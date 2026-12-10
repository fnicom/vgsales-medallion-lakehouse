# Documentação Completa — vgsales-medallion-lakehouse

Dec 10, 2026 · @Francisco

## Visão e escopo

O projeto entrega, de ponta a ponta, um produto de dados de vendas de videogames: ingestão de um CSV do Kaggle, tratamento em camadas (bronze, silver e gold) no Databricks Free Edition e um dashboard com as análises. É um projeto pessoal de portfólio, versionado no GitHub.

| Dentro do escopo | Fora do escopo |
| --- | --- |
| Ingestão manual do `vgsales.csv` na bronze | Agendamento ou orquestração das cargas |
| Tratamento na silver e 5 tabelas gold | Carga incremental e dados em tempo real |
| Dashboard com 4 indicadores e 5 visões | Correção dos erros da fonte |
| Contratos de dados, critérios de aceite, DoR e DoD | Dados de clientes ou informação pessoal |

## Arquitetura

O dado passa por três camadas, sempre no catálogo `workspace`, schema `default`. Cada camada lê só da anterior.

| Camada | Tabela | O que faz | Contrato |
| --- | --- | --- | --- |
| bronze | `bronze_vgsales` | Cópia crua do CSV, com 16.598 linhas, nunca alterada | Não tem |
| silver | `silver_vgsales` | Dado tratado: 16.596 linhas, uma por jogo, plataforma e ano | Contrato da silver |
| gold | 5 tabelas `gold_*` | Agregações prontas para o dashboard | Contrato da gold |

As 5 tabelas gold são `gold_vendas_plataforma`, `gold_jogo_mais_vendido_ano`, `gold_vendas_genero_regiao`, `gold_vendas_publisher` e `gold_vendas_ano`.

## Requisitos

### Funcionais

| # | Requisito | Status |
| --- | --- | --- |
| RF01 | Ingerir o `vgsales.csv` na `bronze_vgsales`, sem alterar os dados | Feito |
| RF02 | Tratar a bronze na `silver_vgsales`: 'N/A' vira nulo, ano vira inteiro e duplicatas são resolvidas | Feito |
| RF03 | Criar a gold de vendas por plataforma, com vendas por região e globais | Feito |
| RF04 | Criar a gold do jogo mais vendido de cada ano | Feito |
| RF05 | Criar a gold de vendas por gênero e região | Feito |
| RF06 | Criar a gold de vendas por publisher | Feito |
| RF07 | Montar o dashboard com as visões de plataforma, jogos por ano, gênero, publisher e região | Feito |
| RF08 | Versionar queries e documentação no GitHub, com README e prints do dashboard | Em andamento |

### Não funcionais

- **Custo zero:** tudo roda no Databricks Free Edition e no GitHub gratuito
- **Bronze imutável:** nenhuma query escreve na bronze depois da ingestão
- **Reprocessável:** silver e gold usam `CREATE OR REPLACE TABLE` e podem ser recriadas a qualquer momento
- **Padrão de nomes:** minúsculo, com underline, sem espaço nem acento, com prefixo da camada
- **Volume:** 16.596 linhas na silver, o que cabe no warehouse pequeno da Free Edition

## Critérios de aceite

Cada requisito é aceito quando passa nos testes abaixo. As regras S1 a S9 e G1 a G7 estão detalhadas nos contratos da silver e da gold.

### Por requisito

| Requisito | Aceito quando |
| --- | --- |
| RF01 | A bronze tem 16.598 linhas e as 11 colunas do CSV (S1) |
| RF02 | Regras S2 a S9 passam: 16.596 linhas, zero 'N/A', 270 anos nulos, 58 publishers nulos, zero duplicatas |
| RF03 | Uma linha por plataforma (G5); soma de `Global_Sales` igual à da silver (G4); vendas em milhões com 2 casas (G3) |
| RF04 | Exatamente um jogo por ano, calculado só com jogos que têm ano (G2); ranking recalculado (G6) |
| RF05 | Soma das vendas por gênero e região bate com a silver (G4) |
| RF06 | Soma das vendas por publisher bate com a silver (G4); os 58 sem publisher aparecem agrupados como 'Desconhecido' (G7) |
| RF07 | Cada gráfico lê de uma tabela gold (G1) e os totais do dashboard batem com a silver |
| RF08 | Repositório com pastas `bronze`, `silver` e `gold`, documentação em `docs` e README com prints do dashboard |

### Regras da silver

| # | Regra | Como validar |
| --- | --- | --- |
| S1 | A bronze nunca é alterada | `COUNT(*)` da bronze continua 16.598 |
| S2 | A silver tem 2 linhas a menos que a bronze | `COUNT(*)` da silver igual a 16.596 |
| S3 | Nenhuma coluna tem 'N/A' | Varredura com `COUNT_IF` em todas as colunas retorna zero |
| S4 | `Year` é inteiro e tem 270 nulos | `COUNT_IF(Year IS NULL)` igual a 270 |
| S5 | `Publisher` tem 58 nulos | `COUNT_IF(Publisher IS NULL)` igual a 58 |
| S6 | Não há duplicatas na chave `Name` + `Platform` + `Year` | `GROUP BY` com `HAVING COUNT(*) > 1` retorna vazio |
| S7 | Madden NFL 13 no PS3 (2012) aparece uma vez, com as vendas somadas | `SELECT` filtrando o jogo retorna 1 linha |
| S8 | `Name`, `Platform`, `Genre` e as colunas de vendas não têm nulo | `COUNT_IF(... IS NULL)` retorna zero |
| S9 | Nome de tabela em minúsculo, com underline, sem espaço nem acento, e prefixo da camada | Revisão do nome: `bronze_`, `silver_`, `gold_` |

### Regras da gold

| # | Regra | Como validar |
| --- | --- | --- |
| G1 | A gold lê só da silver, nunca da bronze | Revisão do `FROM` da query |
| G2 | Gold agregada por ano ignora jogos sem ano | Query com `WHERE Year IS NOT NULL` |
| G3 | Vendas em milhões de cópias, arredondadas em 2 casas | `ROUND(SUM(...), 2)` nas colunas de vendas |
| G4 | O total da gold bate com o da silver (8.920,42), com diferença de até 0,05 por arredondamento; em `gold_vendas_ano`, total da gold mais total sem ano igual ao total da silver | Comparação das somas de `vendas_globais` e `Global_Sales` |
| G5 | Uma linha por chave em cada tabela | `COUNT(*)` igual a `COUNT(DISTINCT chave)` |
| G6 | O ranking do jogo mais vendido é recalculado na gold, com desempate pelo nome | `ROW_NUMBER()` sobre `Global_Sales` |
| G7 | Jogos sem publisher aparecem como 'Desconhecido' (58 jogos) | `SELECT` filtrando 'Desconhecido' retorna `qtd_jogos` igual a 58 |

## Dicionário de dados

### silver\_vgsales

Chave de unicidade: `Name` + `Platform` + `Year`. A coluna `Rank` da bronze não existe na silver.

| Coluna | Tipo | Aceita nulo | Descrição |
| --- | --- | --- | --- |
| `Name` | texto | não | Nome do jogo, sem espaços nas pontas |
| `Platform` | texto | não | Plataforma de lançamento (ex.: PS3, Wii, PSV = PS Vita) |
| `Year` | inteiro | sim | Ano de lançamento; nulo em 270 jogos sem ano informado |
| `Genre` | texto | não | Gênero do jogo |
| `Publisher` | texto | sim | Publicadora; nulo em 58 jogos |
| `NA_Sales` | decimal | não | Vendas na América do Norte, em milhões de cópias |
| `EU_Sales` | decimal | não | Vendas na Europa, em milhões de cópias |
| `JP_Sales` | decimal | não | Vendas no Japão, em milhões de cópias |
| `Other_Sales` | decimal | não | Vendas no resto do mundo, em milhões de cópias |
| `Global_Sales` | decimal | não | Vendas totais, em milhões de cópias |

### Tabelas gold

As gold de plataforma, gênero, publisher e ano têm uma coluna de chave (`Platform`, `Genre`, `Publisher` ou `Year`) e as mesmas colunas de métricas:

| Coluna | Descrição |
| --- | --- |
| `qtd_jogos` | Quantidade de jogos da silver no grupo |
| `vendas_na` | Vendas na América do Norte, em milhões |
| `vendas_eu` | Vendas na Europa, em milhões |
| `vendas_jp` | Vendas no Japão, em milhões |
| `vendas_outros` | Vendas nas outras regiões, em milhões |
| `vendas_globais` | Vendas globais, em milhões |

A `gold_jogo_mais_vendido_ano` tem as colunas `Year`, `Name`, `Platform`, `Genre`, `Publisher` e `vendas_globais`, com uma linha por ano. O esquema completo está no contrato da gold.

## Definition of Ready

Um item só entra em desenvolvimento quando todos os pontos abaixo estão marcados.

- [ ] A pergunta de negócio que o item responde está escrita em uma frase
- [ ] A tabela de origem existe e passou nos critérios de aceite da camada anterior
- [ ] As colunas usadas e a granularidade (uma linha por quê) estão definidas
- [ ] As regras de negócio estão escritas, inclusive o tratamento de nulos
- [ ] Os critérios de aceite do item estão definidos e cada um tem um jeito de validar
- [ ] O dono do dado e os consumidores estão identificados
- [ ] O item cabe em uma sessão de trabalho; se não couber, foi dividido

## Definition of Done

Um item só é considerado entregue quando todos os pontos abaixo estão marcados.

- [ ] A query roda sem erro e cria a tabela com o nome no padrão da camada
- [ ] Todos os critérios de aceite do item passaram, com o resultado registrado em comentário na própria query
- [ ] O código está versionado no GitHub, na pasta da camada, com mensagem de commit clara
- [ ] O contrato de dados e o histórico de versões estão atualizados
- [ ] Os totais foram conferidos contra a camada anterior
- [ ] O dono do dado revisou o resultado
- [ ] Para itens de dashboard: o gráfico foi conferido contra a tabela gold e o print está no README

## Limitações conhecidas

A base vai até cerca de 2016, mas há um jogo de 2017 (Phantasy Star Online 2, 0,03 milhão) e um de 2020 (Imagine: Makeup Artist, 0,29 milhão). Provavelmente são erros da fonte. O dado foi mantido na silver e na gold, e o dashboard filtra os anos até 2016.

Os 270 jogos sem ano e os 58 sem publisher ficam como nulo na silver. As gold por ano ignoram os sem ano (G2), e a gold de publisher agrupa os sem publisher como 'Desconhecido'.

## Como reproduzir

1. Baixar o `vgsales.csv` do Kaggle e carregar na `bronze_vgsales`, sem alterar os dados.
2. Rodar `silver/silver_vgsales.sql` e conferir as regras S1 a S9.
3. Rodar os 5 scripts da pasta `gold` e conferir as regras G1 a G7.
4. Criar o dashboard sobre as tabelas gold.

## Documentos relacionados

- [Contrato de dados da silver](https://claude.ai/artifact/UqbwFSnP4M5ezshknmfhBE)
- [Contrato de dados da gold](https://claude.ai/artifact/Bsci7z7zSDsU2WbaxQJCcg)
- [Registro de decisões](https://claude.ai/artifact/AuxeTYFaMV4SFXPDiEMbtp)
- [Repositório no GitHub](https://github.com/fnicom/vgsales-medallion-lakehouse)
