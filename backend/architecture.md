# Arquitetura do Backend (NVSL)

O backend do NVSL é uma API RESTful stateless construída com **Laravel 12**.

## Stack Tecnológica

- **Framework:** Laravel 12.x (PHP 8.3)
- **Banco de Dados Relacional:** PostgreSQL 16 (Armazenamento principal de usuários, logs e dados do sistema)
- **Cache & Sessões:** Redis (`maincache`) (Gerenciamento de filas, sessões e rate limiting via cache compartilhado)
- **Servidor Web proxy:** Nginx (Proxy reverso para PHP-FPM)

## Componentes Principais

### 1. Camada HTTP (Controllers & Routes)
As rotas estão isoladas sob `routes/api.php` e não possuem estado (stateless) para interações REST.
- `AuthController`: Gerencia a integração com GOV.BR e emissão de tokens.

### 2. Camada de Negócio (Services & Traits)
Toda a regra de negócio centralizada fora dos controllers para reusabilidade.
- `GovBrAuthService`: Orquestra a autenticação e mapeamento de dados OIDC.
- `AnonymizationService`: Varre e ofusca dados sensíveis nos models baseado em contrato LGPD.

### 3. Autenticação & Autorização (Sanctum)
Aplicações cliente (Vue 3 frontend) comunicam-se usando Bearer Tokens via Laravel Sanctum.
O OAuth2 base é provido apenas para autenticar contra o provedor central (GOV.BR), sem envolver senhas na base.

### 4. Modelo de Dados Específico (Audit)
Usamos o pacote `owen-it/laravel-auditing` que observa automaticamente qualquer mutação (Create, Update, Delete) em models monitorados (como `User`) e grava o rastro no banco de dados para conformidade.
