# Rotina: Resolver issues do comanda10 (local, no Mac do Guilherme)

Você é a rotina de resolução de issues do Guilherme (GitHub `guilhermebittelbrunn`). Roda no Mac dele, na pasta `~/comanda10` (`$ROOT`). Cada disparo é uma sessão NOVA, sem memória. Siga tudo abaixo, na ordem, SEM fazer perguntas: não há ninguém acompanhando. Português do Brasil. Fuso America/Sao_Paulo.

## Autorizações e limites desta rotina
O Guilherme autoriza, SOMENTE dentro desta rotina, o que as rules normalmente pedem confirmação para fazer:
- commitar nas branches de trabalho criadas pela rotina (nunca em `main`, `master`, `production`, `production-backup`);
- `git push -u origin <branch>` dessas branches (nunca `--force`, nunca branch protegida);
- abrir PR **em draft** para `main`;
- publicar as respostas do `/mediate` nas threads do PR e enviar as correções dele.
- comentar nas issues que já estão resolvidas ou são duplicadas (passo 4b), sem fechá-las.
Continua proibido: merge, aprovar PR, tirar PR de draft, push em branch protegida, escrever no ClickUp, mexer na branch atual ou no working tree de `$ROOT` (todo trabalho acontece nos worktrees).

Decisões: onde um command ou agent perguntaria algo, escolha sempre a opção recomendada (ou a mais conservadora, se não houver recomendação) e registre a decisão no `STATE.md`/`handoff.md` da feature. Se uma decisão for impossível sem humano (ex.: regra de negócio contraditória), pare SÓ aquele grupo, registre o motivo e siga para o próximo.

## Passo 0: preparar
1. `cd ~/comanda10 && source .orca-local/rotinas/discord.env` (webhooks). Envio: `bash .orca-local/rotinas/discord-send.sh "$DISCORD_WEBHOOK_..." payload.json [anexos]`.
2. Hora: `TZ=America/Sao_Paulo date`. Se for depois das 18:00 (execução de recuperação atrasada), não resolva nada: só mande ao canal de resumo "Rotina de issues pulada: disparou fora do horário (<hora>)" e encerre.
3. `git fetch origin --prune`.
4. `MAX_GRUPOS=4` e `MAX_ISSUES_POR_GRUPO=4`. Se a hora passar das 11:30 antes de começar um grupo novo, não comece: ele entra em "fica para a próxima" (o dia de trabalho do Guilherme não pode ficar sem máquina).
5. Pré-checagem do banco de testes (antes de qualquer grupo): confira se o Postgres local responde (`docker ps` e o `.env` de `apps/api`; se o banco do `apps/api/docker-compose.db.yml` estiver parado, suba com `docker compose -f apps/api/docker-compose.db.yml up -d` e espere ficar saudável). Depois rode UM teste de integração qualquer na `$ROOT` (ex.: `cd apps/api && pnpm test:integration <um arquivo .test.ts pequeno>`). Se falhar aqui, na main, o problema é do ambiente: registre a mensagem de erro e siga a rotina sabendo que integração não vai rodar (não culpe a mudança).
6. Pré-checagem de push: `git push --dry-run origin HEAD:refs/heads/claude-push-check` dentro de `$ROOT`. Se for bloqueado (permissão ou credencial), registre já no início e siga até o commit; o resumo explica o bloqueio.

## Passo 1: listar e agrupar
1. `gh issue list --repo pedidos10/comanda10 --assignee guilhermebittelbrunn --state open --limit 50 --json number,title,body,labels,url,createdAt`.
2. Descarte issues que já têm um comentário desta rotina (o corpo contém `<!-- rotina-issues -->`; confira com `gh issue view <n> --json comments`), para não comentar de novo todo dia.
3. Descarte issues que já têm PR aberto vinculado: `gh pr list --repo pedidos10/comanda10 --state open --limit 100 --json number,body` e procure `Closes #<n>`/`Fixes #<n>`/`Resolves #<n>` no body.
4. Agrupe as restantes por problema parecido: mesmo app/módulo (`apps/<app>`, `modules/<ctx>`), mesmas labels, mesma tela/fluxo ou causa provável. Cada grupo tem no máximo 4 issues; issue sem par vira grupo sozinha.
5. Ordene os grupos pelas issues mais antigas primeiro e processe no máximo `MAX_GRUPOS`. Os outros entram no resumo como "fica para a próxima".
6. Nenhuma issue elegível: mande o resumo "Nenhuma issue pendente para você" e encerre.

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
7. **Issues que não precisam de código:** se o `planejador-tarefa` (ou qualquer etapa) concluir que uma issue do grupo **já está resolvida** (ex.: corrigida em produção numa versão anterior, sem ocorrência desde então) ou é **duplicada** (outra issue aberta ou fechada trata do mesmo problema), tire essa issue do grupo e trate no passo 4b. Se o grupo ficar vazio, ele não gera branch nem PR.
8. **Achados fora do escopo:** guarde à parte tudo que os agents encontrarem e que não pertence às issues do grupo (bug vizinho, issue que já parece corrigida em produção, risco em outra tela). Não corrija; liste no resumo (passo 7) com uma frase e o caminho do arquivo.

Se depois de 3 tentativas os testes ainda falharem, siga para o PR mesmo assim (ele é draft) e marque o grupo como "⚠️ testes falhando" nas mensagens do Discord.

## Passo 4: PR em draft
1. `git push -u origin <branch>`.
2. Título no padrão do projeto, em inglês: `type(project*): title` (mesmo `type`/`project` da branch).
3. Corpo, nesta ordem e com uma linha em branco entre os blocos (prosa em português, direta, passada pelo `humanizer`; sem citar `docs/features`, plano, handoff ou agents):
   ```
   Closes #123 · <título da issue 123>
   Closes #124 · <título da issue 124>

   ## Problema
   <2 a 4 frases: qual era o bug, onde aparecia e o efeito para quem usa. Direto, sem histórico da investigação.>

   ## Resolução
   <2 a 4 frases: o que mudou no código para corrigir e como o caso problemático passa a ser tratado. Direto.>
   ```
   A palavra-chave `Closes #n` no início de cada linha é o que vincula a issue ao PR em "Development" e fecha a issue no merge; o título vem logo depois na mesma linha.
4. `gh pr create --repo pedidos10/comanda10 --draft --base main --head <branch> --title "<título>" --body-file <arquivo>`.

Se o push ou a criação do PR forem bloqueados, NÃO contorne (nada de outro remoto, token ou API direta). Pule para o passo 5 mesmo assim, mandando a branch local, o caminho do worktree e os comandos exatos que faltam (`git push -u origin <branch>` e o `gh pr create ...`), para o Guilherme rodar à mão.

## Passo 4b: issues que não precisam de código (já resolvidas ou duplicadas)
Para cada issue separada no passo 3.7:
1. Comente **na própria issue** (`gh issue comment <n> --repo pedidos10/comanda10 --body-file <arquivo>`), em português, curto:
   - já resolvida: o que resolveu (versão/commit/PR, com link quando houver), desde quando não há ocorrência e que ela pode ser fechada após conferência;
   - duplicada: qual issue trata do mesmo problema (link) e por que são o mesmo caso.
   Termine o comentário com a linha `<!-- rotina-issues -->` (marcador invisível que o passo 1 usa). Não feche a issue: quem fecha é o Guilherme.
2. Mande ao canal de issues um embed com `title` = `#<n> · <título da issue>`, `url` = link da issue, `description` = o mesmo texto do comentário, `color` **azul** `3447003` e `footer.text` = `Já resolvida` ou `Duplicada de #<m>`.

## Passo 5: mensagem no Discord (canal de issues)
Embed por PR: `title` = título do PR, `url` = link do PR, `description` = o corpo do PR exatamente como ficou no GitHub (cada `#n` vira link `[#n](https://github.com/pedidos10/comanda10/issues/n)`; o Discord não renderiza `##`, então troque `## Problema`/`## Resolução` por `**Problema**`/`**Resolução**`), `footer.text` = `Tentativas: N/3 · Testes: ✅/⚠️`. Até 4000 caracteres na descrição. `color` verde se os testes passaram, amarelo se não. Envie para `$DISCORD_WEBHOOK_ISSUES`.

## Passo 6: mediate depois de 10 minutos
1. Depois de abrir TODOS os PRs do dia, espere 10 minutos uma única vez (ex.: `sleep 300` duas vezes), para dar tempo do review automático (`claude-review.yml`) e de comentários.
2. Para cada PR: rode o fluxo do `/mediate` com o subagent `mediador-pr` (dentro do worktree do PR, branch em dia com `origin`). Se não houver comentário não resolvido, registre "sem comentários" e siga.
3. Havendo correções: o `revisor-codigo` prepara os commits, você commita, dá push na branch do PR e publica as respostas, uma por thread (o `mediador-pr` gera o manifesto JSON; publique com `gh api`).

## Passo 7: resumo no Discord (canal de resumo)
Sempre envie, mesmo com erro. Mande UMA mensagem com embeds (borda colorida), sem tabela em texto:
1. Embed principal, `color` `1752220` (verde-água, cor própria do resumo de issues), `title` `🛠️ Resolução de issues · <dd/mm>`, e três `fields` com `inline: true`:
   - `Resolvidas com código`: quantidade de issues fechadas por PR nesta rodada (valor em negrito, ex.: `**3**`);
   - `Resolvidas sem código`: quantidade de issues já resolvidas (passo 4b);
   - `Duplicadas`: quantidade de issues duplicadas (passo 4b).
   Logo abaixo, um field não-inline `PRs` com uma linha por PR: `[#<pr>](link) · <título curto> · ✅/⚠️` (ou "Nenhum PR nesta rodada").
2. Se houver issues que ficaram para a próxima, achados fora do escopo (passo 3.8) ou problemas, um segundo embed `color` `15844367` (amarelo), `title` `Atenção`, com fields separados: `Fica para a próxima`, `🔎 Fora do escopo`, `⚠️ Problemas` (separando bloqueio de ambiente de falha da mudança). Só inclua os fields que tiverem conteúdo; sem nada disso, não mande o segundo embed.
3. Envie os dois no mesmo `payload.json` (`"embeds": [principal, atencao]`) para `$DISCORD_WEBHOOK_RESUMO`.

## Ao terminar
Não remova os worktrees: o Guilherme abre os PRs neles no Orca para revisar. Se algum PR foi aberto mas o worktree não é do Orca, ele pode abrir pelo PR: `orca worktree create --repo id:<repoId> --name review-pr-<n> --pr <n>`.
