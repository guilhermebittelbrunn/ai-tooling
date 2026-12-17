---
name: i18n-sync
description: Adiciona, edita ou valida os textos de UI do repositório no sistema de traduções que ele usa, incluindo o texto de cada código de erro da API. Use quando precisar criar textos de UI, adicionar um código de erro novo da API, ou auditar se algum código de erro ficou sem copy. Strings de interface não ficam soltas no código de tela quando o repositório tem sistema de traduções.
---

# Sincronizar traduções

Todo texto visível passa pelo lugar que o repositório definiu para ele: é o que mantém a copy num lugar só
e permite adicionar um idioma depois sem caçar string no código de tela.

<!-- stack:begin i18n -->
## 0. Descubra o sistema de textos

- Leia a regra do `CLAUDE.md` sobre texto de UI (e o `CLAUDE.md` aninhado do front, se houver).
- Procure um sistema de traduções: pacote ou pasta de dicionários, `i18next`, `next-intl`, `react-intl`,
  `vue-i18n`, `gettext`/`.po`, arquivos `locales/` ou `messages/`, Rails `config/locales`.
- Procure o mapa de erros: onde o front transforma o código de erro da API em mensagem para o usuário.
- Anote: idiomas suportados, onde ficam os arquivos, como uma folha nova é ligada ao índice, como a tela
  lê o dicionário e quais checagens existem (typecheck das chaves, teste de cobertura dos códigos de
  erro, extração de chaves).

### Sem sistema de traduções

Não invente um dicionário. Siga a regra do `CLAUDE.md` para texto de UI: onde a copy vive (constantes,
componente, arquivo de conteúdo), em que idioma e com que tom. Se o `CLAUDE.md` não disser nada, mantenha o
texto onde o código vizinho mantém o dele, no idioma da interface, e registre no handoff que o repositório
não tem sistema de traduções. Para códigos de erro da API, siga como o front já mostra erro hoje. Os passos
abaixo que falam de dicionário ficam `N/A`.

## 1. Adicionar/editar chaves de UI

1. **Localize ou crie a folha** sob o caminho que reflete onde o texto aparece, seguindo a estrutura do
   bloco do slice de referência (título, campos, mensagens, tabela).
2. **Adicione a chave em todos os idiomas suportados**, com nome estável e descritivo
   (`messages.created`, `fields.name.label`).
3. **Ligue a folha nova** ao índice do dicionário, como as outras folhas estão ligadas.
4. Na tela, a variável que guarda a fatia do dicionário tem nome descritivo, nunca `t`/`d` (salvo
   convenção do repositório, como o `t()` do i18next).
5. Mensagens de validação vêm do dicionário, injetadas no schema, em vez de texto fixo.

## 2. Adicionar código de erro da API

Quando a API passar a responder um código de erro novo:

1. Abra o mapa de erros.
2. Adicione a chave com uma frase que diga ao usuário o que aconteceu e, se der, o que fazer.
3. Se o front já traduz código → texto por esse mapa, não precisa mudar a tela.

## 3. Validar

Rode as checagens descobertas no passo 0: typecheck do pacote de traduções e de quem lê as chaves, teste
de cobertura dos códigos de erro, extração de chaves faltantes. Sem checagem automática, confira à mão que
cada chave usada existe em todos os idiomas.

## Checklist final

- [ ] Chave nova em todos os idiomas, na folha da área (ou texto no lugar que o `CLAUDE.md` define, sem
      sistema de traduções).
- [ ] Folha nova ligada ao índice.
- [ ] Código de erro novo da API com texto no mapa de erros.
- [ ] Nenhuma string literal de UI ficou no código de tela, se o repositório tem sistema de traduções.
- [ ] As checagens do repositório passam.
<!-- stack:end i18n -->
