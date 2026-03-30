# Docker — Backend NVSL

## Arquitetura do Dockerfile

O backend usa um **Dockerfile multi-stage** (`BACKEND/Dockerfile-backend`) com duas fases:

| Stage | Imagem Base | Responsabilidade |
|---|---|---|
| `build` | `composer:2` | Instalar dependências PHP sem dev, otimizar autoloader |
| Runtime | `php:8.4-fpm-alpine` | Executar a aplicação com Nginx + PHP-FPM via Supervisord |

### Por que PHP 8.4?

As dependências do projeto (laravel/framework ^12, darkaonline/l5-swagger ^8.6) requerem PHP >= 8.4. O Alpine foi escolhido por sua imagem reduzida (~100MB base).

## Extensões PHP Compiladas

```
pdo, pdo_pgsql, mbstring, intl, zip, opcache, pcntl
```

> **Redis**: Usa a biblioteca `predis/predis` (PHP puro) ao invés da extensão nativa `phpredis`. A variável `REDIS_CLIENT=predis` no docker-compose ativa esse comportamento, eliminando a necessidade de compilar a extensão.

## Processo de Inicialização (entrypoint.sh)

O `docker/entrypoint.sh` executa na ordem:

1. Aguarda o PostgreSQL aceitar conexões (loop com PDO)
2. Gera `APP_KEY` se não estiver definida
3. Executa `php artisan config:cache` e `route:cache`
4. Executa `php artisan migrate --force`
5. Executa `php artisan l5-swagger:generate`
6. Inicia o Supervisord (gerencia php-fpm + nginx)

## Supervisord

Gerencia dois processos dentro do container:

| Processo | Comando | Logs |
|---|---|---|
| `php-fpm` | `php-fpm --nodaemonize` | stdout/stderr |
| `nginx` | `nginx -g "daemon off;"` | stdout/stderr |

Ambos redirecionam para stdout/stderr, disponíveis via `docker logs nvsl-backend`.

## Nginx do Backend

- **Porta interna**: `81` (mapeada para `8081` no host)
- **Raiz**: `/var/www/html/public`
- **PHP-FPM**: `fastcgi_pass 127.0.0.1:9000`
- **Cabeçalhos**: `X-Content-Type-Options`, `X-Frame-Options`, `Referrer-Policy`

## Diretórios Laravel Obrigatórios

Criados no build do Dockerfile:

```
storage/framework/views/     ← compilação das views Blade
storage/framework/cache/     ← cache de aplicação
storage/framework/sessions/  ← sessões (redundante com Redis)
storage/logs/                ← logs do Laravel
bootstrap/cache/             ← cache de config/routes
resources/views/             ← views customizadas (vazio, Blade usa vendor)
```

## Comandos Úteis

```bash
# Ver logs em tempo real
docker logs nvsl-backend --follow

# Acessar o container
docker exec -it nvsl-backend sh

# Regenerar Swagger manualmente
docker exec nvsl-backend php artisan l5-swagger:generate

# Limpar todos os caches
docker exec nvsl-backend sh -c "php artisan config:clear && php artisan route:clear && php artisan view:clear"

# Rebuild forçado
docker compose -f DOCKER/docker-compose.yml up -d --build backend
```

## Healthcheck

```yaml
test: ["CMD", "curl", "-sf", "http://localhost:81/api/health"]
interval: 30s
timeout: 10s
retries: 5
start_period: 30s
```

O container só é considerado "healthy" quando `/api/health` retorna JSON com `status: ok`.
