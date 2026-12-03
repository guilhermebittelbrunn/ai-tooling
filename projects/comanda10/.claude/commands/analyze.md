---
description: Analisa e planeja uma tarefa como PO + Tech Lead (Etapa 1 + Etapa 2 do feature-analysis-guide) e salva o plano em docs/features/<slug>/analyze/plan.md. Aceita ID/link do ClickUp ou descrição livre; pergunta o que for ambíguo antes de decidir.
argument-hint: "[ID/link ClickUp ou descrição — opcional: vazio usa as mudanças atuais]"
allowed-tools: Agent, AskUserQuestion, Read, Write, Edit, Grep, Glob, Bash, ToolSearch, Skill
---

# /analyze

Tarefa a analisar: **$ARGUMENTS**

Você é o orquestrador (loop principal) do papel **Planejador (PO + Tech Lead)**. Conduza assim:

1. **Identifique a entrada**:
   - Se `$ARGUMENTS` for um ID/custom ID do ClickUp (ex.: `DEV-1234`) ou uma URL
     (`https://app.clickup.com/t/<id>`), trate como referência de tarefa do ClickUp.
   - Se for texto, trate como descrição livre.
   - Se vier **vazio**: verifique se há mudanças no working tree (`git status -s`); se houver, pergunte
     (`AskUserQuestion`) se deve planejar/documentar a feature a partir das **mudanças atuais** ou pedir
     um ID/descrição. Sem mudanças, peça o ID/link ou a descrição.

> **Épico?** Se a tarefa do ClickUp tiver **subtarefas**, é um épico. Pergunte (`AskUserQuestion`) se
> deve **aprofundar todas as subtarefas agora** ou montar só o `epic.md` (visão + sequenciamento) +
> stubs por subtarefa. Instrua o `planejador-tarefa` conforme a escolha — ele gera
> `docs/features/<epic-slug>/epic.md` + um plano por subtarefa (ver a seção "Épicos" do agent). Os
> passos abaixo valem para o épico e para cada plano de subtarefa gerado.

2. **Acione o motor**: invoque o subagent **`planejador-tarefa`** (Agent tool, `subagent_type:
   "planejador-tarefa"`), repassando `$ARGUMENTS` (ou o contexto das mudanças) e instruindo a:
   - buscar o contexto no ClickUp quando for o caso;
   - se a tarefa tocar `apps/tablet`, trazer no blueprint o comando `make:*` de cada arquivo novo (regra
     `.claude/rules/tablet-generators.md`);
   - **seguir e ler todos os links acessíveis** citados na tarefa/comentários (wiki/doc do ClickUp via
     `clickup_*_document_pages`, URLs externas via `WebFetch`) e usá-los como base — a wiki/doc é fonte
     autoritativa de produto; links inacessíveis (Figma com senha) viram "referência não lida". Se você
     (orquestrador) já tiver lido prints/imagens enviados pelo usuário, **repasse o conteúdo descrito**
     (quais informações e em que posição) ao agente, pois ele não enxerga as imagens;
   - produzir Etapa 1 (produto) + Etapa 2 (blueprint) + a seção **"Critérios de aceite (produto)"**
     (checklist Markdown com `- [ ]` antes de cada critério, formato §7.1 — é a base que o `/test` vai
     complementar com código e achados) e salvar **o plano** em
     `docs/features/<slug>/analyze/plan.md` (este é o arquivo canônico do início do pipeline);
   - **criar/atualizar o `docs/features/<slug>/STATE.md`** (índice + gate do pipeline) marcando a etapa
     `analyze` como `done` — ver "Estado do pipeline" abaixo;
   - retornar o resumo, o caminho do arquivo e a seção **"Perguntas em aberto"**.

3. **Pergunte antes de decidir**: pegue as "Perguntas em aberto" e faça-as ao usuário com
   `AskUserQuestion` (decisões de produto/escopo/nomes de coluna mais relevantes; ofereça a recomendação
   default como primeira opção). Não invente respostas.

4. **Consolide**: aplique as respostas ao `analyze/plan.md`, ajustando o blueprint. Garanta que o
   `STATE.md` reflita `analyze = done`. Apresente um resumo executivo e o caminho do arquivo. Confirme o
   `<slug>` usado (os outros comandos localizam a feature pelo `STATE.md` mais recente em `docs/features/`).

5. **ClickUp é somente leitura**: **não** poste comentário, não atualize a tarefa, não anexe nada
   (`clickup_create_comment`, `clickup_update_task` e afins estão fora do fluxo). O resultado vive em
   `docs/features/<slug>/` — se o usuário quiser levar algo para o card, ele copia de lá.

6. **Próximo passo**: sugira rodar **`/develop`** para implementar o blueprint.

## Regras de escrita (`humanizer` + `caveman`)

Valem para este comando tanto quanto para os subagents. As duas skills estão no `allowed-tools`.

-   **`caveman` no que você diz na conversa.** Todo texto que chega ao usuário aqui — resumo, achados,
    perguntas do `AskUserQuestion`, próximo passo — sai direto: sem preâmbulo, sem "vou agora…", sem
    narração de tool call, sem tabela decorativa e sem emoji enfeitando. Substância técnica
    inteira, fluff zero, sempre em português.
-   **`humanizer` no que vira arquivo.** Antes de escrever ou editar qualquer prosa (o `analyze/plan.md`, o `epic.md` e o `STATE.md`), passe o
    texto pela skill `humanizer`. Vale inclusive para o que **você** acrescenta a um arquivo que o
    subagent já escreveu ao consolidar as respostas do usuário no plano.
-   **Repita a regra ao acionar o subagent.** Ele já a tem na própria definição, mas reforce no prompt:
    prosa salva passa pelo `humanizer`; o retorno para você sai em `caveman`.
-   **Nunca o contrário.** `caveman` não entra em arquivo salvo, comentário, código nem mensagem de
    commit — esses são lidos por humanos fora desta conversa.

## Estado do pipeline (`STATE.md`)

Toda feature tem um `docs/features/<slug>/STATE.md` — é o **índice + gate** que encadeia as etapas
(`analyze → develop → review → test → observe (opcional)`). Como o contexto é limpo entre etapas, **o
disco é a memória**: os comandos seguintes leem esse arquivo para saber o que já rodou e onde estão os
artefatos.

O `planejador-tarefa` cria/atualiza o `STATE.md` (ver a definição do agent para o schema). O layout de
uma feature é:

```
docs/features/<slug>/
  STATE.md            ← índice + gate
  analyze/plan.md     ← este passo
  develop/handoff.md  ← /develop
  review/review.md    ← /review
  test/               ← /test (criterios-aceite.md, report.md, e2e/)
  observacao.md       ← /observe (opcional)
```

Mantenha tudo em português e em Markdown estruturado. Não implemente código aqui — só análise/plano.
