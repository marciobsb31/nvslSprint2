# NVSL — Documentação do Projeto

Sistema de gestão com autenticação GOV.BR, backend Laravel 12 e frontend Vue 3.

## Estrutura do repositório

| Pasta | Tecnologia | Descrição |
|---|---|---|
| `backend/` | Laravel 12 + PHP 8.4 | API REST + OAuth2 GOV.BR |
| `frontend/` | Vue 3 + Vite + TypeScript | SPA com GovBR Design System |
| `docker/` | Docker Compose | Orquestração de todos os serviços |
| `documentacao/` | Markdown | Documentação técnica (por área) |

## Início rápido

```bash
# 1. Entre no diretório Docker
cd docker

# 2. Configure as variáveis GOV.BR no docker-compose.yml:
#    GOVBR_CLIENT_ID e GOVBR_CLIENT_SECRET

# 3. Suba todos os serviços
docker compose up -d --build

# 4. Acesse
# Frontend:  http://localhost
# API:       http://localhost:8081/api/health
# Swagger:   http://localhost:8081/api/docs
```

## Documentação por área

### Backend

- [Arquitetura](documentacao/backend/architecture.md)
- [Autenticação GOV.BR](documentacao/backend/authentication.md)
- [Anonimização de Dados](documentacao/backend/anonymization.md)
- [Logs de Auditoria](documentacao/backend/audit-logs.md)
- [Segurança](documentacao/backend/security.md)
- [Swagger / OpenAPI](documentacao/backend/swagger.md)
- [Testes](documentacao/backend/testing.md)
- [Docker](documentacao/backend/docker.md)
- [Setup do Ambiente](documentacao/backend/setup.md)
- [SonarQube](documentacao/backend/sonarqube.md)
- [Contribuição](documentacao/backend/contributing.md)

### Frontend

- [Arquitetura](documentacao/frontend/architecture.md)
- [Autenticação](documentacao/frontend/authentication.md)
- [Acessibilidade](documentacao/frontend/accessibility.md)
- [Design system](documentacao/frontend/design-system.md)
- [Setup](documentacao/frontend/setup.md)

### Docker / infra

- [Infraestrutura](documentacao/docker/infrastructure.md)
