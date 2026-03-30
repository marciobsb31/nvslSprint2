# Guia de Contribuição Backend

## Padrões de Código

### PHP 8.4 — Tipagem Estrita

Todos os métodos públicos devem ter type hints de parâmetros e retorno:

```php
// ✅ Correto
public function createOrUpdateUser(GovBrUserDTO $dto): User {}
public function log(string $action, ?int $userId = null, array $context = []): void {}

// ❌ Evitar
public function getUser($id) { ... }
```

### DTOs — Objeto Imutável com `readonly`

Novos objetos de transferência de dados devem usar `readonly`:

```php
readonly class MeuDTO
{
    public function __construct(
        public readonly string $campo,
        public readonly ?string $opcional = null,
    ) {}

    public static function fromArray(array $data): self
    {
        return new self(campo: $data['campo'] ?? '');
    }
}
```

### Clean Code — Responsabilidade Única

Cada classe tem **uma** responsabilidade:

| Camada | Responsabilidade |
|---|---|
| Controller | Validar input, chamar Service, retornar JsonResponse |
| Service | Lógica de negócio, orquestração |
| Model | Persistência, relações, helpers de domínio |
| DTO | Transferência de dados entre camadas |
| Middleware | Transformação transversal de requests/responses |

### Anotações OpenAPI (Swagger)

Todo endpoint novo deve ter anotações `#[OA\...]`:

```php
#[OA\Get(
    path: '/api/meu-endpoint',
    summary: 'Descrição breve',
    tags: ['MinhaTag'],
    security: [['BearerAuth' => []]],
    responses: [
        new OA\Response(response: 200, description: 'Sucesso'),
        new OA\Response(response: 401, description: 'Não autenticado'),
    ]
)]
public function meuMetodo(Request $request): JsonResponse {}
```

Após adicionar, regenere a documentação:
```bash
docker exec nvsl-backend php artisan l5-swagger:generate
```

### Testes

Todo novo endpoint ou Service deve ter cobertura de testes:

```bash
# Rodar todos os testes
docker exec nvsl-backend php artisan test --testdox

# Rodar com cobertura
docker exec nvsl-backend php artisan test --coverage-clover=coverage.xml
```

- **Controllers** → `tests/Feature/`
- **Services/Models** → `tests/Unit/`
- Use `RefreshDatabase` para isolar o banco (SQLite in-memory nos testes)
- Mock serviços externos (ex: `GovBrService`) com `$this->mock()`

### Segurança — Checklist

Antes de abrir o Pull Request, verifique:

- [ ] Nenhum campo sensível (CPF, token, senha) retornado em resposta JSON
- [ ] Inputs validados com `$request->validate()`
- [ ] Endpoints novos protegidos com `auth:sanctum` se necessário
- [ ] Ação sensível registrada no `AuditLogService`
- [ ] Anotação OpenAPI adicionada e Swagger regenerado
