---
name: sentry
description: Investiga um erro de produção reportado no Sentry, pelo MCP do Sentry, em qualquer projeto. Lista os erros, espera o usuário escolher, lê o stacktrace inteiro, cruza com o código e separa bug do código, falha de um serviço de fora e ruído. Quando a causa pede correção, segue o rito do /tarefa:inicio. Escrever no Sentry (resolver, atribuir, ignorar) só com o OK do usuário. O que é só do projeto mora em .claude/comportamento/sentry.md dentro dele.
disable-model-invocation: false
argument-hint: <o link, o id ou um trecho do erro, ou nada>
---

# Investigar um erro do Sentry

O ponto de partida é o que veio junto do comando: $ARGUMENTS

Pode ser o link ou o id de uma issue, um trecho da mensagem de erro, ou nada. Sem nada, a investigação começa pela lista do passo 2.

Listar erros é uma chamada trivial. O valor desta skill é o rito: do erro reportado ao código lido, e da causa provada à correção entregue pelo fluxo normal do projeto. O painel que o time vê só muda com o OK do usuário.

## 0. O comportamento do projeto

```bash
P="$(dirname "$(git rev-parse --path-format=absolute --git-common-dir)")"
cat .claude/comportamento/sentry.md 2>/dev/null || cat "$P/.claude/comportamento/sentry.md" 2>/dev/null
```

O arquivo declara só o que difere do padrão, em seções com estes títulos:

| Seção | O que declara | Sem ela |
|---|---|---|
| **Organização** | a organização, a região e os projetos do Sentry que são deste repositório | descobertos pelas ferramentas no passo 1, com a sugestão de declarar |
| **Busca** | a consulta e a ordem da lista, e o ambiente que importa | `is:unresolved`, pelos mais frequentes, em todos os ambientes |
| **Pistas** | o que o título, o culprit ou um ponto do stacktrace costumam querer dizer neste código | nada: a leitura do código diz |
| **Ruído** | os erros que não são bug (testes forçados, avisos conhecidos) | nada |
| **Escrita** | `confirma` ou `nunca` | `confirma` |
| **Regras** | o que vale só neste projeto | nada |

O arquivo é a decisão do projeto e prevalece sobre o padrão desta skill. Leia também os documentos que ele cita, quando o passo chegar neles.

O shell não guarda variáveis de um comando para o outro: todo comando que usa `$P` começa definindo-o de novo, como acima.

## 1. A conexão

As ferramentas do Sentry vêm de um servidor MCP: o do `.mcp.json` do projeto (`mcp__sentry__*`) ou um conector da conta, com outro prefixo. Procure-as pelo `ToolSearch`, pela palavra `sentry` ou pelo que fazem (o nome de um conector não traz `sentry`), e carregue de uma vez as que o rito usa: a busca de issues, a leitura de uma issue ou de um link, a busca de eventos e, para descobrir a organização, as de organizações e projetos.

- **Sem nenhuma:** diga que o MCP do Sentry não está conectado e pare. Se o `.mcp.json` foi alterado com a sessão aberta, a conexão só aparece ao reiniciar o Claude Code e aprovar o servidor. O endereço do servidor remoto termina em `/mcp`; sem o caminho, ele não responde como MCP. Não tente forçar a conexão de dentro da sessão.
- **Erro de autorização:** a conta logada não vê a organização. Peça ao usuário para refazer o login pelo fluxo que o Claude Code abre, com uma conta que tenha acesso.
- **Sem a Organização declarada:** descubra a organização e o projeto pelas ferramentas. Se houver mais de um candidato, pergunte qual é o deste repositório, em uma linha. No fim, sugira declarar o que foi achado no `sentry.md`, para a próxima sessão não redescobrir.

## 2. Escolher o erro

Com um link ou um id, vá direto ao passo 3.

Sem eles, liste pela **Busca**, filtrando pelo trecho que veio no comando, se veio. Mostre uma tabela com o erro, o culprit, os eventos, os usuários e a última vez visto, e marque o que o **Ruído** declara. Pergunte qual investigar e termine o turno: quem escolhe o erro é o usuário, porque frequência não é prioridade.

## 3. O erro inteiro

Leia a issue completa, e não só o título: a mensagem, o culprit, o stacktrace com as linhas do próprio projeto, as tags (ambiente, release, navegador), o primeiro e o último evento e, quando ajudam, os breadcrumbs e um evento recente. Se a issue tem análise automática do Sentry, leia como pista, e não como conclusão.

O culprit aponta arquivo e função; o título costuma trazer o contexto e, num erro de integração, o código HTTP. Confira as **Pistas** do projeto antes de seguir.

## 4. Do stacktrace ao código

Localize no repositório cada quadro do stacktrace que é do projeto e leia o código de verdade antes de concluir qualquer causa.

- **Compare com a release do erro.** A tag de release diz qual versão quebrou. Se a `origin/main` já mudou o trecho desde então (`git log` no arquivo), diga o que mudou: o erro pode já estar corrigido.
- **Suba pela pilha.** O ponto onde a exceção estourou raramente é a causa. Um erro dentro do cliente HTTP, do acesso ao banco ou do framework quase sempre nasce em quem chamou, com o dado ou a chamada errada. Investigue o chamador.

## 5. A causa

Cruze o stacktrace, o código e o contexto, e diga a causa provável com o que a sustenta (o quadro, a linha, o dado do evento). Classifique o erro numa destas:

- **Bug do código:** a corrigir, pelo passo 6.
- **Falha de um serviço de fora:** a resposta de erro de uma API, de um ERP, de um gateway. O código está certo se trata a falha; a correção, quando há, é tratar melhor (repetir, avisar, registrar sem estourar), e às vezes é só monitorar.
- **Ruído:** o que o **Ruído** declara, ou um erro que não aponta defeito nenhum. Não é bug; diga por quê.
- **Sem prova:** quando o código e o evento não fecham uma causa, diga o que falta (um evento com mais contexto, um log, uma reprodução), e não chute.

Feche o turno com a causa, a classificação e a pergunta do que fazer: corrigir (passo 6), só monitorar ou mexer no Sentry (passo 7). O que o usuário escolher é o próximo passo.

## 6. A correção

A correção é uma tarefa como outra qualquer. Siga os passos 0 a 8 do `${CLAUDE_PLUGIN_ROOT}/skills/inicio/SKILL.md`, lendo o arquivo, com o `inicio.md` do projeto e com a tarefa "corrigir a issue <id ou link> do Sentry". O diagnóstico do passo 4 do inicio já está feito aqui: acrescente o que a **Leitura** do projeto pedir, sem repetir a investigação.

- **A aprovação é a do `inicio.md`.** A escolha do erro ou o pedido de investigar nunca conta como OK para o código.
- **O plano cita a issue**, pelo link, para a PR levá-la junto e o revisor chegar ao erro original.
- **A prova é o erro.** Quando dá, um teste reproduz o caminho do stacktrace e falha antes da correção.

## 7. Escrever no Sentry

Ler, listar e investigar seguem livres. Resolver, atribuir, ignorar, mudar a prioridade, comentar ou vincular uma issue muda o painel que o time vê, e por isso:

- **`confirma`:** descreva antes o que muda e em qual issue, termine o turno na pergunta e só escreva com o sim do usuário. O sim vale para aquela escrita, e não para as próximas.
- **`nunca`:** não escreva. Diga o que faria e onde, para o usuário fazer no painel.

Uma correção que ainda não está em produção não resolve a issue: o Sentry a reabre no próximo evento. Sugira resolver só depois do deploy, ou na próxima release, quando o Sentry oferece.

## 8. O fechamento

Sem correção, feche com o `wrap_up` do app e a classificação do passo 5, em negrito e sozinha, numa linha: **Sentry: <bug do código, falha de serviço de fora, ruído ou sem prova>.** Com correção, o fechamento é o do passo 8 do inicio.
