---
name: write-tests
description: Escreve testes neste repositório seguindo o setup de testes que ele já usa — validação, mapeamento, handlers de rota da API, camada de dados do front e componentes, com mocks nas bordas. Use quando o usuário pedir "escrever testes", "adicionar testes para X", "cobrir com testes", "testar essa rota/hook/componente".
---

# Escrever testes

Testes alinhados ao setup que o repositório já tem. A regra que vale em qualquer stack: escolha o **nível
mais barato que prova o comportamento**. Teste que exige banco, emulador ou app de pé só quando a própria
infra for o objeto do teste.

<!-- stack:begin test-setup -->
## 0. Descubra o setup

Antes de escrever o primeiro teste, levante no repositório:

- **Framework e config**: `vitest.config.*`, `jest.config.*`, `playwright.config.*`, `pytest.ini` ou
  `[tool.pytest]` no `pyproject.toml`, `go test`, `rspec`, `phpunit.xml` etc. Anote o environment (node,
  jsdom, browser), os aliases de import e os arquivos de setup carregados.
- **Onde os testes moram e como se chamam**: pasta `__tests__/`, `tests/`, `spec/` ou arquivo ao lado do
  código; sufixo `.test`/`.spec`/`_test`.
- **Comandos**: rodar um módulo, um arquivo e a suíte inteira. Procure no `CLAUDE.md`, nos scripts do
  manifesto e no CI.
- **Testes existentes do slice de referência** (o que o `CLAUDE.md` indicar ou o recurso mais completo do
  código). Eles mostram a técnica de mock, os helpers de teste e o que já é coberto. Copie a técnica.
- **Matchers disponíveis**: não use matcher que o setup não carrega (ex.: `toBeInTheDocument` sem
  jest-dom).

## 1. Ordem de prioridade (maior ROI primeiro)

1. **Funções puras**: validação de entrada, mapeamento/normalização de dados, helpers. Sem mock, rápidas,
   alto valor.
2. **Handlers de rota**: validação, autorização, ownership e erro, com a camada de dados e o guard
   mockados.
3. **Camada de dados do front** (hooks, stores, serviços), com o cliente de API mockado.
4. **Componentes**: smoke render e interações-chave, com cliente de API e textos mockados.

## 2. Como escrever cada nível

Para cada nível, abra o teste equivalente do slice de referência e repita a estrutura:

- **Função pura**: chame direto e confira o resultado, incluindo entrada inválida.
- **Handler de rota**: mocke a camada de dados e o guard/middleware com a mesma técnica dos testes de rota
  existentes (o guard mockado injeta o contexto autenticado e executa o handler). Para testar o guard de
  verdade (sem sessão, sem perfil, papel insuficiente), mocke o que o guard consulta em vez do guard.
  Cubra o caminho feliz, o erro de validação, o não encontrado e o recurso de outro dono.
- **Camada de dados do front**: mocke o cliente de API e envolva no provider que a camada exige (cliente
  de cache, store). Confira o resultado lendo o cache ou o estado.
- **Componente**: mocke cliente de API e sistema de textos com a fatia mínima usada; confira que renderiza
  e que a interação principal dispara o que deve.

## 3. Convenções

- **Não** teste implementação de biblioteca — teste o comportamento do **seu** código (validação,
  mapeamento, posse, estados de erro/sucesso).
- Mocke nas **bordas** (cliente de API, autenticação, SDK de provedor, alertas, traduções). Evite mockar
  tudo.
- Respeite a ordem que o framework exige entre declarar o mock e importar o módulo sob teste.
- Controle o retorno do mock por teste, não por arquivo, quando os cenários divergem.
- Nomeie e posicione o arquivo como os testes existentes; rode o módulo e garanta verde antes de concluir.

## 4. Onde rodar

Use os comandos descobertos no passo 0: o do módulo afetado durante o trabalho e o da suíte inteira antes
de concluir. Se o repositório tem um teste que confere cobertura de algo (ex.: todo código de erro tem
texto), rode-o também.
<!-- stack:end test-setup -->
