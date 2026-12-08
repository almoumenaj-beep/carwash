#!/usr/bin/env bash
#
# Brings the server up to date with the git branch it follows. server-setup.sh schedules it to run every two
# minutes; when there is nothing new it ends at once and prints nothing. When there is new code it:
#
#   1. puts the site in maintenance mode for the few seconds it needs,
#   2. pulls the code, installs packages when they changed, runs the database migrations,
#   3. refreshes the caches and writes the new version (shown in the footer of the screens),
#   4. rebuilds the web app when anything of the app changed (needs Flutter, installed by the setup),
#   5. puts the site back, or puts the old code back if a step failed.
#
# A commit that failed is not tried again until a newer one arrives. Everything is logged with times in
# /var/log/carwash-update.log (the cron job writes it).
#
# Run by hand, as root:
#   bash server-update.sh          update now if there is something new
#   bash server-update.sh --web    also rebuild the web app, even if nothing changed

set -uo pipefail

# The whole script lives in a function that is read before it runs: an update replaces this very file, and bash
# must not be reading it while that happens.
main() {
  local APP_DIR="${APP_DIR:-/var/www/carwash}"
  local PHP_VERSION="${PHP_VERSION:-8.4}"
  local STATE_DIR="${STATE_DIR:-/var/lib/carwash}"
  local FLUTTER_DIR="${FLUTTER_DIR:-/opt/flutter}"
  local COMPOSER_BIN="${COMPOSER_BIN:-/usr/local/bin/composer}"
  # The user that owns the code. On a server shared with other sites it is the site's own user, and the job can
  # run as that user directly (no root); PHP-FPM is then not reloaded, since the other sites share it.
  local WEB_USER="${WEB_USER:-www-data}"
  local RELOAD_FPM="${RELOAD_FPM:-1}"
  local FORCE_WEB=0
  [ "${1:-}" = "--web" ] && FORCE_WEB=1

  log() { printf '%s  %s\n' "$(date '+%Y-%m-%d %H:%M:%S')" "$*"; }

  as_www() {
    if [ "$(id -u)" -eq 0 ]; then
      runuser -u "$WEB_USER" -- env HOME="$STATE_DIR" COMPOSER_HOME="$STATE_DIR/composer" \
        PATH="$FLUTTER_DIR/bin:/usr/local/bin:/usr/bin:/bin" "$@"
    else
      env HOME="$STATE_DIR" COMPOSER_HOME="$STATE_DIR/composer" \
        PATH="$FLUTTER_DIR/bin:/usr/local/bin:/usr/bin:/bin" "$@"
    fi
  }
  artisan() { (cd "$APP_DIR" && as_www "php$PHP_VERSION" artisan "$@"); }
  git_() { as_www git -C "$APP_DIR" "$@"; }

  if [ "$(id -u)" -ne 0 ] && [ "$(id -un)" != "$WEB_USER" ]; then
    echo "Run as root or as $WEB_USER: sudo bash server-update.sh" >&2
    return 1
  fi
  [ -d "$APP_DIR/.git" ] || { echo "No CarWash checkout in $APP_DIR" >&2; return 1; }
  mkdir -p "$STATE_DIR"
  [ "$(id -u)" -ne 0 ] || chown "$WEB_USER:$WEB_USER" "$STATE_DIR"

  # One update at a time: the cron job starts a new one every two minutes, and a web build can take longer.
  exec 9>"$STATE_DIR/update.lock"
  flock -n 9 || return 0

  local branch local_sha remote_sha changed=""
  branch="$(git_ rev-parse --abbrev-ref HEAD)"

  if ! git_ fetch --quiet origin "$branch" 2>"$STATE_DIR/fetch.err"; then
    # Say so once, not every two minutes.
    if [ ! -f "$STATE_DIR/fetch-failed" ]; then
      log "Could not reach the repository: $(tr '\n' ' ' <"$STATE_DIR/fetch.err")"
      touch "$STATE_DIR/fetch-failed"
    fi
    return 0
  fi
  rm -f "$STATE_DIR/fetch-failed"

  local_sha="$(git_ rev-parse HEAD)"
  remote_sha="$(git_ rev-parse "origin/$branch")"

  if [ "$local_sha" = "$remote_sha" ] && [ "$FORCE_WEB" -eq 0 ]; then
    return 0
  fi

  if [ "$local_sha" != "$remote_sha" ]; then
    if [ "$(cat "$STATE_DIR/failed-sha" 2>/dev/null || true)" = "$remote_sha" ]; then
      return 0
    fi

    changed="$(git_ diff --name-only "$local_sha" "$remote_sha")"
    log "Updating ${local_sha:0:7} -> ${remote_sha:0:7} ($branch)"

    artisan down --retry=30 >/dev/null 2>&1 || true

    if ! update_code "$remote_sha" "$changed"; then
      log "FAILED, putting back ${local_sha:0:7}"
      echo "$remote_sha" >"$STATE_DIR/failed-sha"
      git_ reset --quiet --hard "$local_sha"
      if echo "$changed" | grep -qE '^composer\.(json|lock)$'; then
        (cd "$APP_DIR" && as_www "php$PHP_VERSION" $COMPOSER_BIN install --no-dev --optimize-autoloader --no-interaction >/dev/null 2>&1)
      fi
      refresh_caches
      artisan up >/dev/null 2>&1 || true
      return 1
    fi

    rm -f "$STATE_DIR/failed-sha"
    artisan up >/dev/null 2>&1 || true
  fi

  # The web app: when something of it changed, when asked, or when it has never been built.
  if [ "$FORCE_WEB" -eq 1 ] || echo "$changed" | grep -qE '^mobile/(lib|web|assets|pubspec\.)'; then
    build_web_app
  elif [ ! -f "$APP_DIR/public/app/index.html" ] && [ -x "$FLUTTER_DIR/bin/flutter" ]; then
    build_web_app
  fi

  [ "$local_sha" = "$remote_sha" ] || log "Done: now at $(version)"
  return 0
}

# The version the last update wrote, e.g. "v1.0.160".
version() { grep -o '"version": *"[^"]*"' "$APP_DIR/storage/app/version.json" 2>/dev/null | cut -d'"' -f4 | sed 's/^/v/'; }

refresh_caches() {
  artisan config:cache >/dev/null 2>&1
  artisan route:cache >/dev/null 2>&1
  artisan view:cache >/dev/null 2>&1
  reload_php
}

# Opcache re-reads changed files on its own; the reload only speeds that up, so it is skipped on shared servers.
reload_php() {
  [ "$RELOAD_FPM" = "1" ] && [ "$(id -u)" -eq 0 ] || return 0
  systemctl reload "php$PHP_VERSION-fpm" >/dev/null 2>&1 || true
}

# Steps that must all work; each is checked, since a function used in `if` does not stop on errors.
update_code() {
  local remote_sha="$1" changed="$2"

  git_ reset --quiet --hard "$remote_sha" || return 1

  if echo "$changed" | grep -qE '^composer\.(json|lock)$'; then
    log "Packages changed, installing them"
    (cd "$APP_DIR" && as_www "php$PHP_VERSION" $COMPOSER_BIN install --no-dev --optimize-autoloader --no-interaction >/dev/null) || return 1
  fi

  artisan migrate --force >/dev/null || return 1
  # Defaults added by new versions (roles, expense categories...) reach every car wash; existing data is kept.
  artisan tenants:provision-defaults >/dev/null || return 1
  artisan storage:link --force >/dev/null 2>&1 || true
  artisan app:version >/dev/null || return 1
  artisan config:cache >/dev/null || return 1
  artisan route:cache >/dev/null || return 1
  artisan view:cache >/dev/null || return 1
  reload_php

  return 0
}

# Builds the web app aside and swaps it in, so the site never shows a half-built one. A failed build leaves
# the current web app as it is.
build_web_app() {
  if [ ! -x "$FLUTTER_DIR/bin/flutter" ]; then
    log "The web app changed but Flutter is not installed here: build it elsewhere and upload it to $APP_DIR/public/app"
    return 0
  fi

  log "Building the web app"
  local out="$APP_DIR/storage/app/web-build"
  rm -rf "$out"

  if (cd "$APP_DIR/mobile" && as_www flutter pub get >/dev/null && as_www nice -n 10 flutter build web --release --base-href /app/ -o "$out" >/dev/null); then
    rm -rf "$APP_DIR/public/app.old"
    [ -d "$APP_DIR/public/app" ] && mv "$APP_DIR/public/app" "$APP_DIR/public/app.old"
    mv "$out" "$APP_DIR/public/app"
    rm -rf "$APP_DIR/public/app.old"
    log "Web app built"
  else
    rm -rf "$out"
    log "The web app could not be built: the site keeps the previous one. Run 'bash $APP_DIR/server-update.sh --web' to see why."
  fi
}

# One line, so bash has read all of it before an update can replace this file.
main "$@"; exit $?
