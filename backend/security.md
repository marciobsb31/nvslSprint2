# Segurança do Backend NVSL

## Camadas de Proteção

### 1. Autenticação — Laravel Sanctum (Bearer Token)

Todo endpoint protegido exige o cabeçalho:
```
Authorization: Bearer {token}
```

- Token emitido após callback GOV.BR bem-sucedido
- Armazenado como **hash bcrypt** na tabela `personal_access_tokens`
- Revogado explicitamente no logout (`currentAccessToken()->delete()`)
- Sem refresh token — expiração configurável via `SANCTUM_TOKEN_EXPIRATION`

### 2. Proteção do Fluxo OAuth2 GOV.BR

| Ameaça | Mecanismo |
|---|---|
| **CSRF** | State aleatório de 40 chars, validado no callback com `hash_equals` |
| **Code Interception Attack** | PKCE — `code_verifier` (128 chars) + `code_challenge` SHA-256 |
| **Token Leakage** | Access token GOV.BR **NUNCA** persistido — usado e descartado em memória |
| **Replay Attack** | State e code_verifier removidos da sessão após uso (one-time) |

### 3. Anonimização de Dados (Privacy by Design)

- CPF armazenado como `HMAC-SHA256(cpf, APP_KEY)` — irreversível
- Access token GOV.BR nunca salvo no banco
- Campos sensíveis mascarados em toda resposta via `AnonymizeResponseMiddleware`

*Veja detalhe completo em [anonymization.md](anonymization.md)*

### 4. Cabeçalhos HTTP de Segurança

Configurados no `docker/nginx.conf` do backend:

| Cabeçalho | Valor | Proteção |
|---|---|---|
| `X-Frame-Options` | `DENY` | Clickjacking |
| `X-Content-Type-Options` | `nosniff` | MIME sniffing |
| `Referrer-Policy` | `strict-origin-when-cross-origin` | Vazamento de URL |
| `server_tokens` | `off` | Oculta versão Nginx |

### 5. CORS

Configurado via `Illuminate\Http\Middleware\HandleCors` (nativo do Laravel 12).  
Origens permitidas: definidas por `FRONTEND_URL` no docker-compose.

### 6. Middleware AnonymizeResponseMiddleware

Aplicado globalmente na stack de API. Remove **recursivamente** os seguintes campos de toda resposta JSON antes de enviá-la ao cliente:

```
cpf_hash, cpf, password, remember_token,
govbr_access_token, govbr_refresh_token, id_token, client_secret
```

### 7. Swagger UI — Acesso Restrito

A documentação em `/api/docs` está disponível apenas quando `APP_ENV != production`.  
Em produção, a rota retorna 404.

### 8. Auditoria

Toda ação de autenticação (login, logout, callback, falha) é registrada com:
- ID do usuário
- IP de origem
- User-Agent
- Timestamp

*Veja detalhe completo em [audit-logs.md](audit-logs.md)*
