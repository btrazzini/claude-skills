# claude-skills

Este repositório é o plugin `tarefa` do Claude Code (`plugins/tarefa/`) e o catálogo `btrazzini`
(`.claude-plugin/marketplace.json`). Ele é público.

- **O conteúdo é genérico.** Nada cita nome de projeto, de empresa ou de pessoa, nem data, caminho
  de uma máquina ou e-mail: nem nas skills, nem no README, nem em commit ou PR. Os exemplos usam
  nomes neutros (`Admin`, `fulano/`). A conferência é a leitura do diff, nunca uma lista de
  palavras proibidas, que exporia justamente o que se quer esconder.
- **A cópia em uso é outra.** As sessões usam o plugin instalado, e não esta pasta. Uma edição aqui
  só vale depois do merge e do `claude plugin update tarefa@btrazzini`. Para testar antes:
  `claude --plugin-dir plugins/tarefa`.
- **As skills dependem umas das outras.** O `/tarefa:rascunho` lê o `/tarefa:pronto`, e o
  fechamento do pronto chama o `/tarefa:arquivar`. A tabela "O que cada arquivo pode declarar",
  do `README.md`, acompanha o passo 0 de cada `SKILL.md`.
- **Um padrão novo muda quem não declarou nada.** Os projetos que usam o plugin seguem o padrão
  de cada seção que não declaram. Diga na PR o que muda para eles.
- **Toda mudança entra por PR**, com o `/tarefa:pronto`. O resto está em `.claude/comportamento/`.
