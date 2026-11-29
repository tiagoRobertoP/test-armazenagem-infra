# Infra local do projeto Armazenagem.
#
# Compativel com o GNU Make 3.81 no Windows: as receitas sao so chamadas ao
# docker compose, sem recursos de shell, e os textos nao tem acentos porque o
# cmd.exe nao os exibe direito.

COMPOSE = docker compose

.PHONY: help up down build logs ps db clean test-back test-api test-front

help:
	@echo Alvos disponiveis:
	@echo   make up         - constroi as imagens, sobe tudo e espera ficar pronto
	@echo   make down       - para e remove os containers, mantendo os dados
	@echo   make build      - reconstroi as imagens
	@echo   make logs       - acompanha os logs, Ctrl+C para sair
	@echo   make ps         - mostra o estado dos servicos
	@echo   make db         - sobe apenas o MySQL
	@echo   make clean      - derruba tudo e apaga os dados do banco
	@echo   make test-back  - roda os testes do back em um container Maven
	@echo   make test-api   - roda a collection do Postman contra o back, exige banco limpo
	@echo   make test-front - roda os testes do front em um container Node

up:
	$(COMPOSE) up -d --build --wait

down:
	$(COMPOSE) down

build:
	$(COMPOSE) build

logs:
	$(COMPOSE) logs -f

ps:
	$(COMPOSE) ps

db:
	$(COMPOSE) up -d --wait mysql

clean:
	$(COMPOSE) --profile test down -v

test-back:
	$(COMPOSE) --profile test run --rm back-test

test-api:
	$(COMPOSE) --profile test run --rm api-test

test-front:
	$(COMPOSE) --profile test run --rm front-test
