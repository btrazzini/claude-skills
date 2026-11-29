# Comportamento do /tarefa:inicio neste repositório

Este repositório é o próprio plugin `tarefa`, e é público. Uma tarefa aqui muda uma skill, o catálogo ou o README.

## Título da sessão

`<Contexto> · <assunto>`, com o mesmo contexto do título da PR: a skill que muda (`Inicio`, `Pronto`, `Rascunho`, `Arquivar`), `Docs` para o README e a licença, ou `Tarefa` para o que atravessa o plugin inteiro. Exemplos: `Pronto · Aprovação em modo autônomo`, `Docs · Exemplo de comportamento`.

## Leitura

O `SKILL.md` que muda, inteiro, e as skills que dependem dele: o `/tarefa:rascunho` lê o `/tarefa:pronto`, e o fechamento do pronto chama o arquivar. Identifique, em poucas linhas:

- **As seções:** se a mudança cria, renomeia ou tira uma seção do passo 0, a tabela "O que cada arquivo pode declarar" do `README.md` muda junto.
- **Os projetos que usam o plugin:** uma seção nova ou um padrão novo muda o comportamento de quem não declarou nada. Diga o que muda para eles.

## Aprovação

`segue`
