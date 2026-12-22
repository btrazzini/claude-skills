# Comportamento do /tarefa:inicio neste repositório

Este repositório é o catálogo dos plugins `tarefa` e `repositorio`, e é público. Uma tarefa aqui muda uma skill, o catálogo ou a documentação (o `README.md`, o `docs/` e o `plugins/repositorio/README.md`).

## Título da sessão

`<Contexto> · <assunto>`, com o mesmo contexto do título da PR: a skill que muda (`Inicio`, `Pronto`, `Rascunho`, `Revisar`, `Arquivar`, `Arquiteto`, `Sentry`, `Faxinar`), `Docs` para a documentação e a licença, ou o plugin (`Tarefa`, `Repositorio`) para o que atravessa um plugin inteiro. Exemplos: `Pronto · Aprovação em modo autônomo`, `Docs · Exemplo de comportamento`.

## Leitura

O `SKILL.md` que muda, inteiro, e as skills que dependem dele: o `/tarefa:rascunho` lê o `/tarefa:pronto`, o `/tarefa:revisar-pronto` também (cita os números de passo dele), o `/tarefa:revisar-rascunho` lê o revisar-pronto e o rascunho, o fechamento do pronto chama o arquivar, a faxina limpa o que o arquivar deixa, e o `/tarefa:arquiteto` segue a partida do inicio (cita os números de passo dele) e entrega pelo pronto ou pelo rascunho, então uma mudança nos passos do inicio ou na entrega muda o arquiteto junto. O `/tarefa:sentry` também cita os passos do inicio, na correção. Identifique, em poucas linhas:

- **As seções:** se a mudança cria, renomeia ou tira uma seção do passo 0, a tabela de seções muda junto ("O que cada arquivo pode declarar", no `docs/comportamento.md`, para o `tarefa`; a do `plugins/repositorio/README.md` para a faxina).
- **Os projetos que usam o plugin:** uma seção nova ou um padrão novo muda o comportamento de quem não declarou nada. Diga o que muda para eles.

## Aprovação

`segue`
