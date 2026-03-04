# Setup do Ambiente Backend

## Dependências Requeridas

Embora você possa rodar o sistema nativamente através do `php artisan serve` e banco PostgreSQL local, **recomendamos fortemente** o uso da infraestrutura Docker para evitar quaisquer problemas de versão de PHP ou certificados SSL não conformes locais.

## Como inicializar via Docker (Recomendado)

1. Vá até a raiz do repositório `DOCKER` e clone os arquivos `.env.example` para `.env` tanto no Frontend quanto no Backend.
    - O `docker-compose.yml` central já injeta as variáveis primárias necessárias (banco de dados, rede).
2. Execute o build dos containers na pasta DOCKER:
```bash
docker compose up -d --build
```

### Inicializando a Base de Dados

Após os containers subirem, entre no container `backend` para rodar migrações:
```bash
docker exec -it nvsl-backend sh
php artisan migrate
```

O backend estará ativo em `http://localhost:8000/api`.
