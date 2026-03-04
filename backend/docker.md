# Dockerfile Multi-Stage Custom

O Backend não usa apenas *Sail* padrão; empacota para Produção diretamente.

## Fases do Build

1. **`build`:** Imagem oficial de pacote `composer`. Instala tudo otimaticamente sem ferramentas dev, varrendo o `composer.json` e gerando autoload tunado pela PSR-4.
2. **`fpm`:** Core App com `php:8.3-fpm-alpine`, muito enxuta (100mb root), carrega extensões via `pecl` pro Postgres e o Redis.
3. **`web`:** Proxys `Nginx:stable-alpine` via port 80 emulando front da FPM na port 9000, já lidando com Headers Estáticos HTTP, Cache File e Mime Types.

Toda vez que uma Variável muda, deve-se trocar o mapping hardcoded de environment em `DOCKER/docker-compose.yml` para escalar.
