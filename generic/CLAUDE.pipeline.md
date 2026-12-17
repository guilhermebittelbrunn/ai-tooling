## Pipeline de agentes

```
/spec  →  /analyze  →  /develop  →  /review  →  /test  →  /spec --sync <slug>   (+ /observe · /mediate)
descobrir  planejar     implementar   revisar     QA        fecha a spec na própria branch

/cycle: a linha inteira numa tacada, sem parar para perguntar (não commita)
```

O ciclo começa no backlog de [`specs/`](specs/README.md). Cada comando aciona um subagent
(`estrategista-produto`, `planejador-tarefa`, `desenvolvedor`, `revisor-codigo`, `analista-qa`) e deixa o estado em
`docs/features/<slug>/`. Roteiro completo em [`docs/TASK-PIPELINE.md`](docs/TASK-PIPELINE.md). O que a revisão
cobra: [`docs/review-checklist.md`](docs/review-checklist.md).

Regras sempre em contexto:

- [`.claude/rules/git-commits.md`](.claude/rules/git-commits.md): nunca commitar em branch protegida; commit e push
  só com aprovação.
- [`.claude/rules/code-comments.md`](.claude/rules/code-comments.md): o padrão é não comentar; nunca citar os
  artefatos do fluxo no código.
- [`.claude/rules/writing-skills.md`](.claude/rules/writing-skills.md): `humanizer` no que vira arquivo, `caveman`
  no que fica na conversa.
- [`.claude/rules/board-mode.md`](.claude/rules/board-mode.md): o que muda quando um comando recebe
  `--board <card-id>`.

As skills do pipeline ficam em `.claude/skills/`. As de terceiros estão fixadas em `.claude/skills-lock.json`.
Depois de instalar o pipeline, rode `/adapt-pipeline` uma vez para gravar a stack deste repositório nos agents.
