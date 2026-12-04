NAME = inception
COMPOSE = docker compose -p $(NAME) -f srcs/docker-compose.yml

all: up

up:
	$(COMPOSE) build
	$(COMPOSE) up -d --no-build --pull never

build:
	$(COMPOSE) build

down:
	$(COMPOSE) down

stop:
	$(COMPOSE) stop

start:
	$(COMPOSE) start

restart:
	$(COMPOSE) restart

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps -a

clean: down

fclean:
	$(COMPOSE) down --rmi all --volumes

re: fclean
	$(MAKE) all

.PHONY: all up build down stop start restart logs ps clean fclean re
