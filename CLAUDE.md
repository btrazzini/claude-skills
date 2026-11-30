# claude-skills

Este repositório é o catálogo `btrazzini` de plugins do Claude Code (`.claude-plugin/marketplace.json`),
com os plugins `tarefa` (`plugins/tarefa/`) e `repositorio` (`plugins/repositorio/`). Ele é público.

- **O conteúdo é genérico.** Nada cita nome de projeto, de empresa ou de pessoa, nem data, caminho
  de uma máquina ou e-mail: nem nas skills, nem no README, nem em commit ou PR. Os exemplos usam
  nomes neutros (`Admin`, `fulano/`). A conferência é a leitura do diff, nunca uma lista de
  palavras proibidas, que exporia justamente o que se quer esconder.
- **O porquê está no README.** Antes de mudar uma skill, leia "O problema", "A motivação" e
  "No que ele acredita" no `README.md`. Uma mudança que contraria uma dessas crenças muda o
  README na mesma PR, com o motivo.
- **A cópia em uso é outra.** As sessões usam o plugin instalado, e não esta pasta. Uma edição aqui
  só vale depois do merge e do `claude plugin update <plugin>@btrazzini`. Para testar antes:
  `claude --plugin-dir plugins/<plugin>`.
- **As skills dependem umas das outras.** O `/tarefa:rascunho` lê o `/tarefa:pronto`, e o
  fechamento do pronto chama o `/tarefa:arquivar`, e o `/repositorio:faxinar` limpa o que o arquivar
  deixa. O `/tarefa:arquiteto` segue a partida do `/tarefa:inicio` e entrega pelo pronto, e por
  isso os números de passo que ele cita do inicio mudam junto. As tabelas de seções do
  `README.md` acompanham o passo 0 de cada `SKILL.md`.
- **Um padrão novo muda quem não declarou nada.** Os projetos que usam o plugin seguem o padrão
  de cada seção que não declaram. Diga na PR o que muda para eles.
- **Toda mudança entra por PR**, com o `/tarefa:pronto`. O resto está em `.claude/comportamento/`.
