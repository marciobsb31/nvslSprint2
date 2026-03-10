# Anonimização de Dados Sensíveis

## Princípio

O NVSL adota **Privacy by Design** — dados sensíveis são protegidos na origem, antes de qualquer persistência.

## CPF

O CPF **nunca é armazenado em texto claro** no banco de dados.

### Algoritmo

```php
// User::hashCpf($cpf)
$cpf  = preg_replace('/\D/', '', $cpf);           // Remove máscara
$hash = hash_hmac('sha256', $cpf, config('app.key')); // HMAC-SHA256
```

| Propriedade | Valor |
|---|---|
| Algoritmo | HMAC-SHA256 |
| Salt | APP_KEY (256 bits, única por ambiente) |
| Saída | 64 caracteres hexadecimais |
| Reversível? | **Não** |
| Uso | Unicidade do registro (unique index) |

## Access Token GOV.BR

O `access_token` retornado pelo SSO GOV.BR é usado **apenas na memória** durante o callback e **descartado imediatamente** após o `getUserInfo()`. Ele nunca é persistido em banco, logs ou cache.

## Middleware de Anonimização

`AnonymizeResponseMiddleware` remove os seguintes campos de **todas as respostas JSON**:

```
cpf_hash, cpf, password, remember_token,
govbr_access_token, govbr_refresh_token, id_token, client_secret
```

Funciona de forma **recursiva** em objetos aninhados, garantindo que nenhuma serialização acidental exponha dados.

## Campos Expostos pelo /api/user

```json
{
  "id": 1,
  "name": "João Silva",
  "email": "joao@email.gov.br",
  "picture": null,
  "role": "user",
  "sub": "12345678901"
}
```

> `cpf_hash`, `remember_token` e campos internos **nunca** aparecem aqui.
