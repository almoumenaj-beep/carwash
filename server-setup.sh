#!/usr/bin/env bash
#
# Sets up a fresh Ubuntu server (22.04 or 24.04) to run CarWash: PHP 8.4, Nginx, MySQL, the code, the
# database, HTTPS, the scheduler, the web app and the automatic updates (server-update.sh every two minutes).
#
# Run it once as root, on the server:
#
#   curl -fsSL https://raw.githubusercontent.com/almoumenaj-beep/carwash/main/server-setup.sh -o server-setup.sh
#   sudo bash server-setup.sh your-domain.com you@example.com
#
# The domain's A record must already point at this server. Running the script again is safe: it only fills in
# what is missing, so it can be used to retry after a step failed (HTTPS before DNS was ready, for example).
#
# Options, as environment variables:
#   REPO_URL         the git repository to deploy        (default: the CarWash repository on GitHub)
#   BRANCH           the branch to follow                (default: main)
#   APP_DIR          where the code is placed            (default: /var/www/carwash)
#   SEED_DEMO        yes / no: load the demo car wash with its test accounts on the first install
#   INSTALL_FLUTTER  yes / no: install Flutter so the web app is built here (default: yes)
#   FLUTTER_VERSION  the Flutter release to install      (default: 3.50.1, the one the app is built with)

set -Eeuo pipefail

DOMAIN="${1:-${DOMAIN:-}}"
EMAIL="${2:-${EMAIL:-}}"
REPO_URL="${REPO_URL:-https://github.com/almoumenaj-beep/carwash.git}"
BRANCH="${BRANCH:-main}"
APP_DIR="${APP_DIR:-/var/www/carwash}"
SEED_DEMO="${SEED_DEMO:-}"
INSTALL_FLUTTER="${INSTALL_FLUTTER:-yes}"
FLUTTER_VERSION="${FLUTTER_VERSION:-3.50.1}"

PHP_VERSION="8.4"
DB_NAME="carwash"
DB_USER="carwash"
STATE_DIR="/var/lib/carwash"
FLUTTER_DIR="/opt/flutter"
ENV_FILE="$APP_DIR/.env"

log() { printf '\n\033[1;34m==> %s\033[0m\n' "$*"; }
warn() { printf '\033[1;33m!! %s\033[0m\n' "$*"; }
die() { printf '\033[1;31mxx %s\033[0m\n' "$*" >&2; exit 1; }

trap 'die "The setup stopped at line $LINENO. Fix the problem above and run the script again."' ERR

# Runs a command as the web server's user, which owns the code and everything the site writes.
as_www() {
  runuser -u www-data -- env HOME="$STATE_DIR" COMPOSER_HOME="$STATE_DIR/composer" \
    PATH="$FLUTTER_DIR/bin:/usr/local/bin:/usr/bin:/bin" "$@"
}

artisan() { (cd "$APP_DIR" && as_www "php$PHP_VERSION" artisan "$@"); }

composer_install() { (cd "$APP_DIR" && as_www "php$PHP_VERSION" /usr/local/bin/composer install --no-interaction "$@"); }

set_env() {
  local key="$1" value="$2"
  if grep -q "^${key}=" "$ENV_FILE"; then
    sed -i "s|^${key}=.*|${key}=${value}|" "$ENV_FILE"
  else
    printf '%s=%s\n' "$key" "$value" >>"$ENV_FILE"
  fi
}

ask() {
  local question="$1" default="${2:-}" answer=""
  if [ -t 0 ]; then
    read -r -p "$question${default:+ [$default]}: " answer || true
  fi
  printf '%s' "${answer:-$default}"
}

preflight() {
  [ "$(id -u)" -eq 0 ] || die "Run this script as root: sudo bash server-setup.sh"

  # shellcheck disable=SC1091
  . /etc/os-release
  [ "${ID:-}" = "ubuntu" ] || die "This script is for Ubuntu; this server runs ${PRETTY_NAME:-something else}."
  case "${VERSION_ID:-}" in
    22.04 | 24.04) ;;
    *) warn "Tested on Ubuntu 22.04 and 24.04; this is ${VERSION_ID:-unknown}. Continuing anyway." ;;
  esac

  [ -n "$DOMAIN" ] || DOMAIN="$(ask 'Domain of the site (e.g. wash.example.com)')"
  [ -n "$DOMAIN" ] || die "A domain is needed: sudo bash server-setup.sh your-domain.com you@example.com"
  [ -n "$EMAIL" ] || EMAIL="$(ask "Email for the HTTPS certificate notices" "admin@$DOMAIN")"
  [ -n "$EMAIL" ] || die "An email is needed for the HTTPS certificate."
  if [ -z "$SEED_DEMO" ]; then
    SEED_DEMO="$(ask 'Load the demo car wash with test accounts? (yes/no)' 'yes')"
  fi
}

install_packages() {
  log "Installing the system packages (PHP $PHP_VERSION, Nginx, MySQL)"
  export DEBIAN_FRONTEND=noninteractive
  apt-get update -y
  apt-get install -y software-properties-common curl git unzip zip xz-utils ca-certificates cron ufw \
    nginx mysql-server certbot python3-certbot-nginx openssl

  if ! apt-cache policy | grep -q 'ondrej/php'; then
    add-apt-repository -y ppa:ondrej/php
    apt-get update -y
  fi
  apt-get install -y "php$PHP_VERSION-fpm" "php$PHP_VERSION-cli" "php$PHP_VERSION-mysql" "php$PHP_VERSION-intl" \
    "php$PHP_VERSION-gd" "php$PHP_VERSION-mbstring" "php$PHP_VERSION-xml" "php$PHP_VERSION-curl" \
    "php$PHP_VERSION-zip" "php$PHP_VERSION-bcmath"

  update-alternatives --set php "/usr/bin/php$PHP_VERSION" >/dev/null 2>&1 || true

  if ! command -v composer >/dev/null; then
    log "Installing Composer"
    curl -fsSL https://getcomposer.org/installer -o /tmp/composer-setup.php
    "php$PHP_VERSION" /tmp/composer-setup.php --install-dir=/usr/local/bin --filename=composer
    rm -f /tmp/composer-setup.php
  fi

  systemctl enable --now mysql "php$PHP_VERSION-fpm" nginx cron
}

add_swap_if_small() {
  # Building the web app and installing the code can need more memory than a small server has.
  local memory_mb
  memory_mb="$(awk '/MemTotal/ {print int($2 / 1024)}' /proc/meminfo)"
  if [ "$memory_mb" -lt 2500 ] && [ "$(swapon --show --noheadings | wc -l)" -eq 0 ]; then
    log "Adding 2 GB of swap (this server has ${memory_mb} MB of memory)"
    fallocate -l 2G /swapfile
    chmod 600 /swapfile
    mkswap /swapfile >/dev/null
    swapon /swapfile
    grep -q '^/swapfile' /etc/fstab || echo '/swapfile none swap sw 0 0' >>/etc/fstab
  fi
}

fetch_code() {
  log "Fetching the code from $REPO_URL ($BRANCH)"
  mkdir -p "$STATE_DIR" "$APP_DIR"
  chown -R www-data:www-data "$STATE_DIR" "$APP_DIR"

  if [ -d "$APP_DIR/.git" ]; then
    as_www git -C "$APP_DIR" fetch --quiet origin "$BRANCH"
    as_www git -C "$APP_DIR" checkout --quiet "$BRANCH"
    as_www git -C "$APP_DIR" reset --quiet --hard "origin/$BRANCH"
  else
    [ -z "$(ls -A "$APP_DIR")" ] || die "$APP_DIR exists and is not empty, and is not a CarWash checkout."
    as_www git clone --branch "$BRANCH" "$REPO_URL" "$APP_DIR"
  fi
}

setup_database() {
  log "Preparing the database"
  local password
  if [ -f "$ENV_FILE" ] && grep -q '^DB_PASSWORD=.\+' "$ENV_FILE"; then
    password="$(grep '^DB_PASSWORD=' "$ENV_FILE" | cut -d= -f2-)"
  else
    password="$(openssl rand -base64 36 | tr -dc 'A-Za-z0-9' | head -c 24)"
  fi
  DB_PASSWORD="$password"

  mysql <<SQL
CREATE DATABASE IF NOT EXISTS \`$DB_NAME\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
CREATE USER IF NOT EXISTS '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
ALTER USER '$DB_USER'@'localhost' IDENTIFIED BY '$DB_PASSWORD';
GRANT ALL PRIVILEGES ON \`$DB_NAME\`.* TO '$DB_USER'@'localhost';
FLUSH PRIVILEGES;
SQL
}

configure_app() {
  log "Configuring the application"
  [ -f "$ENV_FILE" ] || as_www cp "$APP_DIR/.env.example" "$ENV_FILE"

  set_env APP_ENV production
  set_env APP_DEBUG false
  set_env APP_URL "https://$DOMAIN"
  set_env LOG_LEVEL warning
  set_env DB_CONNECTION mysql
  set_env DB_HOST 127.0.0.1
  set_env DB_PORT 3306
  set_env DB_DATABASE "$DB_NAME"
  set_env DB_USERNAME "$DB_USER"
  set_env DB_PASSWORD "$DB_PASSWORD"
  chown www-data:www-data "$ENV_FILE"
  chmod 640 "$ENV_FILE"

  composer_install --no-dev --optimize-autoloader

  grep -q '^APP_KEY=.\+' "$ENV_FILE" || artisan key:generate --force
  artisan migrate --force
  artisan tenants:provision-defaults

  local tenants
  tenants="$(mysql -N -B -e "SELECT COUNT(*) FROM $DB_NAME.tenants")"
  if [ "$tenants" = "0" ] && [ "$SEED_DEMO" = "yes" ]; then
    log "Loading the demo car wash"
    # The demo data is made with the test-data library, which is a development package.
    composer_install
    artisan db:seed --force
    composer_install --no-dev --optimize-autoloader
    DEMO_LOADED=yes
  fi

  artisan storage:link --force
  artisan app:version
  artisan config:cache
  artisan route:cache
  artisan view:cache
}

configure_php() {
  log "Tuning PHP"
  cat >"/etc/php/$PHP_VERSION/fpm/conf.d/99-carwash.ini" <<INI
upload_max_filesize = 10M
post_max_size = 12M
memory_limit = 256M
expose_php = Off
INI
  systemctl restart "php$PHP_VERSION-fpm"
}

configure_nginx() {
  log "Configuring Nginx for $DOMAIN"
  cat >/etc/nginx/sites-available/carwash <<NGINX
server {
    listen 80;
    listen [::]:80;
    server_name $DOMAIN;
    root $APP_DIR/public;
    index index.php;
    charset utf-8;
    client_max_body_size 10M;

    add_header X-Content-Type-Options nosniff always;
    add_header Referrer-Policy strict-origin-when-cross-origin always;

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
        include snippets/fastcgi-php.conf;
        fastcgi_pass unix:/run/php/php$PHP_VERSION-fpm.sock;
    }

    location ~ /\.(?!well-known) {
        deny all;
    }
}
NGINX
  ln -sf /etc/nginx/sites-available/carwash /etc/nginx/sites-enabled/carwash
  rm -f /etc/nginx/sites-enabled/default
  nginx -t
  systemctl reload nginx
}

enable_https() {
  log "Turning on HTTPS"
  local server_ip domain_ip
  server_ip="$(curl -4 -fsS --max-time 8 https://api.ipify.org || true)"
  domain_ip="$(getent ahostsv4 "$DOMAIN" | awk '{print $1; exit}' || true)"

  if [ -n "$server_ip" ] && [ "$server_ip" != "$domain_ip" ]; then
    warn "$DOMAIN points to '${domain_ip:-nowhere}', not to this server ($server_ip)."
    warn "Point the domain's A record here, wait for it to spread, then run this script again to get HTTPS."
    HTTPS_DONE=no
    return
  fi

  if certbot --nginx -d "$DOMAIN" -m "$EMAIL" --agree-tos --no-eff-email --redirect --non-interactive; then
    HTTPS_DONE=yes
  else
    warn "The HTTPS certificate could not be issued. Run this script again once the problem is fixed."
    HTTPS_DONE=no
  fi
}

configure_firewall() {
  log "Turning on the firewall (SSH and web only)"
  local ssh_port
  ssh_port="$(sshd -T 2>/dev/null | awk '/^port / {print $2; exit}' || true)"
  ufw allow "${ssh_port:-22}/tcp" >/dev/null
  ufw allow 'Nginx Full' >/dev/null
  ufw --force enable >/dev/null
}

install_flutter() {
  [ "$INSTALL_FLUTTER" = "yes" ] || { warn "Flutter is not installed: the web app has to be built elsewhere and uploaded to $APP_DIR/public/app."; return; }

  if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
    log "Installing Flutter $FLUTTER_VERSION (to build the web app here)"
    git clone --depth 1 --branch "$FLUTTER_VERSION" https://github.com/flutter/flutter.git "$FLUTTER_DIR"
    chown -R www-data:www-data "$FLUTTER_DIR"
  fi
  as_www flutter config --no-analytics --no-cli-animations >/dev/null 2>&1 || true
  as_www flutter precache --web
}

install_schedules() {
  log "Installing the scheduler and the automatic updates"
  cat >/etc/cron.d/carwash <<CRON
SHELL=/bin/bash
PATH=/usr/local/sbin:/usr/local/bin:/usr/sbin:/usr/bin:/sbin:/bin
APP_DIR=$APP_DIR

# The app's own scheduled jobs: closing forgotten drawers, no-shows, recurring expenses, expiring points.
* * * * * www-data cd $APP_DIR && php$PHP_VERSION artisan schedule:run >> /dev/null 2>&1

# Looks for new code every two minutes and updates when there is some.
*/2 * * * * root bash $APP_DIR/server-update.sh >> /var/log/carwash-update.log 2>&1
CRON
  chmod 644 /etc/cron.d/carwash

  cat >/etc/logrotate.d/carwash <<'LOGROTATE'
/var/log/carwash-update.log {
    weekly
    rotate 8
    compress
    missingok
    notifempty
}
LOGROTATE
}

build_web_app() {
  [ "$INSTALL_FLUTTER" = "yes" ] || return 0
  log "Building the web app (a few minutes)"
  APP_DIR="$APP_DIR" bash "$APP_DIR/server-update.sh" --web
}

summary() {
  local scheme="https"
  [ "${HTTPS_DONE:-no}" = "yes" ] || scheme="http"

  cat <<DONE

$(printf '\033[1;32m')CarWash is set up.$(printf '\033[0m')

  Site            $scheme://$DOMAIN
  Customer page   $scheme://$DOMAIN/w/<the car wash's slug>
  Code            $APP_DIR  (follows branch '$BRANCH'; updates itself every 2 minutes)
  Update log      /var/log/carwash-update.log
  Settings        $ENV_FILE  (database password is in there)
DONE

  if [ "${DEMO_LOADED:-no}" = "yes" ]; then
    cat <<DEMO

  Demo accounts (change or remove them before real use):
    owner    test@example.com    password: password    PIN: 1234
    cashier  cashier@example.com password: password    PIN: 1111
    customer page: $scheme://$DOMAIN/w/demo
DEMO
  fi

  if [ "${HTTPS_DONE:-no}" != "yes" ]; then
    warn "HTTPS is not on yet: point $DOMAIN at this server, then run this script again."
  fi
  echo
}

DEMO_LOADED=no
HTTPS_DONE=no
DB_PASSWORD=""

preflight
install_packages
add_swap_if_small
fetch_code
setup_database
configure_app
configure_php
configure_nginx
configure_firewall
install_flutter
install_schedules
enable_https
build_web_app
summary
