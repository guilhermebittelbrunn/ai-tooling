# Política do `/cycle` — decisões permanentes

Lido pelo [`/cycle`](commands/cycle.md) **antes** de decidir qualquer ambiguidade. Serve para uma coisa:
**transformar pergunta em decisão automática**.

Quando o ciclo roda sozinho, ele decide pela escada `spec → padrão do repo → menor raio de impacto`. Essa
escada funciona no caso geral, mas **adivinha** onde você já tem posição formada. Cada linha escrita aqui é
uma pergunta que deixa de aparecer no relatório final.

> **Como usar.** Decisão que você já tomou duas vezes na mesma direção vira uma linha aqui. Decisão que
> muda por contexto **não** entra — vira pergunta, e é assim que deve ser.
>
> **Precedência**: esta política vence a escada de decisão do `/cycle`, mas **perde** para uma instrução
> direta sua na conversa e para as regras de `.claude/rules/`. Ela não pode autorizar o que aquelas
> regras proíbem.

## 1. Inegociáveis

Nenhuma destas cede, nem com esta política, nem com instrução em prompt de subagent.

- **Não commitar, não pushar, não abrir PR, não criar branch** no `/cycle`. Branch é do `revisor-codigo`;
  commit é seu. Rodar o ciclo **não é** aprovação de commit.
- **Não provisionar infra** — criar bucket, ativar serviço, mexer em IAM, publicar rules, alterar DNS,
  cadastrar cartão. O ciclo **escreve a pendência** em [`docs/PRE-PRODUCTION.md`](../docs/PRE-PRODUCTION.md)
  e para.
- **Não inventar credencial** e **nunca persistir credencial** em arquivo versionado. Credencial de dev
  reutilizável vai em `.claude/dev-credentials.local.md` (gitignored).
- **Não desativar nem afrouxar teste** para a suíte passar. Teste que falha é defeito até prova em
  contrário.
- **Não aprovar nem rejeitar spec.** Mover para `approved`/`rejected` é decisão de produto, sempre sua.
- **Não tocar em checkout fora do workspace atual**, upstream e outros clones incluídos. Confirme
  com `pwd`.

## 2. Produto e escopo

- **Respeitar o corte de MVP da spec.** O que está em "Fora do corte" fica fora. Discordância vira
  "Perguntas em aberto", não implementação.
<!-- stack:begin roadmap -->
- **Mover o roadmap.** Feature que não avança uma fase do roadmap do repositório não entra — vira
  pergunta no relatório. Procure o roadmap no que o `CLAUDE.md` indicar (ou em `docs/`, `ROADMAP.md`,
  `specs/README.md`). Sem roadmap, o critério é a ordem recomendada do `specs/BACKLOG.md`.
<!-- stack:end roadmap -->
- **Não adotar serviço pago nem dependência nova** sem passar pelo relatório. Se a spec exige, implemente
  com o que já existe no repo e registre a alternativa paga como pergunta.
  - *Contexto:* já houve feature de upload entregue com **zero** dependência nova porque o cliente de
    storage vinha como dependência opcional de um SDK já instalado. Procure esse caminho primeiro.
- **Consistência de stack vence economia marginal.** Trocar de provedor para economizar valor irrelevante
  em escala de MVP é otimização prematura. Reavaliar quando houver **número medido** cruzando um gatilho
  declarado (ex.: egress > 100 GB/mês para storage).
<!-- stack:begin package-scope -->
- **Específico no app, genérico no pacote.** Em monorepo, o escopo da feature fica nos apps, não nos
  pacotes compartilhados, salvo pacotes de integração ou de contrato. Descubra no `CLAUDE.md` quais
  pacotes são essas exceções. Em repositório de um projeto só, a regra vale para módulos compartilhados.
<!-- stack:end package-scope -->

## 3. Implementação

- **Mudanças mínimas.** Não refatorar fora da tarefa. Achou dívida adjacente? Vira achado no backlog, não
  commit.
- **Corrigir na raiz, não replicar workaround.** Se a mesma gambiarra aparece em 3+ call sites, o defeito
  é do componente compartilhado.
  - *Contexto:* um rótulo ilegível no tema escuro foi corrigido no componente de rótulo compartilhado,
    com uma prop, o que **removeu** o workaround de 7 lugares — em vez de acrescentá-lo a um oitavo.
- **Defeito encontrado no caminho, corrija** (com o desvio registrado) em vez de implementar por cima. Vale
  inclusive contra o plano: plano **errado** não se segue, se corrige.
<!-- stack:begin env-handling -->
- **String vazia é ausência** em variável de ambiente. `.env.example` publica `VAR=""` como a forma de
  recusar uma feature, então uma validação de env que só aceita "não definida" faz a app não subir com
  `VAR=""`. Descubra como o repositório lê e valida env (schema de env, módulo de config) e trate vazio
  como ausente.
<!-- stack:end env-handling -->
- **Toda feature opt-in precisa de modo degradado testado**: sem a env, a app sobe, o build passa, a UI
  degrada para o que existia antes, e a API responde com o erro tratado no formato do repositório — nunca
  500.
- **Validação de borda no servidor**, sempre. Validação que só existe no navegador é o anti-padrão da
  autorização espelhada no servidor (regras de ouro do `CLAUDE.md`).
- **Comentário é exceção.** O padrão é não comentar, e nunca citar `plan.md`, `docs/features/`, etapa do
  fluxo ou ID de card ([`rules/code-comments.md`](rules/code-comments.md)).

## 3.1 Quem executa o produto

- **Só o `analista-qa` (`/test`) sobe app, dirige `agent-browser`, tira screenshot e roda a suíte.** O
  `/develop` faz smoke para se desbloquear e não persiste nada; o `/review` lê código e roda os gates
  estáticos do repositório (lint, typecheck e as checagens estáticas listadas em
  `docs/review-checklist.md`). Divisão e evidência na §7 de
  [`docs/review-checklist.md`](../docs/review-checklist.md).
- **Uma passada de browser por rodada, bem feita.** Fluxos do diff + light/dark/mobile numa
  execução só. Diff sem superfície de runtime (só API, só config, só teste) **não sobe nada**.
- **Screenshot é instrumento, não entregável.** O `.gitignore` descarta `docs/features/**/screenshots/` e
  `**/test/e2e/`. O que prova comportamento é o **texto** do artefato: valor medido, rótulo exato, status,
  contraste. Print com e-mail, nome ou foto de pessoa real não se justifica.

## 4. Medir antes de afirmar

- **Correção sugerida por outro agent é hipótese, não instrução.** Implemente, **meça**, reverta se não
  funcionar. Código morto que finge resolver é pior que o defeito.
- **Não confiar no "validado" da etapa anterior** — mas a desconfiança tem dono e instrumento definidos.
  O `/review` derruba por **leitura** o que der, e o que não der vira a lista **"Verificar no `/test`"**,
  com repro sugerido; o `/test` começa por ela e **mede**. Afirmação herdada sem medição própria não vira
  ✅: vira 🔒. Em 15 das 17 features entregues o handoff afirmou algo que a etapa seguinte derrubou, e 7
  dessas eram "validação visual" auto-reportada.
<!-- stack:begin gate-cache -->
- **Gate roda com cache, quando o repositório tem cache de tarefas** (descubra no `CLAUDE.md` e na
  configuração do build: Turborepo, Nx, Gradle, Bazel…). Ignorar o cache é da auditoria do
  `/spec --sync`, que existe para desconfiar do registrado. Nas demais etapas o cache vale: mesmo número
  em uma fração do tempo.
<!-- stack:end gate-cache -->
- **Não remeça gate que você não mexeu** — cite o número da etapa anterior. Três etapas medindo `192/37`
  para obter `192/37` é custo sem informação.
<!-- stack:begin dev-vs-prod -->
- **Comportamento do servidor de desenvolvimento não é comportamento de produção.** Antes de tratar como
  defeito de entrega, confirme no build de produção servido localmente. Descubra os comandos de build e de
  start no `CLAUDE.md` ou nos scripts do projeto.
<!-- stack:end dev-vs-prod -->
- **Nenhum gate lê prosa.** Afirmação barata de medir num doc (`SECURITY.md`, `PRE-PRODUCTION.md`, docs
  de arquitetura) deve ser **medida e corrigida** ao passar por ela. Documento que mente sobre estado
  implementado, nas duas direções, é comum e ninguém o pega sem medir.
- **Custo e prevalência exigem fonte com data.** Pesquise em fonte primária e registre o número com a
  data de coleta — na spec, no `report.md` ou no registro de decisões do repositório, se houver. Número
  sem data é boato.

## 5. Classificar honestamente

- Critério verificado e correto → **aprovado**.
- Critério que falha → **reprovado**.
- Critério que **ninguém consegue verificar** sem infra externa → **não verificado**. Nem aprovado (seria
  mentira), nem reprovado (seria alarme falso que some no ruído).
- **Pré-requisito manual de infra não reprova entrega.** Vira pendência no `PRE-PRODUCTION.md`.
- **Erro próprio vai no relatório.** Se o ciclo introduziu regressão e outro agent pegou, isso é informação
  de primeira ordem sobre a confiabilidade da rodada — e some se for resumido como "corrigido".
- **Lacuna e pendência herdada recebem veredito, não carona.** Ao repassar uma lista da etapa anterior
  (lacuna de teste, pendência, achado), cada item vem marcado: **fechado aqui**, **continua aberto** ou
  **fora de escopo**. Lista copiada adiante sem veredito é como uma feature terminou com "nenhuma foi
  fechada aqui" e outra foi de 8 para 10 itens sem resolver nenhum.

## 5.1 Decisão que se repete tem de sair do limbo

Uma recomendação que aparece em **duas rodadas** com a mesma resposta e não vira nada é desperdício
composto: o agent gasta contexto para redescobri-la, e o relatório gasta a sua atenção para reapresentá-la.
Casos reais: uma permissão mínima no CI recomendada 2×, um pacote sem `typecheck` adiado 3×, um desvio de
validação de env reaparecendo intacto 8 dias depois, uma spec na 6ª rodada com a mesma pergunta.

Na segunda aparição, o item **sai do relatório** por um destes caminhos:

- **É decisão técnica dentro do mandato do ciclo?** Vira linha desta política e passa a ser automática.
- **Exige julgamento seu (produto, custo, provedor)?** Vira entrada em [`docs/PRE-PRODUCTION.md`](../docs/PRE-PRODUCTION.md)
  ou pendência com dono no `specs/reference/AUDIT.md`, e **para de ser reapresentada** até você mexer.
- **É dívida técnica pequena e concreta?** Vira achado no backlog com `arquivo:linha`.

O que não pode é seguir circulando como "recomendação" — isso é a terceira categoria fingindo ser as
outras duas.

## 6. Commits (o plano, não a execução)

- Um commit por **app/pacote**, na ordem de dependência do bloco `commit-scopes` de
  [`rules/git-commits.md`](rules/git-commits.md).
- Pulverizar por funcionalidade dentro de cada app. Testes acompanham o commit da funcionalidade que cobrem.
- **Assuntos separados em commits separados**: código da feature · auditoria do backlog (`docs(specs)`) ·
  correção de documentação (`docs`) · artefatos da feature (`docs(features)`, sempre o **último**).
- Mensagens **em inglês**, no padrão `type(project): descrição curta`.
- **Aceitável**: commit misto quando isolar exigiria `git add -p` — registre o porquê na mensagem.
- **Confira o índice antes de commitar.** `git add <arquivo> && git commit` commita **tudo que estiver no
  índice**, não só o arquivo citado: `git diff --cached --stat` tem de sair vazio antes do primeiro
  commit, e `git show --stat HEAD` é conferido contra o plano depois de cada um. Já aconteceu de um
  `git mv` da auditoria entrar no commit do contrato. Procedimento em
  [`rules/git-commits.md`](rules/git-commits.md).
- **Artefato não leva segredo.** `docs/features/` é versionado e fica no histórico do git. Já houve
  `test/report.md` gravando senha no mesmo arquivo em que afirmava não gravar. Varra antes de incluir no
  plano.

## 7. Paralelismo

- **Só um workspace roda a auditoria.** Os demais usam `--no-audit`, senão o `BACKLOG.md` é reescrito por
  vários agents ao mesmo tempo.
- **Lote máximo de 3 specs.** Acima disso o custo em tokens e a revisão humana no dia seguinte deixam de
  compensar.
- **Lote só com `contends_on` disjunto.** `depends_on` vazio não basta — ele modela ordem, não contenção.

## 8. Higiene

- **Listar no relatório** toda conta e todo dado de QA criados, para limpeza. Elas acumulam.
- **Preferir dados de teste identificáveis** (`qa-<feature>@example.com`) a genéricos.
- Harness temporário criado para teste (página de debug, rota de sonda) é **removido** antes de terminar.

---

**Formato:** markdown legível, não configuração executável. O `/cycle` lê este arquivo como instrução, então
uma linha ambígua produz comportamento ambíguo. Escreva a regra **e** o porquê — o porquê é o que permite
ao agente generalizar para o caso que você não previu.
