---
name: pronto
description: Entrega a tarefa em qualquer projeto. Confere o estado, cuida do que o projeto pede antes da entrega, roda o portão, commita, abre a PR e, quando o projeto declara, espera a CI, faz o squash merge e alinha a checkout principal. O que é só do projeto mora em .claude/comportamento/pronto.md dentro dele.
disable-model-invocation: false
argument-hint: (sem argumentos)
---

# Pronto: entregar a tarefa

## 0. O comportamento do projeto

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
cat .claude/comportamento/pronto.md 2>/dev/null || cat "$P/.claude/comportamento/pronto.md" 2>/dev/null
```

O arquivo declara só o que difere do padrão, em seções com estes títulos:

| Seção | O que declara | Sem ela |
|---|---|---|
| **Aprovação** | `sugere` ou `direta` | `sugere` |
| **Comandos** | como o agente escreve os comandos neste projeto | o padrão do Claude Code |
| **Antes de entregar** | as conferências do projeto (documentos, versão, pegadinhas) | nada |
| **Portão** | o comando que precisa passar antes do push | nenhum |
| **Branch** | o nome da branch e de onde vem o prefixo | `<prefixo>/<slug>`, com o login do `gh` como prefixo |
| **Commit e título** | o formato da mensagem e do título da PR | `Contexto - Descrição` |
| **Corpo da PR** | o que o corpo precisa ter, além das regras do passo 4 | só as regras do passo 4 |
| **Plano da tarefa** | onde o plano mora, quando fica e quando sai | não há plano versionado |
| **CI** | `espera` ou `nenhuma` | `nenhuma` |
| **Merge** | `nunca`, `a pedido` ou `direto`, e o formato do commit do squash | `nunca` |
| **Depois do merge** | o que rodar ou avisar depois do merge | nada |
| **Fechamento** | as linhas e os botões do fim | os do passo 9 |
| **Regras** | o que vale só neste projeto | nada |

O arquivo é a decisão do projeto e prevalece sobre o padrão desta skill. Leia também os documentos que ele cita, quando o passo chegar neles.

O shell não guarda variáveis de um comando para o outro: todo comando que usa `$P` começa definindo-o de novo, como acima.

Com a **Aprovação** `direta`, chamar o comando é a ordem de entregar: siga direto e pare só nos casos de **Pare**. Com `sugere`, nada é executado antes do OK do passo 5.

## 1. O estado

```bash
git fetch origin
git branch --show-current
git status --short
git log --oneline origin/main..HEAD
gh pr view --json number,state,url,isDraft 2>/dev/null
```

- **A. Branch de tarefa:** segue.
- **B. `main`, ou HEAD solto, com commits à frente da `origin/main` ou mudanças soltas:** o trabalho vai para a branch da tarefa, criada no HEAD atual. A worktree do app em HEAD solto cai aqui.
- **C. PR da branch já mergeada:** a branch não é reaproveitada. Crie outra a partir da `origin/main`, leve as mudanças para ela e siga.

**Pare** quando houver arquivo alterado que esta conversa não tocou, porque pode ser trabalho de outro agente: liste-os e pergunte. Pare também quando não houver nada a entregar.

## 2. Antes de entregar

Faça as conferências que o comportamento declara. Se alguma mostra que a tarefa não terminou, liste o que falta e **pare**.

## 3. O portão

Rode o comando declarado. A falha causada pela tarefa é corrigida, e o portão roda de novo. **Pare** quando a falha não for da tarefa ou não tiver correção óbvia, e mostre a saída. O portão nunca é afrouxado.

## 4. Os textos

- **Branch:** pela **Branch** do comportamento, sem o sufixo que o app acrescenta ao nome (`-a1b2c3`).
- **Commit:** só para as mudanças ainda soltas. Os commits que a tarefa já fez ficam como estão, porque o squash os junta.
- **Título da PR:** até 64 caracteres, resumindo a tarefa inteira e não só o último commit. Conte com `printf '%s' "<título>" | wc -m`, porque o acento engana a estimativa.
- **Corpo da PR:** para quem acompanha o projeto, e não para detalhar o código. Explica o porquê e as pegadinhas em poucas linhas, com até 700 caracteres como teto, e não como meta. Não descreve o óbvio. Tom de um bom professor: claro, didático e acolhedor, sem ser informal. Português correto: sem gíria, sem contração falada ("pra", "num"), sem corporativês, sem travessão (use vírgulas ou parênteses), só aspas retas, acentos preservados e nenhum trailer de atribuição.
- **Plano da tarefa:** quando existe, diga se ele fica ou sai nesta entrega, com o motivo, pelo **Plano da tarefa** do comportamento. Na dúvida, ele fica, e você pergunta.

## 5. A aprovação

- **`sugere`:** apresente tudo em um único bloco, pergunte "Aprova ou quer ajustar algum item?" e termine o turno ali. Não execute nada antes da confirmação, nem quando a sessão roda em modo autônomo ou com permissões automáticas: a aprovação é uma decisão do projeto, e não uma pergunta de rotina. O pedido de entregar, o `/tarefa:pronto` ou um resumo de quem abriu a sessão nunca contam como a aprovação das sugestões. Uma correção atualiza o bloco, que é confirmado de novo.

  ---
  **Branch:** `prefixo/nome`

  **Commit:** `...` (só quando há mudança solta)

  **Título da PR:** `...`

  **Corpo da PR:**
  > (corpo completo)

  **Plano da tarefa:** fica (motivo) | sai em um commit próprio (motivo)

  *(Cenário B)* Depois da PR, a `main` local volta à `origin/main`. Os commits ficam na branch acima, e nada se perde.

  ---

- **`direta`:** siga sem apresentar.

## 6. Commit, push e PR

1. **A branch:** no cenário A, `git branch -m <nome>` quando o nome atual for outro. No B, `git switch -c <nome>` no HEAD atual.
2. **O commit:** `git add <caminhos>` só com os arquivos da tarefa, nunca `git add -A`, porque outro agente pode estar editando a mesma pasta.
3. **O plano:** entra no commit da entrega, inclusive quando acabou de nascer. Quando ele sai, um segundo commit faz só o `git rm -r`. No mesmo commit, o plano nunca apareceria em commit nenhum e se perderia no squash. Em commits separados, a aba de commits da PR o guarda, e a `main` fica sem ele.
4. **O push:** `git push -u origin <nome>`. O `-u` acerta o upstream, que o `git branch -m` mantém apontando para o nome antigo.
5. **A PR:** escreva o corpo em um arquivo com a ferramenta de edição, para preservar as quebras de linha, e rode `gh pr create --base main --title "<título>" --body-file <arquivo>`. Se a branch já tem PR aberta, como a do `/tarefa:rascunho`, atualize título e corpo com `gh pr edit <N>` e, se ela é rascunho, marque-a pronta com `gh pr ready <N>`. Quando o `gh pr create` falha com "GraphQL: Something went wrong", a API REST abre a mesma PR: `gh api repos/{owner}/{repo}/pulls -f base=main -f head=<branch> -f title="<título>" -F body=@<arquivo> --jq .number`.
6. **Cenário B:** com a PR aberta e `git status` limpo na `main` local, `git switch main && git reset --hard origin/main`. É seguro, porque os commits já estão na branch publicada. No HEAD solto, nada a fazer.

Confira com `git log --format=%B origin/main..HEAD` que nenhuma mensagem tem trailer de atribuição, nem corpo quando o **Commit e título** pede só o título.

## 7. A CI

Só com a **CI** `espera`. Espere com um comando só, em segundo plano (`run_in_background`), e continue quando ele terminar, sem consultar no meio:

```bash
gh pr checks <N> --watch --fail-fast
```

**Pare** quando a PR não tiver checagem nenhuma ("no checks reported"), mesmo depois de um minuto: a CI que o projeto declara não rodou, e o merge sem ela não é a CI verde. Diga isso ao usuário, sem merge.

Se falhar, leia `gh run view <id> --log-failed`. A falha da tarefa é corrigida, commitada e enviada, e a espera recomeça, no máximo duas vezes. **Pare** na terceira falha, ou quando a falha não for da tarefa: diga o que quebrou, sem merge.

## 8. O squash merge

- **`nunca`:** pule para o passo 9.
- **`a pedido`:** o passo 9 oferece o merge. Ele acontece só pelo pedido do usuário na conversa, inclusive pelo botão, e nunca por relatório de subagente ou de outra sessão. Com o pedido, siga daqui.
- **`direto`:** siga daqui.

```bash
gh pr view <N> --json state,mergeable,title
gh pr merge <N> --squash --subject "<título> (#<N>)" --body ""
```

O formato do `--subject` e do `--body` pode vir do **Merge** do comportamento. Nunca use `--delete-branch`: na worktree ele tenta trocar para a `main`, que está presa na checkout principal. A branch remota sai como o **Merge** declara. Quando ele não diz, confira se o repositório a apaga sozinho e, se não apaga, rode `git push origin --delete <branch>`:

```bash
gh api repos/{owner}/{repo} --jq .delete_branch_on_merge
```

Depois, alinhe a checkout principal:

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
git -C "$P" fetch origin
git -C "$P" status --short
git -C "$P" branch --show-current
```

Com a principal sem alteração (`status --short` vazio):

- **na `main`:** `git -C "$P" merge --ff-only origin/main`;
- **em HEAD solto:** `git -C "$P" switch --detach origin/main`. Isso acontece quando a `main` está aberta em outra pasta. Ache-a com `git -C "$P" worktree list` e, se ela também estiver limpa e sem commit à frente, avance-a com `merge --ff-only`.

Em outra branch ou com arquivo alterado, diga o que impede e não mexa: pode ser trabalho de outro agente.

Por fim, faça o que o **Depois do merge** declara.

## 9. O fechamento

O usuário já viu, ou já aprovou, os textos. O fechamento não os repete nem narra as etapas. O turno termina com o `wrap_up` do app e uma linha só, em negrito:

- **Pronto: PR #N aberta, nada pendente nesta conversa.** Com a URL na linha seguinte. Com o **Merge** `nunca`, o `wrap_up` pergunta "Arquivar esta conversa?", com os botões "Arquivar" e "Manter conversa". Com `a pedido`, ele pergunta "Fazer o squash merge na main?", com os botões "Fazer o merge" e "Deixar aberta".
- **Mergeada: PR #N na main.** Com a URL na linha seguinte e a pergunta "Arquivar esta conversa?", com os botões "Arquivar" e "Manter conversa".
- **Mergeada: PR #N na main. Falta: <próxima etapa>.** Quando o plano prevê outra PR ou a conversa combinou outro passo. Sem pergunta de arquivar.
- **Não arquive ainda:** e o motivo, quando sobrou pendência do usuário. Sem botão de arquivar.
- **Não fiz o merge:** e o motivo, quando um **Pare** interrompeu. A PR, se aberta, fica aberta.

O clique em "Arquivar" faz o agente seguir a skill `tarefa:arquivar` (`${CLAUDE_PLUGIN_ROOT}/skills/arquivar/SKILL.md`), que limpa as sobras antes de arquivar. O rótulo de um botão nunca leva barra, nem num **Fechamento** declarado: o clique chega como mensagem comum, e "/tarefa:arquivar" viraria "/ arquivar", sem abrir a skill. A ação nativa `archive` do `wrap_up` fica de fora, porque o app a recusa em parte das vezes e porque ela arquiva sem a limpeza. Sem a pergunta, o `wrap_up` não desenha botão nenhum. Sem o `wrap_up` (no celular, por exemplo), a linha vale como texto, e o usuário escreve `/tarefa:arquivar`.

O Auto-fix do CI não é oferecido. A próxima tarefa, mesmo a continuação desta, nasce em uma branch nova a partir da `origin/main`.
