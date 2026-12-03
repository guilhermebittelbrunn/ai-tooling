# Megabrain nos agents: ler antes, escrever depois

Regra compartilhada pelos agents de `.claude/agents/`. A base de conhecimento do comanda10 mora em
`.megabrain/` (versionada; comece pelo `.megabrain/README.md`). O método e as ferramentas vêm do plugin
`megabrain@dev10`, habilitado em `.claude/settings.json`: as skills `megabrain:card` e
`megabrain:tech-decisions`, as CLIs `boot.mjs` e `control.mjs` e os contratos de fluxo e de feature.

Quem **busca informação no código** lê a base antes de concluir. Quem **escreve código** devolve à base o
que mudou, na mesma mudança. Vale para toda tarefa, não só para as que passam pelo `/megabrain:card`.

## O que tem na base e quanto vale cada coisa

| Arquivo | O que guarda | Confiança |
|---|---|---|
| `flows/<fluxo>.md` | processo de negócio dirigido de ponta a ponta: pré-condição entre apps, falha silenciosa, onde encosta em dinheiro | alta no que está `[provado]`; `[não verificado]` é hipótese |
| `features/<app>/<área>.md` | como chegar e operar uma tela, rótulos reais, comandos do `control.mjs`, o que trava | idem |
| `surfaces/<app>.md` | como subir e dirigir cada app | alta |
| `blind-spots.md` | o que não dá para verificar nesta máquina e como o erro aparece | alta: leia antes de concluir |
| `domain-pitfalls.md` | agregado dono do dado, guardado × derivado, `OriginSlug`, matriz/filial, "venda de verdade" | ponto de partida, confira no código |
| `maps/` | mapa de código de módulo ou tela | secundário: descreve o comportamento atual, não o correto |
| `fixtures/*.sql` | pré-condições prontas (`boot.mjs seed <nome>`) | alta |

Em caso de conflito:

- **O código diz o que o sistema faz hoje.** Nenhum arquivo da base vence o código nessa pergunta.
- **O fluxo diz o que o código não mostra**: dependência entre apps, estado em `localStorage`, flag que
  nasce desligada. Leitura de código não substitui isso.
- **Mapa é suspeito quando há bug.** O `maps/api/fiscal.md` já documentou um bug como regra
  (`functional-maps.md`). Verificando feature, o mapa é referência; investigando bug, a divergência entre
  mapa e chamado costuma ser o próprio bug.
- **Divergência é informação.** Fluxo e código discordando quer dizer fluxo desatualizado ou regressão.
  Nunca escolha um lado em silêncio: diga qual dos dois é, com `arquivo:linha` e o trecho da base.

## Ler: todo agent que busca informação no código

1. **Raio de impacto com a base junto.** `node scripts/blast-radius.mjs` imprime, depois do raio, as
   seções `LEIA ANTES — fluxos`, `LEIA ANTES — telas (features)` e `LEIA ANTES — mapas de código`.
   A entrada depende do momento:

   | Momento | Comando |
   |---|---|
   | ainda não há diff (planejamento) | `node scripts/blast-radius.mjs --files <arquivo> [<arquivo> ...]` com os arquivos que a tarefa vai tocar |
   | diff no working tree | `node scripts/blast-radius.mjs` |
   | só o staged | `node scripts/blast-radius.mjs --staged` |
   | PR aberta | `node scripts/blast-radius.mjs origin/<base>...origin/<head>` |

   O script indexa a árvore de trabalho, não o commit (`blind-spots.md` §8), e `--files` não aceita nome
   com espaço (§13).
2. **Complemente pelo `covers:`.** Cada fluxo e feature declara no frontmatter os caminhos que cobre.
   Para pegar o que o raio deixou em `UNRESOLVED` (§9):
   `rg -l "<caminho do módulo ou da tela>" .megabrain/flows .megabrain/features .megabrain/maps`.
3. **Leitura obrigatória por situação:**
   - decisão sobre dado, métrica, escopo de estabelecimento ou canal → `domain-pitfalls.md`;
   - concluir que algo funciona, não funciona ou não dá para verificar → `blind-spots.md`;
   - subir ou dirigir app → seção Superfícies do `README.md` e `surfaces/<app>.md`;
   - montar pré-condição → `fixtures/` antes de inventar dado.
4. **Ponto de partida, confirmado no código** no que for load-bearing. `[provado]` foi dirigido por
   alguém; `[não verificado]` foi escrito lendo código.
5. **Cite a base no artefato da etapa** (`plan.md`, `handoff.md`, `review.md`, `report.md`, triagem de
   PR) quando ela sustentou uma decisão: caminho e seção. **Nunca em comentário de código**: o
   comentário carrega a regra em si (`.claude/rules/code-comments.md`).

## Escrever: todo agent que escreve código

A regra do `CLAUDE.md` da raiz (seção Business Rule Maps) aplicada ao fluxo de agents: regra de negócio
alterada sem o fluxo alterado deixa o próximo agent afirmando o comportamento antigo.

1. **Depois de mexer em comportamento** (regra de negócio, guard, mensagem que o usuário vê,
   pré-condição, caminho de tela, rótulo, flag), rode `node scripts/blast-radius.mjs` no working tree.
   Para cada fluxo, feature ou mapa em `LEIA ANTES`, confira se as asserções continuam valendo. Corrija
   as que mudaram **na mesma mudança**: o arquivo da base vai para o mesmo commit do código que descreve.
2. **Refactor que não muda comportamento não mexe na base.**
3. **Marcas de prova:**
   - escreveu lendo código, sem dirigir → `[não verificado]`;
   - `[provado]` só com o sistema dirigido e evidência (print, resposta de API, saída do `control.mjs`).
     No pipeline, quem promove é o `analista-qa`;
   - mudou uma asserção que estava `[provado]` e não dirigiu de novo → reescreva com o comportamento novo
     e rebaixe para `[não verificado]`. Nunca deixe o texto antigo com a marca de provado.
4. **Mensagem e rótulo de tela, literais do código.**
5. **Sem mapa por reflexo** (`functional-maps.md`). Mapa só para a regra que o código não revela. Área sem
   fluxo que encosta em dinheiro (caixa, pagamento, fiscal, estoque) e vai voltar a ser mexida: registre
   a lacuna na fila de `flows/README.md` e no artefato da etapa. Fluxo se escreve dirigindo, não lendo.
6. **Fluxo ou feature novo segue o contrato do plugin** (`skills/card/references/flow-contract.md` e
   `feature-contract.md`; como achar, abaixo). Sem o plugin, copie a forma de um arquivo vizinho
   (frontmatter `covers:`, pré-condições em tabela, passos, marcas de prova) e diga no retorno que o
   contrato não foi lido.
7. **Achou algo impossível de verificar aqui** (serviço externo, caminho nativo, credencial) → entrada
   nova em `blind-spots.md`, numerada, com sintoma e como evitar.
8. **O que a base aceita.** Português, prosa revisada pelo `humanizer` (gente e agent leem; `caveman`
   nunca). Pode citar card do ClickUp como procedência, como os arquivos atuais fazem. **Não pode
   apontar para `docs/features/**`**, que não é versionado: o link nasce quebrado.
9. **Não mexa** em `config.json`, `control/*.mjs` e `stubs/` sem que a tarefa seja sobre eles: são
   ferramenta, não conhecimento.
10. **Registre no artefato da etapa** uma seção `Megabrain`: arquivos da base alterados, asserções que
    mudaram (antes → depois) e o que ainda falta provar dirigindo. É a entrada do `revisor-codigo` e do
    `analista-qa`.

## Commits

O arquivo de `.megabrain/` entra **no mesmo commit** da mudança de comportamento que documenta, nunca
num `docs(...)` à parte. É a exceção ao "um commit por aplicação" (`.claude/rules/git-commits.md`): o
fluxo acompanha o commit do app que mudou a regra. Antes de fechar o plano de commits, rode
`node scripts/blast-radius.mjs` (ou `--staged`) como o `CLAUDE.md` pede.

## Plugin: achar os arquivos e usar as skills

Dentro de um subagent `${CLAUDE_PLUGIN_ROOT}` não está definido. Ache pelo caminho:

```bash
find ~/.claude/plugins -type f -path '*megabrain*' \
  \( -name boot.mjs -o -name control.mjs -o -name flow-contract.md -o -name feature-contract.md \) 2>/dev/null
```

Nada encontrado quer dizer plugin não instalado nesta máquina. A base em `.megabrain/` continua
legível; diga no retorno que `boot.mjs`, `control.mjs` e os contratos não estavam disponíveis e siga.

| Skill | Como um agent do pipeline usa |
|---|---|
| `megabrain:card` | referência de método para dirigir e provar um fluxo (barra de prova, playbooks) e para abrir os contratos de fluxo e feature. Não rode o ciclo inteiro dela dentro do pipeline `/analyze → /observe`: a etapa continua sendo do agent |
| `megabrain:tech-decisions` | interativa: fecha com o usuário as decisões nebulosas do card antes do `/analyze`. Subagent não executa; recomende no retorno quando o card chegar com decisão técnica em aberto |

`boot.mjs` (subir e derrubar superfície, `env`, `seed`, `migrate`) e `control.mjs` (dirigir PDV, gestão
e linkVendas) são ferramenta do `analista-qa`. Os outros agents só usam quando a própria definição
mandar.
