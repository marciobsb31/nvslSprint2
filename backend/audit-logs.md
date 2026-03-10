# Logs de Auditoria

## Solução Implementada

O NVSL usa uma **solução própria** de auditoria via `AuditLogService` e model `AuditLog`, sem dependência de pacotes externos. Isso garante controle total sobre quais dados são registrados e como os campos sensíveis são tratados.

## Arquitetura

```
app/Services/Audit/AuditLogService.php   ← Serviço (injeção de dependência)
app/Models/AuditLog.php                  ← Model Eloquent (imutável)
database/migrations/.._create_audit_logs_table.php
config/audit.php                         ← Configuração
```

## Tabela audit_logs

| Campo | Tipo | Descrição |
|---|---|---|
| `id` | bigint | PK auto-increment |
| `user_id` | bigint (FK nullable) | null em ações pré-autenticação |
| `action` | varchar(100) | Identificador da ação |
| `ip_address` | inet | IP de origem da requisição |
| `user_agent` | varchar(500) | User-agent do cliente |
| `context` | json | Dados adicionais (já mascarados) |
| `created_at` | timestamp | Imutável — sem `updated_at` |

> A tabela é **append-only**: registros de auditoria **nunca são alterados ou deletados**.

## Ações Registradas

| Ação | Gatilho |
|---|---|
| `auth.login` | Callback GOV.BR bem-sucedido |
| `auth.logout` | `POST /api/auth/logout` |
| `auth.callback_failed` | Erro no callback (state inválido, falha no SSO) |

## Mascaramento de Campos Sensíveis

Os campos definidos em `config/audit.php` são automaticamente substituídos por `***` antes de persistir no `context`:

```php
// config/audit.php
'masked_fields' => [
    'password', 'client_secret',
    'access_token', 'id_token', 'refresh_token', 'cpf',
],
```

## Como Registrar uma Nova Ação

Injete `AuditLogService` via construtor (singleton registrado no `AppServiceProvider`):

```php
public function __construct(
    private readonly AuditLogService $auditLogService,
) {}

// Em alguma ação:
$this->auditLogService->log('minha.acao', $user->id, [
    'detalhe' => 'valor seguro',
]);
```

## Consultar Logs

```bash
# Via artisan no container
docker exec -it nvsl-backend php artisan tinker
# ou diretamente no banco
SELECT * FROM audit_logs ORDER BY created_at DESC LIMIT 20;
```
