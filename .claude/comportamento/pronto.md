# Comportamento do /tarefa:pronto neste repositório

## Aprovação

`direta`

## Antes de entregar

- **A documentação acompanha as skills:** as tabelas de seções ("O que cada arquivo pode declarar", no `docs/comportamento.md`, e a do `plugins/repositorio/README.md`) têm as mesmas seções e os mesmos padrões que o passo 0 de cada `SKILL.md`, e o que o `README.md`, o `docs/` e o `plugins/repositorio/README.md` descrevem bate com o que as skills fazem. Os links entre eles abrem.
- **O conteúdo é genérico:** o repositório é público, então o diff não cita nome de projeto, de empresa ou de pessoa, nem data, caminho de uma máquina ou e-mail. Confira lendo o diff inteiro (`git diff origin/main...HEAD`), e não por uma lista de palavras, porque uma lista exporia justamente os nomes que se quer esconder. Os exemplos usam nomes neutros (`Admin`, `fulano/`).

## Portão

```bash
claude plugin validate .
```

Os avisos de versão, de autor e de diretório não são falhas: o `plugin.json` não tem `version` de propósito, para cada push contar como versão nova.

## Commit e título

`Contexto - Descrição`, com o mesmo contexto do título da sessão: a skill que muda (`Pronto - Para na aprovação em modo autônomo`), `Docs` ou o plugin (`Tarefa`, `Repositorio`).

## Merge

`direto`

## Depois do merge

Atualize a instalação desta máquina, para as próximas sessões já usarem a versão nova:

```bash
claude plugin marketplace update btrazzini
claude plugin update tarefa@btrazzini
claude plugin update repositorio@btrazzini
```
