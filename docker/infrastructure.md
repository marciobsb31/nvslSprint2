# Infraestrutura Docker

## Serviços

| Serviço | Imagem | Porta | Descrição |
|---|---|---|---|
| `nvsl-frontend` | Build local | `80:80` | Vue 3 via Nginx |
| `nvsl-backend` | Build local | `8081:81` | Laravel 12 + PHP-FPM |
| `nvsl-postgres` | postgres:16-alpine | `5432:5432` | Banco de dados |
| `nvsl-redis` | redis:7-alpine | `6379:6379` | Cache e sessões |

## Iniciar

```bash
cd DOCKER

# Primeira execução (build + up)
docker compose up -d --build

# Verificar saúde
docker compose ps
docker logs nvsl-backend --follow

# Parar
docker compose down
```

## Variáveis de Ambiente

As variáveis estão hardcoded no `DOCKER/docker-compose.yml` conforme requisito do projeto.

> Em ambiente produtivo, substituir por Vault, AWS Secrets Manager ou variáveis do CI/CD.

## Redes e Volumes

- **rede**: `nvsl-net` (bridge interna)
- **volume**: `nvsl-pgdata` (dados PostgreSQL persistentes)

## Healthchecks

| Serviço | Endpoint | Critério |
|---|---|---|
| frontend | `http://localhost:80/index.html` | HTTP 200 |
| backend | `http://localhost:81/api/health` | JSON `{"status":"ok"}` |
| postgres | `pg_isready` | Conexão aceita |

## Swagger UI

```
http://localhost:8081/api/docs
```

Disponível apenas em `APP_ENV != production`.
