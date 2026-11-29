# Comportamento do /tarefa:inicio neste repositório

Este repositório é o catálogo dos plugins `tarefa` e `repositorio`, e é público. Uma tarefa aqui muda uma skill, o catálogo ou o README.

## Título da sessão

`<Contexto> · <assunto>`, com o mesmo contexto do título da PR: a skill que muda (`Inicio`, `Pronto`, `Rascunho`, `Arquivar`, `Faxinar`), `Docs` para o README e a licença, ou o plugin (`Tarefa`, `Repositorio`) para o que atravessa um plugin inteiro. Exemplos: `Pronto · Aprovação em modo autônomo`, `Docs · Exemplo de comportamento`.

## Leitura

O `SKILL.md` que muda, inteiro, e as skills que dependem dele: o `/tarefa:rascunho` lê o `/tarefa:pronto`, o fechamento do pronto chama o arquivar, e a faxina limpa o que o arquivar deixa. Identifique, em poucas linhas:

- **As seções:** se a mudança cria, renomeia ou tira uma seção do passo 0, a tabela de seções do `README.md` muda junto ("O que cada arquivo pode declarar" para o `tarefa`, a da seção do `repositorio` para a faxina).
- **Os projetos que usam o plugin:** uma seção nova ou um padrão novo muda o comportamento de quem não declarou nada. Diga o que muda para eles.

## Aprovação

`segue`
