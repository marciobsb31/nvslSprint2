# SonarQube — Análise de Qualidade

## Parâmetros de Avaliação Local

### Backend (PHP)

```bash
# Rodar análise local (requer SonarScanner + SonarQube local)
docker run --rm \
  -e SONAR_HOST_URL="http://localhost:9000" \
  -e SONAR_SCANNER_OPTS="-Dsonar.projectKey=nvsl-backend" \
  -v "$(pwd):/usr/src" \
  sonarsource/sonar-scanner-cli

# Gerar cobertura antes:
php artisan test --coverage-clover=coverage.xml
```

**Arquivo:** `BACKEND/sonar-project.properties`

| Parâmetro | Valor |
|---|---|
| `sonar.sources` | `app,routes` |
| `sonar.tests` | `tests` |
| `sonar.php.coverage.reportPaths` | `coverage.xml` |
| `sonar.php.version` | `8.2` |

### Frontend (TypeScript/Vue)

```bash
# Gerar cobertura antes:
npm run test:coverage

# Rodar análise
sonar-scanner -Dsonar.host.url=http://localhost:9000
```

**Arquivo:** `FRONTEND/sonar-project.properties`

| Parâmetro | Valor |
|---|---|
| `sonar.sources` | `src` |
| `sonar.typescript.lcov.reportPaths` | `coverage/lcov.info` |

## Quality Gates Recomendados

| Métrica | Limite |
|---|---|
| Cobertura de código | ≥ 70% |
| Code Smells | 0 bloqueadores |
| Bugs | 0 |
| Duplicação | < 5% |
| Security Hotspots revisados | 100% |
