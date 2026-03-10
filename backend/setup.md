# Setup do Ambiente Backend

## Pré-requisitos

| Ferramenta | Versão | Uso |
|---|---|---|
| Docker | ≥ 24 | Orquestração dos containers |
| Docker Compose | V2 | Definição dos serviços |

> O backend exige **PHP 8.4**, **PostgreSQL 16** e **Redis 7**. O Docker cuida de tudo automaticamente — **não é necessário instalar PHP localmente**.

## Iniciar via Docker (Recomendado)

```bash
# 1. Na pasta DOCKER, suba todo o stack
cd DOCKER
docker compose up -d --build

# 2. Verifique se o backend está saudável
docker compose ps
# nvsl-backend deve estar "healthy"

# 3. Confirme a API
curl http://localhost:8081/api/health
# → {"status":"ok","database":"ok","cache":"ok"}
```

## Migrations

O **entrypoint** do container executa `php artisan migrate --force` automaticamente ao subir. Não é necessário rodar as migrations manualmente.

Para inspecionar ou rodar comandos Artisan:

```bash
docker exec -it nvsl-backend sh
php artisan migrate:status
php artisan route:list
```

## URLs do Ambiente Local

| Serviço | URL |
|---|---|
| API REST | `http://localhost:8081/api` |
| Swagger UI | `http://localhost:8081/api/docs` |
| Health Check | `http://localhost:8081/api/health` |
| Frontend | `http://localhost:80` |
| PostgreSQL | `localhost:5432` |
| Redis | `localhost:6379` |

## Variáveis de Ambiente

As variáveis estão definidas hardcoded no `DOCKER/docker-compose.yml`.  
Consulte `BACKEND/.env.example` para referência completa.

> ⚠️ Preencha `GOVBR_CLIENT_ID` e `GOVBR_CLIENT_SECRET` com seus valores reais para o login GOV.BR funcionar.
