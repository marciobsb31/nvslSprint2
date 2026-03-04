# Autenticação Integrada GOV.BR + Sanctum

Este sistema utiliza as credenciais federais do GOV.BR para identificação unívoca dos cidadãos e administradores, não requerendo criação de senhas no NVSL.

## Fluxo Técnico (OAuth2 Authorization Code Flow)

1. **Início (Frontend):** O usuário clica em "Login" no Vue. O Frontend redireciona para `/api/auth/redirect`.
2. **Redirecionamento (Backend):** O `AuthController@redirect` processa a chamada e gera a URL de autorização OAuth2 contra `sso.staging.acesso.gov.br`. O frontend redireciona a janela atual.
3. **Autenticação:** O usuário digita CPF/Senha no portal gov.br.
4. **Callback (Backend):** O provedor GOV.BR redireciona de volta para `/api/auth/callback?code=xxx`.
5. **Token Generation (Backend):** 
    - O driver Socialite `acesso-gov-br` troca o código de autorização por tokens de acesso OIDC.
    - Um perfil `User` é recuperado ou criado (`updateOrCreate`).
    - O Laravel Sanctum cria um Session Token (SPA/API token genérico).
6. **Finalização (Frontend):** O backend realiza um `302 Redirect` para a página `/callback` no frontend anexando o Token Sanctum na URL query `?token=XYZ`. O Vue salva o Token na `sessionStorage` e o processo é finalizado.

## Configuração Necessária

As variáveis de ambiente OBRIGATÓRIAS no `.env` do Backend ou injetadas via Docker são:

```ini
GOVBR_CLIENT_ID=codigo-do-cliente
GOVBR_CLIENT_SECRET=segredo-do-cliente
GOVBR_REDIRECT_URI=http://localhost:8000/api/auth/callback
GOVBR_ENVIRONMENT=staging # ou production
```
