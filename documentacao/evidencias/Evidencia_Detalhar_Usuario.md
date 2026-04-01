# Evidência técnica — Detalhar usuário autenticado (`GET /api/user`)

**Projeto:** NVSL (Novo Viver Sem Limite)  
**Componente:** API REST — Backend Laravel (`backend/`)  
**Escopo:** Endpoint que retorna os dados do **utilizador autenticado** (sessão Sanctum / Bearer), com payload **seguro** para o frontend.  
**Data do documento:** 31 de março de 2026  

---

## 1. Objetivo

Permitir que a aplicação cliente (SPA, Postman, integrações) **consulte o perfil corrente** do utilizador após login, incluindo identificação, esfera de atuação, lotação (UF/município derivados de regras de domínio) e **perfis vigentes** vinculados ao utilizador, **sem expor campos sensíveis** desnecessários.

---

## 2. Endpoint

| Método | Rota | Nome da rota |
|--------|------|----------------|
| `GET` | `/api/user` | `user.me` |

**Controlador:** `App\Http\Controllers\Auth\UserController`  
**Método de ação:** `me(Request $request): JsonResponse`

**Implementação (resumo):** a resposta é o array retornado por `$request->user()->toSafeArray()`, onde `user()` é a instância autenticada (`App\Models\Usuario`).

**Ficheiro de rotas:** `backend/routes/api.php` — definido **dentro** do grupo `Route::middleware('auth:sanctum')`.

---

## 3. Autenticação e autorização

- **Obrigatório:** header `Authorization: Bearer <token>` com token Sanctum válido (emitido após GOV.BR ou, em ambientes permitidos, `POST /api/auth/token-de-teste`).
- **Sem token ou token inválido:** resposta **401** (`AuthenticationException` tratada em `bootstrap/app.php`).

Não existe variante “pública” deste endpoint: **não** é possível detalhar outro utilizador por ID nesta rota (não há `GET /api/user/{id}`).

---

## 4. Contrato de resposta (JSON)

Corpo **200:** objeto JSON **plano** (não encapsulado em `data`), com a estrutura produzida por `Usuario::toSafeArray()`:

| Campo | Tipo | Descrição |
|-------|------|-----------|
| `id` | integer | Identificador interno do utilizador. |
| `name` | string | Nome de exibição (`nome` no modelo). |
| `email` | string \| null | E-mail institucional quando existir. |
| `sub` | string | Identificador GOV.BR (`govbr_sub`). |
| `esfera_atuacao` | string \| null | Federal / estadual / municipal. |
| `uf_lotacao` | string \| null | Sigla da UF de lotação (derivada da solicitação aprovada mais recente, quando aplicável). |
| `municipio_lotacao` | string \| null | Nome do município de lotação (mesma regra). |
| `perfis_vigentes` | array | Lista de perfis com vigência; cada item inclui `perfil_usuario_id`, `perfil_id`, `nome`, datas de vigência e `ativo`. |
| `perfil_ativo_id` | integer \| null | `perfil_usuario_id` do perfil marcado como ativo, ou primeiro da lista se nenhum ativo. |

**Documentação OpenAPI:** atributos `#[OA\Get(...)]` no `UserController` e schema `UserResource` no mesmo ficheiro (referência Swagger/L5-Swagger).

---

## 5. Privacidade e campos omitidos

A intenção explícita no código é expor apenas dados **seguros** ao cliente (`toSafeArray`). O middleware global da API (`AnonymizeResponseMiddleware`, grupo `api` em `bootstrap/app.php`) aplica política adicional de anonimização em respostas JSON, alinhada ao desenho “privacy by design” do projeto.

---

## 6. Testes automatizados

**Ficheiro:** `backend/tests/Feature/Auth/UserEndpointTest.php`

| Caso | Comportamento verificado |
|------|---------------------------|
| `usuario_nao_autenticado_recebe_401` | `GET /api/user` sem autenticação → **401**. |
| `usuario_autenticado_recebe_dados_seguros` | Com Bearer → **200** e estrutura com `id`, `name`, `email`, `esfera_atuacao`, `perfis_vigentes`. |
| `resposta_contem_esfera_atuacao` | Fragmento JSON com `esfera_atuacao` coerente com o utilizador de teste. |
| `resposta_contem_perfis_vigentes` | `perfis_vigentes` é array não vazio no cenário federal de teste. |

**Evidência de execução:** `php artisan test --filter=UserEndpointTest` (ou suite completa no CI).

---

## 7. Rastreabilidade de artefatos

| Item | Caminho |
|------|---------|
| Rota | `backend/routes/api.php` (`user.me`) |
| Controller | `backend/app/Http/Controllers/Auth/UserController.php` |
| Montagem do payload | `backend/app/Models/Usuario.php` → método `toSafeArray()` |
| Testes | `backend/tests/Feature/Auth/UserEndpointTest.php` |
| Trait de teste (utilizador + Bearer) | `backend/tests/Traits/ActingAsUserTrait.php` |

---

## 8. Teste manual (Postman)

1. Obter token: **POST** `/api/auth/token-de-teste` (ambiente `local`) ou fluxo GOV.BR.  
2. **GET** `{{baseUrl}}/api/user` com header `Authorization: Bearer {{access_token}}`.  
3. Esperado: **200** e corpo conforme secção 4.

A coleção `postman/NVSL-API.postman_collection.json` inclui o pedido **GET Usuário atual (me)** na pasta autenticada.

---

## 9. Checklist de evidências anexáveis

- [ ] *Print* Postman: `GET /api/user` com **200** e JSON (mascarar `sub`/e-mail se política interna exigir).  
- [ ] *Print*: mesma rota **sem** token → **401**.  
- [ ] Saída dos testes `UserEndpointTest` em verde.  
- [ ] (Opcional) Captura da documentação Swagger do endpoint **Usuário**.

---

## 10. Declaração de escopo cumprido

Foi implementado e testado um endpoint **autenticado** que **detalha o utilizador corrente**, com payload definido em `Usuario::toSafeArray()`, documentação OpenAPI e testes de feature cobrindo 401, 200 e campos principais.

---

## Versão PDF

Para gerar PDF a partir deste Markdown:

```bash
cd documentacao/evidencias/pdf-gen
composer install
php gerar-pdf.php ../Evidencia_Detalhar_Usuario.md ../Evidencia_Detalhar_Usuario.pdf
```

(Se omitir argumentos, o script mantém o comportamento padrão da evidência de Localidades.)
