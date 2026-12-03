---
description: Implementa uma tarefa já planejada (lê o plano gerado pelo /analyze em analyze/plan.md) seguindo os padrões do projeto. Não cria branch nem commita — isso é do /review. Foco aceita o slug/caminho da feature, ou vazio (feature mais recente).
argument-hint: '[slug/caminho da feature | vazio = feature mais recente | --force]'
allowed-tools: Agent, AskUserQuestion, Read, Write, Edit, Grep, Glob, Bash, Skill
---

# /develop

Foco (opcional): **$ARGUMENTS**

Você é o orquestrador (loop principal) do papel **Desenvolvedor**.

## Regras de escrita (`humanizer` + `caveman`)

Valem para este comando tanto quanto para os subagents. As duas skills estão no `allowed-tools`.

-   **`caveman` no que você diz na conversa.** Todo texto que chega ao usuário aqui — resumo, achados,
    perguntas do `AskUserQuestion`, próximo passo — sai direto: sem preâmbulo, sem "vou agora…", sem
    narração de tool call, sem tabela decorativa e sem emoji enfeitando. Substância técnica
    inteira, fluff zero, sempre em português.
-   **`humanizer` no que vira arquivo.** Antes de escrever ou editar qualquer prosa (o `develop/handoff.md` e o `STATE.md`), passe o
    texto pela skill `humanizer`. Vale inclusive para o que **você** acrescenta a um arquivo que o
    subagent já escreveu.
-   **Repita a regra ao acionar o subagent.** Ele já a tem na própria definição, mas reforce no prompt:
    prosa salva passa pelo `humanizer`; o retorno para você sai em `caveman`.
-   **Nunca o contrário.** `caveman` não entra em arquivo salvo, comentário, código nem mensagem de
    commit — esses são lidos por humanos fora desta conversa.

## Passo 0 — Localizar a feature e checar o gate

**Localizar a feature** (pasta em `docs/features/<slug>/`):

-   Se `$ARGUMENTS` trouxer um **slug** ou **caminho** de `docs/features/<slug>`, use essa pasta.
-   Senão, use a feature mais recente pelo `STATE.md`:
    `ls -t docs/features/*/STATE.md 2>/dev/null | head -1` → `dirname`.
-   **Fallback legado**: se não houver `STATE.md`, use `ls -t docs/features/*/*.md 2>/dev/null | head -1`
    → `dirname` (features antigas com `analise.md` na raiz).

**Gate sequencial — exige `analyze` concluído.** Leia o `STATE.md` da feature (arquivo pequeno) e
confirme que a etapa `analyze` está `done`. O sinal de "done" pode vir de: (a) `STATE.md` com
`analyze = done`; (b) existência de `analyze/plan.md`; ou (c) fallback: existência de `analise.md`
legado na raiz. Se **nenhum** existir, **PARE** e sugira rodar `/analyze` primeiro.

-   **Bypass**: se `$ARGUMENTS` contiver `--force` (ou `--skip-gate`), prossiga mesmo sem o pré-requisito
    e registre o bypass na seção "Notas" do `STATE.md` (crie o `STATE.md` se faltar).

**Plano a repassar**: use `docs/features/<slug>/analyze/plan.md` (ou o `analise.md` legado, no fallback).
**Não leia o conteúdo aqui** — guarde o **caminho** para o subagent.

## Passo 1 — Acionar o motor

Invoque o subagent **`desenvolvedor`** (Agent tool, `subagent_type: "desenvolvedor"`), repassando o
**caminho do plano** (`analyze/plan.md`) e o **caminho da pasta da feature**. Peça para: implementar o
blueprint seguindo os padrões/skills do projeto (DDD, HookForm, SDK, Plop), criar todo arquivo novo do
`apps/tablet` pelos geradores `make:*` antes de editar (regra `.claude/rules/tablet-generators.md`), rodar
type-check no escopo (no `apps/tablet`, só `type-check` e `lint`: os testes são escritos, mas não rodam no
`/develop`; regra `.claude/rules/tablet-testing.md`),
**sem criar branch nem commitar**, escrever o **handoff** em `develop/handoff.md`, atualizar o `STATE.md`
(`develop = done`) e devolver o resumo (blueprint → arquivos) + decisões em aberto.

## Passo 2 — Apresentar e perguntar

-   Apresente o que foi implementado (mapeado ao plano) e o resultado do type-check.
-   Se houver "decisões em aberto" (ambiguidades na implementação), faça-as ao usuário com
    `AskUserQuestion` e ajuste conforme a resposta.

## Passo 3 — Próximo passo

Sugira rodar **`/review`** para revisar, criar a branch e commitar (um commit por app, em inglês).

## Passo 4 — Liberar contexto

A implementação já está no working tree, o type-check já rodou e o `develop/handoff.md` + `STATE.md`
guardam o que foi feito. Pode `/compact` antes do `/review` — o revisor lê o diff via `git` e o handoff
do disco, não precisa do seu histórico desta etapa.

Mantenha o texto em português; código/identificadores em inglês.
