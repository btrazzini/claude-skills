# claude-skills

Este repositório é o catálogo `btrazzini` de plugins do Claude Code (`.claude-plugin/marketplace.json`),
com os plugins `tarefa` (`plugins/tarefa/`) e `repositorio` (`plugins/repositorio/`). Ele é público.

- **O conteúdo é genérico.** Nada cita nome de projeto, de empresa ou de pessoa, nem data, caminho
  de uma máquina ou e-mail: nem nas skills, nem nos documentos, nem em commit ou PR. Os exemplos usam
  nomes neutros (`Admin`, `fulano/`). A conferência é a leitura do diff, nunca uma lista de
  palavras proibidas, que exporia justamente o que se quer esconder.
- **O porquê está nos documentos.** Antes de mudar uma skill, leia "Por que existe" no
  `README.md` e as crenças em `docs/crencas.md`. Uma mudança que contraria uma crença muda o
  `docs/crencas.md` na mesma PR, com o motivo. O README é a porta de entrada, curto; a mecânica
  mora em `docs/`, e a da faxina, no `plugins/repositorio/README.md`.
- **A cópia em uso é outra.** As sessões usam o plugin instalado, e não esta pasta. Uma edição aqui
  só vale depois do merge e do `claude plugin update <plugin>@btrazzini`. Para testar antes:
  `claude --plugin-dir plugins/<plugin>`.
- **As skills dependem umas das outras.** O `/tarefa:rascunho` e o
  `/tarefa:revisar-pronto` leem o `/tarefa:pronto`, e o `/tarefa:revisar-rascunho` lê o
  revisar-pronto e o rascunho. O revisar-pronto cita os números de passo do pronto, que mudam junto.
  O fechamento do pronto chama o `/tarefa:arquivar`, e o `/repositorio:faxinar` limpa o que o
  arquivar deixa. O `/tarefa:arquiteto` segue a partida do `/tarefa:inicio` e entrega pelo pronto, e por
  isso os números de passo que ele cita do inicio mudam junto. O `/tarefa:sentry` também cita os
  passos do inicio, na correção. As tabelas de seções do
  `docs/comportamento.md` e do `plugins/repositorio/README.md` acompanham o passo 0 de cada
  `SKILL.md`.
- **Um padrão novo muda quem não declarou nada.** Os projetos que usam o plugin seguem o padrão
  de cada seção que não declaram. Diga na PR o que muda para eles.
- **Toda mudança entra por PR**, com o `/tarefa:pronto`. O resto está em `.claude/comportamento/`.
