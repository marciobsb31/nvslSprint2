# Arquitetura do Backend NVSL

## Stack

| Tecnologia | Versão | Uso |
|---|---|---|
| PHP | 8.4 | Runtime |
| Laravel | ^12.0 | Framework |
| Laravel Sanctum | ^4.0 | Autenticação Bearer token |
| predis/predis | ^2.0 | Cliente Redis (sem extensão nativa) |
| darkaonline/l5-swagger | ^8.6 | Documentação OpenAPI |
| spatie/laravel-activitylog | ^4.8 | Disponível para log de atividades |
| PostgreSQL | 16 | Banco de dados |
| Redis | 7 | Cache e sessões |
| Nginx | Alpine | Web server (porta 81) |
| Supervisord | — | Gerenciador de processos no container |

## Estrutura de Diretórios

```
BACKEND/
├── app/
│   ├── DTOs/
│   │   └── Auth/GovBrUserDTO.php          # DTO imutável (readonly)
│   ├── Http/
│   │   ├── Controllers/
│   │   │   ├── Auth/
│   │   │   │   ├── GovBrAuthController.php  # redirect | callback | logout
│   │   │   │   └── UserController.php       # GET /api/user
│   │   │   └── HealthController.php         # GET /api/health
│   │   └── Middleware/
│   │       └── AnonymizeResponseMiddleware.php
│   ├── Models/
│   │   ├── User.php          # HasApiTokens | hashCpf() | toSafeArray()
│   │   └── AuditLog.php      # append-only, sem updated_at
│   ├── Providers/
│   │   └── AppServiceProvider.php  # DI + anotações @OA globais
│   └── Services/
│       ├── Auth/GovBrService.php   # OAuth2 + PKCE + UserInfo
│       └── Audit/AuditLogService.php # mascaramento + persistência
├── bootstrap/
│   ├── app.php               # Laravel 12 config (Sanctum, CORS, Middleware)
│   └── providers.php         # [AppServiceProvider]
├── config/
│   ├── govbr.php             # Endpoints SSO GOV.BR
│   ├── audit.php             # Campos mascarados nos logs
│   ├── l5-swagger.php        # Swagger UI + BearerAuth
│   └── view.php              # Paths do compilador Blade
├── database/
│   ├── factories/UserFactory.php
│   └── migrations/
│       ├── 2024_01_01_000001_create_users_table.php
│       ├── 2024_01_01_000002_create_audit_logs_table.php
│       └── 2024_01_01_000003_create_personal_access_tokens_table.php
├── docker/
│   ├── entrypoint.sh         # Inicialização: DB wait → migrate → swagger → supervisord
│   ├── nginx.conf            # Proxy para PHP-FPM na porta 81
│   ├── supervisord.conf      # Gerencia php-fpm + nginx
│   └── php.ini               # Configurações PHP
├── routes/
│   ├── api.php               # 5 rotas documentadas
│   └── web.php               # Placeholder
├── tests/
│   ├── Feature/Auth/GovBrAuthControllerTest.php  # 8 testes
│   └── Unit/Auth/GovBrServiceTest.php            # 5 testes
├── artisan                   # CLI do Laravel (arquivo real)
├── public/index.php          # Entry point HTTP
├── Dockerfile-backend        # Multi-stage (composer:2 + php:8.4-fpm-alpine)
├── phpunit.xml               # Config testes + coverage Clover
└── sonar-project.properties  # Análise SonarQube
```

## Fluxo de Dados

```
HTTP Request
    ↓
Nginx (porta 81) → PHP-FPM (9000)
    ↓
bootstrap/app.php (Sanctum | CORS | Anonymize Middleware)
    ↓
routes/api.php → Controller (valida input)
    ↓
Service (lógica de negócio + chamadas externas)
    ↓
Model (Eloquent ORM → PostgreSQL) + AuditLogService
    ↓
JsonResponse → AnonymizeResponseMiddleware → Cliente
```

## Princípios Aplicados

| Princípio | Como |
|---|---|
| **Single Responsibility** | Controller só valida/roteia; Service tem toda lógica |
| **Dependency Injection** | `AuditLogService` singleton via `AppServiceProvider` |
| **Imutabilidade** | DTOs `readonly`, `AuditLog` sem `updated_at` |
| **Privacy by Design** | CPF anonimizado ANTES de persistir, token GOV.BR descartado |
| **Defense in Depth** | Anonimização no Model + Middleware de resposta |
| **Observabilidade** | stdout/stderr → `docker logs`, `/api/health`, Swagger |
| **Stateless** | Bearer token — sem estado de sessão no servidor |
