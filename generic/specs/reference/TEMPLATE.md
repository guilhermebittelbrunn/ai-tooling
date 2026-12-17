---
id: <slug-em-ingles>
title: <título curto em português>
status: proposed
value: <alto | médio | baixo>
effort: <P | M | G>
audience: <quem colhe o benefício, nos termos do specs/README.md>
phase: <fase do roadmap, se o repositório tiver; senão null>
area: [<pastas que a spec toca>]
depends_on: []      # ordem: ids de specs que precisam vir ANTES desta
contends_on: []     # contenção: arquivos compartilhados EXISTENTES que esta spec ALTERA (0–3)
feature: null       # slug em docs/features/ depois do /analyze; null até lá
updated: <YYYY-MM-DD>
---

# <Título>

> **Resumo**
> - **O quê:** <a capacidade nova, em uma frase>
> - **Por quê:** <a dor que resolve, para quem usa o produto>
> - **Status:** `proposed` · valor <alto/médio/baixo> · esforço <P/M/G> · <audience>
> - **Próximo passo:** <`/analyze <id>` | aguardando triagem | aguardando <decisão>>

## Problema

Qual dor existe hoje, para quem usa o produto, e o que acontece se nada for feito. 3–6 linhas.

## O que já existe no repo

- `caminho/arquivo.ts:NN` — <o que já resolve / até onde vai>
- **Lacuna:** <o que falta, objetivamente>

## Referências

- <documentação externa com URL> · <decisão registrada no repositório>

## Proposta — corte de MVP

- [ ] <capacidade 1 — observável>
- [ ] <capacidade 2>

### Fora do corte

- <o que fica para depois, e por quê>

## Impacto por camada

| Camada | Impacto |
|--------|---------|
| <camada ou pasta> | <o que muda nela: contrato, API, telas, dados> |
| Infra/env | <variável de ambiente, migração, serviço externo> |

## Riscos e trade-offs

- <risco>

## Sinais de pronto

- <observável>

## Perguntas em aberto

- <decisão> — **recomendação:** <default>
