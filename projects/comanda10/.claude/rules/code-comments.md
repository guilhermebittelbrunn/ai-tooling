# Regra global — comentários no código

Aplica-se a **todo agent que escreve ou edita código** (`desenvolvedor`, `revisor-codigo`,
`analista-qa`, `mediador-pr`) e ao loop principal. Vale para código de produção, testes, migrations e
scripts.

## 1. O padrão é NÃO comentar

Comentário é dívida: envelhece, mente e some do radar em refactor. Escreva o código de forma que ele se
explique — nome de variável/função claro, função pequena, early return, extração de método/serviço.
Se está sentindo vontade de comentar, primeiro tente **reescrever o código**.

**Nunca comente:**

- o que o código já diz (`// cria o pedido` em cima de `createOrder()`);
- que algo é uma classe, um serviço, um DTO, um getter;
- lógica que qualquer dev competente entende só lendo (um `map`, um `if` óbvio, um guard trivial);
- código morto/comentado — apague, o git guarda o histórico;
- seções decorativas (`// ----- helpers -----`), TODOs genéricos sem dono nem contexto.

## 2. As duas exceções legítimas

Comente **só** nestes dois casos, sempre explicando o **porquê**, nunca o **o quê**, e em 1–3 linhas:

1. **Regra de negócio / restrição de domínio não evidente no código** — ex.: um mínimo cobrado por um
   provedor externo, um comportamento fiscal exigido por lei, uma ordem de status que o parceiro impõe.
2. **Código genuinamente difícil de decifrar** — algoritmo não óbvio, workaround de bug de biblioteca,
   edge case contraintuitivo, race condition tratada de propósito.

## 3. ⛔ NUNCA referencie o fluxo de desenvolvimento com agents

O código vai para o git; **os artefatos do fluxo não vão**. `docs/features/<slug>/` (plano, handoff,
review, critérios, relatórios de teste), cards do ClickUp, wikis, prints, Figma e a conversa com os
agents **não são versionados / não são acessíveis** para quem lê o código depois — dentro ou fora do
time. Um comentário que aponta para eles é uma referência quebrada permanente.

**Proibido em comentário (e em mensagem de commit e docstring):**

- caminhos/artefatos do fluxo: `analyze/plan.md`, `develop/handoff.md`, `review/review.md`,
  `criterios-aceite.md`, `STATE.md`, `docs/features/...`;
- IDs e códigos internos do processo: `DEV-1234`, "card do ClickUp", "conforme a wiki", "print anexado",
  "Figma", "critério 3", "T-06-18", "WR-03", "fase 2", "cenário 1b";
- narração da autoria/etapa: "ajustado no review", "corrigido após o QA", "pedido pelo revisor",
  "conforme discutido", "solicitado na análise", "gerado pelo agent";
- justificativa de edição: "mudado para atender ao plano", "adicionado nesta task".

Se a informação for **realmente** necessária para entender o código, **traga o conteúdo, não o ponteiro**:
escreva a regra de negócio em si (autocontida), sem citar de onde ela veio.

```ts
// ❌ referência quebrada
// Ajustado conforme o critério 4 do plano (docs/features/pix-online/analyze/plan.md) — pedido no review.
if (amount < MIN_FEE) amount = MIN_FEE;

// ✅ a regra, autocontida
// O provedor rejeita cobranças abaixo de R$ 0,30, então o percentual é elevado ao mínimo.
if (amount < MIN_FEE) amount = MIN_FEE;

// ✅ melhor ainda: sem comentário, com o porquê no nome
const chargeableFee = Math.max(calculatedFee, PROVIDER_MIN_FEE);
```

## 4. Onde o contexto do fluxo deve morar

Nada disso se perde — só não vai no código:

- decisões, desvios e pendências → `develop/handoff.md`, `review/review.md`;
- rastreio da tarefa → `STATE.md` e o card do ClickUp;
- o que mudou e por quê, para o time → **mensagem de commit** e descrição da PR (também sem citar
  artefatos não versionados; descreva a mudança em si).
