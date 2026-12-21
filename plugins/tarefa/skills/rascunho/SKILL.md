---
name: rascunho
description: Entrega a tarefa como PR em rascunho (draft), em qualquer projeto. É o /tarefa:pronto inteiro, com a mesma conferência, o mesmo portão e o mesmo cuidado com o plano; a diferença é que a PR sobe como rascunho, para o revisor saber que o merge ainda espera, e o merge não acontece. Lê .claude/comportamento/pronto.md e, quando existe, .claude/comportamento/rascunho.md, dentro do projeto.
disable-model-invocation: false
argument-hint: (sem argumentos)
---

# Rascunho: entregar como PR em rascunho

O rascunho é a entrega quase pronta: em breve a PR é marcada como pronta e pode ser mergeada. Por isso ele faz tudo o que o `/tarefa:pronto` faz, e a única diferença é a PR subir como rascunho, sem merge.

Leia `${CLAUDE_PLUGIN_ROOT}/skills/pronto/SKILL.md` e conduza a jornada exatamente como ela descreve, com as diferenças abaixo. Lido assim, o arquivo mostra o `${CLAUDE_PLUGIN_ROOT}` sem trocar: ele é a pasta `${CLAUDE_PLUGIN_ROOT}`.

## O comportamento do projeto

Leia o `.claude/comportamento/pronto.md`, como o passo 0 do `/tarefa:pronto` manda, e depois o `rascunho.md` da mesma pasta, quando existe:

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
cat .claude/comportamento/rascunho.md 2>/dev/null || cat "$P/.claude/comportamento/rascunho.md" 2>/dev/null
```

O `rascunho.md` declara só o que muda no rascunho em relação ao `pronto.md`, com os mesmos títulos de seção, e prevalece sobre ele.

## As diferenças

- **Passos 1 a 4:** iguais, inclusive as conferências de "Antes de entregar", o portão que trava e a decisão de o plano ficar ou sair.
- **Passo 5, "A aprovação":** no bloco do `sugere`, acrescente a linha **A PR será aberta como rascunho (draft).**
- **Passo 6, "Commit, push e PR":** igual, inclusive o commit que remove o plano quando ele sai. A PR é aberta com `gh pr create --draft --base main`. Se a branch já tem PR, atualize título e corpo, sem `gh pr ready`.
- **Passos 7 e 8, "A CI" e "O squash merge":** não se aplicam. O merge espera a PR ser marcada como pronta (`gh pr ready <N>`, pelo `/tarefa:pronto` ou no GitHub) e então segue o **Merge** do projeto.
- **Passo 9, "O fechamento":** a linha em negrito é **Rascunho: PR #N aberta como rascunho.**, com a URL na linha seguinte. O `wrap_up` pergunta "Arquivar esta conversa?", com os botões "Manter conversa", em primeiro lugar porque a PR ainda vai mudar de estado, e "Arquivar".
