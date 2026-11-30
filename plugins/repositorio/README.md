# O plugin `repositorio`

**Em uma frase:** a faxina segura do repositório git local, sem perder trabalho.

## Por que existe

Com o tempo, um repositório acumula o que as tarefas deixam: worktrees de sessões que acabaram, branches já mergeadas por squash, stashes esquecidos. O `/tarefa:arquivar` limpa a worktree da própria sessão; o `/repositorio:faxinar` varre o resto.

**A pegadinha:** a branch mergeada por squash parece não mergeada para o git, porque o commit da `main` é outro. Uma limpeza ingênua apagaria trabalho entregue com a mesma confiança com que apagaria trabalho perdido.

## Como funciona

A faxina segue um critério só: **nada sai se for a única cópia de um trabalho.** Antes de apagar qualquer coisa, ela tira uma fotografia das referências, para qualquer branch apagada poder voltar. Depois anda em fases, cada uma com a sua confirmação:

1. **Inventário**, somente leitura: um script classifica cada worktree e branch como `SEGURO`, `REVISAR`, `EM_USO` ou `RECENTE` e lista os stashes. Ele entende squash merge, comparando a ponta da branch com a da PR mergeada, e o que é duvidoso é investigado antes de ir para a lista.
2. **Worktrees:** as que você aprovar saem.
3. **Branches locais:** as aprovadas saem.
4. **Stashes:** cada um chega com uma sugestão (apagar, ou guardar como branch), e sai o que você aprovar.
5. **A limpeza do projeto**, quando ele declara um script próprio.
6. **Relatório**, com o espaço liberado e, como sugestão, os comandos para limpar o remoto.

## O que ela nunca faz

- **Tirar uma worktree com sessão aberta nela.** A faxina pergunta ao app quais sessões estão abertas, e só você libera.
- **Mexer no remoto.** Ela não apaga nada lá e não faz push.
- **Mexer em arquivo versionado.** O que está no git é do projeto: uma sobra versionada, como uma pasta de tarefa concluída, aparece como sugestão no relatório e sai por uma PR, não pela faxina.

## O comportamento do projeto

Mora em `.claude/comportamento/faxinar.md`, todo opcional:

| Seção | O que declara | Padrão sem a seção |
|---|---|---|
| Base | a branch remota que conta como entregue | a `origin/HEAD`, ou a `origin/main` |
| Proteger | o que nunca sai (uma segunda checkout, worktrees de outra ferramenta, branches de longa duração) | nada além das regras da skill |
| Limpeza do projeto | um script do projeto para rodar depois das fases | nenhum |
| Regras | o que vale só neste projeto | nada |
