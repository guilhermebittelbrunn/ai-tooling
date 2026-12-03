---
description: Gera o bloco "Observações" da tarefa — só o que NÃO está no card: comportamentos delicados e informações a levar em conta no teste e/ou no deploy. Máximo 3 observações (~150 palavras), em linguagem de negócio, que QA/PO/CTO leem em 30 segundos. Não havendo nada relevante, não gera bloco (resultado comum e válido). Markdown pronto para colar no ClickUp. Etapa opcional, roda depois do /review; não exige /test. Não escreve no ClickUp.
argument-hint: "[opcional: slug/caminho da feature — padrão: mais recente]"
allowed-tools: Agent, AskUserQuestion, Read, Write, Bash, ToolSearch, Skill
---

# /observe

Foco (opcional): **$ARGUMENTS**

Você é o orquestrador do papel **Observador de Tarefa** — a etapa final e **opcional** do fluxo.

## Regras de escrita (`humanizer` + `caveman`)

Valem para este comando tanto quanto para os subagents. As duas skills estão no `allowed-tools`.

-   **`caveman` no que você diz na conversa.** Todo texto que chega ao usuário aqui — resumo, achados,
    perguntas do `AskUserQuestion`, próximo passo — sai direto: sem preâmbulo, sem "vou agora…", sem
    narração de tool call, sem tabela decorativa e sem emoji enfeitando (o `⚠️` do formato da observação é do padrão, esse fica). Substância técnica
    inteira, fluff zero, sempre em português.
-   **`humanizer` no que vira arquivo.** Antes de escrever ou editar qualquer prosa (o `observacao.md` — que vai para o card e é lido por QA, PO e CTO — e o `STATE.md`), passe o
    texto pela skill `humanizer`. Vale inclusive para o que **você** acrescenta a um arquivo que o
    subagent já escreveu.
-   **Repita a regra ao acionar o subagent.** Ele já a tem na própria definição, mas reforce no prompt:
    prosa salva passa pelo `humanizer`; o retorno para você sai em `caveman`.
-   **Nunca o contrário.** `caveman` não entra em arquivo salvo, comentário, código nem mensagem de
    commit — esses são lidos por humanos fora desta conversa.

## Passo 0 — Localizar a feature e checar o gate

1. Se `$ARGUMENTS` trouxer um **slug** ou **caminho** de `docs/features/<slug>`, use essa pasta. Senão,
   use a feature mais recente pelo `STATE.md`: `ls -t docs/features/*/STATE.md 2>/dev/null | head -1` →
   `dirname` (fallback legado: `ls -t docs/features/*/*.md 2>/dev/null | head -1` → `dirname`).
2. **Gate frouxo — exige só `review` concluído** (não exige `/test`). Leia o `STATE.md` (arquivo
   pequeno) e confirme `review = done` (sinal alternativo: existência de `review/review.md`). **Siga
   mesmo que `test` esteja `pending`/`blocked`.** Se nem o `review` tiver rodado, avise e sugira
   `/review` antes — mas não bloqueie se o usuário insistir.
3. Guarde o **caminho da pasta da feature** e o **`<slug>`** para repassar ao subagent — **não leia os
   artefatos aqui** (o subagent lê).

## Passo 1 — Acionar o motor

Invoque o subagent **`observador-tarefa`** (Agent tool, `subagent_type: "observador-tarefa"`), passando
o caminho da pasta da feature (e o slug). Peça para gerar a observação, salvar em
`docs/features/<slug>/observacao.md` e atualizar o `STATE.md` (linha `observe`).

**Reforce as restrições de formato** — é aqui que a observação costuma inchar:

-   **Não repetir o card é a regra número um.** O que já está na descrição, no escopo ou nos critérios
    do PO **não entra** — nem resumido, nem como contexto de abertura. O bloco existe para o que o card
    ainda não diz: comportamento delicado (efeito colateral, impacto em quem não é o alvo, dado
    histórico, dependência de flag/plano/config, concorrência, regressão vizinha) e informação a levar
    em conta **no teste e/ou no deploy**.
-   **Não havendo nada disso, não há bloco.** "Sem observações" é resultado legítimo e frequente —
    aceite-o. Não mande inventar ponto de atenção para preencher espaço, e não trate a ausência como
    falha do agent.
-   **Máximo 3 observações, teto de ~150 palavras**, uma por parágrafo curto. Sem subtítulos, sem
    tabelas, sem changelog de arquivos.
-   **Público: QA, PO e CTO**, lendo de passagem — o QA precisa saber onde olhar além do óbvio, o PO se
    há efeito em algo que ele não pediu, o CTO se há risco ou pendência. Linguagem 100% de negócio,
    zero termo técnico.
-   **Avisos precisos ou nenhum.** Todo ponto de atenção começa com `⚠️ **<Destinatário>:**` e nomeia
    **ação + responsável + lugar** ("⚠️ **Produção:** cadastrar o webhook X no painel do provedor antes
    de liberar"). "Validar em produção" e "atenção ao testar" não são avisos — mande cortar.
-   **Não pode se misturar ao card**: começa com `---` seguido do cabeçalho fixo
    `### <span style="color:#FFCC63">Observações</span>` (esse hex, essa palavra, sempre), é
    autossuficiente (nada de "conforme descrito acima") e não repete nem contradiz a descrição.
-   **Sem referência ao fluxo dos agents**: nada de `plan.md`, `handoff.md`, `criterios-aceite.md`,
    "critério 4", "fase 2", nome de branch/commit — esses artefatos não são versionados e quem lê o card
    não tem acesso. Se a informação importa, ela entra pelo **conteúdo**, não pela citação.

## Passo 2 — Validar com o usuário

Se o agent devolveu **"sem observações"**, não force um texto: informe o usuário em uma linha (com o
motivo) e siga para o passo 3 sem bloco para colar.

Havendo texto, mostre-o completo e **confira você mesmo, antes de perguntar**: alguma frase apenas
repete o que já está no card? cabe em 3 observações? tem termo técnico, lista ou referência a documento
do fluxo? algum aviso genérico? o cabeçalho é exatamente
`### <span style="color:#FFCC63">Observações</span>`? Se algo violar, mande o agent reescrever **antes**
de levar ao usuário — não peça aprovação de um texto fora do padrão.

Então pergunte (`AskUserQuestion`) se está bom ou se precisa ajustar tom/conteúdo — repita até aprovar.

## Passo 3 — Entregar (ClickUp é somente leitura)

**Não publique nada no ClickUp.** Nada de `clickup_update_task`, `clickup_create_comment` ou anexos — a
integração é usada apenas para **ler** contexto. Entregue assim:

1. Apresente o texto final aprovado, em bloco de markdown pronto para copiar.
2. Informe o caminho do arquivo (`docs/features/<slug>/observacao.md`) e diga onde ele deve entrar no
   card (ao final da descrição, depois do conteúdo existente) — a colagem é feita pelo usuário.

## Passo 4 — Liberar contexto

A observação já está salva em disco e o `STATE.md` marca `observe = done`.
Pode `/compact`/`/clear` — a tarefa está encerrada nesta sessão.
