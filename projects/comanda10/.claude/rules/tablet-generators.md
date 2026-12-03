# Regra global — geradores do `apps/tablet`

Aplica-se a toda tarefa que cria arquivo em `apps/tablet` (loop principal e subagents: `planejador-tarefa`,
`desenvolvedor`, `revisor-codigo`, `analista-qa`).

- **Arquivo novo coberto por um gerador nasce pelo gerador.** Tela cheia, seção, overlay, componente, store,
  schema, helper/util, chamada à API (+ handler MSW e factory) e feature saem de
  `pnpm --filter @comanda10/tablet make:<gerador> -- <respostas por nome>`. Depois do gerador, edite os
  arquivos gerados. Nunca crie esses arquivos com `Write`: o hook `require-tablet-generators.sh` bloqueia e
  devolve o comando certo.
- **O gerador é a base da estrutura.** Ele define a pasta, o nome, o teste ao lado, o registro da rota (objeto de
  rotas e router do domínio em `routes/`) e roda `eslint --fix`. Não mova nem renomeie o que ele criou para
  outro padrão.
- **Padrões que o gerador já aplica e o código mantém** (detalhe no `apps/tablet/AGENTS.md`):
  - rotas em objetos aninhados (`SCREENS.<feature>.<domínio>.<chave>`) e um router por domínio em
    `src/features/<f>/routes/`;
  - chamadas do SDK de uma entidade agrupadas em `api/<entidade>Api.ts`, e os hooks de dados `useList…`,
    `useFind…ById` e `use…Crud` (como no gestão);
  - formulário com `HookForm` + `FormProps` (`onSubmit`, `onCancel`) e campos `HookForm*` sem `control`; botões
    `SaveButton`/`ConfirmButton`/`CancelButton`;
  - erro de mutação com `errorAlert(handleClientError(error))`; 401 nunca tratado por chamada (o `queryClient`
    avisa por `onSessionError`); dado de query com `AsyncContainer` e lista com `AsyncList`;
  - telas em `screens/<domínio>/<página>/` (`catalog/productDetail`), espelhando a rota;
  - props em `interface` estendendo a do componente base; constante da query no arquivo do próprio hook;
    campo de formulário sem `placeholder` usa o `label`; vitrine só em `shared/ui`.
- **Comandos e respostas:** tabela "Geradores" do `apps/tablet/AGENTS.md`. `pnpm --filter @comanda10/tablet
  make` abre o menu com todos.
- **Sem gerador** (mapper, policy, service, hook de feature, `types.ts`, fluxo e2e extra): siga a anatomia do
  `apps/tablet/AGENTS.md` e a árvore de `apps/tablet/docs/structure.md`. Arquivo com teste mora numa pasta com o
  nome dele.
- **Gerador que não serve** (falta um tipo de arquivo, o template ficou errado): ajuste o gerador em
  `apps/tablet/.plop/` na mesma tarefa, em vez de contornar à mão.
