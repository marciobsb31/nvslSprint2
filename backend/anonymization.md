# Anonimização de Dados (Compliance LGPD)

Quando um usuário solicita o encerramento do seu cadastro com base no "Direito ao esquecimento" da LGPD, os dados transacionais muitas vezes não podem ser completamente eliminados do banco por motivos de histórico fiscal ou referências. 

Para isso, providenciamos a Ofuscação / Anonimização dos dados de PII (Personally Identifiable Information).

## Trait `Anonymizable`

Adotamos a trait interna `App\Traits\Anonymizable` em qualquer model que carregue dados sensíveis ao sigilo.

Ao adicionar esta trait, o model deve prover o mapeamento:
```php
public function getAnonymizableFields(): array
{
    return [
        'name' => 'Anônimo',
        'email' => fn($model) => 'anonymized_' . $model->id . '@nvsl.local',
    ];
}
```

## Execução

Existe um comando Artisan nativo criado para esta finalidade, a ser operado sob rigor por administradores ou CRON jobs:

```bash
php artisan anonymize:user {ID_DO_USUARIO}
```

Isso apagará irreversivelmente os dados de identificação do Usuário alvo na tabela do banco de dados e gravará essa alteração massiva nos [Logs de Auditoria](./audit-logs.md) para registrar legalmente a ofuscação.
