<p align="center">
  <img src="imagens/banner.png" alt="banner">
</p>

# Atendimento ao Cliente | Análise de Desempenho do SAC

## Sobre o projeto

Este projeto foi desenvolvido como parte dos desafios técnicos do Bootcamp de Analista de Dados, com o objetivo de analisar o desempenho de uma central de atendimento ao cliente (SAC).

A proposta consiste em explorar uma base de dados fictícia, composta por 10.400 clientes e 42.000 chamados, para identificar padrões de atendimento, avaliar a eficiência operacional e compreender os fatores associados à satisfação dos clientes.

Para apresentar os resultados, desenvolvi um relatório interativo no Power BI, permitindo a análise dos indicadores sob diferentes perspectivas.

## Objetivos

- Analisar o volume e a distribuição dos chamados.
- Avaliar o desempenho dos canais de atendimento.
- Identificar os principais motivos de contato.
- Investigar a relação entre o tempo de atendimento e a satisfação dos clientes.
- Avaliar a eficiência na resolução de chamados no primeiro contato.
- Identificar oportunidades de melhoria na experiência do cliente.

## Ferramentas e tecnologias

- **Power BI:** desenvolvimento do relatório interativo e visualização dos dados.

## Estrutura dos dados

A base de dados é composta por duas tabelas relacionadas pelo campo `cliente_id`, com cardinalidade de um para muitos (1:N).

| Tabela | Classificação | Registros |
|---|---|---:|
| Clientes | Dimensão | 10.400 |
| Chamados | Fato | 42.000 |
| **Total** | | **52.400** |

**Período analisado:** 01/01/2025 a 01/08/2026.

### Clientes

- Identificação do cliente
- Segmento
- Canal preferencial
- Data de cadastro

### Chamados

- Identificação do chamado
- Identificação do cliente
- Data e hora de abertura
- Canal de atendimento
- Motivo do contato
- Tempo de atendimento
- Nota de satisfação
- Resolução no primeiro contato

## Indicadores de desempenho (KPIs)

| Indicador | Descrição |
|---|---|
| Total de chamados | Quantidade de chamados registrados |
| Total de clientes | Quantidade de clientes cadastrados |
| Tempo Médio de Atendimento (TMA) | Duração média dos atendimentos em minutos |
| First Contact Resolution (FCR) | Percentual de chamados resolvidos no primeiro contato |
| Satisfação média | Média das avaliações recebidas em uma escala de 1 a 5 |

## Perguntas de negócio

- Quais canais concentram o maior volume de atendimentos?
- Quais são os principais motivos de abertura de chamados?
- Existe relação entre o tempo de atendimento e a satisfação dos clientes?
- Chamados resolvidos no primeiro contato apresentam melhores avaliações?
- Quais segmentos apresentam maior demanda por atendimento?
- Como o volume de chamados evolui ao longo do período analisado?

## Dashboard

<!-- Insira abaixo a imagem do seu dashboard -->

![Dashboard de Atendimento ao Cliente](imagens/dashboard.png)

<!-- Substitua pelo link público do relatório -->

[Visualizar relatório interativo no Power BI](LINK_DO_RELATORIO)

## Análise e recomendações

A análise conjunta dos indicadores permite avaliar a eficiência operacional da central de atendimento e a qualidade da experiência oferecida aos clientes.

Um tempo de atendimento reduzido, por exemplo, não garante que o problema tenha sido solucionado. Por isso, é importante acompanhar esse indicador em conjunto com a taxa de resolução no primeiro contato e as avaliações de satisfação.

A partir dessa perspectiva, algumas recomendações podem orientar a gestão do atendimento:

- Priorizar a investigação dos motivos de contato com maior volume e menor taxa de resolução.
- Identificar oportunidades de capacitação das equipes.
- Monitorar a satisfação dos clientes por canal e segmento.
- Acompanhar a evolução dos indicadores para avaliar a efetividade das ações implementadas.

## Competências desenvolvidas

- Análise exploratória de dados
- Modelagem e relacionamento de dados
- Definição e acompanhamento de KPIs
- Visualização de dados
- Desenvolvimento de dashboards interativos
- Análise de indicadores de negócio
- Data Storytelling

## Fonte dos dados

Os dados utilizados neste projeto são fictícios, gerados em Python com as bibliotecas Pandas, NumPy e Faker, exclusivamente para fins educacionais.

As relações entre tempo de atendimento, resolução no primeiro contato e satisfação fazem parte das regras de geração dos dados e devem ser interpretadas considerando esse contexto.
