# `specs/`: backlog de funcionalidades

Esta pasta é a entrada do ciclo de desenvolvimento. `specs/` guarda o que ainda falta construir e o porquê, uma
spec por arquivo em `features/`. `docs/features/<slug>/` guarda como cada tarefa foi construída. A spec entregue
sai daqui na própria branch que a implementou: depois do `/test`, o `/spec --sync <slug>` move a spec para
`docs/features/<slug>/spec.md` e atualiza o `BACKLOG.md`, e o merge leva os dois para a branch base junto com o
código.

## O ciclo

```
/spec → /analyze <id> → /develop → /review → /test → /spec --sync <slug> → PR
```

Rode `/analyze <id>` na primeira spec `approved` do [`BACKLOG.md`](BACKLOG.md). O `/cycle` faz a rodada inteira
sem acompanhamento. Num board do agent-board, o mesmo ciclo é disparado pelos cards, e a coluna Rascunhos usa o
`/spec` para escrever a spec a partir de um pedido.

## Frontmatter

```yaml
---
id: minha-feature         # slug em inglês = nome do arquivo em features/
title: Título curto
status: proposed          # proposed | approved | in-progress | done | deferred | rejected | superseded
value: alto               # alto | médio | baixo
effort: M                 # P (até 1 dia) | M (2 a 4 dias) | G (mais de 1 semana)
audience: usuario         # quem colhe o benefício: usuario | time | dx | confianca
phase: null               # fase do roadmap, se o repositório tiver um
area: [src/api, src/web]
depends_on: []            # specs que precisam vir antes
contends_on: []           # arquivos compartilhados que a spec altera; o ciclo do board não roda junto specs que cruzam
feature: null             # slug em docs/features/ depois do /analyze
updated: 2026-01-01
---
```

O board lê esse bloco como YAML estrito. Se o bloco não abre, o arquivo inteiro fica de fora. Dois erros comuns:

- `-` sozinho como valor vira o começo de uma lista. Para "nenhum", escreva `null`.
- Caminho com `[`, `(` ou `{` dentro de uma lista entre colchetes abre outra lista. Ponha o caminho entre aspas.

Todo arquivo abre com o bloco **Resumo** (o quê, por quê, status, próximo passo).

## Regras de qualidade

1. **O que já existe no repositório**, com caminho (e linha quando ajudar): prova que a spec não duplica nada.
2. **Corte de MVP explícito**: a menor fatia vertical que entrega valor observável; o resto em "Fora do corte".
3. **Sem pseudo-diff**: nome de arquivo a criar e assinatura de função são do `/analyze`.

## Estrutura

```
specs/
  README.md            ← este arquivo
  BACKLOG.md           ← fonte da ordem
  features/<id>.md     ← uma spec por arquivo
  reference/
    TEMPLATE.md        ← esqueleto de spec nova
    AUDIT.md           ← registro das auditorias do /spec --sync
```
