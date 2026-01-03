#!/bin/bash

# Wait for MariaDB to be ready before attempting a connection, then try to ping MariaDB admin to check
echo "Waiting for database..."
while ! mariadb-admin ping -h"mariadb" --user=root --password=$(cat /run/secrets/db_root_password) --silent; do
    sleep 1
done
echo "Database is up!"

# Check if WordPress is already downloaded
if [ ! -f /var/www/html/wp-config.php ]; then
    # Download WordPress core
    wp core download --allow-root

    # Create wp-config.php using environment variables
    # Read passwords from Docker secrets ans users from .env
    wp config create --allow-root \
        --dbname=$DB \
        --dbuser=$DB_USER \
        --dbpass=$(cat /run/secrets/db_password) \
        --dbhost=mariadb:3306

    # Install WordPress and create admin user
    wp core install --allow-root \
        --url=$DOMAIN_NAME \
        --title="My inception" \
        --admin_user=$WP_ADMIN_USER \
        --admin_password=$(cat /run/secrets/wp_admin_password) \
        --admin_email=$WP_ADMIN_EMAIL

    # Create regular user
    wp user create $WP_USER $WP_USER_EMAIL --allow-root \
        --user_pass=$(cat /run/secrets/wp_user_password) \
        --role=author
fi

# Set correct permissions
chown -R www-data:www-data /var/www/html
chmod -R 755 /var/www/html

# Start PHP-FPM in the foreground (PID 1)
# -F flag tells it to stay in foreground (non-daemonizing)
echo "WordPress is ready! Starting PHP-FPM..."
exec php-fpm8.2 -F