# Inception - Developer Guide
This document explains how to set up, build, run and manage the project for development.

## Repository layout
- srcs/docker-compose.yml — Compose definition for services.
- srcs/requirements/* — build contexts (mariadb, wordpress, nginx).
- secrets/ — plaintext secret files (not tracked).
- Makefile — helper targets: `build`, `up`, `clean`, `db-reset`, `fclean`, `re`.

## Secrets and environment
Compose expects secret files (relative to repo root):
- secrets/db_root_password.txt
- secrets/db_password.txt
- secrets/wp_admin_password.txt
- secrets/wp_user_password.txt

Create example secrets:
```bash
mkdir -p secrets
echo "strong_root_pass" > secrets/db_root_password.txt
echo "strong_db_pass"  > secrets/db_password.txt
echo "admin_pass"      > secrets/wp_admin_password.txt
echo "site_user_pass"  > secrets/wp_user_password.txt
```

Compose uses an `.env` file, create it next to `srcs/docker-compose.yml` with required variables (DB name/user, etc).

```
DOMAIN_NAME=login.42.fr
LOGIN=<login>

# Database connection for WordPress
DB=login_db
DB_USER=login_user

# WordPress Admin/User setup
WP_ADMIN_USER=wp_dev_login
WP_ADMIN_EMAIL=login@42.fr
WP_USER=wp_dummy_login
WP_USER_EMAIL=login_2@42.fr

# Volumes and Network names
NETWORK_NAME=login_net
DB_VOLUME=login_db_vol
WP_VOLUME=login_wp_vol

```
Replace <login> with your username

Secrets are exposed inside containers at `/run/secrets/<name>`.

## Build and launch
From repo root:

- Build all images:
```bash
make build
```

- Start stack (detached):
```bash
make all
```

Do not run `make` with `sudo` unless necessary — it may create root-owned files/volumes.

## Stop and clean
- Stop containers (keep volumes):
```bash
make clean
```

- Remove containers + volumes created by compose (data lost):
```bash
make db-reset
```

- Full destructive prune (images, networks, caches):
```bash
make fclean
```

## Inspecting and managing containers
- Show status:
```bash
docker ps
```

- Service logs:
```bash
docker logs <service>
```

- Exec into a running container:
```bash
docker exec -it <container> bash
```

## Volumes and data persistence
This project uses named volumes declared in the compose file.

Common volume commands:
- List volumes:
```bash
docker volume ls
```
- Inspect a volume:
```bash
docker volume inspect <volume-name>
```
- Examine files inside a volume:
```bash
docker run --rm -v <volume-name>:/data --entrypoint ls <service>:latest -la /data
```
- Fix ownership inside volume (example for MariaDB):
```bash
docker run --rm -v <volume-name>:/var/lib/mysql <service>:latest sh -c "chown -R mysql:mysql /var/lib/mysql"
```
- Remove a specific volume:
```bash
docker volume rm <volume-name>
```

## Verify services are healthy
- HTTP check:
```bash
curl -kI https://localhost/
```
- Database connectivity:
```bash
# from host (if port exposed) or exec into container
docker exec -it mariadb bash
mysql -u root -p
```
Input database root password.

## Troubleshooting common issues
- 502 Bad Gateway:
  - Check `wordpress` and `mariadb` logs; confirm PHP-FPM/socket is up.
  - Ensure DB credentials match secrets.
  - If volumes were created by `root` (from sudo), chown the files as shown above.

- Permissions:
  - Avoid `sudo make`. If host files/dirs are root-owned, chown them back to your user.

- Service readiness:
  - `depends_on` in compose only controls start order, not readiness.

## Useful Commands

### Inspect certificate
```
openssl x509 -in certificate.crt -text -noout
```

### Inspect connection

By using the following commands you can check that the connection is established securely using TLSv1.3 and that responses are only
received through port 443.

```
curl https://login.42.fr --verbose //can check against login.42.fr:443 and http://login.42.fr
curl -vI https://login.42.fr -k 2>&1 | grep -E "TLS|SSL"
```

### Inspect DNS resolution
```
cat /etc/hosts | grep login.42.fr
ping login.42.fr
```

### Access Database

```
docker exec mariadb bash
mysql -u root -p
```