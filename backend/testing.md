# Testes do Backend

## Stack de Testes

| Ferramenta | Uso |
|---|---|
| **PHPUnit 11** | Framework de testes |
| **RefreshDatabase** | Banco limpo em cada teste (SQLite in-memory) |
| **Mockery** | Mock de serviços externos (GovBrService) |

## Executar Testes

```bash
# Dentro do container
docker exec -it nvsl-backend php artisan test

# Com cobertura (gera coverage.xml para SonarQube)
docker exec -it nvsl-backend php artisan test --coverage-clover=coverage.xml

# Localmente (com PHP + extensões)
cd BACKEND
php artisan test --testdox
```

## Suites

| Suite | Arquivo | Testes |
|---|---|---|
| Feature | `tests/Feature/Auth/GovBrAuthControllerTest.php` | 8 testes de integração |
| Unit | `tests/Unit/Auth/GovBrServiceTest.php` | 5 testes unitários |

## O que é Testado

### GovBrAuthControllerTest (Feature)
- `GET /api/auth/redirect` → retorna URL
- `GET /api/auth/callback` → cria usuário e retorna token
- `GET /api/auth/callback` sem code → 422
- Callback não expõe `cpf_hash` na resposta
- `POST /api/auth/logout` → revoga token, retorna 204
- Logout sem auth → 401
- `GET /api/user` → dados seguros do usuário
- `GET /api/user` sem auth → 401

### GovBrServiceTest (Unit)
- URL de autorização contém parâmetros PKCE obrigatórios
- State e code_verifier são armazenados na sessão
- Hash do CPF é irreversível e determinístico
- Hash ignora caracteres não numéricos (máscara)
- CPFs diferentes geram hashes distintos

## Configuração (phpunit.xml)

- Banco: SQLite in-memory (`:memory:`)
- Cache: `array`
- Sessão: `array`
