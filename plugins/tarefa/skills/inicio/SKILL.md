---
name: inicio
description: Abre uma tarefa de programação em qualquer projeto, ou retoma a que já existe. Alinha a branch com a origin/main, prepara a pasta, lê o que o projeto pede, faz o diagnóstico e escreve o plano antes do código. O que é só do projeto mora em .claude/comportamento/inicio.md dentro dele.
disable-model-invocation: false
argument-hint: <a tarefa, ou o número da issue>
---

# Iniciar uma tarefa

A tarefa é o que veio junto do comando: $ARGUMENTS

Sem tarefa, pergunte em uma linha o que o usuário quer, e nada mais.

## 0. O comportamento do projeto

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
cat .claude/comportamento/inicio.md 2>/dev/null || cat "$P/.claude/comportamento/inicio.md" 2>/dev/null
```

O arquivo declara só o que difere do padrão, em seções com estes títulos:

| Seção | O que declara | Sem ela |
|---|---|---|
| **Ponto de partida** | o que fazer com trabalho de outra tarefa na pasta | dizer o que é e parar |
| **Branch** | o nome da branch e de onde vem o prefixo | `<prefixo>/<slug>`, com o login do `gh` como prefixo |
| **Título da sessão** | o que é o contexto no título da conversa | o contexto do título da PR (passo 4) |
| **Preparar a pasta** | o que a worktree precisa e não está no Git | nada |
| **Issue** | se a tarefa se liga a uma issue, e como | nada |
| **Leitura** | o que ler e o que identificar no diagnóstico | `CLAUDE.md` ou `AGENTS.md` e o código que a tarefa toca |
| **Plano** | onde o plano mora, o formato e quando é obrigatório | só no chat |
| **Aprovação** | `espera` ou `segue` | `espera` |
| **Trabalho** | como conduzir as etapas | commits durante a tarefa, sem push |
| **Fechamento** | como avisar que terminou | o do passo 8 |
| **Regras** | o que vale só neste projeto | nada |

O arquivo é a decisão do projeto e prevalece sobre o padrão desta skill. Leia também os documentos que ele cita, quando o passo chegar neles.

O shell não guarda variáveis de um comando para o outro: todo comando que usa `$P` começa definindo-o de novo, como acima.

## 1. O ponto de partida

```bash
git fetch origin
git status --short
git log --oneline origin/main..HEAD
git worktree list
```

- **Worktree do app com a branch ainda sem commits:** alinhe com `git merge --ff-only origin/main`.
- **Commits ou alterações desta mesma tarefa:** é uma retomada. Continue de onde parou, pelo plano.
- **Commits de outra tarefa:** diga o que é (`gh pr view`). Uma branch já mergeada nunca é reaproveitada, porque com o squash o push nela empilharia commits que já estão na `main`. O que fazer em seguida é o que o **Ponto de partida** declara.
- **Checkout principal:** a branch da tarefa nasce no passo 7, a partir da `origin/main`.

## 2. Preparar a pasta

Só quando o comportamento declara. Os arquivos que faltam na worktree vêm da checkout principal (`$P`), com `cp -n`, para nunca sobrescrever.

## 3. A issue

Só quando o comportamento declara.

## 4. Ler e diagnosticar

Leia só o que a tarefa pede, pela **Leitura** do comportamento. Procure também um plano já existente da tarefa: se houver, leia o progresso e continue da próxima etapa.

Diga o diagnóstico em poucas linhas, com o que a **Leitura** manda identificar. Uma alternativa já recusada nos documentos do projeto não volta ao plano sem um fato novo nomeado.

Com a tarefa entendida, dê o título da conversa com o `mcp__ccd_session_mgmt__set_session_title`, carregada antes pelo `ToolSearch`: `<Contexto> · <assunto>`.

- **O contexto** é o mesmo que vai abrir o título da PR (`Contexto - Descrição`), e o **Título da sessão** do comportamento diz o que ele é no projeto. Mudança nas próprias skills e regras usa `Claude`.
- **O assunto** é curto, com até 40 caracteres, sem verbo no começo e sem o nome do projeto, porque o app já agrupa as conversas por projeto.
- Assim, a conversa "Admin · Ações no topo do card" entrega a PR `Admin - Ações no topo do card`. Uma retomada mantém o título que a conversa já tem, e o `/tarefa:pronto` não mexe nele.

## 5. O plano

Os arquivos criados ou alterados, a ordem e como cada passo é conferido. Uma tarefa de uma linha dispensa plano formal: diga o que vai mudar e siga.

Quando o **Plano** declara um arquivo, escreva-o lá, no formato declarado, e reescreva o progresso a cada etapa concluída, com o estado de hoje, sem acrescentar relato.

## 6. A aprovação

- **`espera`:** apresente o plano e aguarde o OK do usuário antes de escrever qualquer código. Uma correção dele atualiza o plano, que é apresentado de novo.
- **`segue`:** diga o entendimento em poucas linhas (o que muda, onde, quantas etapas e o que fica de fora). Pergunte só o que bloqueia. O resto, decida, anote no plano e mencione.

## 7. A branch

Com o plano aprovado, ou já no começo quando a aprovação é `segue`, deixe a branch no padrão da **Branch**:

- **Na worktree com branch:** `git branch -m <nome>`, quando o nome atual não servir. A pasta mantém o nome dado pelo app, porque movê-la com a sessão aberta quebra o diretório de trabalho.
- **Na worktree em HEAD solto:** `git switch -c <nome>`, no HEAD atual, já alinhado no passo 1.
- **Na checkout principal:** `git switch -c <nome> origin/main`.

## 8. O trabalho e o fechamento

Trabalhe etapa por etapa, pelo **Trabalho** do comportamento. O push e a pull request são do `/tarefa:pronto` e do `/tarefa:rascunho`.

Sem **Fechamento** declarado, quando o trabalho terminar, o turno fecha com o `wrap_up` do app e uma destas linhas, em negrito e sozinha:

- **Terminei. Nada ficou pendente. Pode fechar com /tarefa:pronto ou /tarefa:rascunho.** O `wrap_up` pergunta "Entregamos como pronto ou como rascunho?", com os botões "Entregar pronto" e "Entregar rascunho".
- **Ainda não terminou. Falta:** e no máximo três itens, só o que depende do usuário ou do trabalho, sem pergunta e sem botão.

A primeira linha só vale sem nada pendente, porque a ausência dela é o aviso de que ainda não dá para fechar.

**O botão não leva barra.** O clique manda o rótulo como uma mensagem comum, e não como comando: um rótulo como "Usar /tarefa:pronto" chega partido ("/ pronto") e não abre skill nenhuma. Por isso o rótulo diz a intenção, e o agente segue a skill pelo arquivo: "Entregar pronto" é `${CLAUDE_PLUGIN_ROOT}/skills/pronto/SKILL.md`, e "Entregar rascunho" é `${CLAUDE_PLUGIN_ROOT}/skills/rascunho/SKILL.md`. O clique vale como o comando escrito, com a mesma **Aprovação** do projeto. Um **Fechamento** declarado pelo projeto segue a mesma regra.
