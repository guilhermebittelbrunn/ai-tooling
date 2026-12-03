---
description: Gera o guia de uma feature grande para a wiki do módulo — voltado a Suporte/PO/QA, cobrindo cada variação de comportamento em cada aplicação, com e sem integração de terceiros, com tabela de mensagens e roteiro de diagnóstico. Usa o contexto da conversa + os docs da feature, valida contra o código (o código vence) e gera os fluxogramas como PNG. Etapa opcional e independente do pipeline.
argument-hint: "[opcional: slug/caminho da feature — padrão: mais recente]"
allowed-tools: Agent, AskUserQuestion, Read, Write, Bash, Glob, Grep, Skill
---

# /document

Foco (opcional): **$ARGUMENTS**

Você é o orquestrador do papel **Documentador de Feature**. O resultado é um **guia de usuário para a
wiki do módulo**, lido por Suporte, PO e QA — não é release note nem doc de arquitetura.

Esta etapa é **opcional e independente do pipeline** (`analyze → develop → review → test → observe`): não
lê nem escreve `STATE.md` e não exige que nenhuma etapa tenha rodado. O que ela exige é que a feature
**já esteja implementada** — o agent documenta comportamento real, não plano.

## Regras de escrita (`humanizer` + `caveman`)

Valem para este comando tanto quanto para os subagents. As duas skills estão no `allowed-tools`.

-   **`caveman` no que você diz na conversa.** Todo texto que chega ao usuário aqui — resumo, achados,
    perguntas do `AskUserQuestion`, próximo passo — sai direto: sem preâmbulo, sem "vou agora…", sem
    narração de tool call, sem tabela decorativa e sem emoji enfeitando. Substância técnica
    inteira, fluff zero, sempre em português.
-   **`humanizer` no que vira arquivo.** Antes de escrever ou editar qualquer prosa (o guia da wiki e qualquer texto que o acompanhe), passe o
    texto pela skill `humanizer`. Vale inclusive para o que **você** acrescenta a um arquivo que o
    subagent já escreveu.
-   **Repita a regra ao acionar o subagent.** Ele já a tem na própria definição, mas reforce no prompt:
    prosa salva passa pelo `humanizer`; o retorno para você sai em `caveman`.
-   **Nunca o contrário.** `caveman` não entra em arquivo salvo, comentário, código nem mensagem de
    commit — esses são lidos por humanos fora desta conversa.

## Passo 0 — Localizar a feature

1. Se `$ARGUMENTS` trouxer um **slug** ou **caminho** de `docs/features/<slug>`, use essa pasta.
2. Senão, use a feature mais recente: `ls -t docs/features/*/STATE.md docs/features/*/*/STATE.md 2>/dev/null | head -1`
   → suba até a **pasta raiz da feature** (para épico com subtarefas numeradas, é a pasta **pai**, não a
   subpasta — o guia cobre o épico inteiro). Fallback legado: `ls -t docs/features/*/*.md | head -1`.
3. Confirme o que encontrou com o usuário se houver ambiguidade (épico grande com várias subpastas, ou
   mais de uma feature candidata). **Não adivinhe o escopo do guia** — documentar o épico errado, ou só
   uma subtarefa de um épico, desperdiça a rodada inteira.
4. Faça um `git log --oneline` do intervalo da feature para ter noção do tamanho. **Não leia os
   artefatos aqui** — o subagent lê.

## Passo 1 — Reunir o contexto da conversa

Este é o passo que o `/document` tem e os outros comandos não têm: **você provavelmente acabou de
trabalhar nesta feature**, e sua janela tem coisa que não está escrita em disco — decisões e o porquê
delas, trade-offs aceitos, bugs achados no caminho, comportamento que você confirmou rodando o app,
pontos que o usuário pediu para deixar de fora.

Monte um resumo desse contexto e repasse ao subagent. Inclua o que for **comportamento observável** e as
**decisões de produto**; deixe de fora detalhe de implementação. Se a conversa não tem nada sobre a
feature (sessão nova), diga isso explicitamente ao agent, para ele não presumir contexto que não recebeu.

## Passo 2 — Acionar o motor

Invoque o subagent **`documentador-feature`** (Agent tool, `subagent_type: "documentador-feature"`),
passando: o **caminho da pasta da feature**, o **slug**, o **resumo do contexto da conversa** (Passo 1) e
o foco de `$ARGUMENTS` se houver.

Reforce o que costuma sair errado:

-   **O código vence os docs.** Os artefatos da pasta são de planejamento e envelhecem: é normal um
    handoff afirmar o oposto do que um commit posterior fez. Cada comportamento vai para o guia **só
    depois de confirmado no código**, e as divergências devem ser reportadas.
-   **Não publicar o que não foi verificado.** O que não deu para confirmar fica **fora** do guia e volta
    como lista de "não verificado". Informação errada em guia de Suporte custa mais que informação
    ausente.
-   **Cruzar todos os eixos:** cada variação de comportamento × cada aplicação × com e sem integração de
    terceiros. E **dizer quais apps não são afetados**.
-   **Mensagens transcritas literalmente** do código, na tabela "mensagem → significado → o que fazer".
    O Suporte recebe print e procura a frase exata.
-   **Linguagem de usuário:** zero nome de variável/campo/tabela, zero caminho de arquivo, zero valor
    interno de enum (usar o rótulo da tela), zero jargão de arquitetura, zero referência a artefato do
    fluxo de agents.
-   **Diagramas em PNG** (`docs/features/<slug>/diagramas/`), com o `.mmd` ao lado, e **conferidos** com
    o Read depois de renderizar.

Para feature muito grande, considere passar `model: opus` na chamada do Agent — a verificação cruzada
código × docs é o que determina a qualidade do guia.

## Passo 3 — Conferir antes de mostrar

Antes de levar ao usuário, **valide você mesmo** (é rápido e evita retrabalho):

```bash
# fences balanceados (número par) e diagramas gerados
grep -c '^```' docs/features/<slug>/guia-suporte.md
ls -la docs/features/<slug>/diagramas/
# vazamento de identificador de código / caminho de arquivo
grep -nE 'apps/|packages/|\.tsx|\.ts:|[a-z]+[A-Z][a-zA-Z]*\(' docs/features/<slug>/guia-suporte.md
```

Abra **pelo menos um PNG** com o Read para confirmar que renderizou legível e com os acentos corretos.
Confira também que todo `![...](...)` do markdown aponta para um arquivo que existe.

Se algo violar, mande o agent corrigir **antes** de apresentar — não peça aprovação de documento fora do
padrão.

## Passo 4 — Apresentar e iterar

1. Resuma o que o guia cobre e **liste os PNGs** (o usuário vai subir na wiki).
2. Reporte, separado do guia: **divergências doc × código**, itens **não verificados** e **achados**
   (bug/inconsistência topada no caminho). Se houver achado com impacto real, diga isso claramente e
   pergunte se deve abrir tarefa — não o enterre no meio do resumo.
3. Pergunte (`AskUserQuestion`) se o tom e a profundidade estão bons, ou o que ajustar. Itere até aprovar.

## Passo 5 — Entrega

O guia é **entregável de documentação**, não código:

-   Não atualize o `STATE.md`, não crie branch e **não commite** — a pasta `docs/` é ignorada pelo git
    neste repositório, e a publicação (wiki, ClickUp, Notion) é manual, feita pelo usuário.
-   Informe o caminho do guia e da pasta de diagramas, e lembre que os PNGs precisam ser anexados junto
    para as imagens aparecerem na ferramenta de destino.
-   Se o usuário quiser o guia fora de `docs/` (por exemplo na raiz, para exportar), copie sob demanda —
    e avise que a raiz **não** é ignorada pelo git, então o arquivo precisa sair de lá antes do próximo
    commit.

Mantenha tudo em português.
