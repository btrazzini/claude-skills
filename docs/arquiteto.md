# O arquiteto

**Em uma frase:** o `/tarefa:arquiteto` cuida de uma área inteira do projeto, da auditoria à PR, respondendo ao mesmo tempo por design, UX, arquitetura e engenharia.

## Por que existe

Uma área costuma chegar bagunçada porque cada parte foi feita puxando para um lado: a rota por quem pensou a rota, a regra por quem pensou a regra, a tela por quem pensou o desenho. Ninguém segurou o conjunto.

**A pegadinha:** o pedido comum ("melhora essa tela") remenda o sintoma onde ele aparece. A classe repetida em cinco telas é corrigida numa, e o padrão quebrado continua nas outras quatro, à espera da próxima tarefa.

## O que ele resolve

Ele põe alguém para responder pela área inteira, e não por uma disciplina. Toda decisão passa por três perguntas, e a resposta precisa ser sim nas três:

1. **Design e UX:** quem usa a área vê o desenho certo, e nada mudou sem querer?
2. **Arquitetura:** cada regra mora num lugar só, com a dependência na direção certa?
3. **Engenharia:** existe uma prova (um teste, o HTML comparado) que falha se a decisão for desfeita?

Em vez de corrigir cada tela, ele procura **a peça que falta** (o componente, o serviço) e a constrói. O sintoma some em todos os lugares de uma vez.

## Como resolve

1. **Audita em paralelo.** Um time de subagentes olha a área ao mesmo tempo, cada um por um ângulo: as camadas, o desenho, o navegador, o crescimento, a segurança. Nenhum recebe a hipótese de ninguém, nem o veredito de rodadas anteriores: não existe dossiê da área ([por quê](crencas.md#a-prova-antes-do-merge)).
2. **Fecha o contrato antes do código.** As decisões chegam numeradas, cada uma com o motivo e o custo, e o que muda na tela tem seção própria. Você aprova antes de existir uma linha, sempre, mesmo em modo autônomo.
3. **Executa em commits de uma PR só.** O arquiteto escreve as junções e entrega o resto a subagentes, que só trabalham em paralelo quando não dividem arquivos nem o banco de teste. Ele lê cada diff antes do commit. Com uma esteira declarada, quem escreve é ela, e ele lê o lote quando ela para. Você revisa uma PR, commit a commit.
4. **Prova antes de entregar.** O QA na tela, os testes do projeto, uma revisão de código e, por fim, uma revisão de contexto novo do diff inteiro. Depois, cada item do contrato é procurado no diff, para nenhum sumir no caminho.
5. **Deixa o caminho pronto.** O que ficou de fora vira issue, se é trabalho a fazer, ou uma linha no documento da área, se é limite ou decisão. As issues saem depois do seu OK, já na ordem em que devem ser feitas e com o comando que abre cada uma. O que a rodada ensinou sobre conduzir uma rodada fica para as próximas.

## Por que é eficiente

- **O paralelismo encurta o tempo.** Os auditores rodam ao mesmo tempo, e a auditoria leva o tempo do mais lento, e não a soma de todos. O contrato chega em minutos, e não depois de uma tarde de leitura.
- **O contrato evita o retrabalho caro.** O erro de direção aparece quando custa um parágrafo, e não depois de cinquenta arquivos escritos.
- **Cada trabalho vai ao modelo que ele pede.** O julgamento (as camadas, o desenho, as junções) vai ao modelo mais forte; o mecânico (mover, renomear, repetir um molde) vai ao mais barato. O caro só é usado onde muda o resultado.
- **Ele aprende sem inchar.** Os aprendizados de condução têm limite de 20 entradas e prazo de 8 semanas. Uma lição confirmada em duas áreas ou projetos diferentes vira uma proposta de mudança na skill, que você leva a quem mantém o plugin, e sai da lista quando a skill a incorpora.

## Quando não usar

**Para uma correção pequena, use o `/tarefa:inicio`.** O arquiteto roda vários agentes no modelo mais forte, e esse custo só compensa quando o trabalho pega uma área inteira: várias telas de um assunto, uma pasta, um fluxo que cresceu sem plano.

Ele também não é a ferramenta para um produto que ainda não existe. Sem código para auditar, o time não tem o que olhar; o que vem antes é um estudo e um teste de viabilidade descartável.

## O que é do projeto

Mora em `.claude/comportamento/arquiteto.md`, todo opcional: os documentos que estão acima do arquiteto, os contextos em que uma área cai, os ângulos a mais da auditoria, os comandos de verificação, uma esteira que execute o plano fora da sessão. A lista de seções e os padrões estão em [`comportamento.md`](comportamento.md), e o detalhe de cada uma no passo 0 do [`SKILL.md`](../plugins/tarefa/skills/arquiteto/SKILL.md).

Os aprendizados de condução moram em `~/.claude/arquiteto/aprendizados.md`, fora dos projetos, e valem para todos. O que é de um projeto só vai para os documentos dele.
