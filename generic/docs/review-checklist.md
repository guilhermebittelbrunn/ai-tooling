# Checklist de revisão

**Fonte única** das invariantes que uma revisão de código verifica neste repositório. Lida pelo agent
`code-reviewer` (read-only) e pelo `revisor-codigo` (pipeline `/review`) — não duplique este conteúdo em
outro lugar; corrija aqui.

A fonte de verdade das convenções é o [`CLAUDE.md`](../CLAUDE.md) raiz + os `CLAUDE.md` aninhados (quando
houver) + o `AGENTS.md` e as regras em `.claude/rules/` (quando houver). Este arquivo é o destilado
**acionável sobre um diff**.

Verifique **apenas o que o diff toca**. Cite sempre `arquivo:linha` e a regra violada.

Cada seção por camada traz um bloco com a instrução de descoberta: leia as regras de ouro do `CLAUDE.md` e
o slice de referência, derive a invariante equivalente e cobre-a no diff. Uma camada que o repositório não
tem fica `N/A`.

## O que a máquina já cobre

<!-- stack:begin ci-coverage -->
Descubra o que o CI roda em toda PR: leia os workflows (`.github/workflows/*.yml`, `.gitlab-ci.yml`,
`.circleci/`, `azure-pipelines.yml` etc.) e o que o `CLAUDE.md` chama de gates. Monte a tabela abaixo com
os jobs reais. O que está nela **não precisa ser reexecutado à mão numa revisão**, e um "está verde" só
vale como resposta a esses itens.

| Coberto pelo CI | O que isso garante |
|---|---|
| lint/format do repositório | formatação, ordenação de imports, regras de lint |
| typecheck (se a linguagem tiver) | erro de tipo nos módulos que declaram o script |
| suíte de testes | os testes de todos os módulos que o CI roda |
| suíte E2E (se houver job) | os fluxos críticos no navegador, quando o CI os roda |

Confira também o que **não** está no CI (build de produção, migrações, testes que exigem serviço externo).
Mudança que pode quebrar o que ficou de fora (import em escopo de módulo que lê env, config de build,
dependência nova) continua sendo responsabilidade da revisão e do deploy.
<!-- stack:end ci-coverage -->

A consequência prática é onde a revisão humana precisa se concentrar — e é o resto deste arquivo:
convenção de camada, autorização, ownership, chaves de cache, string de UI que existe no dicionário
mas está **errada**, e afirmação de comportamento que ninguém mediu. Nada disso um linter enxerga.

---

## 0. Transversal

<!-- stack:begin module-boundaries -->
Derive dos limites entre módulos declarados no `CLAUDE.md` (em monorepo: o que vai em pacote
compartilhado e o que fica no app; em projeto único: camadas e módulos compartilhados). Sem regra
declarada, use:

- [ ] Domínio específico **não** vazou para módulo compartilhado. Genérico no pacote, específico no app.
- [ ] Módulo compartilhado não importa de app; sem ciclo entre módulos.
- [ ] Nenhuma URL de API ou de serviço hardcoded fora do cliente de API / env tipado do repositório.
<!-- stack:end module-boundaries -->

- [ ] **Mudança mínima**: nada refatorado fora do escopo da tarefa.
- [ ] Identificadores em inglês; nomes descritivos, na convenção de nomes do repositório.
- [ ] Comentários conforme [`.claude/rules/code-comments.md`](../.claude/rules/code-comments.md): sem
      comentário óbvio/decorativo, sem código morto comentado, e **nenhuma referência ao fluxo de agents**
      (`docs/features/**`, `plan.md`, `handoff.md`, `review.md`, ID de card, "pedido no review"). Achou?
      Remova ou reescreva com a regra autocontida.

<!-- stack:begin lint-format -->
Descubra o linter e o formatador do repositório (config na raiz: `biome.json`, `.eslintrc*`,
`eslint.config.*`, `.prettierrc`, `ruff.toml`, `.rubocop.yml`, `.editorconfig` etc.) e o comando que o
`CLAUDE.md` indica para checar.

- [ ] Lint/format limpo no escopo, com o comando do repositório. Respeite as pastas que a config exclui:
      não "corrija" indentação ou estilo nelas.
- [ ] Log de depuração (`console.log`, `print`, `dbg!`…) não entra, se o lint ou o `CLAUDE.md` proíbem.
- [ ] Se houver hook de formatação automática ao editar, confira se ele remove import não usado entre
      edições: adicione o uso antes (ou junto) do import.
<!-- stack:end lint-format -->

- [ ] Se a tarefa nasceu de uma spec (`spec: <id>` no `STATE.md`): o que foi implementado **corresponde ao
      corte de MVP** de `specs/features/<id>.md`. Divergência não é erro, mas tem de ser **registrada** no
      `review.md` — ou a spec estava errada, ou a implementação desviou. Fechar a spec é do `/spec --sync`.

## 1. API / back-end

<!-- stack:begin api-layer -->
Derive das regras de ouro do `CLAUDE.md` e do slice de referência (o que o `CLAUDE.md` indicar ou, sem
indicação, o recurso mais completo e recente do back-end): forma do handler, guard/middleware de
autorização, validação de entrada, persistência e formato de erro. Cobre no diff a mesma forma que o
slice usa. Sem regra declarada, cobre no mínimo:

- [ ] Handler segue a forma do slice de referência (assinatura, wrapper, registro de rota). Rota antiga que
      destoa do slice não é modelo.
- [ ] Protegido pelo guard/middleware de autorização do repositório. Autorização repetida no servidor —
      UI oculta não é proteção.
- [ ] **Ownership**: recurso de uma pessoa ou de um escopo (conta, organização, projeto) só é lido pelo
      filtro desse escopo. Vale em **todos** os handlers que recebem id. Nenhum id do body é confiado sem
      checar o vínculo. Siga a convenção do repositório para recurso alheio (404 para não vazar
      existência, se for a do repositório).
- [ ] Input validado na borda, com a biblioteca e os helpers de validação que o slice usa; PATCH vazio é
      rejeitado.
- [ ] Erro no formato do repositório (código estável + status). Nunca stack trace nem mensagem interna
      como copy.
- [ ] Código de erro novo tem texto para o usuário onde o repositório mapeia erro → mensagem (ver §4).
- [ ] Contrato de resposta (envelope e status por operação) igual ao do slice de referência.
- [ ] Persistência pela camada de acesso a dados do repositório (repositório, model, DAO, query builder),
      com a normalização no lugar em que o slice a faz, não no handler.
- [ ] Header customizado novo foi liberado no CORS, se o repositório configura CORS.
- [ ] Back-end não importa código de UI.
<!-- stack:end api-layer -->

## 2. Front-end

<!-- stack:begin frontend-layer -->
Derive das regras de ouro do `CLAUDE.md` e do slice de referência no front-end: como a tela chama a API,
como busca e cacheia dados, como monta formulário e lista, como trata erro e quais componentes
compartilhados existem. Sem regra declarada, cobre no mínimo:

- [ ] Chamada à API **só** pela camada que o repositório usa para isso (cliente/SDK, serviço, hook de
      dados). Sem chamada HTTP crua espalhada em componente.
- [ ] Renderização no servidor × cliente conforme a convenção do framework e do repositório.
- [ ] Busca de dados e cache seguem o padrão do slice (chaves de cache consistentes entre servidor e
      cliente, invalidação depois de mutação, atualização otimista onde o slice usa).
- [ ] Estado global guarda só estado de interface, se o repositório separa estado de UI de cache de
      servidor.
- [ ] Erro tratado pelo helper de erro do repositório + feedback ao usuário. Sem `try/catch` vazio.
- [ ] Formulário e lista usam os componentes compartilhados do repositório (design system, wrappers de
      formulário, tabela). Não reinvente primitivo.
- [ ] Estados cobertos: loading, submit em andamento (bloqueia duplo clique), vazio, erro.
- [ ] Nome de arquivo e de componente na convenção do repositório.
<!-- stack:end frontend-layer -->

## 3. Módulos compartilhados

<!-- stack:begin shared-packages -->
Derive das regras do `CLAUDE.md` para pacotes ou módulos compartilhados (SDK/cliente de API, design
system, utilitários, traduções). Sem regra declarada, cobre no mínimo:

- [ ] Cliente de API/SDK: método novo registrado onde os outros estão, tipos exportados junto, sem texto de
      produto acoplado; o erro propaga sem ser formatado lá dentro, se a tela é quem conhece o idioma.
- [ ] Design system/componentes compartilhados: presentacionais, sem busca de dados nem sessão; componente
      novo exportado no índice do pacote.
- [ ] Pacote novo segue a configuração dos existentes (privado, config base de TS/lint estendida).
<!-- stack:end shared-packages -->

## 4. i18n

<!-- stack:begin i18n -->
Descubra se o repositório tem sistema de traduções (pacote ou pasta de dicionários, `i18next`,
`next-intl`, `react-intl`, `gettext`, arquivos `locales/`/`messages/`) e o que o `CLAUDE.md` diz sobre
texto de UI. Com sistema de traduções:

- [ ] **Zero string de UI literal no código de tela**: label, placeholder, `aria-label`, toast, título de
      coluna, texto de confirmação, texto de vazio, mensagem de validação.
- [ ] Chave nova existe em todos os idiomas suportados, no arquivo da área; o typecheck ou o teste das
      traduções passa.
- [ ] Variável que guarda o dicionário com nome descritivo, nunca `t`/`d` (salvo convenção do repositório).
- [ ] Código de erro novo da API tem texto no mapa de erros.

Sem sistema de traduções: aplique a regra do `CLAUDE.md` para texto de UI (onde a copy vive, tom, idioma)
e marque os itens acima como `N/A`.
<!-- stack:end i18n -->

## 5. Testes

- [ ] Lógica nova tem teste: validação, mapeamento, helper puro, camada de dados, rota.
- [ ] Cobre caminho feliz **e** cada caminho de erro (validação, não encontrado, sem permissão,
      ownership de terceiro).
- [ ] **Nível certo, custo mínimo**: o teste escolhido é o **mais barato que prova o comportamento**.
      Validação, mapeamento, helper e rota com as dependências mockadas cobrem praticamente tudo —
      inclusive validação de body, código de erro, guard e ownership.
- [ ] Teste que exige **processo externo de pé** (banco, emulador, app servindo) só quando o objeto do
      teste for a **própria infra**. Se existe um, o motivo está escrito — qual comportamento ele prova
      que o unitário não provaria.
- [ ] Sem teste redundante: rota/módulo que já tinha cobertura e cujo **contrato de infra não mudou** não
      ganha cenário novo só por precaução. Teste caro é custo em toda execução da suíte e em toda PR.

<!-- stack:begin test-setup -->
Descubra o framework e o setup de testes (config na raiz ou por módulo: `vitest.config.*`,
`jest.config.*`, `pytest.ini`/`pyproject.toml`, `go test`, `rspec` etc.), onde os testes moram e os
testes existentes do slice de referência. Cobre no diff:

- [ ] Arquivo de teste no lugar e com o nome que o repositório usa.
- [ ] Imports e matchers disponíveis no setup (não use matcher de biblioteca que o setup não carrega).
- [ ] Mock nas **bordas** que os testes existentes já mockam (cliente de API, autenticação, SDK de
      provedor, alertas, traduções), na mesma técnica.
- [ ] Rota da API: mocka a camada de dados **e** o guard, como os testes de rota existentes.
- [ ] Teste quebrado bloqueia o quê: confira se o build ou o merge dependem da suíte.
<!-- stack:end test-setup -->

## 6. Execução — quem roda o quê

**A revisão não executa o produto.** Ela lê código, confere invariantes e roda os gates estáticos. Rodar
teste — de unidade ou de ponta a ponta — é do `analista-qa` (`/test`), único dono do `agent-browser` e de
screenshot.

<!-- stack:begin quality-gates -->
Os gates do repositório estão no `CLAUDE.md`, nos scripts do manifesto (`package.json`, `Makefile`,
`pyproject.toml`, `justfile`…) e no CI. Preencha a tabela com os comandos reais.

| etapa | executa | evidência que persiste |
|-------|---------|------------------------|
| `/develop` | smoke local, só para se desbloquear | nenhuma |
| `/review` | lint/format · typecheck · checagens estáticas do repositório (ex.: cobertura do mapa de erros) | nenhuma |
| `/test` | suíte de testes **e** fluxo ponta a ponta com `agent-browser` | o **texto** do `test/report.md` |
| CI | os jobs do workflow | log e artefatos do job |
<!-- stack:end quality-gates -->

Uma suíte E2E no CI e a passada com `agent-browser` do `/test` não se substituem. A suíte é rede de
regressão: prova que o fluxo ainda funciona do navegador ao banco, e não julga tema, responsivo, idioma nem
legibilidade. Entrega que toca front-end continua exigindo a passada com `agent-browser`, e a suíte verde
não conta como validação visual.

O screenshot não é evidência que sobrevive: o `.gitignore` descarta `docs/features/**/screenshots/` e
`docs/features/**/test/e2e/`. Ele serve para o agent olhar durante a execução. O que prova comportamento
depois é a descrição escrita — o valor medido, o rótulo exato, o status, o contraste. Um `review.md` que
aponta para print não prova nada depois que o print some do disco.

Por que assim, medido sobre 17 features entregues com este pipeline: a validação visual do `/review`
rendeu **4** achados, e em **13 delas rendeu zero** — enquanto custava uma terceira passada pelo mesmo
fluxo, uma conta de QA a mais por rodada e screenshots que o `.gitignore` descarta de qualquer jeito. Os
achados graves do `/review` vieram de **remedir afirmação do handoff** com `curl`, cronômetro ou leitura do
documento, não de olhar imagem. Essa desconfiança continua obrigatória — só mudou de dono. Ver §7.1.

### 7.1 Afirmação da etapa anterior não se verifica sozinha

Em **15 das 17** features entregues o `develop/handoff.md` afirmou algo que a etapa seguinte derrubou, e
**7 dessas eram afirmações de validação visual** — o `/develop` tirou print, olhou e concluiu errado.

- [ ] **`/develop`**: não declare "validado" o que você não mediu. Afirmação de comportamento vai ao
      handoff com **o instrumento que a produziu** (comando, consulta, contagem). Sem instrumento, escreva
      "a verificar no `/test`".
- [ ] **`/review`**: toda afirmação de comportamento do handoff que você **não consegue confirmar lendo o
      código** vira item da lista **"Verificar no `/test`"**, com o repro sugerido. Você não executa —
      nomeia o que precisa ser executado.
- [ ] **`/test`**: começa por essa lista. Afirmação herdada é **hipótese**, não critério aprovado: ou o QA
      mede, ou o critério fica 🔒 não verificado.

### Portas: pilha própria, derrube só o que você subiu

Vale para quem sobe processo, na prática o `analista-qa`. As portas fixas do ambiente de desenvolvimento
são do usuário e de outros cards; o agent não usa nenhuma delas. Processo pendurado no fim da validação
quebra o próximo servidor de desenvolvimento, e o processo é do agent.

<!-- stack:begin dev-environment -->
Descubra no `CLAUDE.md`, nos scripts e nas configs (`.env.example`, `docker-compose.yml`, config de
emuladores, config do servidor de dev) quais portas o ambiente local usa e se o repositório tem um comando
para subir uma pilha isolada em portas livres.

- [ ] Subiu os serviços em portas livres (com o comando de pilha isolada do repositório, se existir) e
      dirigiu o app só nas URLs que ele imprimiu.
- [ ] **Nunca reutilizou porta ocupada.** Porta ocupada é de outro processo.
- [ ] Suíte que depende de serviço (emulador, banco, E2E) rodou contra a pilha própria.
- [ ] **Derrubou só os PIDs/containers que subiu** e confirmou que as portas pararam de responder. O
      `report.md` registra as portas usadas e essa confirmação.
<!-- stack:end dev-environment -->

- [ ] **Teardown também quando dá errado**: validação que falhou ou foi abortada derruba a pilha do mesmo
      jeito, antes de escrever o relatório.
- [ ] ⛔ **Nunca `pkill -f node`, `pkill -f next` ou `killall node`** (nem o equivalente para o runtime do
      repositório). Isso mata o editor, o dev server do usuário e os outros workspaces abertos na máquina.

## 7. Formato do relatório

```
## Revisão — <escopo>

### 🔴 Bloqueante
- arquivo:linha — <problema> (regra: <qual>). Sugestão: <correção>

### 🟡 Atenção
- ...

### 🟢 Sugestão / nit
- ...

### ✅ OK
- <o que está conforme as convenções>

### 👁 Verificar no `/test`
- <afirmação do handoff que não dá para confirmar lendo o código> — repro sugerido: <como medir>
```

Se nada for bloqueante, diga claramente. **Não invente problemas**: só reporte o que conseguir confirmar
lendo o código.
