#!/usr/bin/env sh

set -e

# docker-entrypoint for CI/CLI image
# - allow enabling xdebug at runtime via ENABLE_XDEBUG=1
# - if first arg looks like an option (starts with -) prepend php

# Enable xdebug at runtime if requested
if [ "${ENABLE_XDEBUG:-0}" = "1" ]; then
    if [ -f /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini ]; then
        echo "Enabling xdebug"
        # Use a safe edit method: sed -> temp in /tmp, then overwrite file.
        # This avoids sed creating a temp file in the target directory (which requires directory write permission).
        TMPF=$(mktemp /tmp/docker-php-xdebug.XXXXXX) || TMPF=/tmp/docker-php-xdebug.$$ 
        if sed 's/^xdebug.mode=off/xdebug.mode=coverage/' /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini > "$TMPF"; then
            # Overwrite the original file (requires write permission to the file itself)
            cat "$TMPF" > /usr/local/etc/php/conf.d/docker-php-ext-xdebug.ini || true
        fi
        rm -f "$TMPF" || true
    fi
fi

# first arg is an option (e.g. -v) -> prepend php
if [ "${1#-}" != "$1" ]; then
    set -- php "$@"
fi

exec "$@"
