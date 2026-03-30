# Swagger / OpenAPI — Backend NVSL

## Acesso

| Ambiente | URL |
|---|---|
| Desenvolvimento | `http://localhost:8081/api/docs` |
| Produção | ❌ Bloqueado (404) |

## Tecnologia

Pacote **`darkaonline/l5-swagger`** ^8.6, que usa **`zircote/swagger-php`** para gerar a especificação OpenAPI 3.0 a partir de atributos PHP `#[OA\...]` nas classes.

## Endpoints Documentados

| Método | Rota | Auth | Tag |
|---|---|---|---|
| `GET` | `/api/auth/redirect` | Público | Autenticação |
| `GET` | `/api/auth/callback` | Público | Autenticação |
| `POST` | `/api/auth/logout` | 🔒 Bearer | Autenticação |
| `GET` | `/api/user` | 🔒 Bearer | Usuário |
| `GET` | `/api/health` | Público | Sistema |

## Autenticação na UI

O Swagger UI tem o botão **"Authorize"** configurado com `BearerAuth` (Sanctum).

Para testar endpoints protegidos:
1. Chame `GET /api/auth/redirect` → obtenha a URL do SSO
2. Complete o login GOV.BR → receba o token no callback
3. No Swagger UI, clique em **Authorize** e insira: `{seu_token}`
4. Todos os endpoints 🔒 incluirão `Authorization: Bearer {token}` automaticamente

## Gerar / Regenerar

```bash
# Via docker exec
docker exec nvsl-backend php artisan l5-swagger:generate

# O entrypoint.sh faz isso automaticamente ao subir o container
```

## Arquivos Relevantes

| Arquivo | Descrição |
|---|---|
| `config/l5-swagger.php` | Configuração: título, rotas, BearerAuth |
| `app/Providers/AppServiceProvider.php` | Anotações globais `@OA\Info`, `@OA\Server`, `@OA\SecurityScheme` |
| `app/Http/Controllers/Auth/GovBrAuthController.php` | Anotações dos endpoints de auth |
| `app/Http/Controllers/Auth/UserController.php` | Schema `UserResource` |
| `app/Http/Controllers/HealthController.php` | Endpoint de health |
| `storage/api-docs/api-docs.json` | Spec OpenAPI gerado (não commitar) |

## Como Adicionar um Novo Endpoint

```php
use OpenApi\Attributes as OA;

#[OA\Get(
    path: '/api/meu-recurso',
    summary: 'Descrição do endpoint',
    tags: ['MinhaTag'],
    security: [['BearerAuth' => []]],
    responses: [
        new OA\Response(
            response: 200,
            description: 'Recurso retornado',
            content: new OA\JsonContent(
                properties: [
                    new OA\Property(property: 'id', type: 'integer'),
                    new OA\Property(property: 'nome', type: 'string'),
                ]
            )
        ),
        new OA\Response(response: 401, description: 'Não autenticado'),
    ]
)]
public function index(Request $request): JsonResponse
{
    // ...
}
```

Depois regenere:
```bash
docker exec nvsl-backend php artisan l5-swagger:generate
```

## Troubleshooting

| Problema | Solução |
|---|---|
| `500` em `/api/docs` | Verifique se `storage/framework/views` existe e tem permissão de escrita |
| Swagger não atualiza | `php artisan l5-swagger:generate` + `php artisan view:clear` |
| Endpoint não aparece | Verifique se a anotação `#[OA\Get(...)]` está no método correto e o namespace `OpenApi\Attributes` está importado |
