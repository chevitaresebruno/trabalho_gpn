# Backend — Saúde Cidadã (módulo Saúde do Cidadão Digital)

API FastAPI que implementa os processos P1 (publicação de dados oficiais) e P2
(acompanhamento vacinal) do trabalho de Gerência de Processos de Negócio.

## Execução

```sh
# na raiz do monorepo
docker compose up --build
```

A API fica disponível em `http://localhost:8080/api` (via nginx) e a
documentação OpenAPI em `http://localhost:8080/api/docs`.

## Desenvolvimento local

```sh
uv run --env-file .env health-care           # inicia a API
uv run pytest -q                             # testes unitários
docker compose -f ../docker-compose.test.yml run --rm backend-tests  # integração
```

## Contas demo (seed)

| Perfil | E-mail | Senha |
|---|---|---|
| Cidadão | cidadao@demo.com | demo1234 |
| Curadoria | staff@demo.com | demo1234 |
| UBS | ubs@demo.com | demo1234 |
