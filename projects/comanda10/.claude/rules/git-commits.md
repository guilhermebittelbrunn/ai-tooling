# Regra global — commits e branches

Aplica-se a todo o trabalho neste repositório (loop principal e subagents).

- **⛔ REGRA CENTRAL — nenhum commit em branch protegida**: `main`, `master`, `production`,
  `production-backup`. Sem exceção. Todo código produzido a partir dessas branches exige **branch nova**
  (criada a partir dela) para que o merge aconteça via **Pull Request** — é assim que o código chega em
  produção com segurança. Se o usuário pedir para commitar direto numa delas, recuse e explique.
- **Sempre verifique a branch atual antes de commitar**: `git rev-parse --abbrev-ref HEAD`. Se for
  protegida, pare e crie uma branch de feature primeiro.
- **Dono da branch = `revisor-codigo`**: ele é o único agent que **define o nome** (padrão abaixo) e
  **cria** a branch. `planejador-tarefa`, `desenvolvedor` e `analista-qa` não nomeiam nem criam branch;
  se estiverem em branch protegida, param e sinalizam.
- **Padrões (do README da raiz):**
  - Branch: `project*/type/title` (ex.: `api/feat/minha-tarefa`).
  - Commit: `type(project): descrição curta` (validado pelo git-commit-msg-linter).
  - PR: `type(project*): title`.
  - `type` ∈ feat / fix / style / chore / ci / refactor / perf / test / docs.
  - `project` = pasta em `apps/`; múltiplos projetos: omitir ou concatenar com hífen.
- **Idioma — sempre em inglês:** nomes de branch e mensagens de commit/PR são escritos **em inglês**.
  Use o idioma de origem **apenas** para nome próprio ou termo brasileiro sem equivalente direto em
  inglês (ex.: `Boleto`, `SPED`, `NFC-e`, `NFe`, `CNPJ`, `Pix`).
- **Um commit por aplicação:** não misture aplicações diferentes no mesmo commit. Separe por app/pacote
  e faça **um commit por aplicação** (ex.: um em `gestao`, um em `sdk`/`packages`, um em `api`). Cada
  commit deve ser coeso e, na medida do possível, independente. Ordene de forma lógica (ex.: tipos/SDK →
  API → frontend consumidor).
- **Pulverize por funcionalidade (commits pequenos):** dentro de cada aplicação, **não** gere um único
  commit gigante (evite commits com +10 arquivos misturando assuntos). Quebre em **vários commits
  menores e coesos, um por funcionalidade/unidade de mudança**, para dar controle e facilitar review e
  revert. Ex.: na `api`, um commit para a **criação da nova origem** (value objects + seed) e outro para
  a **criação do pedido** (guards/validações do use case); na `pdv`, um commit para **registrar a origem
  no fluxo** e outro para o **checkout/revisão**. Os arquivos de teste/specs acompanham o commit da
  funcionalidade que cobrem. Mantenha a ordem lógica de dependência entre os commits.
- **Base megabrain no mesmo commit:** arquivo de `.megabrain/` (fluxo, feature, mapa, blind spot) entra
  no commit da mudança de comportamento que ele documenta, nunca num `docs(...)` separado (`CLAUDE.md`,
  seção Business Rule Maps; `.claude/rules/megabrain.md`). É a exceção ao "um commit por aplicação": o
  arquivo da base acompanha o commit do app que mudou a regra.
- **Épicos (tarefas com subtarefas):** branch do épico `feat/<epic-title>` (a partir de `main`); cada
  subtarefa é uma **sub-branch** `<project>/feat/<epic-title>-<subtask-title>` que faz PR **para a branch
  do épico**; ao final, um PR do épico para `main`. Dentro de cada subtarefa vale o "um commit por
  aplicação". Os nomes descrevem **o que a mudança faz, em inglês** — nunca derivam do slug da pasta em
  `docs/features/`, do número da fase nem do título do card (ex.: épico `feat/table-tablet`, sub-branch
  `api/feat/table-tablet-device-pairing`). As pastas de `docs/features/` organizam só a
  documentação; código e infraestrutura não respondem a elas.
- **Push só com o "sim" do usuário, e no fim do `/review` ou do `/mediate`:** depois de **todos** os
  commits aprovados, o orquestrador do `/review` **pergunta** se deve sincronizar
  (`git push -u origin <branch>`); no `/mediate`, a pergunta de commit e push das correções da PR vem no
  fim da triagem, com os commits preparados pelo `revisor-codigo` na branch da PR. Fora disso, nunca faça
  `git push`. Nunca pushe para branch protegida, nunca use `--force`, nunca abra PR
  por conta própria.
- Há um hook `PreToolUse` que bloqueia `git commit` em branch protegida como rede de segurança, mas a
  verificação proativa continua sendo responsabilidade de quem vai commitar.
