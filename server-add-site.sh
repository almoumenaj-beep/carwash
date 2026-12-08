#!/usr/bin/env bash
#
# Adds CarWash as one more site on a server that already hosts other sites (Nginx, PHP-FPM and MySQL in place).
# Unlike server-setup.sh, which prepares a whole empty server, this one never touches what is already there:
# it only creates things named after the site, and it checks every Nginx and PHP-FPM change before applying it.
#
# What it creates (SITE defaults to "labspark"):
#   - a Linux user and group SITE, which owns the code and runs the site
#   - the code in /var/www/SITE, and the job state in /var/lib/SITE
#   - a MySQL database and user SITE, with a random password (kept in the site's .env)
#   - a PHP-FPM pool SITE (/etc/php/<version>/fpm/pool.d/SITE.conf, socket /run/php/SITE.sock)
#   - an Nginx site /etc/nginx/sites-available/SITE, and its HTTPS certificate
#   - /etc/cron.d/SITE: the scheduler every minute and server-update.sh every two minutes, both run as SITE
#   - a backup of the existing Nginx and PHP-FPM settings in /root/backup-before-SITE-<time>.tar.gz
#
# Run it once as root:
#   sudo bash server-add-site.sh labspark.io [you@example.com]
#
# The email is optional: without it the certificate uses the account the other sites already registered.
#
# The domain must already reach this server (through Cloudflare when the firewall only lets Cloudflare in).
# Running it again is safe: it only fills in what is missing, so it can retry the HTTPS step.
#
# Options, as environment variables:
#   SITE         name used for the user, folders, database, pool and Nginx site   (default: labspark)
#   REPO_URL     the git repository to deploy       (default: the CarWash repository on GitHub)
#   BRANCH       the branch to follow               (default: main)
#   SEED_DEMO    yes / no: load the demo car wash and replace its passwords with random ones (default: no)
#   PHP_VERSION  the PHP-FPM version to use         (default: the installed php command's)

set -Eeuo pipefail

DOMAIN="${1:-${DOMAIN:-}}"
EMAIL="${2:-${EMAIL:-}}"
SITE="${SITE:-labspark}"
REPO_URL="${REPO_URL:-https://github.com/almoumenaj-beep/carwash.git}"
BRANCH="${BRANCH:-main}"
SEED_DEMO="${SEED_DEMO:-no}"
PHP_VERSION="${PHP_VERSION:-$(php -r 'echo PHP_MAJOR_VERSION . "." . PHP_MINOR_VERSION;' 2>/dev/null || true)}"

APP_DIR="/var/www/$SITE"
STATE_DIR="/var/lib/$SITE"
LOG_DIR="/var/log/$SITE"
ENV_FILE="$APP_DIR/.env"
POOL_FILE="/etc/php/$PHP_VERSION/fpm/pool.d/$SITE.conf"
NGINX_FILE="/etc/nginx/sites-available/$SITE"
NGINX_LINK="/etc/nginx/sites-enabled/$SITE"
SOCKET="/run/php/$SITE.sock"

log() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
die() { printf '\033[1;31mxx %s\033[0m\n' "$*" >&2; exit 1; }

trap 'die "Stopped at line $LINENO. Nothing of the other sites was changed; fix the problem above and run the script again."' ERR

as_site() {
  runuser -u "$SITE" -- env HOME="$STATE_DIR" COMPOSER_HOME="$STATE_DIR/composer" \
    PATH="/usr/local/bin:/usr/bin:/bin" "$@"
}

artisan() { (cd "$APP_DIR" && as_site "php$PHP_VERSION" artisan "$@"); }

composer_install() { (cd "$APP_DIR" && as_site "php$PHP_VERSION" /usr/local/bin/composer install --no-interaction "$@"); }

set_env() {
  local key="$1" value="$2"
  if grep -q "^${key}=" "$ENV_FILE"; then
    sed -i "s|^${key}=.*|${key}=${value}|" "$ENV_FILE"
  else
    printf '%s=%s\n' "$key" "$value" >>"$ENV_FILE"
  fi
}

random_text() { openssl rand -base64 48 | tr -dc 'A-Za-z0-9' | head -c "$1"; }

preflight() {
  [ "$(id -u)" -eq 0 ] || die "Run this script as root: sudo bash server-add-site.sh domain email"
  [ -n "$DOMAIN" ] || die "A domain is needed: sudo bash server-add-site.sh your-domain.com you@example.com"
  [[ "$SITE" =~ ^[a-z][a-z0-9_-]{1,30}$ ]] || die "SITE must be lowercase letters, digits, - or _ (got '$SITE')."

  for command_name in nginx mysql composer git certbot openssl; do
    command -v "$command_name" >/dev/null || die "$command_name is not installed: this script is for a server that already runs sites."
  done
  [ -n "$PHP_VERSION" ] && [ -d "/etc/php/$PHP_VERSION/fpm/pool.d" ] || die "No PHP-FPM found for version '${PHP_VERSION:-?}'."
  command -v "php-fpm$PHP_VERSION" >/dev/null || die "php-fpm$PHP_VERSION is missing."

  if [ -d "$APP_DIR" ] && [ ! -d "$APP_DIR/.git" ] && [ -n "$(ls -A "$APP_DIR")" ]; then
    die "$APP_DIR exists and is not a CarWash checkout; not touching it."
  fi
  if getent passwd "$SITE" >/dev/null && [ "$(getent passwd "$SITE" | cut -d: -f6)" != "$STATE_DIR" ]; then
    die "A user named '$SITE' already exists and is not this site's; choose another SITE name."
  fi
}

backup_settings() {
  local archive="/root/backup-before-$SITE-$(date +%Y%m%d-%H%M%S).tar.gz"
  log "Backing up the Nginx and PHP-FPM settings to $archive"
  tar -czf "$archive" /etc/nginx "/etc/php/$PHP_VERSION/fpm" /etc/cron.d /etc/letsencrypt/renewal 2>/dev/null
  chmod 600 "$archive"
}

create_user() {
  log "Creating the user $SITE and its folders"
  if ! getent passwd "$SITE" >/dev/null; then
    useradd --system --user-group --home-dir "$STATE_DIR" --no-create-home --shell /usr/sbin/nologin "$SITE"
  fi
  install -d -o "$SITE" -g "$SITE" -m 755 "$APP_DIR" "$STATE_DIR" "$LOG_DIR"
}

fetch_code() {
  log "Fetching the code from $REPO_URL ($BRANCH)"
  as_site git ls-remote --heads "$REPO_URL" "$BRANCH" | grep -q . || die "Cannot read $REPO_URL (is it public? does the branch '$BRANCH' exist?)."

  if [ -d "$APP_DIR/.git" ]; then
    as_site git -C "$APP_DIR" fetch --quiet origin "$BRANCH"
    as_site git -C "$APP_DIR" checkout --quiet "$BRANCH"
    as_site git -C "$APP_DIR" reset --quiet --hard "origin/$BRANCH"
  else
    as_site git clone --branch "$BRANCH" "$REPO_URL" "$APP_DIR"
  fi
}

setup_database() {
  log "Preparing the database $SITE"
  if [ -f "$ENV_FILE" ] && grep -q '^DB_PASSWORD=.\+' "$ENV_FILE"; then
    DB_PASSWORD="$(grep '^DB_PASSWORD=' "$ENV_FILE" | cut -d= -f2-)"
  else
    DB_PASSWORD="$(random_text 28)"
  fi

  mysql <<SQL
CREATE DATABASE IF NOT EXISTS \`$SITE\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '$SITE'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER '$SITE'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL PRIVILEGES ON \`$SITE\`.* TO '$SITE'@'localhost';
FLUSH PRIVILEGES;
SQL
}

configure_app() {
  log "Configuring the application"
  [ -f "$ENV_FILE" ] || as_site cp "$APP_DIR/.env.example" "$ENV_FILE"

  set_env APP_ENV production
  set_env APP_DEBUG false
  set_env APP_URL "https://$DOMAIN"
  set_env LOG_LEVEL warning
  set_env DB_CONNECTION mysql
  set_env DB_HOST 127.0.0.1
  set_env DB_PORT 3306
  set_env DB_DATABASE "$SITE"
  set_env DB_USERNAME "$SITE"
  set_env DB_PASSWORD "$DB_PASSWORD"
  chown "$SITE:$SITE" "$ENV_FILE"
  chmod 600 "$ENV_FILE"

  composer_install --no-dev --optimize-autoloader

  grep -q '^APP_KEY=.\+' "$ENV_FILE" || artisan key:generate --force
  artisan migrate --force
  artisan tenants:provision-defaults

  local tenants
  tenants="$(mysql -N -B -e "SELECT COUNT(*) FROM \`$SITE\`.tenants")"
  if [ "$tenants" = "0" ] && [ "$SEED_DEMO" = "yes" ]; then
    log "Loading the demo car wash, with random passwords instead of the well-known ones"
    # The demo data is made with the test-data library, which is a development package.
    composer_install
    artisan db:seed --force
    composer_install --no-dev --optimize-autoloader
    replace_demo_credentials
  fi

  artisan storage:link --force
  artisan app:version
  artisan config:cache
  artisan route:cache
  artisan view:cache
}

replace_demo_credentials() {
  OWNER_PASSWORD="$(random_text 16)"
  OWNER_PIN="$(printf '%06d' $((RANDOM * 32768 % 900000 + 100000)))"
  CASHIER_PASSWORD="$(random_text 16)"
  CASHIER_PIN="$(printf '%06d' $((RANDOM * 32768 % 900000 + 100000)))"

  artisan tinker --execute "
    foreach ([
      'test@example.com' => ['$OWNER_PASSWORD', '$OWNER_PIN'],
      'cashier@example.com' => ['$CASHIER_PASSWORD', '$CASHIER_PIN'],
    ] as \$email => [\$password, \$pin]) {
      App\\Models\\User::withoutGlobalScopes()->where('email', \$email)->firstOrFail()
        ->forceFill(['password' => Illuminate\\Support\\Facades\\Hash::make(\$password), 'pin_hash' => Illuminate\\Support\\Facades\\Hash::make(\$pin)])
        ->save();
    }
  " >/dev/null
  DEMO_LOADED=yes
}

configure_php_pool() {
  if [ -f "$POOL_FILE" ]; then
    log "The PHP-FPM pool $SITE already exists; leaving it as it is"
    return
  fi

  log "Adding the PHP-FPM pool $SITE"
  cat >"$POOL_FILE" <<POOL
[$SITE]
user = $SITE
group = $SITE
listen = $SOCKET
listen.owner = www-data
listen.group = www-data
listen.mode = 0660
pm = dynamic
pm.max_children = 10
pm.start_servers = 2
pm.min_spare_servers = 1
pm.max_spare_servers = 4
pm.max_requests = 500
POOL

  if ! "php-fpm$PHP_VERSION" -t; then
    rm -f "$POOL_FILE"
    die "The PHP-FPM settings did not pass the check; the new pool was removed and nothing was reloaded."
  fi
  # A graceful reload: the other sites keep answering while the workers are replaced one by one.
  systemctl reload "php$PHP_VERSION-fpm"
  local waited=0
  while [ ! -S "$SOCKET" ] && [ "$waited" -lt 20 ]; do
    sleep 0.5
    waited=$((waited + 1))
  done
  [ -S "$SOCKET" ] || die "The pool started but $SOCKET did not appear."
}

configure_nginx() {
  if [ -f "$NGINX_FILE" ]; then
    log "The Nginx site $SITE already exists; leaving it as it is"
    return
  fi

  log "Adding the Nginx site for $DOMAIN"
  local names="$DOMAIN"
  if getent ahosts "www.$DOMAIN" >/dev/null; then
    names="$DOMAIN www.$DOMAIN"
  fi

  cat >"$NGINX_FILE" <<NGINX
server {
    listen 80;
    listen [::]:80;
    server_name $names;
    root $APP_DIR/public;
    index index.php;
    charset utf-8;
    client_max_body_size 10M;
    server_tokens off;

    add_header X-Frame-Options "SAMEORIGIN" always;
    add_header X-Content-Type-Options "nosniff" always;
    add_header Referrer-Policy "strict-origin-when-cross-origin" always;

    gzip on;
    gzip_types text/css application/javascript application/json image/svg+xml application/wasm;

    location / {
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    # The web app is rebuilt on updates, so the browser must always check for a newer copy.
    location /app/ {
        index index.html;
        add_header Cache-Control "no-cache" always;
        # A location with its own add_header drops the ones of the server block, so they are repeated here.
        add_header X-Frame-Options "SAMEORIGIN" always;
        add_header X-Content-Type-Options nosniff always;
        add_header Referrer-Policy strict-origin-when-cross-origin always;
        try_files \$uri \$uri/ /index.php?\$query_string;
    }

    location ~ \.php\$ {
        fastcgi_pass unix:$SOCKET;
        fastcgi_param SCRIPT_FILENAME \$realpath_root\$fastcgi_script_name;
        include fastcgi_params;
        fastcgi_hide_header X-Powered-By;
        fastcgi_read_timeout 60;
    }

    location ~ /\.(?!well-known).* {
        deny all;
    }
}
NGINX
  ln -sf "$NGINX_FILE" "$NGINX_LINK"

  if ! nginx -t; then
    rm -f "$NGINX_LINK" "$NGINX_FILE"
    die "The Nginx settings did not pass the check; the new site was removed and nothing was reloaded."
  fi
  systemctl reload nginx
}

enable_https() {
  log "Asking for the HTTPS certificate"
  local domains=(-d "$DOMAIN")
  grep -q "www.$DOMAIN" "$NGINX_FILE" && domains+=(-d "www.$DOMAIN")

  # Without an email, certbot uses the account the other sites already registered.
  local contact=()
  [ -z "$EMAIL" ] || contact=(-m "$EMAIL")

  if certbot --nginx "${domains[@]}" "${contact[@]}" --agree-tos --no-eff-email --redirect --non-interactive; then
    HTTPS_DONE=yes
  else
    warn "The certificate could not be issued (is the domain active and does it reach this server?). Run this script again later."
    HTTPS_DONE=no
  fi
  nginx -t
}

install_schedules() {
  log "Installing the scheduler and the automatic updates (run as $SITE)"
  cat >"/etc/cron.d/$SITE" <<CRON
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
APP_DIR=$APP_DIR
STATE_DIR=$STATE_DIR
WEB_USER=$SITE
PHP_VERSION=$PHP_VERSION
RELOAD_FPM=0

# The app's own scheduled jobs: closing forgotten drawers, no-shows, recurring expenses, expiring points.
* * * * * $SITE cd $APP_DIR && php$PHP_VERSION artisan schedule:run >> /dev/null 2>&1

# Looks for new code every two minutes and updates when there is some.
*/2 * * * * $SITE bash $APP_DIR/server-update.sh >> $LOG_DIR/update.log 2>&1
CRON
  chmod 644 "/etc/cron.d/$SITE"

  cat >"/etc/logrotate.d/$SITE" <<LOGROTATE
$LOG_DIR/update.log {
    weekly
    rotate 8
    compress
    missingok
    notifempty
}
LOGROTATE
}

summary() {
  local scheme="https"
  [ "${HTTPS_DONE:-no}" = "yes" ] || scheme="http"

  cat <<DONE

$(printf '\033[1;32m')$SITE is added.$(printf '\033[0m')

  Site            $scheme://$DOMAIN
  Customer page   $scheme://$DOMAIN/w/<the car wash's slug>
  Code            $APP_DIR  (user $SITE, branch '$BRANCH', updates itself every 2 minutes)
  Settings        $ENV_FILE
  Database        $SITE (user $SITE), password: $DB_PASSWORD
  PHP-FPM pool    $POOL_FILE  (socket $SOCKET)
  Nginx site      $NGINX_FILE
  Cron            /etc/cron.d/$SITE
  Update log      $LOG_DIR/update.log
  Backup          $(ls -1t /root/backup-before-"$SITE"-*.tar.gz | head -1)
DONE

  if [ "${DEMO_LOADED:-no}" = "yes" ]; then
    cat <<DEMO

  Demo car wash (slug demo), with random credentials:
    owner    test@example.com     password: $OWNER_PASSWORD    PIN: $OWNER_PIN
    cashier  cashier@example.com  password: $CASHIER_PASSWORD    PIN: $CASHIER_PIN
DEMO
  fi

  if [ "${HTTPS_DONE:-no}" != "yes" ]; then
    warn "HTTPS is not on yet: once $DOMAIN reaches this server, run this script again."
  fi
  echo
}

DEMO_LOADED=no
HTTPS_DONE=no
DB_PASSWORD=""

preflight
backup_settings
create_user
fetch_code
setup_database
configure_app
configure_php_pool
configure_nginx
install_schedules
enable_https
summary
