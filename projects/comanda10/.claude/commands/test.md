---
description: QA unificado — gera os critérios de aceite (formato §7.1) E roda os testes ligados às mudanças; sob demanda gera também o roteiro de critérios/teste manual e valida rodando o app/e2e. Foco opcional; por padrão usa as mudanças atuais + a feature mais recente.
argument-hint: "[opcional: slug/foco | 'manual' | --force]"
allowed-tools: Agent, AskUserQuestion, Read, Write, Edit, Grep, Glob, Bash, Skill
---

# /test

Foco (opcional): **$ARGUMENTS**

Você é o orquestrador (loop principal) do papel **Analista de QA**. Este comando **unifica** geração de
critérios de aceite + execução de testes.

## Regras de escrita (`humanizer` + `caveman`)

Valem para este comando tanto quanto para os subagents. As duas skills estão no `allowed-tools`.

-   **`caveman` no que você diz na conversa.** Todo texto que chega ao usuário aqui — resumo, achados,
    perguntas do `AskUserQuestion`, próximo passo — sai direto: sem preâmbulo, sem "vou agora…", sem
    narração de tool call, sem tabela decorativa e sem emoji enfeitando. Substância técnica
    inteira, fluff zero, sempre em português.
-   **`humanizer` no que vira arquivo.** Antes de escrever ou editar qualquer prosa (o `test/criterios-aceite.md`, o `test/report.md` e o `STATE.md`), passe o
    texto pela skill `humanizer`. Vale inclusive para o que **você** acrescenta a um arquivo que o
    subagent já escreveu.
-   **Repita a regra ao acionar o subagent.** Ele já a tem na própria definição, mas reforce no prompt:
    prosa salva passa pelo `humanizer`; o retorno para você sai em `caveman`.
-   **Nunca o contrário.** `caveman` não entra em arquivo salvo, comentário, código nem mensagem de
    commit — esses são lidos por humanos fora desta conversa.

## Passo 0 — Determinar o foco e checar o gate (argumento é opcional)

> **Não carregue o diff nem os artefatos na sua própria janela.** Quem lê o diff completo, o handoff, o
> review e o plano é o subagent `analista-qa`, uma única vez. O orquestrador só **detecta** o escopo,
> **checa o gate** e **repassa caminhos**.

1. Escopo alterado: rode **apenas** `git diff --name-only` (nomes) para ver quais arquivos mudaram.
   **Não rode `git diff` completo aqui** — o subagent faz isso.
2. Localizar a feature: se `$ARGUMENTS` trouxer **slug/caminho**, use-o; senão, a feature mais recente
   por `ls -t docs/features/*/STATE.md 2>/dev/null | head -1` → `dirname` (fallback legado:
   `ls -t docs/features/*/*.md 2>/dev/null | head -1` → `dirname`). Guarde os **caminhos** do
   `develop/handoff.md`, do `review/review.md` e do `analyze/plan.md` (ou `analise.md` legado) — **não
   leia o conteúdo aqui** (o subagent lê).
3. **Gate sequencial — exige `review` concluído.** Leia o `STATE.md` e confirme `review = done` (sinal
   alternativo: existência de `review/review.md`). Se faltar, **PARE** e sugira rodar `/review`.
    - **Bypass**: `$ARGUMENTS` com `--force`/`--skip-gate` prossegue e registra o bypass em "Notas" do
      `STATE.md`.
4. `$ARGUMENTS` pode ainda conter: um caminho a focar, uma descrição, e/ou a palavra **`manual`** para já
   incluir o roteiro de teste manual sem perguntar.
5. Determine o `<slug>` da feature (da pasta) para salvar a saída em `docs/features/<slug>/test/`.

## Passo 1 — Acionar o motor (critérios + testes)

Invoque o subagent **`analista-qa`** (Agent tool, `subagent_type: "analista-qa"`), repassando a **lista
de arquivos alterados** (`git diff --name-only`), os **caminhos** do `develop/handoff.md`, do
`review/review.md` e do plano, o caminho da pasta da feature, e o foco. Instrua-o a **ler ele mesmo o
diff completo, o handoff e o review** (e só a seção de critérios do plano) — não cole esse conteúdo no
prompt. Se o escopo tocar `apps/tablet`, lembre que teste novo parte do esqueleto do gerador e que o fim
da rodada é `pnpm --filter @comanda10/tablet verify`. Peça para, **na mesma execução**:

-   **Gerar os critérios de aceite** partindo da seção **"Critérios de aceite (produto)"** do
    `analyze/plan.md` (todos entram, texto do planejador preservado) e **complementando** com o que só o
    código e os achados do `review/review.md` revelam. Formato §7.1: Markdown com `- [ ]` **antes de cada
    título de critério**. Salvar em `docs/features/<slug>/test/criterios-aceite.md`;
-   **Rodar os testes do fluxo afetado** — não só os do arquivo alterado: unit **e** integração de tudo
    que depende do escopo (via `--findRelatedTests` + varredura reversa + suíte do módulo quando o
    arquivo for compartilhado). A meta é **antecipar a pipeline**: nada relacionado pode quebrar depois
    do push. Reporte pass/fail, o raio de testes coberto e as lacunas;
-   **Criar** unitário para todo comportamento do escopo (sucesso e falha) e teste de integração **só
    quando a camada de infra precisar ser exercitada de fato** — query real, migração/constraint, rota ou
    resolver novo, middleware de auth/ownership, transação, mapper contra colunas reais. Comportamento que
    o unitário já prova **não** ganha integração: cada `*.test.ts` sobe banco e seed e encarece a pipeline
    para sempre. O `report.md` registra, por rota tocada, por que criou ou por que não criou;
-   **Testes e2e** do fluxo, quando houver fluxo de usuário (ver Passo 4), montando as pré-condições e
    conferindo o dado gravado pelo MCP `comanda10-dev` (API de dev), conforme o protocolo da definição do
    agente;
-   Ao final, atualizar o `STATE.md` (`test = done`; `blocked` se algum teste relacionado falhar).

> O `analista-qa` **não cria branch, não nomeia branch e não commita** — isso é do `revisor-codigo`
> (`/review`). Se ele reportar que está numa branch protegida (`main`/`production`), **pare**: rode o
> `/review` para criar a branch antes de qualquer commit dos testes gerados.

## Passo 2 — Apresentar

Mostre, juntos: o resultado dos testes (pass/fail + lacunas), o checklist de critérios de aceite e,
se houve e2e, o **estado de dev alterado** pelo MCP (o que foi aberto, criado ou fechado, e o que foi
restaurado) e os bloqueios que o agente escolheu não destravar.

## Passo 3 — Critérios/teste manual (sob demanda)

Se `$ARGUMENTS` contiver `manual`, **já inclua** no `test/criterios-aceite.md` o **roteiro de teste manual**
passo a passo (inputs → resultado esperado) para você executar. Caso contrário, **pergunte**
(`AskUserQuestion`) se deseja gerar esse roteiro manual também.

## Passo 4 — Validação executável end-to-end (com confirmação)

O objetivo é **acessar o app rodando e percorrer o fluxo como usuário**, não só buildar (compilar/servir
prova só o build). Se fizer sentido validar rodando o app/e2e, **pergunte antes** (`AskUserQuestion`) —
especialmente se puder alterar estado real. Ao autorizar:

-   Instrua o `analista-qa` a **subir e DIRIGIR** o app com a skill **`agent-browser`** (driver padrão;
    Playwright/Chromium só como fallback), navegando/clicando e **observando o resultado** — não parar em
    "compilou e serviu". Prints do fluxo vão para `docs/features/<slug>/test/e2e/`.
-   **Ambiente**: o agente checa a porta antes de subir. App que **já estava rodando** é seu — ele
    reutiliza e não derruba. App que **ele** subiu, ele derruba no fim, liberando a porta (API `3333`,
    gestão `5173`, linkVendas `3000`, PDV web `3002`). Cobre isso no retorno dele.
-   **Credenciais de DEV**: as do estabelecimento único já estão salvas na definição do `analista-qa`.
    Só **pergunte ao usuário** se o fluxo exigir um usuário/app que não esteja lá; ao receber, mande o
    agente salvar na própria definição para as próximas rodadas (é base de dev, fora do git).
-   **Pré-condições pela API (MCP `comanda10-dev`)**: o agente diagnostica a API (dono da porta e
    banco) antes do primeiro clique, monta pelo MCP o que o fluxo exige (ex.: caixa aberto para
    pagamento) e, depois de cada ação pela tela, confere o que foi gravado. O MCP só escreve se a API
    responder e apontar para o Postgres local, e registra toda escrita. Bloqueio que é **objeto do
    teste** (ex.: "não permite pagar com caixa fechado") ou que a própria feature deveria ter resolvido
    **não** é destravado: vira evidência de falha ou pendência.
-   **Autorização**: a confirmação do e2e acima cobre o preparo de cenário no banco de dev local. Se o
    `environment` do MCP mostrar a API ligada a outro banco, o agente não escreve e devolve o bloqueio:
    aí sim alinhe com o usuário antes de subir outra API.
-   Se faltar backend/seed/dados que o MCP não consiga montar, alinhe o que subir ou registre o bloqueio.

Caso não seja autorizado ou não haja como dirigir o app, fique no roteiro manual e registre o motivo.

## Passo 5 — Cross-check

-   Liste os ambientes a conferir (PDV × Gestão, mobile × desktop, modos do LinkVendas) e follow-ups.
-   **Não escreva no ClickUp** (comentário/update/anexo): a integração é somente leitura em todo o fluxo.
    Os critérios e o relatório ficam em `docs/features/<slug>/test/` para o usuário levar ao card se quiser.

## Passo 6 — Liberar contexto

Critérios e resultados de teste já estão salvos em `docs/features/<slug>/test/` e o `STATE.md` marca
`test = done`. Pode `/compact`/`/clear` ao concluir a tarefa, ou seguir para `/observe` (opcional) para
gerar a observação final não-técnica para o card do ClickUp.

Mantenha tudo em português e em Markdown estruturado.
