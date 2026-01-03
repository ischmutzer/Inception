FROM debian:bookworm

# Install dependencies: PHP-FPM, PHP-MySQL (for DB connection) and curl
RUN apt-get update && apt-get install -y \
    php8.2-fpm \
    php8.2-mysql \
    curl \
    mariadb-client \
    && rm -rf /var/lib/apt/lists/*

# Create the directory before using it
RUN mkdir -p /var/www/html /run/php

# Install WP-CLI (Command Line Interface for WordPress)
RUN curl -O https://raw.githubusercontent.com/wp-cli/builds/gh-pages/phar/wp-cli.phar \
    && chmod +x wp-cli.phar \
    && mv wp-cli.phar /usr/local/bin/wp

# Copy setup script
COPY tools/setup.sh /usr/local/bin/
RUN chmod +x /usr/local/bin/setup.sh

WORKDIR /var/www/html

# Switches PHP‑FPM from using a Unix domain socket to listening on TCP port 9000.
RUN sed -i 's/listen = \/run\/php\/php8.2-fpm.sock/listen = 9000/g' /etc/php/8.2/fpm/pool.d/www.conf

# Port 9000 for PHP-FPM communication
EXPOSE 9000

# Execute the setup script
ENTRYPOINT ["/usr/local/bin/setup.sh"]