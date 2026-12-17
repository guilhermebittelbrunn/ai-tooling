---
name: new-api-route
description: Cria uma rota HTTP na API seguindo o padrão do repo — validação na borda, guard de autorização, camada de dados e código de erro traduzível. Use quando o usuário pedir "criar/adicionar uma rota/endpoint na API", "expor um recurso na api", ou como passo da skill new-crud. Para o CRUD vertical completo (contrato + app + i18n) use /new-crud.
---

# Nova rota na API

Gera handlers HTTP no padrão do repositório, copiando a forma do slice de referência em vez de inventar uma.

<!-- stack:begin api-layer -->
## 0. Descubra o padrão

- **Slice de referência**: o que o `CLAUDE.md` indicar ou, sem indicação, o recurso mais completo e
  recente do back-end (o que tem validação, autorização, camada de dados e testes). Rota legada que destoa
  dele não é modelo.
- Leia as regras do back-end: `CLAUDE.md` raiz e aninhado, `AGENTS.md`, `.claude/rules/`.
- No slice, anote: onde mora o handler e como a rota é registrada; o wrapper ou middleware de
  autorização; a biblioteca e os helpers de validação; a camada de dados (repositório, model, DAO) e onde
  a normalização acontece; o formato de resposta por operação; o formato de erro; onde o contrato (tipos)
  é declarado.

## 1. Entradas a confirmar com o usuário

- **Recurso** (singular + plural) e onde ele é persistido.
- **Operações**: list / create / get-by-id / update / delete (quais aplicam).
- **Escopo de autorização**: de quem é o recurso (pessoa, conta, organização, projeto) e qual guard o
  protege.
- **Campos** do recurso e seus tipos.

## 2. Passo a passo

Em cada passo, abra o arquivo equivalente do slice e repita a estrutura trocando nomes e campos.

1. **Contrato**: declare os tipos do recurso e dos payloads onde o repositório declara contrato (pacote de
   tipos, SDK, schema). Se o contrato nasce num pacote compartilhado, a API importa de lá.
2. **Validação**: schema de criação (campos obrigatórios) e de atualização (tudo opcional, rejeitando
   objeto vazio), com os helpers de parse e a resposta de erro de validação que o slice usa. Limites em
   constantes.
3. **Normalização**: só se precisar (datas, opcionais). No mesmo lugar em que o slice normaliza.
4. **Camada de dados**: siga a classe/módulo base do repositório; acrescente só as consultas específicas
   (listar por escopo etc.).
5. **Handlers**: coleção (listar + criar) e item (buscar + atualizar + excluir), cada um protegido pelo
   guard do escopo. Corpo lido e validado na borda; PATCH parcial sem campos indefinidos.
6. **Escopo**: recurso de uma pessoa ou de um escopo só é lido pelo filtro desse escopo, em todo handler
   que recebe id. Recurso alheio responde como o repositório responde a "não encontrado".
7. **Respostas e erros**: envelope e status por operação iguais aos do slice. Erro sempre no formato do
   repositório (código estável + status), nunca stack trace.
8. **Códigos de erro → texto**: todo código novo ganha texto para o usuário onde o repositório mapeia
   erro → mensagem. Use a skill [`/i18n-sync`](../i18n-sync/SKILL.md).

## 3. Checklist final

- [ ] Guard aplicado em todos os métodos; autorização não depende só da UI.
- [ ] Validação na borda com os helpers do repositório.
- [ ] Contrato declarado no lugar do repositório e importado de lá.
- [ ] Código de erro novo com texto no mapa de erros (e o teste de cobertura dele passa, se existir).
- [ ] Back-end não importa código de UI.
- [ ] Typecheck e lint do repositório passam no escopo.

> O front consome esta rota **apenas** pela camada que o repositório usa para chamar a API (SDK, cliente,
> serviço). Adicione ou atualize o método correspondente — ver `/new-crud`.
<!-- stack:end api-layer -->
