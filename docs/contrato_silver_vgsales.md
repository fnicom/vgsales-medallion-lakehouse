# Contrato de Dados — silver\_vgsales

9 de dezembro de 2026 · Francisco

## Visão geral

A `silver_vgsales` é a tabela tratada de vendas de videogames, com 16.596 linhas, uma por jogo, plataforma e ano. Ela alimenta as tabelas gold de análise de vendas.

- **Localização:** `workspace.default.silver_vgsales` (catálogo `workspace`, schema `default`)
- **Origem:** `workspace.default.bronze_vgsales`, carregada manualmente do arquivo `vgsales.csv` (Kaggle, 16.598 linhas)
- **Camada:** silver (arquitetura medalhão: bronze, silver, gold)
- **Unidade das vendas:** milhões de cópias

## Partes

O dono do dado responde por regras e mudanças; quem consome precisa ser avisado antes de qualquer alteração.

| Papel | Responsável | Responsabilidade |
| --- | --- | --- |
| Dono do dado (data owner) | Francisco (PO) | Define regras de negócio, aprova mudanças e formaliza quem acessa |
| Produtor | Time de engenharia de dados | Carrega a bronze, trata e publica a silver |
| Consumidores | Tabelas gold e analistas de vendas (a definir) | Usam a silver conforme este contrato |
| Aprovação de mudanças | Dono do dado | Valida o impacto antes de publicar nova versão |

## Esquema

A silver tem 10 colunas. A coluna `Rank` da bronze foi removida porque a posição no ranking deixa de valer depois que as duplicatas são resolvidas.

| Coluna | Tipo | Aceita nulo | Descrição de negócio |
| --- | --- | --- | --- |
| Name | texto | não | Nome do jogo, sem espaços nas pontas |
| Platform | texto | não | Plataforma de lançamento (ex.: PS3, Wii, PSV = PS Vita) |
| Year | inteiro | sim | Ano de lançamento; nulo em 270 jogos sem ano informado |
| Genre | texto | não | Gênero do jogo |
| Publisher | texto | sim | Publicadora; nulo em 58 jogos |
| NA\_Sales | decimal | não | Vendas na América do Norte, em milhões de cópias |
| EU\_Sales | decimal | não | Vendas na Europa, em milhões de cópias |
| JP\_Sales | decimal | não | Vendas no Japão, em milhões de cópias |
| Other\_Sales | decimal | não | Vendas no resto do mundo, em milhões de cópias |
| Global\_Sales | decimal | não | Vendas totais, em milhões de cópias |

Chave de unicidade: `Name` + `Platform` + `Year`.

## SLA de atualização

Valores propostos, a confirmar com os consumidores. Hoje a carga é manual, a partir de um CSV estático.

- **Frequência:** a cada carga da bronze, com a silver recriada por inteiro (`CREATE OR REPLACE TABLE`)
- **Prazo:** silver disponível até 1 hora depois de a bronze ser carregada
- **Em caso de atraso ou falha:** o dono do dado avisa os consumidores antes do horário combinado de uso

## Regras de qualidade e tratamento

A silver aplica quatro regras sobre a bronze, que nunca é alterada.

| # | Regra | Resultado |
| --- | --- | --- |
| 1 | `'N/A'` em `Year` e `Publisher` vira nulo; `Year` é convertido para inteiro | 270 anos nulos e 58 publishers nulos |
| 2 | Linhas idênticas ficam apenas uma (ex.: Metroid Prime no Wii, com vendas iguais) | 1 linha removida |
| 3 | Mesmo jogo, plataforma e ano com vendas diferentes têm as vendas somadas (ex.: Madden NFL 13 no PS3, 2012) | 1 linha consolidada |
| 4 | Espaços nas pontas de `Name` são removidos | — |

Validações após cada carga:

- Total de linhas igual a 16.596 (bronze com 16.598 menos 2 duplicatas)
- Zero ocorrências de `'N/A'` em qualquer coluna
- Zero duplicatas na chave `Name` + `Platform` + `Year`
- Nenhum nulo em `Name`, `Platform`, `Genre` e nas colunas de vendas

Observação: o dono do dado manteve na silver os jogos sem ano. Gold que agrega por ano precisa filtrar `Year IS NOT NULL`.

## Critérios de aceite

A silver só é aceita quando todas as verificações abaixo passam. Cada regra tem um jeito de validar com SQL simples.

### Silver

| # | Regra | Como validar |
| --- | --- | --- |
| S1 | A bronze nunca é alterada | `COUNT(*)` da bronze continua 16.598 |
| S2 | A silver tem 2 linhas a menos que a bronze | `COUNT(*)` da silver igual a 16.596 |
| S3 | Nenhuma coluna tem `'N/A'` | Varredura com `COUNT_IF` em todas as colunas retorna zero |
| S4 | `Year` é inteiro e tem 270 nulos | `COUNT_IF(Year IS NULL)` igual a 270 |
| S5 | `Publisher` tem 58 nulos | `COUNT_IF(Publisher IS NULL)` igual a 58 |
| S6 | Não há duplicatas na chave `Name` + `Platform` + `Year` | `GROUP BY` com `HAVING COUNT(*) > 1` retorna vazio |
| S7 | Madden NFL 13 no PS3 (2012) aparece uma vez, com as vendas somadas | `SELECT` filtrando o jogo retorna 1 linha |
| S8 | `Name`, `Platform`, `Genre` e as colunas de vendas não têm nulo | `COUNT_IF(... IS NULL)` retorna zero |
| S9 | Nome de tabela em minúsculo, com underline, sem espaço nem acento, e prefixo da camada | Revisão do nome: `bronze_`, `silver_`, `gold_` |

### Gold

Regras para as tabelas gold que alimentam o dashboard.

| # | Regra | Como validar |
| --- | --- | --- |
| G1 | A gold lê só da silver, nunca da bronze | Revisão do `FROM` da query |
| G2 | Gold agregada por ano ignora jogos sem ano | Query com `WHERE Year IS NOT NULL` |
| G3 | Vendas em milhões de cópias, arredondadas em 2 casas | `ROUND(SUM(...), 2)` nas colunas de vendas |
| G4 | O total da gold bate com o da silver | Soma de `Global_Sales` na gold igual à soma na silver, com tolerância de arredondamento |
| G5 | Uma linha por plataforma na gold de plataforma | `COUNT(*)` igual a `COUNT(DISTINCT Platform)` |
| G6 | O ranking de vendas é recalculado na gold, nunca herdado da bronze | Coluna de ranking criada com `ROW_NUMBER()` sobre `Global_Sales` |

## Limitações conhecidas da fonte

A fonte é um arquivo público e não pode ser corrigida por este projeto. Os problemas abaixo foram mantidos nas tabelas e documentados.

| Limitação | Efeito | Decisão |
| --- | --- | --- |
| Anos de lançamento fora do período da base, que vai até cerca de 2016: dois jogos de 2017 (Phantasy Star Online 2, no PS4 e no PS Vita, e Brothers Conflict: Precious Baby, no PS Vita; somados, 0,05 milhão de cópias) e um de 2020 (Imagine: Makeup Artist, Nintendo DS, 0,29 milhão de cópias) | A gold do jogo mais vendido por ano mostra 2017 e 2020 como últimos anos, com jogos de vendas muito baixas | Dado mantido na silver e na gold, porque a fonte não pode ser corrigida. Provável erro na fonte. O dashboard filtra os anos até 2016 |
| 270 jogos sem ano e 58 sem publisher | Não entram em agregações por ano; aparecem como nulo nas tabelas | Mantidos na silver com nulo; gold por ano filtra `Year IS NOT NULL` (G2) |

## Acesso e classificação

O acesso é concedido por grupo, e o dono do dado formaliza quem participa de cada um. Pedidos individuais passam pelo dono do dado.

| Grupo | Permissão | Quem participa |
| --- | --- | --- |
| Engenharia de dados | Leitura e escrita | Time produtor |
| Consumidores de vendas | Somente leitura | Analistas e tabelas gold (lista a definir) |

Classificação: dado público, sem informação pessoal, portanto fora do escopo da LGPD. A base é do Kaggle e não contém dados de clientes.

## Política de mudança

Qualquer mudança neste contrato é comunicada aos consumidores antes de entrar em vigor, para que eles se adaptem sem quebrar relatórios.

| Tipo de mudança | Exemplo | Aviso mínimo |
| --- | --- | --- |
| Quebra de compatibilidade | Remover ou renomear coluna, mudar tipo, mudar a chave de unicidade | 15 dias, com nova versão major |
| Mudança de regra | Trocar a soma de duplicatas por manter a maior venda | 7 dias |
| Adição compatível | Nova coluna ao final da tabela | Aviso no mesmo dia |

Fluxo: o produtor propõe a mudança, o dono do dado aprova, os consumidores são notificados e a nova versão é publicada. Prazos acima são propostos e podem ser ajustados com os consumidores.

## Histórico de versões

| Versão | Data | Mudança |
| --- | --- | --- |
| 1.0 | 09/12/2026 | Primeira versão: silver criada a partir da bronze com as regras 1 a 4 |
