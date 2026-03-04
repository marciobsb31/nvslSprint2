# Análise SonarQube

Neste projeto utilizamos **SonarQube** para Static Application Security Testing (SAST) e Quality Gates de Código.

## Regras de Configuração

O arquivo raiz contém um `sonar-project.properties`:
- Analisa os códigos do backend ignorando frameworks base (`vendor/`).
- Mapeia o relatório XML de coverage `coverage.xml` do PHPUnit.

## Dependências para Análise

Seu runtime local precisa ter o `sonar-scanner` e um container centralizado ou projeto Cloud do Sonar rodando.

### Comando

Estando na pasta `BACKEND`:
```sh
# Gere o report primeiro:
php artisan test --coverage-clover coverage.xml

# Envie:
sonar-scanner -Dsonar.login=SEU_TOKEN
```
Evite comitar chaves pessoais na Properties do Sonarqube, passando-as durante CLI.
