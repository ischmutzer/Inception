#!/bin/bash

# Initialize MariaDB data directory if it's empty
if [ ! -d "/var/lib/mysql/mysql" ]; then
    echo "Initializing MariaDB data directory..."
    mysql_install_db --user=mysql --datadir=/var/lib/mysql
fi

# Read secrets into variables
ROOT_PASS=$(cat /run/secrets/db_root_password)
USER_PASS=$(cat /run/secrets/db_password)

# Start a temporary MariaDB instance to configure users
# We use a temporary socket to avoid external connections during setup
mysqld --user=mysql --datadir=/var/lib/mysql --skip-networking &
pid="$!"

# Wait for MariaDB to start
for i in {30..0}; do
    if mysqladmin ping --silent || mysqladmin -u root -p"$ROOT_PASS" ping --silent; then
        break
    fi
    echo "Waiting for MariaDB to start..."
    sleep 1
done

# Set up the database if it doesn't exist already
if ! mysql -u root -e "USE $DB" >/dev/null 2>&1; then
mysql --user=root << EOF
-- Set root password and secure the installation
ALTER USER 'root'@'localhost' IDENTIFIED BY '$ROOT_PASS';
-- Create WordPress database
CREATE DATABASE IF NOT EXISTS \`$DB\`;
-- Create WordPress user and grant permissions
CREATE USER IF NOT EXISTS '$DB_USER'@'%' IDENTIFIED BY '$USER_PASS';
GRANT ALL PRIVILEGES ON \`$DB\`.* TO '$DB_USER'@'%';
-- Apply changes
FLUSH PRIVILEGES;
EOF

# Shut down the temporary instance
echo "Shutting down temporary MariaDB instance..."
mysqladmin -u root -p$(cat /run/secrets/db_root_password) shutdown
fi

# Start MariaDB for real in the foreground (PID 1)
echo "MariaDB is ready! Starting daemon..."
exec mysqld --user=mysql --datadir=/var/lib/mysql --bind-address=0.0.0.0