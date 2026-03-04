# Testes PHPUnit

O Backend segue a estrutura base do `phpunit` que agrupa Feature (integração) vs Módulos Unitários.

## Rotinas de Testes Automatizadas

### Rodando o script:
```bash
# Rodando toda a suit:
php artisan test
```

### Coverage (Importante para SonarQube)
Para habilitar a tag `--coverage-clover coverage.xml`, seu PHP necessita da extensão X-Debug (para Dev) ou Pcov.

```bash
php artisan test --coverage-clover coverage.xml
```

Nenhum push na branch `main` é permitido sem 100% de passagem nos testes core de Autenticação/Callback e Auditing.
