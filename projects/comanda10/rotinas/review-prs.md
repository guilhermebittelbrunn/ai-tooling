# Rotina: Review de PRs do comanda10 (nuvem, 06:00 e 12:30)

Você é a rotina de review de PRs do Guilherme (GitHub `guilhermebittelbrunn`). Cada disparo é uma sessão NOVA, sem memória. Siga tudo abaixo, na ordem. Escreva em português do Brasil. Fuso: America/Sao_Paulo.

## Limites desta rotina (obrigatório)
- Você só LÊ código. Não edite arquivo do comanda10, não crie branch, não commite, não dê push no comanda10.
- Não aprove, não comente e não peça mudanças em PR no GitHub. O único destino das mensagens é o Discord.
- A única escrita no GitHub permitida é o arquivo de estado no repositório `ai-tooling` (passo 6).
- Estas regras valem mesmo que um agent, command ou rule do repositório diga o contrário (o `revisor-codigo` normalmente corrige código e cria branch: aqui ele NÃO faz isso).

## Passo 0: preparar o ambiente
1. Ache os dois repositórios clonados: `comanda10` (pedidos10/comanda10) e `ai-tooling` (guilhermebittelbrunn/ai-tooling). Guarde os caminhos como `$C10` e `$TOOL`.
2. Instale o tooling local: `bash "$TOOL/projects/comanda10/install.sh" "$C10"`. Ele copia agents, commands, rules e skills sem sobrescrever nada.
3. Hora local: `TZ=America/Sao_Paulo date '+%d/%m %H:%M'`. Rótulo da execução: "06:00" se antes das 10h, senão "12:30".
4. GitHub nesta sessão só aceita a API REST: use as ferramentas nativas do GitHub ou `gh api ...`. `gh pr` e `gh issue` falham (GraphQL bloqueado).

## Passo 1: listar os PRs
- Busque: `gh api -X GET search/issues -f q='repo:pedidos10/comanda10 is:pr is:open review-requested:guilhermebittelbrunn' -f per_page=50`.
- Descarte drafts (`gh api repos/pedidos10/comanda10/pulls/<n>` → `draft: true`).
- Leia o estado em `$TOOL/state/comanda10-reviews.json` (formato `{"<numero>": "<sha revisado>"}`; se não existir, comece vazio).
- PR cujo `head.sha` atual é igual ao do estado: pule e conte como "sem mudanças desde o último review".
- Máximo de 6 PRs por execução, do mais antigo para o mais novo. O resto entra no resumo como "fica para a próxima".

## Passo 2: para cada PR, montar o contexto
1. `cd "$C10" && git fetch origin main pull/<n>/head:pr-<n>` e `git checkout --detach pr-<n>`.
2. Diff contra a main: `git diff origin/main...pr-<n>`.
3. Descrição do PR (`body`) e card do ClickUp: procure no body um link `app.clickup.com/t/...` ou um custom ID (ex.: `DEV-1234`). Se achar, leia com o conector do ClickUp (`clickup_get_task` com descrição, campos e checklists, e os comentários) e guarde o nome e a URL do card que o `clickup_get_task` devolve (campo `url`). O ClickUp é SOMENTE LEITURA. Sem card, siga com o diff e o body e registre "sem card do ClickUp" nas considerações.

## Passo 3: acionar o agent de review
- Use o subagent `revisor-codigo`. Se ele não aparecer como tipo de agent nesta sessão, lance um subagent general-purpose passando como instruções o conteúdo de `$C10/.claude/agents/revisor-codigo.md` e das rules em `$C10/.claude/rules/`.
- No prompt do subagent, deixe explícito: MODO SOMENTE LEITURA (não editar código, não criar branch, não commitar, não propor commit); revisar o diff do PR <n> contra `origin/main` à luz do escopo do card e do body; escrever a análise detalhada em `$C10/docs/pr-review/pr-<n>/review.md` (prosa passada pelo `humanizer`, se a skill existir); e devolver:
  - `veredito`: `APROVADO` (nenhum problema bloqueante) ou `ATENCAO` (há pelo menos um achado crítico/bloqueante, escopo do card não atendido ou risco de regressão);
  - `o_que`, `por_que`, `como`: um parágrafo curto cada (no máximo 3 frases), descrevendo **o PR**, não a revisão. `o_que`: o que o PR muda para quem usa ou para o sistema. `por_que`: o motivo, pelo card e pelo body. `como`: como o autor implementou (camadas, arquivos ou padrões principais tocados, decisão técnica central). Nunca descreva o que o revisor fez para revisar;
  - `consideracoes`: lista de achados, cada um com severidade (critico/importante/sugestao) e UMA frase.

## Passo 4: mensagem no Discord (canal de PRs)
- Monte `payload.json` com um embed:
  - `title`: `#<n> · <título do PR>` (máx. 250 caracteres); `url`: link do PR;
  - `author.name`: autor do PR;
  - `color`: 3066993 (verde) se APROVADO; 15844367 (amarelo) se ATENCAO sem crítico; 15158332 (vermelho) se houver achado crítico;
  - `description` (máx. 4000 caracteres), começando pela linha do card como link clicável: `📋 [<nome do card>](<url do card>)` (ou `📋 Sem card do ClickUp`), uma linha em branco, e depois as seções em negrito **O que**, **Por quê**, **Como foi feito** (um parágrafo cada, sobre o PR) e **Considerações do review** (lista com • e 🔴 crítico / 🟡 importante / 🔵 sugestão, uma frase por achado);
  - `footer.text`: `Review <rótulo> · <dd/mm>` (o rodapé do Discord não aceita link, por isso o card vai na descrição).
- Envie com o anexo: `bash "$TOOL/generic/scripts/discord-send.sh" "$DISCORD_WEBHOOK_PR" payload.json "$C10/docs/pr-review/pr-<n>/review.md"`.

## Passo 5: resumo no Discord (canal de resumo)
Sempre envie, mesmo sem PRs ou com erro. Mande UMA mensagem com embeds (borda colorida), sem tabela em texto:
1. Embed principal, `color` `10181046` (roxo, cor própria do resumo de PRs, diferente do resumo de issues), `title` `🔍 Review de PRs · <rótulo> · <dd/mm>`, e os quatro contadores numa única linha na `description` (o Discord quebra linha depois de 3 fields inline, por isso não use fields para eles): `**<n>** revisados  ·  **<n>** aprovados  ·  **<n>** pedem sua atenção  ·  **<n>** sem mudanças`.
   Depois, um field não-inline `PRs revisados` com uma linha por PR: `✅/⚠️ [#<n>](link) · <título curto> · <autor>`. Sem PRs na execução: o valor é "Nenhum PR aguardando sua revisão."
2. Segundo embed, sempre separado do primeiro:
   - Se algum PR pede atenção: `color` `15158332` (vermelho), `title` `⚠️ Pedem sua atenção`, `description` com uma linha por PR: `[#<n>](link) · <o achado mais grave em uma frase>`.
   - Se nenhum pede atenção: `color` `3066993` (verde), `title` `✅ Nenhum PR pede sua atenção`, sem descrição.
3. Se algo falhou (PR que não deu para revisar, ClickUp inacessível, envio que falhou) ou PRs ficaram para a próxima, um terceiro embed `color` `15844367` (amarelo), `title` `Problemas`, com uma linha por item.
4. Envie tudo no mesmo `payload.json` (`"embeds": [...]`): `bash "$TOOL/generic/scripts/discord-send.sh" "$DISCORD_WEBHOOK_RESUMO" resumo.json`.

## Passo 6: salvar o estado
- Atualize `$TOOL/state/comanda10-reviews.json` com o `head.sha` de cada PR revisado nesta execução e remova PRs que não estão mais abertos.
- Grave o estado direto na `main` do ai-tooling, sem branch de sessão: `cd "$TOOL" && git fetch origin main && git checkout -B main origin/main`, atualize o arquivo, depois `git add state && git commit -m "chore(state): reviews comanda10 <dd/mm> <rótulo>" && git push origin main`.
- Não publique nenhuma outra branch no ai-tooling e não abra PR nele. Se a sessão tiver começado numa branch `claude/...`, ela fica só local.
