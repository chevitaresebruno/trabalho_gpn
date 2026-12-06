# Cidadão Digital — módulo Saúde (entrega GPN + IC)

Monorepo de entrega interna do trabalho de **Gerência de Processos de Negócio**
(Ifes, Bacharelado em Sistemas de Informação) e do módulo Saúde da IC *
*"Cidadão Digital: desenvolvimento de um super aplicativo mobile para integração
de serviços públicos e cidadania na Grande Vitória/ES"**.

O protótipo operacionaliza os dois processos modelados em BPMN:

- **P1 — Publicação de dados de saúde no Cidadão Digital** (colaboração
  multi-pool: Cidadão ⇄ App ⇄ SESA-ES ⇄ OpenStreetMap): ciclo periódico de
  ingestão, validação, curadoria de exceções, publicação georreferenciada e
  notificação de campanhas;
- **P2 — Acompanhamento vacinal mediado pelo app** (colaboração: Cidadão ⇄ App
  ⇄ UBS): detecção de doses em atraso, lembrete, solicitação de agendamento,
  encaminhamento à UBS e resposta (confirmação com data/local ou recusa).

> O trabalho da disciplina não exige implementação; este app é um incremento que
> torna os protótipos demonstráveis ponta a ponta e alimenta as seções 4.6
> (interfaces) e 4.7 (rastreabilidade) do relatório em [`report/`](report/).

## Stack e arquitetura

- **Backend**: FastAPI + SQLAlchemy 2 + psycopg (Python 3.14), JWT + RBAC.
- **Worker**: APScheduler (rota diária do P2 às 07:00, `America/Sao_Paulo`).
- **Frontend**: React 19 + Vite + TypeScript + Tailwind CSS v4 + Leaflet.
- **Banco**: PostgreSQL 17, **sem porta publicada** e em rede `internal`.
- **Infra**: Docker Compose com builds multi-stage; nginx não-provisionado
  (`nginx-unprivileged`) servindo o SPA e fazendo proxy de `/api`.

```
host ── :8080 ──> [web: nginx + SPA]
                       │ /api (proxy)
                       ▼
                  [api: FastAPI] ──┐
                       │            ├── rede "edge"    (web ⇄ api)
                  [worker] ─────────┼── rede "backend" (api ⇄ worker ⇄ db)
                       │            │      internal: true
                       ▼            │
                  [db: Postgres 17]─┘   sem ports:, fechado para o host
```

Somente o serviço `web` publica porta no host (`8080`). O Postgres só é
acessível de dentro da rede interna do Compose — inspeção via
`make psql` (`docker compose exec db psql ...`). O tráfego entre containers
não sai para a rede física além do necessário.

## Como rodar

```sh
cp .env.example .env        # ajuste segredos se desejar
make up                     # ou: docker compose up --build -d
```

- App: <http://localhost:8080>
- Documentação OpenAPI: <http://localhost:8080/api/docs>
- Healthcheck: <http://localhost:8080/api/healthz>

O serviço `db-init` cria o schema e aplica o seed demo de forma idempotente
(re-rodar `make seed` não duplica dados).

### Contas demo (senha `demo1234`)

| Perfil | E-mail | Papel no app |
|---|---|---|
| Cidadão | `cidadao@demo.com` | carteira vacinal, mapa, agendamentos, reportes |
| Curadoria | `staff@demo.com` | disparar P1, fila de curadoria, publicar unidades |
| UBS | `ubs@demo.com` | fila de agendamentos, confirmar/recusar |

## Roteiro de demonstração

1. **P1 — publicação**: entre como *Curadoria* → **Disparar ciclo P1**. O painel
   mostra a execução (`unidades`, `campanhas`, `itens de curadoria`). Abra
   **Curadoria** e resolva um reporte (as fixtures incluem dois registros
   inválidos propositais: unidade fora da área e campanha com período invertido).
2. **P2 — acompanhamento vacinal**: como *Cidadão*, abra **Carteira** → a dose de
   Influenza aparece **em atraso** (o seed cria datas relativas a hoje). Leia o
   alerta em **Alertas** e **Solicite agendamento** escolhendo a UBS.
3. **Resposta da UBS**: como *UBS*, abra a **Fila**, **Confirme** a data/hora
   (ou recuse com motivo). O cidadão recebe a notificação e vê a dose como
   **Agendada** em **Carteira/Agenda**.
4. **Exceção do P1**: reinicie a API com
   `SIMULATE_SOURCE_FAILURE=sesa` no `.env` e dispare o ciclo: a execução é
   registrada como `failed` e as campanhas não são publicadas, reproduzindo o
   gateway “APIs responderam?” do BPMN.
5. **Rota diária do P2**: em *Curadoria*, use **Rota diária (P2)** para executar
   o job agendado sob demanda (idempotente: não duplica notificações).

Os dados de SESA-ES e OpenStreetMap são **simulados a partir de fixtures**
(`backend/src/health_care/fixtures/`), com o mesmo contrato previsto para as
APIs oficiais. O adaptador está isolado em `ingestion/` para troca futura.

## Estrutura do monorepo

```
├── backend/            # FastAPI, domínio, ingestão, worker, testes
│   ├── src/health_care/
│   │   ├── routers/    # auth, público, cidadão, notificações, curadoria, UBS
│   │   ├── ingestion/  # adaptadores (SESA/OSM), regras de qualidade, runner
│   │   ├── domain.py   # regras puras (status de dose, transições, janelas)
│   │   ├── jobs.py     # rota diária do P2
│   │   ├── worker.py   # APScheduler
│   │   └── seed.py     # dados demo idempotentes
│   └── tests/          # pytest (unitários + integração com Postgres)
├── frontend/           # React/TS/Tailwind/Leaflet (SPA + nginx)
├── report/             # relatório Typst/PDF, BPMN, tema e capturas de tela
├── docker-compose.yml          # stack completa (db interno)
├── docker-compose.test.yml     # Postgres efêmero + suíte de testes
├── Makefile
└── README.md
```

## Rastreabilidade BPMN → tela → API

| Processo | Atividade BPMN | Tela | Endpoint/ação |
|---|---|---|---|
| P1 | Solicitar campanhas/unidades (mensagens SESA/OSM) | Curadoria → Painel | `POST /api/staff/sync` |
| P1 | Normalizar, regras de qualidade | backend | `ingestion/rules.py` |
| P1 | Dados íntegros? / Curadoria manual | Curadoria → Fila | `GET/POST /api/staff/issues` |
| P1 | Atualizar cache e camadas do mapa | Mapa de unidades | `GET /api/units` |
| P1 | Notificar cidadãos | Alertas | `GET /api/me/notifications` |
| P1 | Reportar inconsistência (cidadão) | Detalhe da unidade | `POST /api/me/issues` |
| P2 | Detectar dose em atraso | Carteira vacinal | worker + `GET /api/me/records` |
| P2 | Enviar solicitação | Carteira (modal) | `POST /api/me/appointments` |
| P2 | Validar elegibilidade | backend | regra em `routers/citizen.py` |
| P2 | Receber solicitação / Há vaga? | UBS → Fila | `GET /api/ubs/requests` |
| P2 | Confirmar ou recusar | UBS (modal) | `POST /api/ubs/requests/{id}/confirm\|refuse` |
| P2 | Notificar desfecho | Alertas / Agenda | `GET /api/me/notifications` |

## Testes

```sh
make test          # unitários (integração é pulada sem Postgres acessível)
make test-docker   # suíte completa contra Postgres efêmero (26 testes)
```

A suíte de integração percorre o fluxo completo: ciclo P1 (incluindo falha de
fonte auditada), detecção de dose em atraso, solicitação, confirmação e recusa
pela UBS, e reporte de inconsistência com retorno da curadoria ao cidadão.

## Relatório e apresentação

- [`report/main.pdf`](report/main.pdf) — relatório completo (54 páginas, ABNT sóbrio):
  modelo de negócio, requisitos e histórias, fichas dos processos, BPMN, validação
  por traces, interfaces, rastreabilidade e apêndices;
- [`report/main.typ`](report/main.typ) / [`report/template.typ`](report/template.typ)
  — fontes Typst do relatório;
- [`report/processos/`](report/processos/) — IRs, BPMNs editáveis e imagens SVG;
- [`report/img/`](report/img/) — diagramas BPMN, mapa de navegação, arquitetura e
  capturas de tela do app;
- [`report/tema.txt`](report/tema.txt) — texto de apresentação do tema ao professor;
- [`apresentacao/main.pdf`](apresentacao/main.pdf) — slides (17, Typst 16:9) e
  fontes editáveis.

Para recompilar: `make report`, `make slides`. Para gerar o pacote de entrega:
`make pacote` (cria `entrega_gpn.zip` com relatório, processos, apresentação,
README e `repositorio.txt`).

**Repositório GitHub:** https://github.com/chevitaresebruno/cidadao-digital-saude
(substituir pela URL definitiva após a publicação; o histórico local já está
preparado com commits temáticos).

## Limites e decisões

- Dados oficiais são **simulados** (fixtures) para reprodutibilidade da demo;
  não há chamadas às APIs da SESA-ES/OSM neste protótipo.
- Integração transacional com a regulação oficial do SUS está **fora de escopo**
  (não há API pública de agendamento); o fluxo do P2 é *mediado pelo app*.
- Verificação etária por IA (ECA Digital) não faz parte deste recorte.
- O backend é FastAPI por decisão do grupo para esta entrega; o plano de IC em
  produção prevê microsserviços em Golang. A modelagem de processos e os
  contratos de dados são os mesmos, permitindo portar a implementação.
- O schema é criado via `create_all` + seed (protótipo); a evolução para
  produção prevê migrações com Alembic.
