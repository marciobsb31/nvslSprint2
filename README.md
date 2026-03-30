# NVSL — Documentação do Projeto

Sistema de gestão com autenticação GOV.BR, backend Laravel 12 e frontend Vue 3.

## Repositórios

| Repositório | Tecnologia | Descrição |
|---|---|---|
| `BACKEND/` | Laravel 12 + PHP 8.3 | API REST + OAuth2 GOV.BR |
| `FRONTEND/` | Vue 3 + Vite + TypeScript | SPA com GovBR Design System |
| `DOCKER/` | Docker Compose | Orquestração de todos os serviços |
| `DOCS/` | Markdown | Documentação técnica do projeto |

## Início Rápido

```bash
# 1. Clone os repositórios e entre no diretório Docker
cd DOCKER

# 2. Configure as variáveis GOV.BR no docker-compose.yml:
#    GOVBR_CLIENT_ID e GOVBR_CLIENT_SECRET

# 3. Suba todos os serviços
docker compose up -d --build

# 4. Acesse
# Frontend:  http://localhost
# API:       http://localhost:8081/api/health
# Swagger:   http://localhost:8081/api/docs
```

## Documentação por Área

### Backend
- [Arquitetura](backend/architecture.md)
- [Autenticação GOV.BR](backend/authentication.md)
- [Anonimização de Dados](backend/anonymization.md)
- [Logs de Auditoria](backend/audit-logs.md)
- [Segurança](backend/security.md)
- [Swagger / OpenAPI](backend/swagger.md)
- [Testes](backend/testing.md)
- [Docker](backend/docker.md)
- [Setup do Ambiente](backend/setup.md)
- [SonarQube](backend/sonarqube.md)
- [Contribuição](backend/contributing.md)

### Frontend
- [Arquitetura](frontend/architecture.md)
- [Autenticação](frontend/authentication.md)
- [Testes](frontend/testing.md)

### Docker / Deploy
- [Infraestrutura](docker/infrastructure.md)
- [Deploy](docker/deploy.md)
