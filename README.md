# VG Sales Medallion Lakehouse

Projeto de dados de ponta a ponta sobre vendas de videogames: ingestão de um CSV, tratamento em camadas (bronze, silver e gold) no Databricks e um dashboard com as análises. Feito como projeto pessoal de portfólio, com documentação de produto de dados (contrato de dados, critérios de aceite, Definition of Ready e Definition of Done).

## Dashboard

![Dashboard VG Sales](docs/dashboard.png)

O dashboard tem quatro indicadores e cinco visões:

- **Indicadores:** total de unidades vendidas (8.920.420.000), total de jogos (16.596), plataforma líder (PS2) e gênero líder (Action)
- Vendas globais por plataforma
- Vendas globais por ano, com filtro de intervalo de anos
- Vendas por gênero e região: América do Norte, Europa, Japão e outras regiões
- Top 10 publishers por venda global
- Jogo mais vendido de cada ano

**Destaque:** o Role-Playing é o único gênero em que o Japão vende mais que a América do Norte e a Europa.

## Arquitetura

O projeto segue a arquitetura medalhão, com uma tabela por responsabilidade.

| Camada | Tabela | O que contém |
| --- | --- | --- |
| Bronze | `bronze_vgsales` | O CSV original, sem alteração (16.598 linhas) |
| Silver | `silver_vgsales` | Dado tratado e sem duplicatas (16.596 linhas) |
| Gold | `gold_vendas_plataforma` | Vendas por plataforma, com vendas por região e globais |
| Gold | `gold_vendas_ano` | Vendas por ano de lançamento |
| Gold | `gold_vendas_genero_regiao` | Vendas por gênero e região |
| Gold | `gold_vendas_publisher` | Vendas por publisher |
| Gold | `gold_jogo_mais_vendido_ano` | Jogo mais vendido de cada ano |

Todas as tabelas ficam em `workspace.default`. As vendas estão em milhões de cópias.

## Regras de tratamento (bronze para silver)

- `'N/A'` em `Year` e `Publisher` vira nulo, e `Year` é convertido para inteiro (270 anos nulos e 58 publishers nulos)
- Linhas idênticas ficam apenas uma (ex.: Metroid Prime no Wii)
- Mesmo jogo, plataforma e ano com vendas diferentes têm as vendas somadas (ex.: Madden NFL 13 no PS3, 2012)
- Espaços nas pontas de `Name` são removidos
- A coluna `Rank` é removida, porque deixa de valer depois da deduplicação; nas gold, o ranking é recalculado

A bronze nunca é alterada, e a silver e as gold usam `CREATE OR REPLACE TABLE`, então podem ser recriadas a qualquer momento.

## Estrutura do repositório

```text
docs/
  contrato_silver_vgsales.md       Contrato de dados e critérios de aceite
  dashboard.png                    Print do dashboard
  requisitos.md                    Requisitos, Definition of Ready e Definition of Done
medalhao/
  bronze/
    exploracao_bronze.sql          Exploração e validação da bronze
  silver/
    silver_vgsales.sql             Tratamento da bronze
  gold/
    gold_vendas_plataforma.sql
    gold_vendas_ano.sql
    gold_vendas_genero_regiao.sql
    gold_vendas_publisher.sql
    gold_jogo_mais_vendido_ano.sql
```

## Documentação

- **[Contrato de dados da silver](docs/contrato_silver_vgsales.md):** dono, consumidores, esquema, SLA, regras de qualidade, acesso e política de mudança
- **[Critérios de aceite](docs/contrato_silver_vgsales.md#critérios-de-aceite):** 9 regras para a silver (S1 a S9) e 6 para as gold (G1 a G6), cada uma com um jeito de validar em SQL
- **[Requisitos](docs/requisitos.md#requisitos):** RF01 a RF08, mais requisitos não funcionais (custo zero, bronze imutável, tabelas reprocessáveis e padrão de nomes)
- **[Definition of Ready](docs/requisitos.md#definition-of-ready) e [Definition of Done](docs/requisitos.md#definition-of-done):** checklists para um item entrar em desenvolvimento e para ser considerado entregue

## Limitações conhecidas da fonte

A base vai até cerca de 2016, mas há dois jogos de 2017 (Phantasy Star Online 2, no PS4 e no PS Vita, e Brothers Conflict: Precious Baby, no PS Vita; somados, 0,05 milhão de cópias) e um de 2020 (Imagine: Makeup Artist, Nintendo DS, 0,29 milhão de cópias). É provável que sejam erros da fonte, que não pode ser corrigida por este projeto. O dado foi mantido nas tabelas e o dashboard filtra os anos até 2016.

Além disso, 270 jogos não têm ano e 58 não têm publisher. Eles ficam na silver com valor nulo, e as gold por ano ignoram os jogos sem ano.

## Como reproduzir

1. Baixe o `vgsales.csv` no [Video Game Sales](https://www.kaggle.com/datasets/gregorut/videogamesales), do Kaggle
2. No Databricks Free Edition, use **Add or upload data** para criar a tabela `bronze_vgsales` a partir do CSV
3. Rode `medalhao/silver/silver_vgsales.sql` e depois os cinco arquivos da pasta `medalhao/gold`
4. Crie o dashboard sobre as tabelas gold

## Tecnologias

Databricks Free Edition (SQL, tabelas Delta, dashboards), GitHub e Kaggle como fonte dos dados.
