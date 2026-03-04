# Logs de Auditoria

Para manter conformidade governamental e aderência à LGPD, todas as alterações vitais na base de dados estão rastreadas usando a biblioteca `owen-it/laravel-auditing`.

## Como Funciona

Toda vez que uma Model com a *Trait* `\OwenIt\Auditing\Auditable` for  Criada (`created`), Atualizada (`updated`) ou Deletada (`deleted`), um Observer inserirá um registro na tabela `audits`.

O registro contém:
- Rastro Temporal (Data/Hora)
- Model afetada e ID da linha (`auditable_type`, `auditable_id`)
- `old_values`: Como o dado era antes (JSON)
- `new_values`: Como ficou após alteração (JSON)
- Rastro do responsável: ID do Usuário, Endereço IP e User-Agent.

## Exclusão de Campos Sensíveis

Em Models como o `User`, não registramos certas alterações críticas, para evitar dump de senhas em planilhas de log:
```php
protected $auditExclude = [
    'password',
    'remember_token',
];
```

## Como Implementar em Novas Models

1. Implemente a interface `OwenIt\Auditing\Contracts\Auditable` na sua classe Model.
2. Utilize a trait `OwenIt\Auditing\Auditable`.

Exemplo:
```php
class Formulario extends Model implements \OwenIt\Auditing\Contracts\Auditable
{
    use \OwenIt\Auditing\Auditable;
}
```
