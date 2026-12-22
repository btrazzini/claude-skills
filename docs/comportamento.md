# O comportamento de cada projeto

Como um projeto diz às skills o que é só dele, o que cada arquivo pode declarar e como mudar o próprio plugin. O porquê de tudo isso está em [`crencas.md`](crencas.md).

## O ciclo de uma tarefa

As skills seguem a ordem de uma tarefa, a da tabela de [comandos do README](../README.md#os-comandos). Em cada passo, o que muda de um projeto para outro é uma seção do arquivo dele:

- **Ao abrir,** o `/tarefa:inicio` alinha a branch com a `origin/main`, prepara a pasta, lê o que o projeto manda ler e escreve o plano. Se ele espera o seu OK ou segue direto é a **Aprovação**. A conversa ganha um título como `Admin · Ações no topo do card`.
- **Ao entregar,** o `/tarefa:pronto` roda o **Portão**, abre a PR e, quando o **Merge** deixa, faz o squash merge e alinha a pasta principal. O `/tarefa:rascunho` faz o mesmo, mas a PR sobe como rascunho, para o revisor saber que o merge ainda espera.
- **Ao entregar com releitura,** o `/tarefa:pronto-revisar` e o `/tarefa:rascunho-revisar` releem antes todos os arquivos editados, corrigem o que acharem e seguem para a entrega de mesmo nome. Eles não têm arquivo próprio: valem o `pronto.md` e o `rascunho.md`.
- **Ao fechar,** o `/tarefa:arquivar` confere se nada ficou sem entregar, roda a **Limpeza** do projeto, remove a worktree e a branch já entregues e arquiva a conversa.

Quando o trabalho é uma área inteira, o `/tarefa:arquiteto` faz o papel do inicio e entrega pelo pronto ou pelo rascunho. Ele tem documento próprio: [`arquiteto.md`](arquiteto.md).

Quando a tarefa nasce de um erro de produção, o `/tarefa:sentry` investiga o erro no Sentry, pelo MCP do Sentry, e a correção segue o inicio. Escrever no Sentry (resolver, atribuir, ignorar) depende da **Escrita** do projeto.

## Onde mora cada coisa

```
este repositório                                  cada projeto
  .claude-plugin/marketplace.json  catálogo         .claude/comportamento/
  plugins/tarefa/                                     inicio.md    o que é do projeto ao abrir
    .claude-plugin/plugin.json                        pronto.md    ao entregar (e em rascunho)
    skills/inicio/SKILL.md   ──lê no passo 0──▶       rascunho.md  só o que muda no rascunho
    skills/pronto/SKILL.md                            arquivar.md  a limpeza do projeto
    skills/rascunho/SKILL.md                          arquiteto.md o que é do projeto numa rodada
    skills/pronto-revisar/SKILL.md                    sentry.md    a organização e as pistas do Sentry
    skills/rascunho-revisar/SKILL.md
    skills/arquivar/SKILL.md
    skills/arquiteto/SKILL.md
    skills/sentry/SKILL.md
```

Cada skill começa lendo o comportamento da pasta da sessão e, se ela ainda não o tem, o da pasta principal do repositório. Por isso, uma sessão aberta dentro da worktree da tarefa lê o comportamento daquela branch.

## O que cada arquivo pode declarar

**O arquivo declara só o que difere do padrão.** Tudo o que ele não diz segue a skill, e um projeto sem arquivo nenhum recebe o padrão mais cauteloso.

| Skill | Seções | Padrão sem a seção |
|---|---|---|
| `inicio` | Ponto de partida, Branch, Título da sessão, Preparar a pasta, Issue, Leitura, Plano, Aprovação (`espera` ou `segue`), Trabalho, Fechamento, Regras | branch `<prefixo>/<slug>`, plano só no chat, espera o OK |
| `pronto` | Aprovação (`sugere` ou `direta`), Comandos, Antes de entregar, Portão, Branch, Commit e título, Corpo da PR, Plano da tarefa, CI, Merge (`nunca`, `a pedido` ou `direto`), Depois do merge, Fechamento, Regras | sugere, sem portão, sem CI, sem merge |
| `rascunho` | as mesmas do `pronto`, só com o que muda | segue o `pronto.md` |
| `arquivar` | Limpeza, Sessões velhas, Regras | `git worktree prune` e a remoção da worktree entregue |
| `arquiteto` | Fundamentos, Contextos, Donos das peças, Fundação, Áreas, Ângulos, Verificação, Executor, Entrega, Regras | o `CLAUDE.md` como fundamento, um contexto só, os ângulos da skill, o Portão do `pronto.md` como verificação, os subagentes da sessão e uma PR única |
| `sentry` | Organização, Busca, Pistas, Ruído, Escrita (`confirma` ou `nunca`), Regras | descobre a organização, lista `is:unresolved` pelos mais frequentes e só escreve no Sentry com o OK |

A tabela completa, com o que cada seção quer dizer, está no passo 0 de cada `SKILL.md`. A do `/repositorio:faxinar` está no [README do plugin](../plugins/repositorio/README.md).

## Um exemplo

Um `pronto.md` de um projeto que entrega direto:

```markdown
## Aprovação

`direta`

## Portão

`composer qa`, que roda o estilo, a análise estática e os testes.

## Merge

`direto`, com `--subject "<título> (#<N>)" --body ""`.

## Depois do merge

Se a PR trouxe migration, avise que o banco local pede `artisan migrate`.
```

Este repositório também usa o próprio plugin: o comportamento dele está em [`.claude/comportamento/`](../.claude/comportamento/), e cada mudança nas skills é entregue com o `/tarefa:pronto`.

## Mudar o plugin

1. Edite a skill em `plugins/<plugin>/skills/`.
2. Teste sem instalar: `claude --plugin-dir <este repositório>/plugins/<plugin>`.
3. Entregue com o `/tarefa:pronto`, que valida com `claude plugin validate .`, abre a PR e faz o squash merge na `main`.
4. Atualize a instalação:
   ```bash
   claude plugin marketplace update btrazzini
   claude plugin update tarefa@btrazzini
   claude plugin update repositorio@btrazzini
   ```

**O `plugin.json` não tem `version`, de propósito:** cada push conta como versão nova. A mudança vale nas sessões abertas depois.

Um plugin novo entra como pasta irmã em `plugins/`, com o próprio `plugin.json`, e uma linha no `marketplace.json`.

## Limites conhecidos

- **Só onde o plugin está instalado.** A instalação de usuário vale para a máquina em que foi feita. Para as sessões na nuvem (claude.ai/code), o plugin precisa ser adicionado à conta em claude.ai/customize/plugins.
- **O catálogo tem um nome fixo.** Os comandos de instalação usam o catálogo `btrazzini`. Quem fizer um fork e quiser publicar o próprio catálogo troca o `name` do `.claude-plugin/marketplace.json` e, nos comandos, o `btrazzini` pelo nome novo e pelo endereço do fork.
- **O comando chama pelo prefixo.** As skills são `/tarefa:inicio`, `/tarefa:pronto` e assim por diante. Um projeto que ainda tem skills próprias com os mesmos nomes (`/pronto`, `/inicio`) continua com elas funcionando lado a lado, e os documentos dele podem ainda citar os nomes antigos.
- **Uma mensagem de outra sessão não abre a skill.** As skills só começam quando a pessoa escreve o comando. Para pedir a uma sessão que rode uma delas, mande o caminho do `SKILL.md` instalado, em `~/.claude/plugins/cache/btrazzini/tarefa/<versão>/skills/`.
- **O modo autônomo puxa para seguir direto.** Em modo autônomo ou com permissões automáticas, uma sessão tende a não parar na aprovação. A regra é explícita na skill; se ainda assim ela seguir, a regra precisa ficar mais firme.
- **A limpeza do projeto pode pedir permissão.** Um script de limpeza rodado pelo `/tarefa:arquivar` passa pelas permissões da sessão. Para ele rodar sem perguntar, libere o comando nas permissões do projeto.
