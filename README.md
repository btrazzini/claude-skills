# claude-skills

**Escreva `/tarefa:inicio` em qualquer projeto. O jeito de trabalhar é o mesmo em todos, e o que é de cada projeto fica nele.**

Um catálogo de plugins do Claude Code para o dia a dia de quem programa em vários projetos: abrir uma tarefa, entregar a PR, cuidar de uma área inteira e limpar o que ficou para trás.

## Por que existe

**O problema:** quem trabalha em vários projetos acaba escrevendo as mesmas skills em cada um, uma para abrir a tarefa, uma para entregar, uma para arquivar. As cópias divergem, e o que se aprende num projeto não chega aos outros: o mesmo erro volta no projeto vizinho.

**A pegadinha:** os projetos não são iguais, e nem devem ser. Um pede aprovação antes da PR; outro faz o merge sozinho; outro nunca pode mostrar o conteúdo de um arquivo. Uma skill única, copiada para todos, apagaria essas diferenças.

**A solução:** separar o que é igual do que é de cada projeto. **O fluxo mora aqui**, num plugin instalado uma vez por máquina. **O comportamento mora no projeto**, em `.claude/comportamento/<skill>.md`, versionado com o código. Cada skill começa lendo esse arquivo, e a decisão do projeto prevalece.

## Os comandos

| Comando | O que faz |
| --- | --- |
| `/tarefa:inicio` | Abre a tarefa: alinha a branch, lê o que o projeto pede, faz o diagnóstico e escreve o plano |
| `/tarefa:pronto` | Entrega: roda o portão do projeto, commita, abre a PR e, quando o projeto deixa, faz o merge |
| `/tarefa:rascunho` | O mesmo que o pronto, mas a PR sobe como rascunho |
| `/tarefa:arquivar` | Fecha: confere que nada ficou sem entregar, limpa a worktree e arquiva a conversa |
| `/tarefa:arquiteto` | Cuida de uma área inteira, da auditoria à PR ([por que e como](docs/arquiteto.md)) |
| `/repositorio:faxinar` | Varre worktrees, branches e stashes esquecidos, sem perder trabalho ([como](plugins/repositorio/README.md)) |

## Começar

1. **Instale**, uma vez por máquina:
   ```bash
   claude plugin marketplace add btrazzini/claude-skills
   claude plugin install tarefa@btrazzini --scope user
   claude plugin install repositorio@btrazzini --scope user   # opcional: a faxina
   ```
   No app do Claude, também dá pelo botão `+` ao lado do campo de mensagem, em "Add plugins".
2. **Declare o que é do projeto**, em `.claude/comportamento/<skill>.md`, só com o que difere do padrão ([as seções de cada skill e um exemplo](docs/comportamento.md)). É opcional: sem o arquivo, cada skill usa o padrão mais cauteloso. Nenhuma faz merge, e a abertura e a entrega esperam o seu OK.
3. **Use.** `/tarefa:inicio <a tarefa>`, e o resto vem na ordem.

## Uma tarefa, do começo ao fim

> **Você:** /tarefa:inicio os cards do mapa precisam das ações no topo
>
> **Claude:** É do painel, então o contexto é `Admin`. O plano tem três passos: (…). Aprova?
>
> **Você:** Aprovo. *(o trabalho acontece)*
>
> **Você:** /tarefa:pronto
>
> **Claude:** **Título da PR:** `Admin - Ações no topo do card` · **Corpo:** (…). Aprova ou quer ajustar algum item?

Num projeto que entrega direto, o mesmo `/tarefa:pronto` não pergunta nada: roda o portão, abre a PR e faz o merge, porque é o que o comportamento dele declara.

## Onde está cada coisa

| Se você quer… | Leia |
| --- | --- |
| Entender no que o plugin acredita, e por quê | [`docs/crencas.md`](docs/crencas.md) |
| Configurar um projeto: as seções de cada skill e um exemplo | [`docs/comportamento.md`](docs/comportamento.md) |
| Saber quando usar o arquiteto e por que ele compensa | [`docs/arquiteto.md`](docs/arquiteto.md) |
| Limpar o repositório local com segurança | [`plugins/repositorio/README.md`](plugins/repositorio/README.md) |
| Mudar uma skill deste catálogo | [`docs/comportamento.md`](docs/comportamento.md), "Mudar o plugin" |
| Conhecer os limites antes de esbarrar neles | [`docs/comportamento.md`](docs/comportamento.md), "Limites conhecidos" |

## O que ele não é

- **Não é uma CI.** Ele roda na sua sessão, com o portão que o projeto declara.
- **Não substitui o `CLAUDE.md`.** As regras gerais de cada projeto continuam lá; o comportamento só diz como estas skills se encaixam nelas.
- **Não decide pelo projeto.** Ele não muda a política de merge nem a de aprovação de ninguém: lê e segue.

## Licença

[MIT](LICENSE): use, copie, altere e redistribua estas skills, com fins comerciais ou não, desde que mantenha o aviso da licença, que credita a origem. Se construir algo em cima delas, um link de volta para este repositório é bem-vindo.
