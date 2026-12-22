---
name: pronto-revisar
description: Faz o double check de todos os arquivos editados na tarefa, corrige o que achar e entrega pelo /tarefa:pronto, em qualquer projeto. É uma releitura na própria sessão, sem subagentes e sem /code-review. Use quando o usuário pedir para revisar ou fazer double check dos arquivos editados e entregar. Lê o .claude/comportamento/pronto.md do projeto.
disable-model-invocation: false
argument-hint: (sem argumentos)
---

# Revisar e entregar

Duas etapas, nesta ordem: a releitura de todos os arquivos editados e a entrega do `/tarefa:pronto`. A releitura vem primeiro porque uma correção depois do portão obriga a rodá-lo de novo.

A releitura acontece na própria sessão, sem subagentes e sem `/code-review`, para custar pouco. Quem quer entregar sem ela, como num diff muito grande, chama o `/tarefa:pronto` direto.

## 1. O que reler

Leia primeiro o comportamento do projeto, como o passo 0 do `/tarefa:pronto` manda (`${CLAUDE_PLUGIN_ROOT}/skills/pronto/SKILL.md`), porque as **Regras** dele valem também na releitura. Se o projeto protege o conteúdo de algum arquivo, confira esse arquivo só do jeito que ele declara.

```bash
git fetch origin
git diff --name-status origin/main...HEAD
git status --short -uall
```

A lista é a soma dos dois: o que já foi commitado na branch e o que está solto. Ficam de fora só os arquivos gerados por ferramenta (compilados, travas de dependência) e os binários. Na branch com PR já mergeada (o cenário C do passo 1 do `/tarefa:pronto`), releia só o que veio depois do merge, porque com o squash o diff ainda mostra o que já foi entregue.

**Pare** nos mesmos casos do passo 1 do `/tarefa:pronto`: arquivo alterado que esta conversa não tocou, ou nada a entregar.

## 2. A releitura

Abra de novo cada arquivo da lista, inteiro, e o diff dele. Vale o que está no disco, e não o que você lembra de ter escrito. São todos os arquivos, sem amostra. No arquivo apagado ou renomeado, procure quem ainda o cita.

- **O pedido:** cada parte do que o usuário pediu, ou do plano, está no diff, e nada além disso entrou.
- **O código:** a lógica, os casos de borda, os erros, a segurança, as sobras (código morto, depuração, comentário velho) e as regras do projeto para aquele tipo de arquivo.
- **Os testes:** cobrem o que mudou e falhariam se a mudança fosse desfeita.
- **Os textos:** nenhum comentário ou documento ainda descreve o estado antigo, inclusive nos arquivos que a tarefa não editou. Procure pelos nomes que mudaram com `git grep`.

## 3. As correções

- **Defeito da tarefa:** corrija e releia o trecho corrigido. Se o projeto não tem **Portão**, rode também a verificação que prova a correção. Não faça commit aqui: a entrega cuida do que ficou solto.
- **Defeito que já existia antes da tarefa:** não corrija. Cite-o no resultado.
- **Pare** quando a releitura mostrar que a tarefa não terminou, ou quando a correção depender de uma decisão do usuário. Diga o que falta e não entregue.

## 4. A entrega

Leia `${CLAUDE_PLUGIN_ROOT}/skills/pronto/SKILL.md` e conduza a jornada exatamente como ela descreve, do passo 0 ao fim. Lido assim, o arquivo mostra o `${CLAUDE_PLUGIN_ROOT}` sem trocar: ele é a pasta `${CLAUDE_PLUGIN_ROOT}`. A **Aprovação**, o **Merge** e as outras seções do projeto valem iguais, e chamar esta skill nunca conta como a aprovação do `sugere`.

A única diferença é o resultado da releitura, em até três linhas: o que foi corrigido, o que ficou citado sem correção ou, se for o caso, que nada precisou mudar. Com a **Aprovação** `sugere`, ele vem antes do bloco do passo 5. Com `direta`, vem antes da linha do fechamento.
