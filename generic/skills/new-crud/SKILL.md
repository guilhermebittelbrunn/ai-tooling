---
name: new-crud
description: Scaffolda um CRUD vertical completo de um recurso neste repositório, do contrato até a UI — contrato e cliente de API, rotas na API, camada de dados do front, página de lista + formulários de criar/editar e textos de UI. Use quando o usuário pedir "criar um CRUD de X", "adicionar o recurso X de ponta a ponta", "uma tela de listagem + cadastro de X". Segue o slice de referência do repositório.
---

# CRUD vertical completo

Orquestra um recurso de ponta a ponta copiando o **slice de referência** do repositório, camada por
camada. Esta skill compõe [`/new-api-route`](../new-api-route/SKILL.md) (camada API) e
[`/i18n-sync`](../i18n-sync/SKILL.md) (textos de UI).

<!-- stack:begin reference-slice -->
## 0. Descubra o slice e alinhe o recurso

- **Slice de referência**: o que o `CLAUDE.md` indicar ou, sem indicação, o recurso mais completo e
  recente do código (o que atravessa contrato, API, front e textos, com testes). Leia as regras por
  escopo (`CLAUDE.md` aninhados, `AGENTS.md`, `.claude/rules/`).
- Monte o **mapa de arquivos** do slice, uma linha por camada: tipos/contrato, cliente de API, validação,
  camada de dados, handlers, camada de dados do front, validação do formulário, componentes de
  formulário e lista, páginas, registro de rota/navegação, textos, mapa de erros, testes.
- Alinhe com o usuário: nome singular/plural e onde persiste; campos e tipos; escopo de autorização (de
  quem é o recurso); operações (list/create/get/update/delete); se há ativar/desativar (toggle).

> Antes de criar arquivos, **abra cada arquivo do mapa** e use como template. Replique a estrutura, troque
> nomes e campos.

## 1. Contrato

- Tipos do recurso e dos payloads de criação/atualização onde o slice declara os dele.
- Se o front fala com a API por um SDK/cliente, crie os métodos do recurso (listar, buscar por id, criar,
  atualizar, excluir) no mesmo formato e registre-os onde os outros estão registrados.

## 2. Camada API

Siga [`/new-api-route`](../new-api-route/SKILL.md) na íntegra: validação, normalização, camada de dados,
handlers, guard, códigos de erro com texto.

## 3. Camada de dados do front

Espelhe os hooks/stores/serviços do slice:

- Listagem e busca por id, com chave de cache consistente e busca desligada quando falta o id.
- Mutations de criar/atualizar/excluir com o feedback e o tratamento de erro do slice, invalidando ou
  atualizando o cache como ele faz.
- Toggle de ativo, se houver, com a mesma estratégia do slice (ex.: atualização otimista só no cache).

## 4. UI

Espelhe as telas do slice:

- **Validação do formulário** no mesmo padrão, com mensagens vindas do sistema de textos.
- **Campos** com os componentes de formulário compartilhados do repositório.
- **Lista** com o componente de tabela/lista compartilhado (busca, recarregar, vazio).
- **Criar/editar** com os mesmos containers, rodapé e estados de carregamento/erro do slice.
- **Rotas e navegação**: registre a tela onde o repositório registra rotas, títulos e itens de navegação.
  Se houver teste que confere esse registro, ele tem de passar.
- **Textos**: tudo pelo sistema de textos — ver passo 5.

## 5. Textos de UI

Use [`/i18n-sync`](../i18n-sync/SKILL.md): crie as chaves do recurso no mesmo formato do bloco do slice e
garanta o texto de cada código de erro do passo 2. Sem sistema de traduções, siga a regra do `CLAUDE.md`
para texto de UI.

## 6. Fechamento

- Rode os gates estáticos do repositório (lint/format e typecheck dos módulos tocados).
- **Smoke local**: abra as telas de lista/criar/editar o suficiente para saber se o slice está de pé. Não
  guarde screenshot — a validação que vira evidência é do `/test`, que percorre os fluxos de
  lista/criar/editar/excluir/toggle com o `agent-browser` e cobre estados de erro/vazio, responsivo e tema.
  Registre no handoff o que não conseguiu medir, como "a verificar no `/test`".
- Considere chamar o agente **`code-reviewer`** sobre o diff para validar as convenções.

## Checklist final

- [ ] Front chama a API **só** pela camada que o repositório usa para isso; sem chamada HTTP crua nem URL
      hardcoded.
- [ ] Guards na API espelham a autorização; posse checada quando aplicável.
- [ ] Zero string de UI literal; chaves no sistema de textos; códigos de erro com texto.
- [ ] Camada de dados do front no padrão do slice.
- [ ] Componentes compartilhados usados; sem primitivo duplicado.
- [ ] Gates estáticos passam.
<!-- stack:end reference-slice -->
