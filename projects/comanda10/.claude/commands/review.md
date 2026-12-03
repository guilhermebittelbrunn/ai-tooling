---
description: Revisa o diff atual (invariantes DDD + padrões de frontend/SDK), aplica correções, garante que nada seja commitado em main/production (branch de feature + PR) e prepara o commit no padrão do husky — pedindo sua aprovação antes de commitar e, ao final, se deve dar push. Foco opcional; por padrão usa as mudanças atuais + o handoff/plano da feature mais recente.
argument-hint: '[opcional: slug/foco | --force — padrão: mudanças atuais + feature mais recente]'
allowed-tools: Agent, AskUserQuestion, Read, Write, Edit, Grep, Glob, Bash, Skill
---

# /review

Foco (opcional): **$ARGUMENTS**

Você é o orquestrador (loop principal) do papel **Revisor de Código**, com **gate de commit**.

## ⛔ REGRA CENTRAL — INVIOLÁVEL, VALE ACIMA DE QUALQUER OUTRA INSTRUÇÃO DESTE COMANDO

**Nenhum commit pode ser feito em `main` ou `production`** (e, pela mesma razão, em `master` e
`production-backup`). Sem exceção — nem hotfix, nem "só um ajuste", nem pedido explícito do usuário.

Todo código produzido enquanto se está numa dessas branches **exige uma branch nova**, criada a partir
dela, para que o merge aconteça via **Pull Request**. Na prática, **antes de qualquer `git add`**:

1. `git rev-parse --abbrev-ref HEAD`.
2. Se a branch for protegida, o `revisor-codigo` (dono da branch) já deve ter criado a branch de feature
   no padrão do README (`project*/type/title`, em inglês). Confirme que você **não está mais** numa
   branch protegida antes de stagear qualquer arquivo. Se, por qualquer motivo, ainda estiver, **PARE**:
   crie a branch com o nome que o revisor propôs e só então siga.
3. Se o usuário pedir para commitar direto em branch protegida, **recuse** e explique: o caminho é
   branch + PR. (O hook `PreToolUse` também bloqueia, mas ele é rede de segurança, não o controle.)

## Regras de escrita (`humanizer` + `caveman`)

Valem para este comando tanto quanto para os subagents. As duas skills estão no `allowed-tools`.

-   **`caveman` no que você diz na conversa.** Todo texto que chega ao usuário aqui — resumo, achados,
    perguntas do `AskUserQuestion`, próximo passo — sai direto: sem preâmbulo, sem "vou agora…", sem
    narração de tool call, sem tabela decorativa e sem emoji enfeitando. Substância técnica
    inteira, fluff zero, sempre em português.
-   **`humanizer` no que vira arquivo.** Antes de escrever ou editar qualquer prosa (o `review/review.md`, o `STATE.md` e as mensagens de commit), passe o
    texto pela skill `humanizer`. Vale inclusive para o que **você** acrescenta a um arquivo que o
    subagent já escreveu, como o bloco de commits realizados que você anexa ao `review/review.md` no fim.
-   **Repita a regra ao acionar o subagent.** Ele já a tem na própria definição, mas reforce no prompt:
    prosa salva passa pelo `humanizer`; o retorno para você sai em `caveman`.
-   **Nunca o contrário.** `caveman` não entra em arquivo salvo, comentário, código nem mensagem de
    commit — esses são lidos por humanos fora desta conversa.

## Passo 0 — Determinar o foco e checar o gate (argumento é opcional)

> **Não carregue o diff nem os artefatos na sua própria janela.** Quem lê o diff completo, o handoff e o
> plano é o subagent `revisor-codigo`, uma única vez. O orquestrador só **detecta** o escopo, **checa o
> gate** e **repassa caminhos**.

1. Mudanças atuais: rode **apenas** `git status -s` (nomes de arquivo) para confirmar que há mudanças e
   identificar apps/módulos afetados. **Não rode `git diff`/`git diff --staged` aqui** — o subagent faz isso.
2. Localizar a feature: se `$ARGUMENTS` trouxer um **slug/caminho** de `docs/features/<slug>`, use-o;
   senão, a feature mais recente por `ls -t docs/features/*/STATE.md 2>/dev/null | head -1` → `dirname`
   (fallback legado: `ls -t docs/features/*/*.md 2>/dev/null | head -1` → `dirname`). Guarde os
   **caminhos** do `develop/handoff.md` e do `analyze/plan.md` (ou `analise.md` legado) — **não leia o
   conteúdo aqui** (o subagent lê).
3. **Gate sequencial — exige `develop` concluído.** Leia o `STATE.md` e confirme `develop = done` (sinal
   alternativo: existência de `develop/handoff.md`). Se faltar, **PARE** e sugira rodar `/develop`.
    - **Bypass**: `$ARGUMENTS` com `--force`/`--skip-gate` prossegue e registra o bypass em "Notas" do
      `STATE.md`.
4. `$ARGUMENTS` pode ainda refinar o foco: um caminho de arquivo a priorizar ou uma descrição.
5. Se não houver mudanças no diff, avise e pare.

## Passo 1 — Acionar o motor

Invoque o subagent **`revisor-codigo`** (Agent tool, `subagent_type: "revisor-codigo"`), repassando: a
**lista de arquivos alterados** (`git status -s`), os **caminhos** do `develop/handoff.md` e do plano
(`analyze/plan.md`), o caminho da pasta da feature, e o foco de `$ARGUMENTS` (se houver). Instrua-o a
**ler ele mesmo o diff completo** (`git diff`/`git diff --staged`) e o **handoff** (e o plano só se
precisar de intenção mais profunda) — não cole esse conteúdo no prompt. Se o diff tocar `apps/tablet`, peça
também a conferência da estrutura contra os geradores (regra `.claude/rules/tablet-generators.md`). Peça
para: analisar o diff
(antes/depois + raio de impacto), validar contra o handoff/plano, **resolver a branch** (ele é o dono:
cria a branch de feature no padrão do README se a atual for protegida, ou reutiliza a branch da feature),
aplicar correções dos problemas claros,
**apontar** lacunas de teste do escopo (sem rodar/criar testes), rodar type-check/lint, escrever o
resultado em `review/review.md`, deixar o `STATE.md` com `review = in-progress` e devolver achados +
**decisões em aberto** + **plano de commits proposto** + arquivos sugeridos. (O `review = done` é você,
orquestrador, que marca no Passo 3, após os commits.)

## Passo 2 — Apresentar e perguntar

-   Apresente os achados e, **explicitamente, as correções aplicadas pelo revisor** — arquivo + o que
    mudou (before/after ou trecho do diff). O usuário deve **conseguir revisar o que foi alterado antes
    de qualquer commit**; correções **nunca** são commitadas automaticamente.
-   Se houver "decisões em aberto" (correções ambíguas que mudam comportamento), faça-as ao usuário com
    `AskUserQuestion` e aplique conforme a resposta.

## Passo 3 — Gate de commit (obrigatório)

**Antes de tudo, confirme a branch** (`git rev-parse --abbrev-ref HEAD`) — ver a **REGRA CENTRAL** no
topo. O `revisor-codigo` é o dono da branch e já deve tê-la resolvido (criada ou reutilizada); o nome
vem no retorno dele e no `review/review.md`. **Você não inventa nome de branch** — se precisar criar,
use o nome que ele propôs. Se ainda estiver numa branch protegida, **não stageie nada** até criar a
branch de feature.

**Confirme também que o NOME é válido**, não só que a branch não é protegida — commitar em cima de
branch com nome fora do padrão é o erro mais comum aqui. O revisor já valida e reporta; se o retorno dele
não disser nada sobre isso, cheque você:

```bash
BRANCH=$(git rev-parse --abbrev-ref HEAD)
echo "$BRANCH" | grep -Eq '^([a-z][a-zA-Z0-9]*(-[a-z][a-zA-Z0-9]*)*/)?(feat|fix|style|chore|ci|refactor|perf|test|docs)/[a-z0-9]+(-[a-z0-9]+)*$' \
  && echo "branch OK: $BRANCH" || echo "BRANCH INVALIDA: $BRANCH"
```

Deu inválida: **pare antes do `git add`** e resolva com o revisor (renomear com `git branch -m` se a
branch ainda for só local e sem commit de terceiro, ou criar a correta a partir dela). Confirme o novo
nome com o usuário via `AskUserQuestion` antes de seguir.

**Épico?** Se o plano (`analyze/plan.md`) ou o `STATE.md` indicar que a tarefa é **subtarefa de um
épico** (campo `epic:` do `STATE.md` ou linha "Épico" no cabeçalho do plano): a sub-branch deve sair **da branch do épico**
(`feat/<epic-title>`), não de `main` — o revisor cria a branch do épico (a partir de `main`) se faltar e
grava o nome no `branch:` do `STATE.md` do épico, para as próximas subtarefas reutilizarem. Nome da
sub-branch: `<project>/feat/<epic-title>-<subtask-title>` (fará PR para a branch do épico). Os nomes
descrevem o que a mudança faz, em inglês; **não derivam** do slug da pasta em `docs/features/`, do número
da fase nem do título do card. O plano não traz nome de branch — quem nomeia é o revisor.

Regras de commit (ver `.claude/rules/git-commits.md`):

-   **Em inglês** (mensagens e nomes); exceção só p/ nome próprio/termo BR (`Boleto`, `SPED`, `CNPJ`...).
-   **Um commit por aplicação:** se o diff toca mais de um app/pacote, **agrupe os arquivos por app** e
    proponha **N commits** (ex.: `gestao`, `sdk`, `api`) — não misture apps num único commit.

**Plano de commits (apresente ANTES de qualquer ação):** liste **todos os commits que pretende fazer**,
em ordem lógica (tipos/SDK → API → frontend), e **para cada um**: a **mensagem final**
(`type(project): short description`) e os **arquivos exatos** que entram. Aplique **um commit por
aplicação** e **pulverize por funcionalidade** dentro de cada app (commits pequenos e coesos, um por
funcionalidade — evite um commit gigante com +10 arquivos; ver `.claude/rules/git-commits.md`). Use
`AskUserQuestion` para o usuário aprovar o plano (agrupamento, arquivos e mensagens).

**Commit bloco a bloco, com preview (só após aprovação):** para **cada commit**, na ordem:

1. `git add <arquivos-daquele-bloco>` — **stagea apenas os arquivos do bloco** e mostre a mensagem
   proposta, para o usuário **visualizar no git (staged changes) o que entra naquele commit antes de
   confirmar**. (Se quiser, mostre `git diff --staged --stat` do bloco.)
2. Confirme aquele bloco com o usuário; **só então** `git commit -m "type(project): ..."`.
3. Siga para o próximo bloco. Se o usuário recusar/ajustar um bloco, **pare** e reorganize antes de
   prosseguir.

Garanta que o staging contenha **somente** os arquivos do bloco corrente (não arraste mudanças não
relacionadas/tooling). Se o usuário recusar, não commite.

**Sincronizar com o remoto (após TODOS os commits):** feito o último commit aprovado, **pergunte**
(`AskUserQuestion`) se deve subir os commits para a nuvem. Só com o "sim":

```bash
git push -u origin <branch>      # primeira vez na branch
git push                         # se o upstream já existir
```

Regras do push: **nunca** para branch protegida (`main`/`master`/`production`/`production-backup`),
**nunca** com `--force`, e **nunca** abra PR por conta própria. Se o usuário recusar, os commits ficam
locais — registre isso no `review/review.md`.

**Finalizar o estado (após os commits aprovados):** marque no `STATE.md` a linha `review` → `done`
(`quando` = `date '+%Y-%m-%d %H:%M'`, `artefato: review/review.md`, `branch` do frontmatter) e anexe ao
`review/review.md` os commits realizados (mensagem + hash curto) e se foram **enviados ao remoto** ou
ficaram locais. Se o usuário não commitou nada, deixe `review = in-progress`.

## Passo 4 — Liberar contexto

Os commits já estão no histórico do git e o `review/review.md` + `STATE.md` registram a revisão. Pode
`/compact` (ou `/clear`) antes do `/test` — o `analista-qa` lê o diff, o handoff e o review do disco/git,
não da conversa. Em tarefas simples você pode **pular o `/test`** e seguir direto para `/observe`
(opcional) — o `/observe` só exige que o `review` tenha rodado, não o `/test`.

Mantenha tudo em português.
