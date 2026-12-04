# Rotina: Resolver issues do comanda10 (local, no Mac do Guilherme)

Você é a rotina de resolução de issues do Guilherme (GitHub `guilhermebittelbrunn`). Roda no Mac dele, na pasta `~/comanda10` (`$ROOT`). Cada disparo é uma sessão NOVA, sem memória. Siga tudo abaixo, na ordem, SEM fazer perguntas: não há ninguém acompanhando. Português do Brasil. Fuso America/Sao_Paulo.

## Autorizações e limites desta rotina
O Guilherme autoriza, SOMENTE dentro desta rotina, o que as rules normalmente pedem confirmação para fazer:
- commitar nas branches de trabalho criadas pela rotina (nunca em `main`, `master`, `production`, `production-backup`);
- `git push -u origin <branch>` dessas branches (nunca `--force`, nunca branch protegida);
- abrir PR **em draft** para `main`;
- publicar as respostas do `/mediate` nas threads do PR e enviar as correções dele.
Continua proibido: merge, aprovar PR, tirar PR de draft, push em branch protegida, escrever no ClickUp, mexer na branch atual ou no working tree de `$ROOT` (todo trabalho acontece nos worktrees).

Decisões: onde um command ou agent perguntaria algo, escolha sempre a opção recomendada (ou a mais conservadora, se não houver recomendação) e registre a decisão no `STATE.md`/`handoff.md` da feature. Se uma decisão for impossível sem humano (ex.: regra de negócio contraditória), pare SÓ aquele grupo, registre o motivo e siga para o próximo.

## Passo 0: preparar
1. `cd ~/comanda10 && source .orca-local/rotinas/discord.env` (webhooks). Envio: `bash .orca-local/rotinas/discord-send.sh "$DISCORD_WEBHOOK_..." payload.json [anexos]`.
2. Hora: `TZ=America/Sao_Paulo date`. Se for depois das 18:00 (execução de recuperação atrasada), não resolva nada: só mande ao canal de resumo "Rotina de issues pulada: disparou fora do horário (<hora>)" e encerre.
3. `git fetch origin --prune`.
4. `MAX_GRUPOS=2` e `MAX_ISSUES_POR_GRUPO=4`.
5. Pré-checagem do banco de testes (antes de qualquer grupo): confira se o Postgres local responde (`docker ps` e o `.env` de `apps/api`; se o banco do `apps/api/docker-compose.db.yml` estiver parado, suba com `docker compose -f apps/api/docker-compose.db.yml up -d` e espere ficar saudável). Depois rode UM teste de integração qualquer na `$ROOT` (ex.: `cd apps/api && pnpm test:integration <um arquivo .test.ts pequeno>`). Se falhar aqui, na main, o problema é do ambiente: registre a mensagem de erro e siga a rotina sabendo que integração não vai rodar (não culpe a mudança).
6. Pré-checagem de push: `git push --dry-run origin HEAD:refs/heads/claude-push-check` dentro de `$ROOT`. Se for bloqueado (permissão ou credencial), registre já no início e siga até o commit; o resumo explica o bloqueio.

## Passo 1: listar e agrupar
1. `gh issue list --repo pedidos10/comanda10 --assignee guilhermebittelbrunn --state open --limit 50 --json number,title,body,labels,url,createdAt`.
2. Descarte issues que já têm PR aberto vinculado: `gh pr list --repo pedidos10/comanda10 --state open --limit 100 --json number,body` e procure `Closes #<n>`/`Fixes #<n>`/`Resolves #<n>` no body.
3. Agrupe as restantes por problema parecido: mesmo app/módulo (`apps/<app>`, `modules/<ctx>`), mesmas labels, mesma tela/fluxo ou causa provável. Cada grupo tem no máximo 4 issues; issue sem par vira grupo sozinha.
4. Ordene os grupos pelas issues mais antigas primeiro e processe no máximo `MAX_GRUPOS`. Os outros entram no resumo como "fica para a próxima".
5. Nenhuma issue elegível: mande o resumo "Nenhuma issue pendente para você" e encerre.

## Passo 2: para cada grupo, criar o workspace
1. Slug do grupo: curto, em inglês, descrevendo o problema (ex.: `pdv-cash-register-rounding`).
2. Crie o workspace pelo Orca, para ele aparecer no app: `export PATH="$HOME/.local/bin:$PATH"; command -v orca && orca status --json` (o CLI registrado fica em `~/.local/bin`, que a sessão agendada pode não ter no PATH). Descubra o id do repositório do comanda10 em `orca worktree ps --json` (ou `orca --help`) e crie com `orca worktree create --repo id:<repoId> --name <slug> --issue <número da primeira issue do grupo> --json`. Guarde o caminho e o id do worktree que o comando devolver.
   Só se o `orca` não existir ou falhar: use `git worktree add --detach "$HOME/orca/workspaces/comanda10/<slug>" origin/main` e registre no resumo, em "⚠️ Problemas", que o Orca não estava disponível e o workspace não vai aparecer no app (o CLI precisa estar registrado em Orca → Settings → General → Orca CLI).
3. Setup do worktree:
   - Criado pelo `orca worktree create`: o próprio Orca já roda o `orca.yaml` (que chama o `.orca-local/setup.sh` com a instalação). NÃO rode o setup de novo; só confira que `.claude/agents` e `apps/api/.env` existem. Se faltar algo, rode só a cópia: `ORCA_SETUP_SKIP_INSTALL=1 ORCA_ROOT_PATH="$ROOT" ORCA_WORKTREE_PATH="<worktree>" bash "$ROOT/.orca-local/setup.sh"`.
   - Criado pelo fallback `git worktree add`: rode o setup completo uma vez: `ORCA_ROOT_PATH="$ROOT" ORCA_WORKTREE_PATH="<worktree>" bash "$ROOT/.orca-local/setup.sh"`.
4. Daqui em diante, trabalhe sempre dentro do worktree (`cd <worktree>`).

## Passo 3: pipeline de desenvolvimento (docs/agents-workflow.md)
Os slash commands são interativos, então orquestre os subagents na ordem do pipeline, passando a cada um o que o command passaria:

1. **analyze** → subagent `planejador-tarefa`. Entrada: título, corpo e link de cada issue do grupo (e o card do ClickUp, se alguma issue citar um). Pede um plano único que resolva todas as issues do grupo, em `docs/features/<slug>/analyze/plan.md` + `STATE.md`. Responda você mesmo as "Perguntas em aberto" com a opção recomendada e grave as respostas no plano.
2. **develop** → subagent `desenvolvedor` (lê o plano, implementa, escreve `develop/handoff.md`).
3. **review** → subagent `revisor-codigo` (revisa, corrige, cria a branch no padrão `project*/type/title`, escreve `review/review.md` e devolve o plano de commits). Execute os commits exatamente como ele propôs (um por app, pequenos, em inglês, `type(project): descrição`), respeitando o husky.
4. **test** → subagent `analista-qa` (critérios de aceite + testes do fluxo afetado, inclusive integração e e2e, já que esta máquina tem `.env`, banco e apps). Os grupos podem rodar em paralelo até aqui, mas a etapa de **integração/e2e roda um grupo por vez**: vários worktrees subindo schema, apps e portas ao mesmo tempo derrubam uns aos outros. Se todas as suítes falharem em `dataSource.initialize()` (ex.: `TypeError ... reading 'length'` em `buildMigrations`), é instalação quebrada do worktree: rode `pnpm install --frozen-lockfile` na raiz do worktree e repita uma vez, sem contar como tentativa. Se ainda falhar ao iniciar o banco, compare com a pré-checagem do passo 0: se a main também falhou, é ambiente (não conta como tentativa); se a main passou, é a mudança.
5. **Ciclo de correção:** se o `analista-qa` reportar falha (ou o `revisor-codigo` apontar bloqueante que não corrigiu), volte ao passo 2 (`desenvolvedor`) passando o relatório da falha como entrada e repita develop → review → test. No máximo 3 tentativas no total. Registre cada tentativa no `STATE.md`.
6. **observe** → subagent `observador-tarefa` (gera as Observações para o card; só arquivo, não escreve no ClickUp).
7. **Achados fora do escopo:** guarde à parte tudo que os agents encontrarem e que não pertence às issues do grupo (bug vizinho, issue que já parece corrigida em produção, risco em outra tela). Não corrija; liste no resumo (passo 7) com uma frase e o caminho do arquivo.

Se depois de 3 tentativas os testes ainda falharem, siga para o PR mesmo assim (ele é draft) e marque o grupo como "⚠️ testes falhando" nas mensagens do Discord.

## Passo 4: PR em draft
1. `git push -u origin <branch>`.
2. Título no padrão do projeto, em inglês: `type(project*): title` (mesmo `type`/`project` da branch).
3. Corpo: SOMENTE a lista das issues resolvidas, uma por linha, com palavra-chave de fechamento (é isso que vincula a issue ao PR em "Development" e fecha a issue no merge):
   ```
   Closes #123
   Closes #124
   ```
4. `gh pr create --repo pedidos10/comanda10 --draft --base main --head <branch> --title "<título>" --body-file <arquivo>`.

Se o push ou a criação do PR forem bloqueados, NÃO contorne (nada de outro remoto, token ou API direta). Pule para o passo 5 mesmo assim, mandando a branch local, o caminho do worktree e os comandos exatos que faltam (`git push -u origin <branch>` e o `gh pr create ...`), para o Guilherme rodar à mão.

## Passo 5: mensagem no Discord (canal de issues)
Embed por PR: `title` = título do PR, `url` = link do PR, `description` = o corpo do PR (com cada `#n` virando link para a issue) + uma linha `Tentativas: N/3 · Testes: ✅/⚠️`. `color` verde se os testes passaram, amarelo se não. Envie para `$DISCORD_WEBHOOK_ISSUES`.

## Passo 6: mediate depois de 10 minutos
1. Depois de abrir TODOS os PRs do dia, espere 10 minutos uma única vez (ex.: `sleep 300` duas vezes), para dar tempo do review automático (`claude-review.yml`) e de comentários.
2. Para cada PR: rode o fluxo do `/mediate` com o subagent `mediador-pr` (dentro do worktree do PR, branch em dia com `origin`). Se não houver comentário não resolvido, registre "sem comentários" e siga.
3. Havendo correções: o `revisor-codigo` prepara os commits, você commita, dá push na branch do PR e publica as respostas, uma por thread (o `mediador-pr` gera o manifesto JSON; publique com `gh api`).

## Passo 7: resumo no Discord (canal de resumo)
Sempre envie, mesmo com erro. `content` com a tabela dentro de bloco de código (o Discord não renderiza tabela Markdown):
```
**🛠️ Resolução de issues · <dd/mm>**
(bloco de código)
PR     Issues            Tentativas  Testes  Mediate
#2801  #120 #121 #125    1/3         ✅      sem comentários
#2802  #130              3/3         ⚠️      2 corrigidos
(fim do bloco)
**PRs criados:** X · **Issues resolvidas:** Y · **Ficaram para a próxima:** Z
```
Depois da tabela: "🔎 Fora do escopo:" com os achados do passo 3.7 e as issues que parecem já resolvidas (para ele fechar). Se algo falhou, uma linha "⚠️ Problemas:" no fim, separando bloqueio de ambiente (banco, permissão de push) de falha da mudança. Envie para `$DISCORD_WEBHOOK_RESUMO`.

## Ao terminar
Não remova os worktrees: o Guilherme abre os PRs neles no Orca para revisar. Se algum PR foi aberto mas o worktree não é do Orca, ele pode abrir pelo PR: `orca worktree create --repo id:<repoId> --name review-pr-<n> --pr <n>`.
