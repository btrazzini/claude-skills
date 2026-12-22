# No que ele acredita

Cada skill deste catálogo segue as crenças abaixo. Cada uma traz o seu porquê ao lado: é ele que diz, um dia, se a crença ainda faz sentido. Uma mudança numa skill que contraria uma delas muda este documento na mesma PR, com o motivo.

## O projeto manda

- **O projeto decide.** Se a entrega pede aprovação, se o merge é automático, qual comando é o portão: tudo isso é do projeto. *Por quê:* a regra de um projeto deve mudar pela revisão de quem cuida dele, e não por uma atualização de fora.
- **Sem arquivo, o mais cauteloso.** Um projeto que ainda não declarou nada recebe o padrão que sugere, espera o OK e não faz merge. *Por quê:* o erro de esperar demais custa um clique; o de fazer merge sem querer custa um revert.
- **A aprovação é de quem pediu, mesmo em modo autônomo.** Quando o projeto pede aprovação, a skill termina o turno na pergunta. O pedido de entregar, ou o resumo de quem abriu a sessão, nunca conta como aprovação. *Por quê:* o modo autônomo puxa para seguir direto, e a aprovação é uma decisão do projeto, e não uma pergunta de rotina.
- **Mexer num sistema de fora espera o OK.** Resolver, atribuir ou ignorar um erro no Sentry, por exemplo, só acontece com o sim de quem pediu, dado para aquela escrita. *Por quê:* o painel é do time inteiro, e uma issue resolvida por engano some da vista de todos até voltar a quebrar.
- **Sigilo quando o projeto pede.** Um projeto pode declarar que o conteúdo dos arquivos nunca aparece, nem no chat, nem no commit, nem na PR, e as conferências passam a usar só os nomes. *Por quê:* há projeto em que o conteúdo de um arquivo não pode sair dele, nem num resumo; declarado no projeto, o sigilo vale em toda sessão, sem depender de alguém lembrar de pedir.

## Uma tarefa, um rastro limpo

- **Uma tarefa, uma branch, um squash.** A branch nasce da `origin/main`, nunca é reaproveitada depois do merge e vira um commit só na `main`. O título é `Contexto - Descrição`, até 64 caracteres, sem prefixo de tipo como `Feat:` ou `Fix:`. *Por quê:* um commit por tarefa deixa a `main` fácil de ler e cada entrega fácil de reverter.
- **O título da conversa anuncia a PR.** A conversa se chama `<Contexto> · <assunto>`, com o mesmo contexto que vai abrir o título da PR. *Por quê:* na lista de conversas, dá para saber de que parte do projeto cada uma trata sem abri-la.
- **O plano fica na PR, não na `main`.** O plano entra no commit da entrega e, na última PR, sai num commit próprio. *Por quê:* a aba de commits da PR guarda o que foi planejado, e a `main` não acumula planos que já acabaram.

## A prova antes do merge

- **O portão não se afrouxa.** A falha causada pela tarefa é corrigida; a que não é dela para tudo e é mostrada a quem pediu. *Por quê:* um portão que cede uma vez deixa de provar alguma coisa.
- **A conferência é local.** O padrão não espera CI: o portão de cada projeto roda na própria sessão, antes do push. *Por quê:* nem todo projeto tem CI, e o portão local responde antes de a PR existir.
- **A releitura é escolha de quem entrega.** O `/tarefa:pronto` não relê os arquivos editados; quem quer o double check chama o `/tarefa:revisar-pronto` ou o `/tarefa:revisar-rascunho`. *Por quê:* a releitura pega o que o portão não vê, como um documento que ainda descreve o estado antigo, mas num diff muito grande ela custa mais do que rende, e só quem entrega sabe quando compensa.
- **Quem audita não recebe o veredito de antes.** O arquiteto não guarda dossiê da área, e os auditores não leem as conclusões de rodadas anteriores. *Por quê:* quem recebe um veredito volta confirmando, e o defeito que a rodada anterior não viu continua escondido. O que passa de uma rodada para a outra são os documentos da área, escritos como decisão do projeto.
