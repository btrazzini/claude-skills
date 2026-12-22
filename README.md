# claude-skills

Um catálogo de plugins para o Claude Code que dá a todos os seus projetos o mesmo jeito de trabalhar: abrir uma tarefa numa branch nova, entregar a PR, cuidar de uma área inteira do código e limpar o que ficou para trás.

**O fluxo é o mesmo em todos os projetos, e o que é de cada projeto fica nele.** Um projeto pode pedir a sua aprovação antes da PR, outro pode fazer o merge sozinho. Cada um declara isso num arquivo próprio, e os comandos obedecem.

Um plugin do Claude Code é um pacote de comandos que você instala uma vez e chama no chat com uma barra, como `/tarefa:inicio`.

## Como é usar

> **Você:** /tarefa:inicio o botão de salvar some no celular
>
> **Claude:** A mudança é no formulário de cadastro: o botão fica escondido em telas estreitas. O plano tem três passos: (…). Aprova?
>
> **Você:** Aprovo. *(o Claude escreve o código numa branch nova)*
>
> **Você:** /tarefa:pronto
>
> **Claude:** **Título da PR:** `Cadastro - Botão de salvar visível no celular` · **Corpo:** (…). Aprova ou quer ajustar algum item?

Num projeto que entrega direto, o mesmo `/tarefa:pronto` não pergunta nada: roda os testes do projeto, abre a PR e faz o merge, porque é isso que o projeto declarou.

## Por que existe

**O problema:** quem usa o Claude Code em vários projetos acaba ensinando, em cada um, o mesmo jeito de trabalhar: como abrir a branch, como escrever a PR, quando parar e pedir aprovação. Esse ensino vira instruções copiadas de projeto em projeto, as cópias divergem, e o que se aprende num projeto não chega aos outros. O mesmo erro volta no projeto vizinho.

**A pegadinha:** os projetos não são iguais, e nem devem ser. Um pede aprovação antes da PR; outro faz o merge sozinho; outro nunca pode mostrar o conteúdo de um arquivo. Um fluxo único, copiado para todos, apagaria essas diferenças.

**A solução:** separar o que é igual do que é de cada projeto. **O fluxo mora aqui**, num plugin instalado uma vez por máquina. **O que é do projeto mora nele**, em `.claude/comportamento/<comando>.md`, versionado com o código. Cada comando começa lendo esse arquivo, e a decisão do projeto prevalece.

## Os comandos

| Comando | O que faz |
| --- | --- |
| `/tarefa:inicio` | Abre a tarefa: prepara a branch, lê o que o projeto pede, faz o diagnóstico e escreve o plano |
| `/tarefa:pronto` | Entrega: roda a conferência do projeto (os testes, por exemplo), commita, abre a PR e, quando o projeto deixa, faz o merge |
| `/tarefa:rascunho` | O mesmo que o pronto, mas a PR sobe como rascunho |
| `/tarefa:revisar-pronto` | Relê todos os arquivos editados, corrige o que achar e entrega pelo pronto |
| `/tarefa:revisar-rascunho` | A mesma releitura, e entrega pelo rascunho |
| `/tarefa:arquivar` | Fecha: confere que nada ficou sem entregar, remove a worktree já entregue e arquiva a conversa |
| `/tarefa:arquiteto` | Cuida de uma área inteira do código, da auditoria à PR ([por que e como](docs/arquiteto.md)) |
| `/tarefa:sentry` | Investiga um erro de produção do Sentry, do stacktrace ao código, e entrega a correção como uma tarefa |
| `/repositorio:faxinar` | Varre worktrees, branches e stashes esquecidos, sem perder trabalho ([como](plugins/repositorio/README.md)) |

## Começar

Precisa do [Claude Code](https://code.claude.com/docs/en/overview) e de um repositório no GitHub, com a branch principal `main` e o [`gh`](https://cli.github.com) autenticado.

1. **Instale**, uma vez por máquina:
   ```bash
   claude plugin marketplace add btrazzini/claude-skills
   claude plugin install tarefa@btrazzini --scope user
   claude plugin install repositorio@btrazzini --scope user   # opcional: a faxina
   ```
   No app do Claude, também dá pelo botão `+` ao lado do campo de mensagem, em "Add plugins".
2. **Use.** Num projeto qualquer, escreva `/tarefa:inicio <a tarefa>`. Sem configurar nada, os comandos usam o padrão mais cauteloso: esperam o seu OK antes do código e antes da PR, e nunca fazem merge.
3. **Ajuste ao projeto, quando quiser.** Crie `.claude/comportamento/pronto.md` (um arquivo por comando, com o nome dele sem o prefixo) só com o que difere do padrão, como o comando que roda os testes (a seção **Portão**) ou o merge automático. As opções de cada comando e um exemplo estão em [`docs/comportamento.md`](docs/comportamento.md).

## Onde está cada coisa

| Se você quer… | Leia |
| --- | --- |
| Configurar um projeto: as opções de cada comando e um exemplo | [`docs/comportamento.md`](docs/comportamento.md) |
| Entender no que o plugin acredita, e por quê | [`docs/crencas.md`](docs/crencas.md) |
| Saber quando usar o arquiteto e por que ele compensa | [`docs/arquiteto.md`](docs/arquiteto.md) |
| Limpar o repositório local com segurança | [`plugins/repositorio/README.md`](plugins/repositorio/README.md) |
| Mudar um comando deste catálogo | [`docs/comportamento.md`](docs/comportamento.md), "Mudar o plugin" |
| Conhecer os limites antes de esbarrar neles | [`docs/comportamento.md`](docs/comportamento.md), "Limites conhecidos" |

## O que ele não é

- **Não é uma CI.** Ele roda na sua sessão do Claude Code, com a conferência que o projeto declara.
- **Não substitui o `CLAUDE.md`.** As regras gerais de cada projeto continuam lá; o arquivo de comportamento só diz como estes comandos se encaixam nelas.
- **Não decide pelo projeto.** Ele não muda a política de merge nem a de aprovação de ninguém: lê e segue.

## Licença

[MIT](LICENSE): use, copie, altere e redistribua estes plugins, com fins comerciais ou não, desde que mantenha o aviso da licença, que credita a origem. Se construir algo em cima deles, um link de volta para este repositório é bem-vindo.
