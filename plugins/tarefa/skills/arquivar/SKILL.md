---
name: arquivar
description: Fecha a sessão sem deixar sobras, em qualquer projeto. Confere se nada ficou sem entregar, roda a limpeza que o projeto declara e arquiva a conversa. Use quando o usuário pedir para arquivar, inclusive pelo botão "Arquivar" do fechamento do /tarefa:pronto e do /tarefa:rascunho. Remove a worktree e a branch da sessão quando já foram entregues.
disable-model-invocation: false
argument-hint: (sem argumentos)
---

# Arquivar: fechar a sessão sem deixar sobras

O pedido do usuário é a confirmação da limpeza, porque ela só tira o que já foi entregue ou se refaz sozinho. Siga nesta ordem.

## 0. O comportamento do projeto

O comportamento vem desta pasta e, quando ela não o tem, da checkout principal. Os scripts da limpeza rodam sempre da principal, porque o branch da sessão pode ser anterior a eles:

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
cat .claude/comportamento/arquivar.md 2>/dev/null || cat "$P/.claude/comportamento/arquivar.md" 2>/dev/null
```

O arquivo pode declarar três coisas, cada uma em uma seção com este título:

- **Limpeza:** o comando que tira as sobras (branches mergeadas, worktrees, caches), com o caminho a partir de `$P`.
- **Sessões velhas:** o comando que lista as sessões arquivadas do repositório que já podem sair, e o motivo a dar.
- **Regras:** o que vale só neste projeto e prevalece sobre as regras gerais do fim desta skill.

Sem o arquivo, ou sem uma das seções, vale o padrão de cada passo abaixo. Siga o que o arquivo declara: ele é a decisão do projeto.

O shell não guarda variáveis de um comando para o outro: todo comando que usa `$P` começa definindo-o de novo, como acima.

## 1. As pendências

```bash
git status --porcelain
git log --oneline @{u}..HEAD 2>/dev/null || git log --oneline origin/main..HEAD
git rev-parse HEAD
gh pr list --head "$(git branch --show-current)" --state merged --json headRefOid --jq '.[].headRefOid'
```

Uma alteração sem commit ou um commit sem push mantêm a conversa aberta, porque esse trabalho só existe nesta pasta. O turno termina com uma linha em negrito, **Não arquive ainda:**, e o que sobrou, sem botão de arquivar.

Os commits listados não contam quando o `HEAD` é o commit de uma pull request mergeada, porque o squash merge os deixa fora da `main`. Uma pull request aberta não impede: o branch está no GitHub, e a conversa volta pela lista de arquivadas se a revisão pedir ajuste.

## 2. As sessões velhas

Só quando o comportamento declara **Sessões velhas**. Rode o comando declarado. Se ele listar sessões, passe as 25 primeiras ao `mcp__ccd_session_mgmt__delete_session`, carregada antes pelo `ToolSearch`, com o motivo declarado. O app mostra um cartão ao usuário, e é ele quem aprova. As outras ficam para a próxima vez. Se o usuário recusar o cartão, ou a ferramenta não existir, siga para o passo 3.

Sem a seção, pule este passo.

## 3. As sobras

Com **Limpeza** declarada, rode o comando, com o `$P` definido nele. Sem ela, rode só o que é seguro em qualquer repositório:

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
git -C "$P" worktree prune
```

e diga que o projeto não declara uma limpeza própria.

A falha da limpeza é relatada e não impede o arquivamento, porque a próxima rodada retoma o que ficou.

## 4. A worktree da sessão

Com ou sem **Limpeza** declarada, a worktree desta sessão sai quando já foi entregue. O script do projeto costuma preservá-la, porque a sessão ainda está viva nela. Ela sai só com as três condições, conferidas no passo 1:

- a sessão roda em uma worktree, e não na checkout principal (`git rev-parse --git-dir` é diferente do `--git-common-dir`);
- o `HEAD` é o commit de uma pull request mergeada da branch;
- não há alteração sem commit (`git status --porcelain` vazio).

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
W="$(git rev-parse --show-toplevel)"
B="$(git branch --show-current)"
git -C "$P" worktree remove "$W" && { [ -z "$B" ] || git -C "$P" branch -D "$B"; }
```

Sem `--force`: se o git recusar, a worktree fica, e o aviso diz por quê. Se faltar uma das condições, ela também fica. A branch sai com `-D` porque o squash deixa os commits fora da `main`, e a pull request mergeada no mesmo commit prova que nada se perde. Depois disso, a pasta da sessão não existe mais: nenhum comando de shell vem depois, só o arquivamento.

## 5. Arquivar

Diga em uma ou duas linhas o que saiu e o que ficou. Depois chame `mcp__ccd_session_mgmt__archive_session` com `session_id: "self"`, carregada antes pelo `ToolSearch`. Ela vem por último, porque encerra a conversa. Fora do app, ou com a chamada recusada, diga que a limpeza terminou e que o arquivamento fica com o usuário.

## Regras gerais

- **O histórico de conversas nunca é apagado pelo agente.** O `~/.claude/projects` guarda a memória do agente e as conversas de outros projetos, e a lista de arquivadas do app depende dele.
- **A memória do agente nunca sai**, nem a sessão em uso.
- **As outras pastas de worktree ficam com o app,** que as guarda para reaproveitar e as remove sozinho. Só a da própria sessão sai, e só entregue (passo 4). Um worktree sem pull request mergeada ou com alteração sem commit sempre fica.
- **As branches remotas ficam com o GitHub.** As sem pull request podem ser trabalho em andamento de outra pessoa.
- **A branch removida volta pelo `gh pr checkout <número>`,** e é por ele que se retoma uma sessão antiga que ficou sem a branch local.
