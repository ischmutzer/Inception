LOGIN = ischmutz
COMPOSE_FILE = srcs/docker-compose.yml
ENV_FILE=.env

# Use the 'build' command to ensure it reads the Dockerfiles from the build context
all: build up

build:
	@docker compose -f $(COMPOSE_FILE) build

up:
	@docker compose -f $(COMPOSE_FILE) up -d

# Stop and remove containers, networks
clean:
	@docker compose -f $(COMPOSE_FILE) down

# Removes stopped containers, unused networks, dangling images and build cache
fclean: clean
	@docker system prune -fa

# Removes volumes, clearing db
db-reset:
	@docker compose -f $(COMPOSE_FILE) down -v

re: fclean all

.PHONY: all build up clean fclean re