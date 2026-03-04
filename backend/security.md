# Infraestrutura de Segurança NVSL Backend

Nossa API possui controles rigorosos.

## Rate Limiting Restritivo

A rota de `/api` aplica o middleware nativo do Laravel (`throttle:api`) com cota padrão de 60 requisições por minuto ao mesmo IP/Token para mitigar ataques DDoS ou Scripting.

## Content Security Providers (CORS & HEADERS)

- **CORS Config**: Rejeitamos acessos XHR de origens que não sejam o Frontend delimitado pelo `FRONTEND_URL` (`http://localhost` localmente). Rotas permitidas: `/api/*`.
- **Headers HTTP Nginx / Middleware**:
  1. `X-Frame-Options: DENY`: Evita Clickjacking em painéis administrativos.
  2. `X-XSS-Protection: 1; mode=block`
  3. `X-Content-Type-Options: nosniff`
  4. `Strict-Transport-Security` (Em Produção)
  5. `Content-Security-Policy: default-src 'self'`

## Token Laravel Sanctum

O Frontend não retém Refresh Tokens para este MVP, o token de SPA Session do Sanctum é armazenado localmente e expira com um TTL determinado (Token Lifetime / Revogação de Logout).

Toda requisição que requeira autenticação (`/api/user` etc) deve conter o cabeçalho:
`Authorization: Bearer XYZ`.
O POST para logout destrói este token ativamente no backend impedindo reuso desautorizado.
