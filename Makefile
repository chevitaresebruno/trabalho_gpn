SHELL := /bin/bash
COMPOSE := docker compose
TYPST ?= $(shell command -v typst 2>/dev/null || echo $(HOME)/.typst/bin/typst)

.PHONY: up down down-v logs ps seed test test-docker report slides bpmn pacote psql shell

up:            ## sobe a stack completa (db + api + worker + web) com build
	$(COMPOSE) up --build -d

down:          ## derruba os containers, preservando o volume do Postgres
	$(COMPOSE) down

down-v:        ## derruba tudo e apaga o banco (volume pgdata)
	$(COMPOSE) down -v

logs:          ## acompanha os logs
	$(COMPOSE) logs -f --tail=100

ps:            ## status dos serviços
	$(COMPOSE) ps

seed:          ## roda schema + seed demo novamente (idempotente)
	$(COMPOSE) run --rm db-init

test:          ## testes unitários (integração é pulada sem Postgres local)
	cd backend && uv run pytest -q

test-docker:   ## suíte completa (unitários + integração) contra Postgres efêmero
	$(COMPOSE) -f docker-compose.test.yml run --rm --build backend-tests

report:        ## recompila o relatório Typst
	cd report && $(TYPST) compile main.typ

slides:        ## recompila a apresentação Typst
	cd apresentacao && $(TYPST) compile main.typ

pacote:        ## gera entrega_gpn.zip (relatório, processos, slides, README)
	python3 scripts/package.py

bpmn:          ## regenera os .bpmn a partir dos IRs (skill bpmn-builder)
	cd report/processos && for ir in *.ir.json; do \
		python3 $$HOME/Documents/skills/bpmn-builder/scripts/generate.py "$$ir" -o "$${ir%.ir.json}.bpmn"; \
	done

psql:          ## abre um psql dentro do container do Postgres (sem porta no host)
	$(COMPOSE) exec db psql -U $${POSTGRES_USER:-gpn} -d $${POSTGRES_DB:-gpn}

shell:         ## shell no container da API
	$(COMPOSE) exec api sh
