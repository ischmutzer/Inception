FROM debian:bookworm

RUN apt-get update && apt-get install -y \
    mariadb-server \
    #removes apt-get cache to make image size smaller
    && rm -rf /var/lib/apt/lists/*

# MariaDB places runtime files at /var/run/mysql such as the socket and PID file
RUN mkdir -p /var/run/mysqld \
    && chown -R mysql:mysql /var/run/mysqld \
    && chmod 777 /var/run/mysqld

#replaces bind address in mariadb conf file to make sure mariadb is listening on all network interfaces
RUN sed -i 's/bind-address            = 127.0.0.1/bind-address            = 0.0.0.0/' /etc/mysql/mariadb.conf.d/50-server.cnf

COPY tools/setup.sh /usr/local/bin

RUN chmod +x /usr/local/bin/setup.sh

EXPOSE 3306

CMD ["/usr/local/bin/setup.sh"]