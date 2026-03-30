# Autenticação GOV.BR

## Fluxo OAuth2 com PKCE

```
Frontend          Backend                GOV.BR SSO
   |                  |                      |
   |-- GET /auth/redirect ----------------->|
   |<-- { url: "https://sso..." } ----------|
   |                  |                      |
   |---- redirect -----------------------------------> SSO Login
   |<----- callback com ?code=... + ?state= ----------|
   |                  |                      |
   |-- GET /auth/callback?code&state -----> |
   |                  |-- POST /token -----> |
   |                  |<-- access_token ---- |
   |                  |-- GET /userinfo ----> |
   |                  |<-- user data -------- |
   |                  |                      |
   |                  |-- upsert user (CPF anonimizado)
   |                  |-- create Sanctum token
   |                  |                      |
   |<-- { token, user } --------------------|
   |                  |                      |
   |-- todas as requisições com Bearer token |
```

## Segurança do Fluxo

| Proteção | Mecanismo |
|---|---|
| **CSRF** | State aleatório (40 chars) validado no callback |
| **Code Interception** | PKCE (SHA-256 code_challenge) |
| **Token Storage** | Access token GOV.BR NUNCA persistido |
| **Bearer Token** | Sanctum — hash bcrypt, expiração configurável |
| **CPF** | HMAC-SHA256 irreversível antes de qualquer persistência |

## Endpoints

| Método | Rota | Auth | Descrição |
|---|---|---|---|
| `GET` | `/api/auth/redirect` | Público | Retorna URL do SSO |
| `GET` | `/api/auth/callback` | Público | Processa o callback |
| `POST` | `/api/auth/logout` | Bearer | Revoga o token |
| `GET` | `/api/user` | Bearer | Retorna dados do usuário |

## Configuração

```env
GOVBR_CLIENT_ID=seu_client_id
GOVBR_CLIENT_SECRET=seu_client_secret
GOVBR_REDIRECT_URI=http://localhost/callback
GOVBR_SSO_URL=https://sso.staging.acesso.gov.br   # staging
# GOVBR_SSO_URL=https://sso.acesso.gov.br          # produção
```
