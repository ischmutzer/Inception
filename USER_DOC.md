# Inception — User Guide

This document describes how to install and run this project.

## Overview
- Services: mariadb, wordpress, nginx.
- Compose file: `srcs/docker-compose.yml`
- Build & orchestration helper: `Makefile` (targets: `build`, `up`, `clean`, `fclean`, `db-reset`, `re`).

## Secrets / Environment
Compose expects secret files referenced in `srcs/docker-compose.yml`. Place plaintext secret files at (relative to repository root):
- `secrets/db_root_password.txt`
- `secrets/db_password.txt`
- `secrets/wp_admin_password.txt`
- `secrets/wp_user_password.txt`

Also provide an `.env` file (same directory as compose) with variables required by the services (e.g. DB name, DB user) if used by your Dockerfiles.

Example to create secrets:
```bash
mkdir -p secrets
echo "strong_root_pass" > secrets/db_root_password.txt
echo "strong_db_pass"   > secrets/db_password.txt
echo "admin_pass"       > secrets/wp_admin_password.txt
echo "site_user_pass"   > secrets/wp_user_password.txt
```
Ensure files are readable by Docker (default file mode is fine).

## Build and Run
From repository root:
```bash
# build images and start containers (detached)
make all

# or manually:
docker compose -f srcs/docker-compose.yml build
docker compose -f srcs/docker-compose.yml up -d
```
Do not run `make` with `sudo` unless you understand the implications (files and volumes may become root-owned).

## Accessing the Site / Admin
- Nginx is published on host port 443 by default. Open:
  - https:/login.42.fr
- WordPress admin:
  - https://login.42.fr/wp-admin
  - Admin username and password: read from `secrets/wp_admin_password.txt` for password and .env for username.

The DNS `login.42.fr` is resolved to point to `127.0.0.1` at `/etc/hosts`. If you are setting this up for the first time in a machine, you need to add `127.0.0.1 login.42.fr` to `/etc/hosts`.

## Stopping and Cleaning
- Stop containers (keep volumes):
```bash
make clean
# or
docker compose -f srcs/docker-compose.yml down
```
- Stop and remove volumes (data lost):
```bash
make db-reset
# or
docker compose -f srcs/docker-compose.yml down -v
```
- Full prune (destructive: removes unused images, networks, build cache):
```bash
make fclean
# note: fclean runs broad docker prune; it is destructive
```

## Logs & Debugging
- Show status:
```bash
docker compose -f srcs/docker-compose.yml ps
or
docker ps
```
- Check logs of a service:
```bash
docker logs <service>
```
- Check whether connection is established
```
curl https://login.42.fr --verbose -k
```

## Common Issues
- 502 Bad Gateway from Nginx:
  - Check `wordpress` and `mariadb` logs for startup errors.
  - Ensure DB credentials and secrets are correct and readable by the containers.
  - If volumes were created as root (from running `make` with sudo), fix ownership or remove volumes and recreate.
  - `depends_on` does not wait for service readiness; backend may not be ready when nginx receives requests.

- Permission problems:
  - Avoid running `make` with `sudo`. If you must run as root, chown host data dirs afterwards:
  ```bash
  sudo chown -R $USER:$USER /home/$USER/data
  ```

## Useful Commands
```bash
# rebuild images and restart
make re

# bring stack up (detached)
make up

# build only
make build
```

## Notes
- The Docker Compose file uses named volumes for persistence; removing containers does not remove those volumes unless `-v` is used.
- Keep secret files hidden.
- For production use, add healthchecks and proper HTTPS certificates; the provided Nginx uses a self-signed cert for local testing.
