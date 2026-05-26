#!/bin/bash

sleep 10

if [ ! -f /var/www/wordpress/wp-config.php ]; then

    #creer le fichier wp-config.php avec les infos de cnx a mariadb
    wp config create \
        --allow-root \
        --dbname=$MYSQL_DATABASE \
        --dbuser=$MYSQL_USER \
        --dbpass=$MYSQL_PASSWORD \
        --dbhost=mariadb:3306 \
        --path='/var/www/wordpress'

    #installer wordpress avec les infos donnes 
    wp core install \
        --allow-root \
        --url=https://$DOMAIN_NAME \
        --title="Inception" \
        --admin_user=$WP_ADMIN \
        --admin_password=$WP_ADMIN_PASSWORD \
        --admin_email=$WP_ADMIN_EMAIL \
        --path='/var/www/wordpress'

    #creer user2
    wp user create \
        --allow-root \
        $WP_USER $WP_USER_EMAIL \
        --user_pass=$WP_USER_PASSWORD \
        --role=author \
        --path='/var/www/wordpress'

fi

#la ou php-fpm stocke son pid
mkdir -p /run/php

exec /usr/sbin/php-fpm7.4 -F
