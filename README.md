# ai-tooling

Meu tooling de IA para o [Claude Code](https://claude.com/claude-code): agents, commands, rules, skills e rotinas agendadas, mantidos fora dos repositórios dos projetos e organizados por projeto.

A ideia é ter um lugar só para o que eu uso no dia a dia com agents. O que serve para qualquer projeto fica em `generic/`. O que é especializado fica em `projects/<projeto>/`, no mesmo layout do repositório de destino, pronto para ser copiado para um checkout ou para um workspace novo (worktree ou sessão na nuvem).

## Estrutura

```
ai-tooling/
├── generic/                      # pipeline de agentes para qualquer repositório (preset do agent-board)
│   ├── .claude/
│   │   ├── agents/               # planejador, desenvolvedor, revisor, QA, observador, mediador, estrategista
│   │   ├── commands/             # /spec, /analyze, /develop, /review, /test, /observe, /mediate, /cycle, /adapt-pipeline...
│   │   ├── rules/                # modo board, commits e branches, comentários, escrita
│   │   ├── hooks/                # bloqueia commit e push em branch protegida
│   │   ├── scripts/              # check-skill-refs.py: toda skill citada existe, todo bloco de stack fecha
│   │   ├── cycle-policy.md
│   │   └── settings.json
│   ├── .kanban/                  # modelo do board.yml e do setup.sh do ambiente de nuvem
│   ├── docs/                     # review-checklist, feature-analysis-guide, TASK-PIPELINE
│   ├── specs/                    # esqueleto do backlog de specs
│   ├── skills/                   # skills próprias (spec-audit, write-tests, new-crud, new-api-route, i18n-sync)
│   ├── skills-lock.json          # skills de terceiros, fixadas por commit na origem
│   ├── scripts/                  # fetch-skills.py, discord-send.sh
│   ├── CLAUDE.pipeline.md        # seção que entra no CLAUDE.md do repositório
│   ├── manifest.yml              # o que vai para o repositório alvo e como (lido pelo agent-board)
│   └── install.sh
├── projects/
│   ├── agent-board/              # o mesmo pipeline com a stack do agent-board escrita nos agents
│   └── comanda10/
│       ├── .claude/              # agents, commands e rules do comanda10
│       ├── rotinas/              # rotinas agendadas
│       ├── skills-lock.json
│       └── install.sh
└── state/                        # estado das rotinas (ex.: último commit revisado por PR)
```

## Usar em um projeto

```bash
git clone https://github.com/guilhermebittelbrunn/ai-tooling
bash ai-tooling/generic/install.sh ~/meu-projeto        # pipeline genérico
bash ai-tooling/projects/agent-board/install.sh ~/agent-board
bash ai-tooling/projects/comanda10/install.sh ~/comanda10
```

Os `install.sh`:

- copiam `.claude`, `docs` e o que mais a pasta tiver para o checkout;
- nunca sobrescrevem um arquivo que já existe (o que veio da branch ou foi editado localmente vence);
- baixam as skills de terceiros do `skills-lock.json` direto do repositório de origem.

## Pipeline genérico e adaptação

`generic/` é o pipeline do agent-board sem a stack dele. O processo, os papéis, os formatos dos artefatos e as
skills que cada agent usa são os mesmos. O que depende da stack (gates, slice de referência, regras de ouro,
design system, escopos de commit) fica entre `<!-- stack:begin <id> -->` e `<!-- stack:end <id> -->`, com uma
instrução de descoberta que funciona sozinha.

Depois de instalar, rode `/adapt-pipeline` no repositório. Ele lê o código e reescreve só esses blocos e as skills
de stack (`write-tests`, `new-crud`, `new-api-route`, `i18n-sync`), sem tirar nenhuma skill que os agents citam.
`projects/agent-board/` é o resultado dessa adaptação para o próprio agent-board.

O agent-board usa `generic/manifest.yml` para preparar um repositório pela tela de Novo board: gera o
`board.yml`, abre uma PR com o pipeline e dispara o `/adapt-pipeline` na branch da PR.

## Skills

As skills de terceiros não são redistribuídas aqui: o `generic/skills-lock.json` guarda repositório, caminho e
commit de cada uma, e o `generic/scripts/fetch-skills.py` baixa a pasta da skill naquele commit, com a licença.
As próprias ficam em `generic/skills/` (genéricas) ou em `projects/<projeto>/.claude/skills/`.

Para conferir o pipeline antes de publicar:

```bash
python3 generic/.claude/scripts/check-skill-refs.py generic --skills-dir generic/skills --lock generic/skills-lock.json
python3 generic/.claude/scripts/check-skill-refs.py projects/agent-board --skills-dir projects/agent-board/.claude/skills --lock generic/skills-lock.json
```

## Rotinas

As rotinas são prompts autocontidos: cada disparo começa uma sessão nova, sem memória, e segue o arquivo do início ao fim.

| Rotina | Onde roda | Quando | O que faz |
|---|---|---|---|
| `review-prs.md` | Tarefa agendada na nuvem do Claude Code (repositórios do projeto + este) | 06:00 e 12:30 | Lista os PRs que pedem minha revisão, roda o agent `revisor-codigo` em modo só leitura com o diff contra a `main` e o card do ClickUp, manda um resumo por PR (com o `review.md` anexado) e uma tabela final no Discord |
| `resolver-issues.md` | Tarefa local do Claude Code Desktop, na máquina | Manhã, dias úteis | Agrupa as issues atribuídas a mim (até 4 por grupo), cria um worktree por grupo em `~/comanda10-worktrees`, roda o pipeline analyze → develop → review → test → observe com até 3 tentativas, abre PR em draft com `Closes #n`, espera 10 min e roda o `/mediate` |

Os webhooks do Discord nunca ficam neste repositório. Na nuvem eles vão como variáveis de ambiente do ambiente da tarefa (`DISCORD_WEBHOOK_PR`, `DISCORD_WEBHOOK_ISSUES`, `DISCORD_WEBHOOK_RESUMO`). Na máquina, ficam num arquivo local fora do git.

## Adicionar um projeto

1. Crie `projects/<projeto>/` com o mesmo layout (`.claude/agents`, `.claude/commands`, `.claude/rules`).
2. Copie o `install.sh` de um projeto existente.
3. Para partir do pipeline genérico, instale `generic/` num checkout, rode `/adapt-pipeline` e copie o resultado para `projects/<projeto>/`.

## O que não entra aqui

Este repositório é público. Documentação interna, configurações locais, `.env`, MCPs com dados de ambiente e qualquer segredo ficam fora dele.
