# NVSL — Docker Infrastructure

Orquestração dos serviços do **NVSL** (frontend Vue 3, API Laravel 12, PostgreSQL, Redis).

## Serviços (`docker-compose.yml`)

| Serviço     | Imagem / build        | Porta host | Descrição                          |
|------------|------------------------|------------|------------------------------------|
| `frontend` | `nvsl-frontend:latest` | `80`       | SPA com Nginx (porta interna 80)   |
| `backend`  | `nvsl-backend:latest`  | `8081`→81  | API Laravel + Nginx interno na **81** |
| `postgres` | `postgres:16-alpine`   | `5432`     | Banco relacional                   |
| `redis`    | `redis:7-alpine`       | `6379`     | Cache / sessão                     |
| `ssl-proxy`| `nginx:alpine`         | `443`      | Opcional (`profile: ssl`); proxy HTTPS → `backend:81` |

Healthchecks: frontend `http://localhost:80/index.html`; backend **dentro do container** `http://localhost:81/api/health` (mapeamento host `8081:81`).

## Convenções (alinhar com NVSL_DOCKER / evitar conflitos de PR)

| O quê | Valor canônico |
|--------|----------------|
| Nginx da API **dentro** do container `backend` | porta **81** (`healthcheck`, `ssl-proxy` → `http://backend:81`) |
| API no **host** | `http://localhost:8081` (`ports: "8081:81"`) |
| Frontend no **host** | `http://localhost` (`80:80`) |
| `ssl-proxy` | `profiles: [ssl]` — não sobe no `up` padrão; use `--profile ssl` |
| Volume `nvsl-ssl-certs` | gerenciado pelo Compose; `external: true` só via `docker-compose.override.yml` se a infra exigir |
| Contextos de build | `NVSL_COMPOSE_*` com fallback `../frontend` e `../backend`; no Azure irmão, `.env` com `../NVSL_FRONTEND` e `../NVSL_BACKEND` |

Subir também o proxy HTTPS (GOV.BR em domínio de teste):

```bash
docker compose --profile ssl up -d --build
```

## Contexto de build (monorepo × Azure — sem conflito de path)

O `docker-compose.yml` usa **interpolacao** para o diretório de build:

- `NVSL_COMPOSE_FRONTEND_CONTEXT` — padrão **`../frontend`** (pasta `frontend` ao lado de `docker/` no monorepo).
- `NVSL_COMPOSE_BACKEND_CONTEXT` — padrão **`../backend`**.

No **Azure DevOps**, com repositórios irmãos `NVSL_FRONTEND` e `NVSL_BACKEND`, defina no pipeline ou num `.env` na raiz do compose:

```env
NVSL_COMPOSE_FRONTEND_CONTEXT=../NVSL_FRONTEND
NVSL_COMPOSE_BACKEND_CONTEXT=../NVSL_BACKEND
```

Copie `docker/.env.example` para `.env` e ajuste. O Compose carrega `.env` automaticamente para interpolar o YAML.

## Quick start (monorepo)

Na raiz do monorepo:

```bash
cd docker
docker compose up --build -d
docker exec -it nvsl-backend php artisan migrate --force
```

- Frontend: http://localhost  
- API: http://localhost:8081/api  

## Variáveis de ambiente da aplicação

Valores principais estão em `docker-compose.yml` (serviço `backend`). Para **nvsl.dev** ou outros ambientes, prefira sobrescrever via variáveis de pipeline / segredos, sem duplicar chaves no mesmo arquivo.

## SSL proxy (`ssl-proxy/nginx-ssl.conf`)

O Nginx deve apontar para **`http://backend:81`** (porta interna do container backend). Alinhe com `ports` e `healthcheck` do serviço `backend`.

## Documentação

Instruções adicionais podem existir em `documentacao/` no monorepo (caminhos relativos podem variar conforme o repositório clonado).
