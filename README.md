# claude-skills

**Escreva `/tarefa:inicio` em qualquer projeto. O jeito de trabalhar é o mesmo em todos, e o que é de cada projeto fica nele.**

Este repositório é um catálogo de plugins do Claude Code, com dois plugins:

- **`tarefa`** cuida do ciclo de uma tarefa de programação: abrir com o plano certo, entregar a PR do jeito que o projeto pede, guardar em rascunho quando ainda não é a hora do merge e fechar a conversa sem deixar sobras. Para o trabalho que pega uma área inteira, ele conduz uma rodada de arquiteto.
- **`repositorio`** cuida da manutenção do repositório local: a faxina de worktrees, branches e stashes que as tarefas deixaram, sem perder trabalho.

A maior parte deste README fala do `tarefa`. O `repositorio` tem a sua seção, mais abaixo.

## O problema

Quem trabalha em vários projetos com o Claude Code acaba escrevendo as mesmas skills em cada um: uma para abrir a tarefa, uma para entregar, uma para arquivar. Cada cópia nasce de outra, evolui por conta própria e, com o tempo, elas divergem.

O que se aprende em um projeto não chega aos outros. Uma correção para um erro do `gh`, um cuidado com a contagem de caracteres do título, um botão que não aparecia no fechamento: cada lição fica presa na cópia onde aconteceu, e o mesmo erro volta no projeto vizinho.

## A motivação

Os projetos não são iguais, e nem devem ser. Um pede aprovação antes de abrir a PR; outro entrega e faz o merge sozinho; outro guarda credenciais e nunca pode mostrar o conteúdo de um arquivo. Uma skill única, copiada para todos, apagaria essas diferenças. Cópias separadas espalham as lições.

O que se quer é as duas coisas ao mesmo tempo: um fluxo só, melhorado em um lugar, e o direito de cada projeto decidir como esse fluxo se comporta nele.

## A solução

Separar o que é igual do que é de cada projeto:

- **O fluxo mora aqui**, num plugin instalado uma vez por máquina e atualizado com um comando.
- **O comportamento mora no projeto**, em `.claude/comportamento/<skill>.md`, versionado junto com o código e mudado pela PR do próprio projeto.

Cada skill começa lendo esse arquivo. Ele declara só o que difere do padrão, e a decisão do projeto prevalece.

## O ciclo

Quatro skills, na ordem em que uma tarefa acontece:

1. **Abra.** O `/tarefa:inicio` alinha a branch com a `origin/main`, prepara a pasta, lê o que o projeto manda ler, faz o diagnóstico e escreve o plano. Conforme o projeto, ele espera o seu OK antes do código ou segue direto. A conversa ganha um título como `Admin · Ações no topo do card`.
2. **Entregue.** O `/tarefa:pronto` confere se a tarefa terminou, roda o portão do projeto, commita, abre a PR e, quando o projeto deixa, faz o squash merge e alinha a pasta principal.
3. **Ou guarde em rascunho.** O `/tarefa:rascunho` faz exatamente o mesmo que o pronto, mas a PR sobe como rascunho, para o revisor saber que o merge ainda espera.
4. **Feche.** O `/tarefa:arquivar` confere se nada ficou sem entregar, roda a limpeza do projeto, remove a worktree e a branch já entregues e arquiva a conversa.

Quando o trabalho é uma área inteira (as telas de um assunto, uma pasta, um fluxo que cresceu sem plano), o `/tarefa:arquiteto` abre a tarefa como o inicio, mas no lugar do plano faz uma rodada:

- um time de subagentes audita a área por ângulos (camadas, desenho, o navegador, o crescimento, a segurança);
- o contrato, com as decisões numeradas, espera o seu OK antes do código, sempre;
- a execução sai em commits de uma PR só, com cada diff lido antes do commit;
- a verificação termina com uma revisão de contexto novo do diff inteiro e o confronto do contrato com o diff;
- o que ficou de fora vira issue, com a ordem em que elas devem ser feitas.

A entrega é pelo `/tarefa:pronto` ou pelo `/tarefa:rascunho`, como você escolher. O que a rodada ensina sobre conduzir uma rodada mora em `~/.claude/arquiteto/aprendizados.md`, fora dos projetos, e vale para todos.

## No que ele acredita

- **O projeto decide.** Se a entrega pede aprovação, se o merge é automático, qual comando é o portão: tudo isso é do projeto. *Por quê:* a regra de um projeto deve mudar pela revisão de quem cuida dele, e não por uma atualização de fora.
- **Sem arquivo, o mais cauteloso.** Um projeto que ainda não declarou nada recebe o padrão que sugere, espera o OK e não faz merge. *Por quê:* o erro de esperar demais custa um clique; o de fazer merge sem querer custa um revert.
- **A aprovação é de quem pediu, mesmo em modo autônomo.** Quando o projeto pede aprovação, a skill termina o turno na pergunta. O pedido de entregar, ou o resumo de quem abriu a sessão, nunca conta como aprovação.
- **Uma tarefa, uma branch, um squash.** A branch nasce da `origin/main`, nunca é reaproveitada depois do merge e vira um commit só na `main`. O título é `Contexto - Descrição`, até 64 caracteres, sem prefixo de tipo como `Feat:` ou `Fix:`.
- **O título da conversa anuncia a PR.** A conversa se chama `<Contexto> · <assunto>`, com o mesmo contexto que vai abrir o título da PR. *Por quê:* na lista de conversas, dá para saber de que parte do projeto cada uma trata sem abri-la.
- **O plano fica na PR, não na `main`.** O plano entra no commit da entrega e, na última PR, sai num commit próprio. *Por quê:* a aba de commits da PR guarda o que foi planejado, e a `main` não acumula planos que já acabaram.
- **O portão não se afrouxa.** A falha causada pela tarefa é corrigida; a que não é dela para tudo e é mostrada a quem pediu.
- **A conferência é local.** O padrão não espera CI: o portão de cada projeto roda na própria sessão, antes do push.
- **Quem audita não recebe o veredito de antes.** O arquiteto não guarda dossiê da área, e os auditores não leem as conclusões de rodadas anteriores. *Por quê:* quem recebe um veredito volta confirmando, e o defeito que a rodada anterior não viu continua escondido. O que passa de uma rodada para a outra são os documentos da área, escritos como decisão do projeto.
- **Sigilo quando o projeto pede.** Um projeto pode declarar que o conteúdo dos arquivos nunca aparece, nem no chat, nem no commit, nem na PR, e as conferências passam a usar só os nomes.

## O que ele não é

- **Não é uma CI.** Ele roda na sua sessão, com o portão que o projeto declara.
- **Não substitui o `CLAUDE.md`.** As regras gerais de cada projeto continuam lá; o comportamento só diz como estas skills se encaixam nelas.
- **Não decide pelo projeto.** Ele não muda a política de merge nem a de aprovação de ninguém: lê e segue.

## Uma tarefa com o plugin

Num projeto que pede aprovação:

> **Você:** /tarefa:inicio os cards do mapa precisam das ações no topo
>
> **Claude:** É do painel, então o contexto é `Admin`. Mexe nas views do painel e no JavaScript do mapa, e as classes que o script lê precisam ficar. O plano tem três passos: (…). Aprova?
>
> **Você:** Aprovo.
>
> *(o trabalho acontece; a conversa já se chama "Admin · Ações no topo do card")*
>
> **Claude:** **Terminei. Nada ficou pendente. Pode fechar com /tarefa:pronto ou /tarefa:rascunho.**
>
> **Você:** /tarefa:pronto
>
> **Claude:** **Branch:** `fulano/acoes-no-topo-do-card` · **Título da PR:** `Admin - Ações no topo do card` · **Corpo:** (…). Aprova ou quer ajustar algum item?

Num projeto que entrega direto, o mesmo `/tarefa:pronto` não pergunta nada: roda o portão, abre a PR e faz o merge, porque é isso que o comportamento dele declara.

## Começar, em três passos

1. **Instale o plugin**, uma vez por máquina:
   ```bash
   claude plugin marketplace add btrazzini/claude-skills
   claude plugin install tarefa@btrazzini --scope user
   claude plugin install repositorio@btrazzini --scope user   # opcional: a faxina
   ```
   No app do Claude, também dá pelo botão `+` ao lado do campo de mensagem, em "Add plugins".
2. **Declare o comportamento do projeto**, em `.claude/comportamento/inicio.md`, `pronto.md` e `arquivar.md` (o `rascunho.md` é opcional). Escreva só o que difere do padrão, com os títulos de seção que o passo 0 de cada skill lista. O `arquiteto.md` também é opcional.
3. **Use.** `/tarefa:inicio <a tarefa>` para abrir, `/tarefa:arquiteto <a área>` para uma área inteira, `/tarefa:pronto` ou `/tarefa:rascunho` para entregar, `/tarefa:arquivar` para fechar.

## Como funciona, em detalhe

Daqui para baixo, a mecânica.

```
este repositório                                  cada projeto
  .claude-plugin/marketplace.json  catálogo         .claude/comportamento/
  plugins/tarefa/                                     inicio.md    o que é do projeto ao abrir
    .claude-plugin/plugin.json                        pronto.md    ao entregar (e em rascunho)
    skills/inicio/SKILL.md   ──lê no passo 0──▶       rascunho.md  só o que muda no rascunho
    skills/pronto/SKILL.md                            arquivar.md  a limpeza do projeto
    skills/rascunho/SKILL.md                          arquiteto.md o que é do projeto numa rodada
    skills/arquivar/SKILL.md
    skills/arquiteto/SKILL.md
```

Cada skill começa lendo o comportamento da pasta da sessão e, se ela ainda não o tem, o da pasta principal do repositório. Por isso, uma sessão aberta dentro da worktree da tarefa lê o comportamento daquela branch.

### O que cada arquivo pode declarar

| Skill | Seções | Padrão sem a seção |
|---|---|---|
| `inicio` | Ponto de partida, Branch, Título da sessão, Preparar a pasta, Issue, Leitura, Plano, Aprovação (`espera` ou `segue`), Trabalho, Fechamento, Regras | branch `<prefixo>/<slug>`, plano só no chat, espera o OK |
| `pronto` | Aprovação (`sugere` ou `direta`), Comandos, Antes de entregar, Portão, Branch, Commit e título, Corpo da PR, Plano da tarefa, CI, Merge (`nunca`, `a pedido` ou `direto`), Depois do merge, Fechamento, Regras | sugere, sem portão, sem CI, sem merge |
| `rascunho` | as mesmas do `pronto`, só com o que muda | segue o `pronto.md` |
| `arquivar` | Limpeza, Sessões velhas, Regras | `git worktree prune` e a remoção da worktree entregue |
| `arquiteto` | Fundamentos, Contextos, Donos das peças, Fundação, Áreas, Ângulos, Verificação, Executor, Entrega, Regras | o `CLAUDE.md` como fundamento, um contexto só, os ângulos da skill, o Portão do `pronto.md` como verificação, os subagentes da sessão e uma PR única |

A tabela completa, com o que cada seção quer dizer, está no passo 0 de cada `SKILL.md`.

### Um exemplo de comportamento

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

Tudo o que o arquivo não diz segue o padrão da skill.

Este repositório também usa o próprio plugin: o comportamento dele está em [`.claude/comportamento/`](.claude/comportamento/), e cada mudança nas skills é entregue com o `/tarefa:pronto`.

### Mudar o plugin

1. Edite a skill em `plugins/<plugin>/skills/`.
2. Teste sem instalar: `claude --plugin-dir <este repositório>/plugins/<plugin>`.
3. Entregue com o `/tarefa:pronto`, que valida com `claude plugin validate .`, abre a PR e faz o squash merge na `main`.
4. Atualize a instalação:
   ```bash
   claude plugin marketplace update btrazzini
   claude plugin update tarefa@btrazzini
   claude plugin update repositorio@btrazzini
   ```
   O `plugin.json` não tem `version` de propósito: cada push conta como versão nova. A mudança vale nas sessões abertas depois.

Um plugin novo entra como pasta irmã em `plugins/`, com o próprio `plugin.json`, e uma linha no `marketplace.json`.

## O plugin `repositorio`

Com o tempo, um repositório acumula o que as tarefas deixam: worktrees de sessões que acabaram, branches já mergeadas por squash, stashes esquecidos. O `/tarefa:arquivar` limpa a worktree da própria sessão; o `/repositorio:faxinar` varre o resto.

A faxina segue um critério só: **nada sai se for a única cópia de um trabalho.** Ela anda em fases, cada uma com a sua confirmação:

1. **Inventário**, somente leitura: um script classifica cada worktree, branch e stash como `SEGURO`, `REVISAR`, `EM_USO` ou `RECENTE`. Ele entende squash merge, comparando a ponta da branch com a da PR mergeada, e o que é duvidoso é investigado antes de ir para a lista.
2. **Worktrees**, 3. **branches locais** e 4. **stashes**: o que você aprovar sai, com uma fotografia das referências antes, para qualquer branch poder voltar.
5. **A limpeza do projeto**, quando ele declara um script próprio.
6. **Relatório**, com o espaço liberado e, como sugestão, os comandos para limpar o remoto.

Uma worktree com sessão aberta nela nunca sai: a faxina pergunta ao app quais sessões estão abertas, e só você libera. Ela nunca apaga nada no remoto, não faz push e não mexe em arquivo versionado.

O comportamento do projeto mora em `.claude/comportamento/faxinar.md`, todo opcional:

| Seção | O que declara | Padrão sem a seção |
|---|---|---|
| Base | a branch remota que conta como entregue | a `origin/HEAD`, ou a `origin/main` |
| Proteger | o que nunca sai (uma segunda checkout, worktrees de outra ferramenta, branches de longa duração) | nada além das regras da skill |
| Limpeza do projeto | um script do projeto para rodar depois das fases | nenhum |
| Regras | o que vale só neste projeto | nada |

## Limites conhecidos

- **Só onde o plugin está instalado.** A instalação de usuário vale para a máquina em que foi feita. Para as sessões na nuvem (claude.ai/code), o plugin precisa ser adicionado à conta em claude.ai/customize/plugins.
- **O catálogo tem um nome fixo.** Os comandos de instalação usam o catálogo `btrazzini`. Quem fizer um fork e quiser publicar o próprio catálogo troca o `name` do `.claude-plugin/marketplace.json` e, nos comandos, o `btrazzini` pelo nome novo e pelo endereço do fork.
- **O comando chama pelo prefixo.** As skills são `/tarefa:inicio`, `/tarefa:pronto` e assim por diante. Um projeto que ainda tem skills próprias com os mesmos nomes (`/pronto`, `/inicio`) continua com elas funcionando lado a lado, e os documentos dele podem ainda citar os nomes antigos.
- **Uma mensagem de outra sessão não abre a skill.** As skills só começam quando a pessoa escreve o comando. Para pedir a uma sessão que rode uma delas, mande o caminho do `SKILL.md` instalado, em `~/.claude/plugins/cache/btrazzini/tarefa/<versão>/skills/`.
- **O modo autônomo puxa para seguir direto.** Em modo autônomo ou com permissões automáticas, uma sessão tende a não parar na aprovação. A regra é explícita na skill; se ainda assim ela seguir, a regra precisa ficar mais firme.
- **A limpeza do projeto pode pedir permissão.** Um script de limpeza rodado pelo `/tarefa:arquivar` passa pelas permissões da sessão. Para ele rodar sem perguntar, libere o comando nas permissões do projeto.

## Licença

[MIT](LICENSE): use, copie, altere e redistribua estas skills, com fins comerciais ou não, desde que mantenha o aviso da licença, que credita a origem. Se construir algo em cima delas, um link de volta para este repositório é bem-vindo.
