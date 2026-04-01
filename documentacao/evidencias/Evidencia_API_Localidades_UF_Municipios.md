# Evidência técnica — API de UF e Municípios (Localidades)

**Projeto:** NVSL (Novo Viver Sem Limite)  
**Componente:** API REST — Backend Laravel (`backend/`)  
**Escopo:** Exposição de Unidades Federativas (UF) e Municípios brasileiros para uso em formulários e integrações (ex.: solicitação de cadastro).  
**Data do documento:** 31 de março de 2026  

---

## 1. Objetivo

Disponibilizar endpoints **somente leitura** que retornem listas de UFs e de municípios **a partir do banco de dados** da aplicação, com formato adequado a componentes de UI (`value` / `label`), alinhado aos dados oficiais do **IBGE** (replicados localmente).

**Decisão de arquitetura:** não há chamada ao serviço do IBGE em tempo de requisição; os dados são mantidos nas tabelas `ufs` e `municipios` e atualizados via comando Artisan de importação.

---

## 2. Endpoints implementados

Prefixo global da API Laravel: **`/api`**.

| Método | Rota | Descrição |
|--------|------|-----------|
| `GET` | `/api/localidades/ufs` | Lista todas as UFs, ordenadas por nome. |
| `GET` | `/api/localidades/municipios?uf={SIGLA}` | Lista municípios da UF informada (sigla com 2 caracteres). |
| `GET` | `/api/localidades/completo` | Payload único: UFs + municípios agrupados por sigla da UF. |

**Registro das rotas:** `backend/routes/api.php` (grupo de rotas nomeadas `localidades.*`).  
**Controlador:** `App\Http\Controllers\LocalidadeController`.

---

## 3. Contrato de resposta (JSON)

### 3.1 `GET /api/localidades/ufs`

- **200:** `{ "data": [ { "value": "<sigla>", "label": "<sigla> - <nome>" }, ... ] }`

### 3.2 `GET /api/localidades/municipios?uf=GO`

- **200:** `{ "data": [ { "value": "<nome>", "label": "<nome>" }, ... ] }` (ordenado por nome).  
- **422:** ausência de `uf` ou sigla com tamanho diferente de 2 — corpo com mensagem explicativa.

### 3.3 `GET /api/localidades/completo`

- **200:**
  - `data.ufs`: array com `value`, `label`, `id`.  
  - `data.municipios_por_uf`: objeto cuja chave é a **sigla** da UF (ex.: `"GO"`) e o valor é array de `{ "value", "label" }`.

---

## 4. Modelagem e persistência

| Artefato | Descrição |
|----------|-----------|
| Tabela `ufs` | Migração base `2024_01_01_000010_create_ufs_table.php` — estrutura alinhada ao modelo de localidades do IBGE (`id_ibge`, `sigla`, `nome`, região, etc., conforme evolução do schema). |
| Tabela `municipios` | Migração base `2024_01_01_000011_create_municipios_table.php` — `id_ibge`, `nome`, `uf_id` com FK para `ufs`. |
| Model `App\Models\Uf` | Relacionamento `hasMany` com `Municipio`. |
| Model `App\Models\Municipio` | Relacionamento `belongsTo` com `Uf`. |

*Nota:* eventuais migrações posteriores ao schema podem ajustar colunas (ex.: timestamps); o comportamento da API permanece baseado nas entidades `Uf` e `Municipio` e nas tabelas homônimas.

---

## 5. Carga e atualização dos dados (IBGE)

Comando Artisan:

- **Assinatura:** `php artisan localidades:importar-ibge`  
- **Implementação:** `App\Console\Commands\ImportarLocalidadesIbgeCommand`  
- **Fonte:** API pública do IBGE — estados e municípios por estado (documentado no próprio comando).

**Evidência operacional sugerida:** registro de log ou *screenshot* da execução bem-sucedida do comando no ambiente (Docker: `docker exec -it nvsl-backend php artisan localidades:importar-ibge`).

---

## 6. Segurança e autenticação

As três rotas de localidades estão **fora** do grupo `auth:sanctum` em `routes/api.php` — **não exigem token** para leitura, por se tratarem de dados cadastrais públicos de referência geográfica.

Demais políticas da API (CORS, *middleware* global, etc.) aplicam-se conforme `bootstrap/app.php` e configurações do projeto.

---

## 7. Documentação OpenAPI (Swagger)

O controlador utiliza atributos `OpenApi\Attributes` (`#[OA\Get(...)])` para descrever os endpoints no grupo **Localidades**, integrando-se à documentação gerada pelo projeto (L5-Swagger), quando habilitada.

---

## 8. Testes automatizados

Arquivo: `backend/tests/Feature/Localidade/LocalidadeTest.php`

| Caso | Comportamento verificado |
|------|---------------------------|
| `lista_ufs` | `GET /api/localidades/ufs` retorna 200 e estrutura `data[].value`, `data[].label`. |
| `lista_municipios_por_uf` | `GET .../municipios?uf=GO` retorna 200 e quantidade esperada de municípios no cenário de teste. |
| `uf_obrigatoria_para_municipios` | Sem parâmetro `uf` → 422. |
| `uf_com_tamanho_invalido_retorna_422` | `uf` com tamanho ≠ 2 → 422. |
| `endpoint_completo_retorna_ufs_e_municipios` | `GET .../completo` retorna `data.ufs` e `data.municipios_por_uf`. |
| `municipios_por_uf_agrupados_corretamente` | Chave `GO` presente e contagem de municípios coerente. |

**Evidência de execução:** saída de `php artisan test --filter=LocalidadeTest` (ou suite completa) no CI ou localmente.

---

## 9. Integração com o domínio NVSL

- Formulários de **solicitação de cadastro** utilizam campos `uf` e `municipio` validados contra o domínio (`SolicitacaoCadastroRequest` e serviços associados).  
- A API de localidades fornece as opções exibidas ao usuário, mantendo consistência com o cadastro baseado em sigla UF e nome de município.

---

## 10. Rastreabilidade de artefatos (caminhos no repositório)

| Item | Caminho |
|------|---------|
| Rotas | `backend/routes/api.php` |
| Controller | `backend/app/Http/Controllers/LocalidadeController.php` |
| Models | `backend/app/Models/Uf.php`, `backend/app/Models/Municipio.php` |
| Import IBGE | `backend/app/Console/Commands/ImportarLocalidadesIbgeCommand.php` |
| Testes | `backend/tests/Feature/Localidade/LocalidadeTest.php` |
| Migrações (base) | `backend/database/migrations/2024_01_01_000010_create_ufs_table.php`, `2024_01_01_000011_create_municipios_table.php` |

---

## 11. Checklist de evidências anexáveis (manual)

- [ ] *Print* ou export do Postman: `GET {{baseUrl}}/api/localidades/ufs` com **200**.  
- [ ] *Print*: `GET .../municipios?uf=GO` com **200**.  
- [ ] *Print*: `GET .../completo` com **200** (trecho do JSON).  
- [ ] *Print*: `GET .../municipios` sem query → **422**.  
- [ ] Log ou *screenshot* do comando `localidades:importar-ibge` concluído.  
- [ ] Saída dos testes `LocalidadeTest` em verde.  
- [ ] (Opcional) Página Swagger/UI com os três endpoints listados em **Localidades**.

---

## 12. Declaração de escopo cumprido

Foram implementados e registrados em código:

1. Três endpoints REST documentados e testados para listagem de UF, municípios por UF e payload completo.  
2. Persistência relacional com integridade referencial (município → UF).  
3. Pipeline de dados a partir do IBGE via comando de importação, sem dependência do IBGE em cada requisição da API pública de localidades.  
4. Cobertura de testes de feature para respostas felizes e validação do parâmetro `uf`.

---

*Documento gerado para fins de evidência de entrega / auditoria técnica. Anexos visuais (imagens, PDFs) podem ser incorporados a um pacote de evidência conforme processo interno do órgão.*

---

## Versão PDF

O ficheiro **`Evidencia_API_Localidades_UF_Municipios.pdf`** (mesma pasta que este Markdown) pode ser regenerado após editar o `.md`:

```bash
cd documentacao/evidencias/pdf-gen
composer install
php gerar-pdf.php
```

Outros `.md` na pasta `evidencias/`:

```bash
php gerar-pdf.php ../Evidencia_Detalhar_Usuario.md ../Evidencia_Detalhar_Usuario.pdf
```

(Utilize o PHP do sistema ou `C:\xampp\php\php.exe` no Windows, se necessário.)
