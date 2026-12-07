# ai-tooling

Meu tooling de IA para o [Claude Code](https://claude.com/claude-code): agents, commands, rules, skills e rotinas agendadas, mantidos fora dos repositórios dos projetos e organizados por projeto.

A ideia é ter um lugar só para o que eu uso no dia a dia com agents. O que serve para qualquer projeto fica em `generic/`. O que é especializado fica em `projects/<projeto>/`, no mesmo layout do repositório de destino, pronto para ser copiado para um checkout ou para um workspace novo (worktree ou sessão na nuvem).

## Estrutura

```
ai-tooling/
├── generic/
│   ├── scripts/
│   │   └── discord-send.sh       # envia mensagem (com anexos) para um webhook do Discord
│   └── skills/                   # skills que servem para qualquer projeto
├── projects/
│   └── comanda10/
│       ├── .claude/
│       │   ├── agents/           # planejador, desenvolvedor, revisor, QA, observador, mediador de PR...
│       │   ├── commands/         # /analyze, /develop, /review, /test, /observe, /mediate...
│       │   └── rules/            # commits e branches, comentários, megabrain, tablet
│       ├── rotinas/
│       │   ├── review-prs.md     # rotina agendada na nuvem: review dos PRs que pedem minha revisão
│       │   └── resolver-issues.md# rotina local: resolve as issues atribuídas a mim e abre PRs em draft
│       ├── skills-lock.json      # skills de terceiros usadas pelos agents (baixadas da origem)
│       └── install.sh            # copia tudo para um checkout do projeto
└── state/                        # estado das rotinas (ex.: último commit revisado por PR)
```

## Usar em um projeto

```bash
git clone https://github.com/guilhermebittelbrunn/ai-tooling
bash ai-tooling/projects/comanda10/install.sh ~/comanda10
```

O `install.sh`:

- copia `.claude/agents`, `.claude/commands`, `.claude/rules` e as skills de `generic/skills` para o checkout;
- nunca sobrescreve um arquivo que já existe (o que veio da branch ou foi editado localmente vence);
- baixa as skills de terceiros listadas em `skills-lock.json` direto do repositório de origem.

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
3. Quando um agent deixar de depender do projeto, mova-o para `generic/` e deixe em `projects/<projeto>/` só a versão especializada.

## O que não entra aqui

Este repositório é público. Documentação interna, configurações locais, `.env`, MCPs com dados de ambiente e qualquer segredo ficam fora dele.
