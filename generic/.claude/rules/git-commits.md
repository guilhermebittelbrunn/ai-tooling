# Regra global — commits e branches

Aplica-se a todo o trabalho neste repositório (loop principal e subagents).

- **⛔ REGRA CENTRAL — nenhum commit em branch protegida**: `main`, `master`, `production`,
  `production-backup`. Sem exceção. Todo código produzido a partir dessas branches exige **branch nova**
  (criada a partir dela) para que o merge aconteça via **Pull Request**. Se o usuário pedir para commitar
  direto numa delas, recuse e explique.
- **Sempre verifique a branch atual antes de commitar**: `git rev-parse --abbrev-ref HEAD`. Se for
  protegida, pare e crie uma branch de feature primeiro.
- **Dono da branch = `revisor-codigo`**: ele é o único agent que **define o nome** (padrão abaixo) e
  **cria** a branch. `planejador-tarefa`, `desenvolvedor` e `analista-qa` não nomeiam nem criam branch;
  se estiverem em branch protegida, param e sinalizam.
- **Commit só com aprovação explícita do usuário.** Nunca commite ao final de uma tarefa/plano por
  iniciativa própria: o usuário revisa o diff primeiro. O `/review` apresenta o plano de commits e
  commita bloco a bloco, cada um confirmado.

## Padrões (canônicos aqui)

<!-- stack:begin commit-lint -->
Confira se o repositório tem linter de mensagem de commit (commitlint, husky, lefthook, hook
`commit-msg` em `.git/hooks` ou no CI). Se tiver, a configuração dele vence onde divergir deste padrão.
Sem linter, o formato é **convenção humana**, então respeitá-lo é responsabilidade de quem escreve a
mensagem.
<!-- stack:end commit-lint -->

- Branch: `<project>/<type>/<title>` (ex.: `api/feat/user-archive`).
- Commit: `type(project): descrição curta`.
- PR: `type(project): title`.
- `type` ∈ `feat` / `fix` / `style` / `chore` / `ci` / `refactor` / `perf` / `test` / `docs`.
- `project` = um dos escopos do bloco abaixo. Tooling de IA → `claude`. Backlog de funcionalidades
  (`specs/`) → `specs`. Vários escopos num commit único → omita o escopo (`feat: …`) ou concatene com
  hífen, mas prefira **separar em commits** (regra abaixo).

<!-- stack:begin commit-scopes -->
Os escopos de commit e a ordem dos commits saem da estrutura do repositório. Descubra-os no `CLAUDE.md`
(mapa do repositório), no manifesto do workspace (`package.json` com `workspaces`, `pnpm-workspace.yaml`,
`go.work`, `Cargo.toml` com `[workspace]`, solução .NET etc.) e nas pastas de primeiro nível:

- **Escopo (`project`)**: em monorepo, o nome de cada app ou pacote (a pasta, ou o nome do pacote sem o
  prefixo da organização); vários pacotes no mesmo commit → `packages`. Em repositório de um projeto só,
  use a camada ou o módulo de primeiro nível tocado (`api`, `web`, `db`, `cli`…) ou omita o escopo.
- **Ordem por dependência**: quem define o contrato vem antes de quem o consome. Em geral: tipos/contrato
  compartilhado → back-end/API → front-end → traduções. Siga a ordem que o `CLAUDE.md` declarar, se
  declarar.
- **Exemplo de pulverização**: no back-end, um commit para a rota nova (validação + persistência) e outro
  para a autorização; no front-end, um para a camada de dados e outro para a tela ou o formulário.
<!-- stack:end commit-scopes -->

- **Idioma — sempre em inglês:** nomes de branch e mensagens de commit/PR são escritos **em inglês**.
  Use o idioma de origem **apenas** para nome próprio ou termo sem equivalente direto (ex.: `Pix`,
  `Boleto`, `CNPJ`).

## Granularidade

- **Um commit por aplicação/pacote:** não misture escopos diferentes (do bloco `commit-scopes`) no mesmo
  commit. Ordene pela ordem de dependência do mesmo bloco.
- **Pulverize por funcionalidade:** dentro de cada app, quebre em **vários commits pequenos e coesos, um
  por unidade de mudança** (evite commits com +10 arquivos misturando assuntos; ver o exemplo do bloco
  `commit-scopes`). Testes acompanham o commit da funcionalidade que cobrem.
- **Artefatos do fluxo:** `docs/features/<slug>/` é versionado (histórico da feature) e entra como
  **último commit**, separado do código: `docs(features): <slug>`.
  - ⛔ **Varra o artefato por segredo antes de incluí-lo no plano.** `docs/features/` é versionado e fica
    no histórico do git. Já aconteceu de um `test/report.md` gravar uma senha de QA **no mesmo arquivo** em
    que afirmava "nenhuma senha foi gravada em arquivo".
    Senha, token, chave e e-mail real de pessoa não entram — nem em roteiro de teste, nem em bloco de log
    colado, nem em nome de arquivo. Credencial de dev reutilizável vive em
    `.claude/dev-credentials.local.md` (gitignored).
  - Screenshot é descartado pelo `.gitignore` (`docs/features/**/screenshots/`,
    `docs/features/**/test/e2e/`) — então o print **não** é evidência que sobrevive, e prova em imagem tem
    de virar texto no markdown da etapa. Print com e-mail, nome ou foto de pessoa real não se justifica.
- **Épicos (tarefas com subtarefas):** branch do épico `feat/<epic-slug>` (a partir de `main`); cada
  subtarefa é uma sub-branch `<project>/feat/<epic-slug>-<subtask>` que faz PR **para a branch do
  épico**; ao final, um PR do épico para `main`. Dentro de cada subtarefa vale o "um commit por app".

## Executar o plano de commits — confira o índice

`git add <arquivo> && git commit` **não restringe o commit a `<arquivo>`**: commita tudo que estiver no
índice. Se algo já foi preparado antes (um `git mv` de outra etapa, um `git add` anterior), vai junto em
silêncio e o commit cruza assuntos que o plano tinha separado.

Aconteceu: uma rodada do `/cycle` deixou no índice o `git mv` de uma spec arquivada, e o primeiro commit —
que devia ter só o contrato — levou o rename junto.

- **Antes do primeiro commit:** `git diff --cached --stat` tem de sair **vazio**. Se não sair, descubra o
  que está preparado e decida a qual commit do plano aquilo pertence. Não siga em frente.
- **Depois de cada commit:** `git show --stat --oneline HEAD` conferido contra a lista de arquivos do
  plano. Divergiu, corrija **antes** do próximo.
- Ainda não pushado → `git reset <base>` (mixed, preserva o working tree) e refaça. Depois do push, não
  reescreva histórico.

## Push

**Push só com o "sim" do usuário, e no fim do `/review`:** depois de **todos** os commits aprovados, o
orquestrador do `/review` **pergunta** se deve sincronizar (`git push -u origin <branch>`). Fora disso,
nunca faça `git push`. Nunca pushe para branch protegida, nunca use `--force`, nunca abra PR por conta
própria.

O hook `PreToolUse` `.claude/hooks/block-protected-branch-write.sh` bloqueia commit em branch protegida,
push para branch protegida e `--force` como rede de segurança — mas a verificação proativa continua
sendo responsabilidade de quem vai commitar.
