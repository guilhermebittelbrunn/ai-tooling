# Regra global — testes do `apps/tablet`

Aplica-se a toda tarefa que mexe em `apps/tablet` (loop principal e subagents).

- **Quem desenvolve não roda os testes do tablet.** Durante o desenvolvimento (loop principal, `desenvolvedor`
  e `/develop`) e a revisão (`revisor-codigo` e `/review`), rode só:
  - `pnpm --filter @comanda10/tablet type-check`
  - `pnpm --filter @comanda10/tablet lint` (ou `lint:fix`)
- **Proibido nessas etapas:** `test`, `test:watch`, `test:integration`, `test:all`, `test:coverage`, `verify`
  (inclui os testes), `e2e`, `e2e:flow`, `maestro` e `jest`/`npx jest` direto. A suíte é lenta e prolonga o
  desenvolvimento.
- **Os testes continuam sendo escritos.** A matriz de testes do `apps/tablet/AGENTS.md` vale normalmente:
  `.spec`, `.test.tsx` e fluxo e2e nascem junto do código, pelo gerador. Só a execução sai do desenvolvimento.
- **Quem roda:** o `/test` (`analista-qa`) ou a pessoa, manualmente. Ao entregar, liste os testes criados ou
  alterados (no handoff ou na resposta) e o comando para rodá-los, ex.:
  `pnpm --filter @comanda10/tablet test:all --findRelatedTests <arquivos>`.
- Se a pessoa pedir explicitamente para rodar os testes, rode.
