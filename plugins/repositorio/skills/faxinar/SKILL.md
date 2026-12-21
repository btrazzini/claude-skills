---
name: faxinar
description: Faxina faseada e segura do repositório git local (worktrees, branches locais e stashes), com inventário somente leitura, classificação do que pode sair sem perder trabalho e confirmação antes de cada fase. Nunca altera o remoto nem arquivos versionados. O que é só do projeto mora em .claude/comportamento/faxinar.md dentro dele.
disable-model-invocation: false
argument-hint: (sem argumentos)
---

# Faxinar o repositório local

A faxina remove só o que vive na máquina: worktrees, branches locais e stashes. O critério de tudo é um só: **nada sai se for a única cópia de um trabalho**. O remoto, os arquivos versionados, o banco e os containers ficam fora, e o que for achado neles vira sugestão no relatório final.

Ela completa o `/tarefa:arquivar`, quando ele está instalado: o arquivar tira a worktree da própria sessão, já entregue; a faxina varre o repositório inteiro, com o que as outras sessões deixaram.

## 0. O comportamento do projeto e a pasta de trabalho

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
cat "$P/.claude/comportamento/faxinar.md" 2>/dev/null
```

O arquivo declara só o que difere do padrão, em seções com estes títulos:

| Seção | O que declara | Sem ela |
|---|---|---|
| **Base** | a branch remota que conta como entregue | a `origin/HEAD`, ou a `origin/main` |
| **Proteger** | o que nunca sai: uma segunda checkout, worktrees de outra ferramenta, branches de longa duração | nada além das regras abaixo |
| **Limpeza do projeto** | um script do projeto que roda depois das fases, com o caminho a partir de `$P` | nenhum |
| **Regras** | o que vale só neste projeto | nada |

O arquivo é a decisão do projeto e prevalece sobre o padrão desta skill.

**A pasta de trabalho.** Escolha uma pasta para as fotografias e o inventário: a pasta temporária da sessão (o scratchpad), quando existir, ou uma criada com `mktemp -d`. O shell não guarda variáveis de um comando para o outro, então escreva o caminho completo dela em cada comando abaixo, onde aparece `<pasta>`. Faça o mesmo com o `$P`, definindo-o de novo em cada comando que o usa.

## Regras que valem em todas as fases

- **Somente leitura até a confirmação.** Cada fase apresenta o que vai sair, pergunta e só então executa. A aprovação de uma fase não vale para a seguinte.
- **Conte pelo comando, nunca de cabeça.** Todo número dito ao usuário vem de um `wc -l` ou de uma contagem do script. Um "18" que na verdade é 19 mina a confiança na faxina inteira.
- **Fotografia antes de apagar.** No início, salve o estado, para que qualquer branch apagada possa voltar com `git branch <nome> <sha>`:
  ```bash
  git -C "$P" for-each-ref refs/heads --format='%(refname:short) %(objectname)' > "<pasta>/branches-antes.txt"
  git -C "$P" stash list --format='%gd %H %gs' > "<pasta>/stashes-antes.txt"
  ```
- **Squash merge engana o `git branch -d`.** Branch mergeada por squash nunca é ancestral da base, então o `-d` recusa e o `--merged` não a lista. A segurança vem do script (o ponto final da branch contido no ponto final da PR mergeada, ou no remoto), e a remoção usa `-D`.
- **Nunca apague no remoto** (`git push --delete`), nem faça push, commit em arquivo versionado ou checkout na pasta principal sem pedido. Quando a faxina remota fizer sentido, entregue o comando pronto para o usuário rodar.
- **Sessão aberta é trabalho vivo.** Uma worktree com sessão aberta nela fica fora da remoção, mesmo limpa e sem commit. Pergunte ao app: carregue o `mcp__ccd_session_mgmt__list_sessions` pelo `ToolSearch` e veja se alguma sessão não arquivada trabalha naquela pasta. Sem a ferramenta, vale o veredito `RECENTE` do script (mexida há menos de 12 horas). Em qualquer caso, só o usuário libera, confirmando que aquela sessão terminou.
- **O que o comportamento protege nunca entra numa lista de remoção**, nem como sugestão.

## Fase 1: inventário

Rode a partir da pasta principal do repositório, e não de dentro de um worktree. Passe a **Base** como segundo argumento quando o comportamento a declara:

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
cd "$P" && "${CLAUDE_SKILL_DIR}/scripts/inventario.sh" "<pasta>/inventario" > "<pasta>/inventario.tsv"
du -sh "$P/.claude/worktrees" 2>/dev/null
```

O script faz `git fetch --prune`, lê as PRs pelo `gh` quando ele existe e devolve uma linha por item (o cabeçalho do script descreve as colunas). Os vereditos são:

| Veredito | Significado |
|---|---|
| `SEGURO` | Sem alteração pendente, e todo commit já está na base, em uma PR mergeada ou em alguma branch do remoto. |
| `REVISAR` | Há commit ou alteração que pode não existir em outro lugar. |
| `EM_USO` | Branch de um worktree que fica. Sai junto com o worktree, nunca sozinha. |
| `RECENTE` | Worktree mexido há menos de 12 horas. |

Depois, confira as sessões abertas pelo app, como as regras mandam, e tire da lista o que o comportamento protege.

Antes de apresentar, **investigue cada `REVISAR`**, porque o script é conservador:

- Worktree ou branch com commits fora da base e sem PR: procure os títulos dos commits no log da base e nas PRs (`git log origin/main --format='%s' | grep -F "<título>"` e `gh pr list --state all --search "<termo>"`). Trabalho entregue por outra branch, com squash, aparece com o mesmo título e o `(#NNNN)` no fim.
- Alteração não commitada: mostre os arquivos. Pasta não versionada que é dependência gerada (`vendor`, `node_modules`) não é trabalho e permite o `--force`. Arquivo de código modificado é trabalho.
- PR aberta: compare a cópia local com o remoto (`git rev-list --left-right --count origin/<b>...<b>`). Atrás ou igual ao remoto é `SEGURO`.

Apresente o resumo em grupos, com o espaço que cada grupo ocupa, e a recomendação: o que sai, o que fica e por quê. Termine com uma pergunta só.

## Fase 2: worktrees

Para cada worktree aprovado:

```bash
git -C "$P" worktree remove "<caminho>"            # --force só para a sujeira derivável confirmada na fase 1
git -C "$P" branch -D "<branch-do-worktree>"       # só quando o veredito do worktree era SEGURO
git -C "$P" worktree prune
```

Nunca use `rm -rf` na pasta: o git continua registrando o worktree e a branch fica presa a ele. Ao fim, mostre `git worktree list` e o novo `du -sh`.

## Fase 3: branches locais

Apague de uma vez as `SEGURO` aprovadas (`xargs git -C "$P" branch -D < lista`) e confirme o total pelo log de saída. Depois, liste as restantes em uma tabela, separadas em dois grupos, porque a decisão de cada grupo é diferente:

1. **Inteiras no remoto** (`nao_enviados = 0`): apagar a cópia local não perde nada, e o checkout da branch remota a traz de volta.
2. **Só nesta máquina** (`sem_remoto` ou commits não enviados): apagar perde o trabalho. Mostre data, último commit e quanto do conteúdo ainda difere da base, e deixe o usuário escolher uma a uma.

## Fase 4: stashes

Mostre uma tabela com índice, data, branch de origem, tamanho, arquivos principais e o estado da PR da branch de origem, com uma sugestão por linha. É descartável o stash que só guarda artefato de tarefa (plano, progresso), o de branch cancelada ou o que mexe em código que não existe mais na base. Merece olhar o que tem lógica e não aparece na base.

- **Apagar:** guarde os hashes antes (`git rev-parse 'stash@{n}'`) e apague do maior índice para o menor, porque cada `drop` renumera os seguintes.
- **Guardar como branch sem mexer na pasta principal** (o `git stash branch` troca o checkout dela):
  ```bash
  git -C "$P" worktree add -q --detach "<pasta>/stash-wt" "stash@{n}^1"
  git -C "<pasta>/stash-wt" switch -q -c "<nome>"
  git -C "<pasta>/stash-wt" stash apply --index "stash@{n}"
  git -C "<pasta>/stash-wt" add -A
  git -C "<pasta>/stash-wt" commit -q -m "<mensagem no padrão do repositório>"
  git -C "$P" worktree remove "<pasta>/stash-wt"
  git -C "$P" stash drop -q "stash@{n}"
  ```
  Avise que a branch nasce na base antiga do stash, e que retomar o trabalho pede uma branch nova da base atual com `cherry-pick`.

## Fase 5: limpeza do projeto

Só quando o comportamento declara **Limpeza do projeto**. Diga o que o script faz, pergunte e rode. A falha é relatada e não desfaz as fases anteriores.

## Fase 6: relatório

Feche com o que mudou (worktrees, branches e stashes removidos, espaço liberado), onde estão as fotografias de restauração e o que ficou para o usuário decidir. Inclua, como sugestão e sem executar:

- Branches do usuário no remoto com PR fechada ou mergeada, com o comando `git push origin --delete ...` pronto. Só entram as que têm o ponto final igual ao de uma PR, porque a página da PR as restaura. As demais podem ser a única cópia depois da faxina local.
- Sobras versionadas que o repositório tenha (pastas de tarefa concluídas, por exemplo), que viram uma tarefa com branch e PR, e não faxina local.
