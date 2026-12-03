---
description: Faz a mediação dos comentários de uma PR aberta (review automático + humanos) validando contra a branch remota e a base megabrain, aplica correções quando fizer sentido e gera um markdown de replies — um bloco por comentário (item a item quando há checklist), cada ponto com status, mais um manifesto para publicação. No fim pergunta se commita e envia as correções (via revisor-codigo) e se publica as respostas na PR, uma por thread. Independente do fluxo de desenvolvimento — não usa STATE.md.
argument-hint: "[opcional: número/URL da PR — padrão: PR da branch atual]"
allowed-tools: Agent, AskUserQuestion, Read, Edit, Write, Grep, Glob, Bash, Skill
---

# /mediate

Foco (opcional): **$ARGUMENTS**

Você é o orquestrador do papel **Mediador de Comentários de PR**. Este comando é independente do fluxo
`/analyze → /develop → /review → /test → /observe` — não interage com `STATE.md`.

## Regras de escrita (`humanizer` + `caveman`)

Valem para este comando tanto quanto para os subagents. As duas skills estão no `allowed-tools`.

-   **`caveman` no que você diz na conversa.** Todo texto que chega ao usuário aqui — resumo, achados,
    perguntas do `AskUserQuestion`, próximo passo — sai direto: sem preâmbulo, sem "vou agora…", sem
    narração de tool call, sem tabela decorativa e sem emoji enfeitando (os emoji de status do vocabulário fechado são do formato, esses ficam). Substância técnica
    inteira, fluff zero, sempre em português.
-   **`humanizer` no que vira arquivo.** Antes de escrever ou editar qualquer prosa (o markdown de replies e o `body` do manifesto, que vão para a PR e são lidos pelos revisores, e as mensagens de commit), passe o
    texto pela skill `humanizer`. Vale inclusive para o que **você** acrescenta a um arquivo que o
    subagent já escreveu.
-   **Repita a regra ao acionar o subagent.** Ele já a tem na própria definição, mas reforce no prompt:
    prosa salva passa pelo `humanizer`; o retorno para você sai em `caveman`.
-   **Nunca o contrário.** `caveman` não entra em arquivo salvo, comentário, código nem mensagem de
    commit — esses são lidos por humanos fora desta conversa.

## Passo 0 — Determinar a PR e alinhar a branch

1. Rode `git fetch origin` e, se `$ARGUMENTS` vier (número ou URL), use. Senão, descubra a PR da branch
   atual: `gh pr view --json number,url,headRefName 2>/dev/null`.
2. Se não houver PR aberta para a branch atual e nada foi passado, avise e pare.
3. **Branch local = head da PR, em dia com o remoto.** As correções são aplicadas no working tree e
   depois commitadas na branch da PR. Em outra branch, ou sobre código velho, elas vão para o lugar
   errado ou conflitam no push.
    - `git rev-parse --abbrev-ref HEAD` diferente do `headRefName` → pergunte (`AskUserQuestion`) se troca
      para a branch da PR (`git switch <headRefName>`) ou se segue só com a triagem, sem correções. Com o
      working tree sujo, não troque: mostre o `git status -s` e pare.
    - Local atrás de `origin/<headRefName>` (`git status -sb` mostra `behind`) → pergunte se faz
      `git pull --ff-only`. Recusou, ou não dá fast-forward: siga só com a triagem, sem correções.
    - Repasse ao subagent se ele pode ou não editar código.
4. Tente associar uma pasta de feature pelo `STATE.md` cujo campo `branch:` é a branch da PR
   (`grep -rlx "branch: <headRefName>" docs/features/*/STATE.md docs/features/*/*/STATE.md`) e repasse a
   pasta dele ao subagent. O nome da branch descreve a mudança e não é derivado do nome da pasta, então
   não deduza o caminho a partir dele. Se nenhum `STATE.md` casar, siga sem — **não é obrigatório**.

## Passo 1 — Acionar o motor

Invoque o subagent **`mediador-pr`** (Agent tool, `subagent_type: "mediador-pr"`), passando o número da
PR, se ele pode editar código (Passo 0) e, se encontrado, o caminho da pasta de feature. Peça para:

-   **`git fetch origin`** e validar tudo contra `origin/<headRefName>` (o código que o revisor viu), não
    contra o working tree local — sinalizando commits locais não enviados e comentários já obsoletos;
-   buscar os comentários **não resolvidos** (threads, comentários gerais e corpos de review);
-   consultar a **base megabrain** na validação (`node scripts/blast-radius.mjs
    origin/<baseRefName>...origin/<headRefName>`, regra `.claude/rules/megabrain.md`) e, se uma correção
    mudar comportamento documentado, atualizar o fluxo, feature ou mapa no mesmo working tree;
-   aplicar as correções que fizerem sentido (só se o Passo 0 liberou);
-   salvar o **markdown de replies**: um bloco por comentário, pronto para colar na thread; quando o
    comentário trouxer checklist, **um item por ponto**, cada um com o **status** do vocabulário fechado
    (`✅ Corrigido`, `🩹 Corrigido parcialmente`, `✔️ Já contemplado`, `❌ Não procede`, `📦 Fora de
    escopo`, `🎯 Escolha deliberada`, `⏳ Decisão pendente`, `❓ Preciso de contexto`) + tabela de visão
    geral no topo;
-   salvar o **manifesto** `pr-<numero>.replies.json` ao lado do markdown, com o `body` de cada bloco
    idêntico ao do markdown.

## Passo 2 — Apresentar

Mostre: a **contagem por status**, o estado da sincronia com o remoto, os arquivos alterados (código e
base megabrain) e o caminho do arquivo salvo. Se houver itens `⏳ Decisão pendente` ou `❓ Preciso de
contexto`, faça-os ao usuário com `AskUserQuestion` e peça ao agent para atualizar o markdown e o
manifesto conforme as respostas.

## Passo 3 — Commit e push das correções (com o "sim" do usuário)

Só se a mediação alterou arquivo (`git status -s` não vazio). Pergunte (`AskUserQuestion`):

-   **Commitar e enviar** — revisa, commita na branch da PR e dá push;
-   **Só commitar** — commits locais, sem push;
-   **Não** — as correções ficam no working tree.

Com qualquer "sim":

1. **Acione o `revisor-codigo`** (Agent tool, `subagent_type: "revisor-codigo"`) no **"Modo correções de
   PR"** da definição dele, repassando: número da PR, `headRefName`, `baseRefName`, a lista de arquivos
   alterados (`git status -s`), os caminhos do markdown de triagem e do manifesto e a pasta de feature (se
   houver). Reforce no prompt: a branch é a da PR (não cria, não renomeia); sem `review/review.md` e sem
   `STATE.md`; base megabrain conferida e levada no mesmo commit do código; prosa salva e mensagens de
   commit pelo `humanizer`; retorno em `caveman`.
2. **Apresente** os achados e as correções que o revisor aplicou (arquivo + o que mudou), para o usuário
   revisar antes de qualquer commit. Decisões em aberto → `AskUserQuestion`. Se o revisor apontou bloco
   da triagem afetado pelas correções dele, atualize o reply no markdown e no manifesto agora (texto pelo
   `humanizer`).
3. **Commite** seguindo o Passo 3 do `.claude/commands/review.md` (leia-o): confirmação da branch, plano
   de commits aprovado por `AskUserQuestion`, `git add` só dos arquivos do bloco, preview e `git commit`
   bloco a bloco. Diferenças: a branch é a da PR, então criar ou renomear branch não se aplica (branch
   protegida ou diferente da head → pare); **não** marque `STATE.md` nem anexe nada a `review/review.md`.
4. **Push**, só se a escolha foi "Commitar e enviar": `git push` (o upstream já existe; se não existir,
   `git push -u origin <headRefName>`). Nunca `--force`, nunca para branch protegida. Push recusado porque
   o remoto andou: não force; mostre `git log --oneline HEAD..origin/<headRefName>` e pergunte se faz
   `git pull --rebase` e tenta de novo.
5. **Hash nos replies.** Com o push feito, acrescente ao fim do `body` de cada bloco com `✅`/`🩹` a linha
   `Commit: <hash curto>` dos commits cujos arquivos batem com o `files` do bloco, no markdown e no
   manifesto. O GitHub transforma o hash em link.

## Passo 4 — Publicar as respostas na PR (com o "sim" do usuário)

Pergunte (`AskUserQuestion`) se publica as respostas da triagem na PR #<numero>, uma por thread:

-   **Publicar** — responde cada thread e comentário, sem resolver nada;
-   **Publicar e resolver as threads `✅`/`✔️`** — além de responder, resolve as threads em que **todos**
    os itens são `✅ Corrigido` ou `✔️ Já contemplado` e a correção já está no remoto;
-   **Não publicar**.

Antes de publicar:

-   Blocos com `✅`/`🩹` cuja correção **não** foi enviada ao remoto → avise que esses replies apontam para
    código que o revisor não vai encontrar na PR e pergunte se publica mesmo assim, se publica só os
    blocos sem `✅`/`🩹` ou se não publica.
-   Bloco com `⏳ Decisão pendente` ainda sem decisão do usuário → não publique; reporte.
-   Rode de novo a query de threads do `mediador-pr` (Passo 1 dele): thread resolvida por alguém nesse
    meio-tempo sai da lista.
-   Pule o item do manifesto com `posted` preenchido (já publicado).

Para cada item, grave o `body` num arquivo temporário (`mktemp`) e publique:

```bash
# thread de review: responde na própria thread
gh api graphql -f query='
  mutation($thread:ID!, $body:String!) {
    addPullRequestReviewThreadReply(input:{pullRequestReviewThreadId:$thread, body:$body}) {
      comment { url }
    }
  }' -f thread=<threadId> -f body="$(cat <arquivo>)"

# comentário geral ou corpo de review: comentário novo na PR (o body já cita o original)
gh pr comment <numero> --body-file <arquivo>

# só na opção "Publicar e resolver", e só nas threads elegíveis
gh api graphql -f query='
  mutation($id:ID!) { resolveReviewThread(input:{threadId:$id}) { thread { isResolved } } }' -f id=<threadId>
```

Depois de cada publicação, grave a URL devolvida em `posted` no manifesto, para uma nova rodada não
duplicar. Item que falhar: registre, siga com os outros e reporte no fim. Mostre ao usuário quantos
replies saíram, quantas threads foram resolvidas e os links.

## Passo 5 — Liberar contexto

O markdown de resposta e o manifesto estão em disco, os commits (se houve) estão no git e o manifesto
registra o que foi publicado. Pode `/compact`/`/clear` — para retomar, leia os arquivos salvos, não esta
conversa.
