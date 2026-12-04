#!/usr/bin/env bash

set -eu

# Replace any site config left by DDEV's Apache/PHP-FPM mode.
rm -f /etc/apache2/sites-enabled/apache-site.conf /etc/apache2/sites-enabled/000-default.conf

sudo cp /mnt/ddev_config/php/*.ini /usr/local/etc/php/conf.d/

if [ ! -e /var/www/vendor ] && [ ! -L /var/www/vendor ]; then
    ln -s /var/www/html/vendor /var/www/vendor
fi
