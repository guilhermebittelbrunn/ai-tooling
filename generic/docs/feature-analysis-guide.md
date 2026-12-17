# Guia de análise e entrega de tarefas

Roteiro de **tech lead** para analisar, planejar e revisar uma tarefa neste repositório. É o checklist
que o `planejador-tarefa` (`/analyze`) preenche e que o `analista-qa` (`/test`) usa para derivar critérios
de aceite.

> **Como usar**
>
> - Marque itens não aplicáveis como `N/A` — a maioria das tarefas usa uma fração do guia.
> - **Toda afirmação precisa de evidência no código** (cite `arquivo:linha`). Antes de propor
>   estrutura nova, procure o helper/padrão que já existe.
> - O slice de referência (seção 0) é o modelo de ponta a ponta — leia-o antes de desenhar qualquer
>   coisa nova.
> - Camada que o repositório não tem (sem front-end, sem banco, sem traduções) fica `N/A` inteira.
> - A saída de cada etapa é **Markdown estruturado** (tabelas, listas, títulos), salvo em
>   `docs/features/<slug>/` — ver [`TASK-PIPELINE.md`](TASK-PIPELINE.md).

---

## 0. Onde olhar primeiro (slice de referência)

<!-- stack:begin reference-slice -->
O slice de referência é o que o `CLAUDE.md` indicar ou, sem indicação, o recurso mais completo e recente
do código (o que atravessa mais camadas e tem testes). Monte a tabela com os caminhos reais dele:

| Camada | Caminho |
|--------|---------|
| Tipos/contrato | onde o tipo do recurso é declarado e compartilhado entre back e front |
| Cliente de API | como o front chama esse recurso (SDK, serviço, hook) |
| Rota da API | o arquivo do handler e o registro da rota |
| Autorização | o guard/middleware que protege a rota |
| Validação | o schema de entrada |
| Persistência | repositório/model/query e o que normaliza o dado |
| UI + dados | a tela e os hooks/stores que ela usa |
| i18n | onde moram os textos da tela, se houver sistema de traduções |
| Testes | os testes do recurso em cada camada |

Leia também as regras por escopo (`CLAUDE.md` aninhados, `AGENTS.md`, `.claude/rules/`), se existirem.
<!-- stack:end reference-slice -->

---

## 1. Contexto da tarefa

- [ ] Resumo objetivo da feature/tarefa em uma frase.
- [ ] Objetivos explícitos e o que **não** está no escopo.
- [ ] **Corte de MVP**: qual é a menor fatia vertical que entrega valor observável? O que fica para
      depois? Resista a construir o caso geral.
- [ ] Apps, módulos ou camadas impactados.
- [ ] **Papéis e permissões**: quem pode ver e quem pode agir? Use o modelo de permissão do repositório.
- [ ] Dependências externas (provedores, APIs de terceiros, serviços pagos) e vars de env novas.
- [ ] É **genérico** (cabe num módulo compartilhado) ou **específico do produto** (fica no app)? Siga a
      regra do `CLAUDE.md` para essa fronteira.

### 1.1 Fontes, links e anexos

- [ ] A tarefa aponta para doc/wiki, Figma, print, PR ou planilha? **Siga e leia todo link acessível**
      antes de analisar — costuma ser a fonte real de requisitos.
- [ ] Prints/imagens definem **quais informações aparecem e onde** (layout/posições), **não** o tema
      visual (o tema vem dos tokens do design system).
- [ ] Links inacessíveis (Figma com senha, auth) → registre como **"referência não lida"** e peça
      export/print; nunca infira o conteúdo.
- [ ] Em épicos, leia também o material que cobre o **épico inteiro**, não só a subtarefa.

---

## 2. Dados

<!-- stack:begin data-layer -->
Descubra a camada de dados do repositório: banco (SQL, documento, chave-valor), ORM ou query builder,
como o schema é declarado (migrations, schema do ORM, só o tipo do DTO) e como o slice de referência lê e
grava. Acrescente aqui os itens que essa tecnologia exige (migration, índice, regra de segurança, soft
delete, campos de auditoria preenchidos automaticamente, paginação padrão da camada de dados).
<!-- stack:end data-layer -->

### 2.1 Entidade e campos

- [ ] Entidade/tabela/coleção nova ou existente? Nome na convenção do repositório.
- [ ] Para cada campo novo: nome (dê **≥2 opções** quando não for óbvio), tipo, valor default,
      `null` permitido? e a justificativa.
- [ ] **Escopo/ownership**: o recurso pertence a quem (pessoa, conta, organização, projeto)? Toda leitura
      filtra por esse escopo depois da autorização.
- [ ] Campos que a camada de dados preenche sozinha (datas de criação/atualização, exclusão lógica) não
      entram no payload de criação.

### 2.2 Consultas

- [ ] Que consultas a feature exige (filtro, ordenação, busca, paginação)?
- [ ] A paginação e a ordenação padrão da camada de dados atendem? Ordenação ou busca diferente disso é
      **decisão de arquitetura a registrar**, não algo a improvisar no handler.
- [ ] Consulta nova precisa de **índice** ou de migration? Registre o que criar.
- [ ] Regras de acesso no banco precisam mudar? Ver o `SECURITY.md` do repositório, se houver.

### 2.3 Dados existentes

- [ ] Registros já gravados ficam válidos com o campo novo ausente? A normalização trata a ausência?
- [ ] Precisa de migration de dados ou script de backfill? Quem roda, quando, e é idempotente?
- [ ] **Tarefa de "ajustar algo que já existe"**: mapeie **cada campo/elemento exigido à sua origem de
      dado real** — já existe no contrato? precisa de campo novo? precisa de tela de configuração/upload
      que ainda não existe? Nunca conclua "é só refatorar" sem checar a infraestrutura de suporte.

---

## 3. Contrato

<!-- stack:begin api-contract -->
Descubra onde o contrato entre back-end e front-end vive (pacote de tipos, SDK, schema OpenAPI/GraphQL,
tipos gerados, ou tipos duplicados em cada lado) e como o slice de referência o declara. Se existe uma
porta única do front para a API (SDK, cliente gerado), comece sempre por ela.
<!-- stack:end api-contract -->

- [ ] Tipo do recurso novo/alterado: campos, formato das datas, campos anuláveis.
- [ ] Payload de criação e de atualização — o que é obrigatório em cada um.
- [ ] Operações expostas ao front (listar, buscar por id, criar, atualizar, excluir) e o retorno de cada
      uma, na forma do slice de referência.
- [ ] Mudança de contrato **quebra** consumidor existente? Liste os usos (`rg` pelo nome do tipo/método) e
      o plano de atualização — a ordem de commit segue o bloco `commit-scopes` de
      [`.claude/rules/git-commits.md`](../.claude/rules/git-commits.md).

---

## 4. API / back-end

<!-- stack:begin api-layer -->
Descubra no slice de referência a forma do handler, o registro da rota, o guard/middleware, a
biblioteca de validação, a camada de persistência e o formato de erro. Escreva aqui os itens concretos
que o plano precisa decidir para essa stack (arquivo da rota, helper de validação, onde normalizar,
configuração de CORS).
<!-- stack:end api-layer -->

### 4.1 Rota e autorização

- [ ] Método(s) e path.
- [ ] **Guard/middleware** que protege a rota e o papel ou escopo exigido.
- [ ] **Ownership**: todo handler que toca o id confere o vínculo com o contexto autenticado. Siga a
      convenção do repositório para recurso alheio (404 para não vazar existência, se for a dele).

### 4.2 Validação na borda

- [ ] Schema de entrada, com os limites extraídos em constantes.
- [ ] PATCH vazio é rejeitado.
- [ ] Defaults de campo opcional aplicados onde o slice de referência os aplica.

### 4.3 Persistência

- [ ] Camada de acesso a dados no padrão do slice (repositório, model, DAO).
- [ ] Normalização (datas, opcionais) no lugar em que o slice a faz, **nunca** espalhada no handler.

### 4.4 Erros

- [ ] Toda resposta de erro segue o formato do repositório (código estável + status). Nunca stack trace,
      nunca mensagem interna como copy.
- [ ] Liste os **códigos novos** e o status de cada um.
- [ ] Todo código novo tem texto para o usuário no mapa de erros do repositório, se houver. Use
      `/i18n-sync`.
- [ ] Contrato de resposta (envelope e status por operação) igual ao do slice.

---

## 5. Front-end

<!-- stack:begin frontend-layer -->
Descubra no slice de referência como o front organiza rotas e telas, como renderiza (servidor × cliente),
como busca e cacheia dados, quais componentes compartilhados de formulário e lista existem e como trata
erro. Escreva aqui os itens concretos que o plano precisa decidir para essa stack (árvore de arquivos,
chaves de cache, prefetch, skeleton de loading, registro de rota/título).
<!-- stack:end frontend-layer -->

### 5.1 Rotas e renderização

- [ ] Onde a tela entra na árvore de rotas e se exige sessão.
- [ ] Renderização no servidor × cliente conforme a convenção do repositório.
- [ ] Estado de loading inicial.

### 5.2 Dados

- [ ] Camada de dados da tela no padrão do slice (hooks/stores/serviços), com chave de cache consistente.
- [ ] Mutations invalidam ou atualizam o cache como o slice faz.
- [ ] Erro tratado pelo helper de erro do repositório.
- [ ] Nenhuma chamada HTTP crua nem URL de API hardcoded fora da camada que o repositório usa para isso.

### 5.3 Formulários e listas

- [ ] Validação do formulário no padrão do slice, com mensagens vindas do sistema de textos.
- [ ] Campos e lista com os componentes compartilhados do repositório; não reinvente primitivo.
- [ ] Sentinela para "sem valor" em select/radio, mapeada para `null` na mutation, quando o componente
      exigir.
- [ ] Estados: loading inicial, submit em andamento (bloqueia duplo clique), vazio, erro.

### 5.4 i18n e a11y

<!-- stack:begin i18n -->
Descubra se o repositório tem sistema de traduções e o que o `CLAUDE.md` diz sobre texto de UI. Com
sistema de traduções: zero string de UI literal na tela (label, placeholder, `aria-label`, toast, título
de coluna, confirmação, texto de vazio, mensagem de validação); chave nova em todos os idiomas suportados;
variável do dicionário com nome descritivo. Sem sistema de traduções: siga a regra do `CLAUDE.md` para
texto de UI. Use `/i18n-sync` nos dois casos.
<!-- stack:end i18n -->

- [ ] Controles com nome acessível, foco visível e ordem de tabulação coerente.

---

## 6. Autorização e segurança

- [ ] **Autorização espelhada no servidor.** UI oculta nunca é a única proteção: todo endpoint tem guard
      + checagem de ownership.
- [ ] Nenhum id vindo do body é confiado sem checar vínculo com o contexto autenticado.
- [ ] Dado sensível (token, segredo, PII) não vaza em DTO, log ou mensagem de erro.

<!-- stack:begin auth-layers -->
Descubra as camadas server-side de autorização do repositório (middleware/proxy de sessão, checagem na
página, guard da API, regras do banco, rate limit) e diga em qual(is) a regra nova entra. Veja o
`SECURITY.md` do repositório, se houver.
<!-- stack:end auth-layers -->

---

## 7. Testes

- [ ] **Unit** do que é lógica pura: validação, mapeamento, helper de derivação.
- [ ] **Camada de dados do front** (hooks/stores), com o cliente de API mockado, quando houver front.
- [ ] **Rota da API** com a camada de dados **e o guard** mockados.
- [ ] Cenários: caminho feliz + **cada** caminho de erro (validação, não encontrado, sem permissão,
      ownership de outro usuário).
- [ ] **Nível certo, custo mínimo**: os itens acima cobrem quase tudo. Teste que exige **processo
      externo de pé** (banco, emulador, app servindo) só quando o objeto do teste for a **infra**. Se
      planejar um, escreva o que ele prova que o unitário não provaria.
- [ ] Use a skill `/write-tests`.

<!-- stack:begin test-setup -->
Descubra o framework de testes, onde os testes moram, como os existentes mockam as bordas e os comandos
para rodar um módulo e a suíte inteira (no `CLAUDE.md`, nos scripts e no CI). Registre aqui os comandos.
<!-- stack:end test-setup -->

---

## 8. O que o `/test` vai ter de percorrer

Regra do `CLAUDE.md` sobre quem executa o produto: front-end não está pronto sem ser percorrido com
`agent-browser` — **uma vez**, no `/test`. Aqui o plano **encomenda** essa passada; quem executa é o
`analista-qa`.

- [ ] Fluxos a percorrer, nomeados (qual tela, qual ação, qual resultado esperado).
- [ ] Estados que precisam existir para o fluxo ser observável: normal, vazio, erro, formulário inválido,
      submit em andamento — e **como produzir cada um** (seed, dado de QA, requisição forçada).
- [ ] Combinações que o diff torna arriscadas: **light + dark + mobile**, e os papéis que o diff toca.
- [ ] O que **não** dá para observar sem infra externa — já marcado, para virar 🔒 em vez de reprovar.

---

## 9. Critérios de aceite

Monte um quadro com casos explícitos, cobrindo:

- [ ] Autorização: com sessão × sem perfil × não autenticado.
- [ ] Ownership: tentar acessar/editar/excluir recurso de **outro** usuário (esperado: o status que o
      repositório usa para recurso alheio).
- [ ] Papéis e permissões do produto, quando relevante.
- [ ] Valores-limite: mínimo/máximo de tamanho, `0`, negativo, string vazia, campo só com espaços,
      data inválida, campo opcional ausente × `null` × preenchido.
- [ ] Filtros/busca combinados e resultado vazio; manipulação de URL/query param para acessar dado alheio.
- [ ] Duplo clique / submit repetido / cancelar durante requisição.
- [ ] Comportamento **anterior × posterior** à mudança.
- [ ] Erros esperados com o código de erro exato e a mensagem traduzida.
- [ ] Tema (light/dark) e responsivo (mobile/desktop), quando houver UI.

### 9.1 Formato obrigatório de entrega

Sempre que a IA gerar os critérios de aceite, o output **deve** estar neste formato:

```markdown
# Critérios de Aceite (Checklist)

- [ ] **Título do Critério**
  Descrição detalhada do comportamento esperado (pelo menos 2 frases). Inclua regras de negócio,
  estados especiais, `error.code` esperado e referência a fluxos alternativos.

- [ ] **...**
```

Regras adicionais:
- A lista contém *todos* os critérios relevantes levantados na análise, sem limite máximo.
- Cada critério tem um parágrafo explicativo abaixo do título, com ênfase em cenários-limite, estados
  nulos, erros esperados, múltiplos cliques, mudança de URL e manipulação de filtro.
- Casos específicos (valor `null`, lista vazia, permissão negada, arredondamento) são detalhados
  explicitamente dentro do texto do critério.

---

## 10. Blueprint técnico (Etapa 2)

Depois da análise, produza exemplos concretos para aprovação **antes** de implementar:

- [ ] **Contrato**: o tipo do recurso + payloads de criação/atualização escritos, e a assinatura das
      operações expostas ao front.
- [ ] **Rota**: método/path, guard, esqueleto do handler, payload de exemplo e resposta de exemplo
      (JSON), tabela código de erro → status.
- [ ] **Persistência**: forma do registro, métodos da camada de dados e o que é normalizado.
- [ ] **Front**: árvore de arquivos a criar, chaves de cache e a lista de campos do formulário com o
      componente de cada um.
- [ ] **i18n**: a árvore de chaves novas + códigos no mapa de erros (ou `N/A` sem sistema de traduções).
- [ ] **Adaptação de código existente**: arquivos afetados, pseudo-diffs, pontos de atenção.
- [ ] **Ordem de implementação/commit**: a ordem de dependência do bloco `commit-scopes` de
      [`.claude/rules/git-commits.md`](../.claude/rules/git-commits.md).
- [ ] **Env/config nova** e onde configurar (local, ambientes de deploy).

> **Objetivo:** um mini blueprint validado antes de codar — reduz retrabalho e alinha decisões.

---

## 11. Revisão pós-implementação (Etapa 3)

Compare o entregue com a análise e o blueprint. O checklist operacional de revisão (o que o
`revisor-codigo` e o `code-reviewer` aplicam) é [`review-checklist.md`](review-checklist.md).

- [ ] Cada item do blueprint foi entregue? Divergências registradas e justificadas?
- [ ] Cada critério de aceite foi verificado — por unit, integração, e2e ou manual? Anexe evidência.
<!-- stack:begin quality-gates -->
- [ ] Os gates estáticos do repositório limpos no escopo (lint/format e typecheck, com os comandos que o
      `CLAUDE.md`, os scripts do projeto ou o CI definem).
<!-- stack:end quality-gates -->
- [ ] Fluxo percorrido pelo `/test` (light/dark/mobile), com o observado descrito **em texto**
      no `report.md` — o screenshot é gitignored e não sobrevive.
- [ ] Melhorias detectadas durante a revisão documentadas (mesmo que fiquem fora de escopo).

---

## 12. Pós-entrega

<!-- stack:begin post-delivery -->
Descubra onde o repositório faz deploy e o que vive fora do código (provedor de hospedagem, segredos,
banco gerenciado, provedores com webhook) no `CLAUDE.md`, no `docs/PRE-PRODUCTION.md` e nas configs de
deploy. Cobre:

- [ ] Vars de env e segredos a configurar em cada ambiente de deploy.
- [ ] Migrations, índices e regras de segurança a aplicar ou publicar.
- [ ] Webhook a cadastrar no provedor e o que valida que ele chegou.
- [ ] O que um consumidor externo (outro repositório, cliente da API) precisa ajustar para usar a feature.
<!-- stack:end post-delivery -->

- [ ] Plano de rollback (é só reverter o commit? há dado gravado que fica órfão?).
