---
name: revisar-rascunho
description: Faz o double check de todos os arquivos editados na tarefa, corrige o que achar e entrega como PR em rascunho (draft) pelo /tarefa:rascunho, em qualquer projeto. É a mesma releitura do /tarefa:revisar-pronto; a diferença é a entrega, que sobe como rascunho e não faz merge. Lê .claude/comportamento/pronto.md e, quando existe, .claude/comportamento/rascunho.md, dentro do projeto.
disable-model-invocation: false
argument-hint: (sem argumentos)
---

# Revisar e entregar como rascunho

Leia `${CLAUDE_PLUGIN_ROOT}/skills/revisar-pronto/SKILL.md` e conduza a jornada exatamente como ela descreve, com as diferenças abaixo. Lido assim, o arquivo mostra o `${CLAUDE_PLUGIN_ROOT}` sem trocar: ele é a pasta `${CLAUDE_PLUGIN_ROOT}`.

- **Passo 1, "O que reler":** leia também o `rascunho.md` do projeto, como o `/tarefa:rascunho` manda, porque ele prevalece sobre o `pronto.md`.
- **Passos 2 e 3, "A releitura" e "As correções":** iguais.
- **Passo 4, "A entrega":** pelo `/tarefa:rascunho` (`${CLAUDE_PLUGIN_ROOT}/skills/rascunho/SKILL.md`), e não pelo pronto. O resultado da releitura aparece no mesmo lugar.
