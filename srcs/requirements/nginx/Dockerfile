FROM debian:bookworm

# Install NGINX and OpenSSL
RUN apt-get update && apt-get install -y \
    nginx \
    openssl \
    && rm -rf /var/lib/apt/lists/*

# Create directory for SSL certificate
RUN mkdir -p /etc/nginx/ssl

RUN rm /etc/nginx/sites-enabled/default

# Generate a self-signed certificate
RUN openssl req -x509 -nodes -days 365 -newkey rsa:2048 \
    -keyout /etc/nginx/ssl/private.key \
    -out /etc/nginx/ssl/certificate.crt \
    -subj "/C=AT/ST=VIE/L=VIE/O=42/CN=ischmutz.42.fr"

# Copy the NGINX configuration
COPY conf/nginx.conf /etc/nginx/conf.d/default.conf

# Expose the mandatory port 443
EXPOSE 443

# Start NGINX daemon in the foreground
CMD ["nginx", "-g", "daemon off;"]