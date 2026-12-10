# Documentação do Projeto — vgsales-medallion-lakehouse

9 de dezembro de 2026 · Francisco

## Documentos do projeto

Um projeto de dados precisa de oito documentos. Neste projeto, ainda faltam o contrato de dados da gold, o registro de decisões e parte do dicionário de dados.

| Documento | Para que serve | Neste projeto |
| --- | --- | --- |
| Visão e escopo | Diz qual problema o produto resolve e o que fica de fora | Este documento, na seção de requisitos |
| Requisitos funcionais e não funcionais | Lista o que o produto precisa fazer e as restrições | Este documento |
| Contrato de dados | Combinado entre quem produz e quem consome cada tabela | [Feito para a silver](contrato_silver_vgsales.md); falta o da gold |
| Critérios de aceite | Testes que provam que o combinado foi cumprido | Feito, dentro do contrato da silver |
| Definition of Ready e Definition of Done | Quando um item pode começar e quando está entregue | Este documento |
| Dicionário de dados | Significado de cada coluna | Parcial: esquema no contrato da silver |
| README do repositório | Mostra o projeto, as camadas e os prints do dashboard | [Feito](../README.md) |
| Registro de decisões | Por que uma regra foi escolhida (ex.: somar duplicatas com vendas diferentes) | A fazer |

## Requisitos

O produto é um dashboard de vendas de videogames, alimentado por tabelas gold construídas sobre a arquitetura medalhão (bronze, silver e gold) no Databricks Free Edition.

### Funcionais

| # | Requisito | Status |
| --- | --- | --- |
| RF01 | Ingerir o `vgsales.csv` na `bronze_vgsales`, sem alterar os dados | Feito |
| RF02 | Tratar a bronze na `silver_vgsales`: `'N/A'` vira nulo, ano vira inteiro e duplicatas são resolvidas | Feito |
| RF03 | Criar a gold de vendas por plataforma, com vendas por região e globais | Feito |
| RF04 | Criar a gold do jogo mais vendido de cada ano | Feito |
| RF05 | Criar a gold de vendas por gênero e região | Feito |
| RF06 | Criar a gold de vendas por publisher | Feito |
| RF07 | Montar o dashboard com as visões de plataforma, jogos por ano, gênero, publisher e região | Feito |
| RF08 | Versionar queries e documentação no GitHub, com README e prints do dashboard | Feito |

### Não funcionais

- **Custo zero:** tudo roda no Databricks Free Edition e no GitHub gratuito
- **Bronze imutável:** nenhuma query escreve na bronze depois da ingestão
- **Reprocessável:** silver e gold usam `CREATE OR REPLACE TABLE` e podem ser recriadas a qualquer momento
- **Padrão de nomes:** minúsculo, com underline, sem espaço nem acento, com prefixo da camada
- **Volume:** 16.596 linhas na silver, o que cabe no warehouse pequeno da Free Edition

## Critérios de aceite

Cada requisito é aceito quando passa nos testes abaixo. As regras S1 a S9 e G1 a G6 estão detalhadas no [contrato de dados da silver](contrato_silver_vgsales.md#critérios-de-aceite).

| Requisito | Aceito quando |
| --- | --- |
| RF01 | A bronze tem 16.598 linhas e as 11 colunas do CSV (S1) |
| RF02 | Regras S2 a S9 passam: 16.596 linhas, zero `'N/A'`, 270 anos nulos, 58 publishers nulos, zero duplicatas |
| RF03 | Uma linha por plataforma (G5); soma de `Global_Sales` igual à da silver (G4); vendas em milhões com 2 casas (G3) |
| RF04 | Exatamente um jogo por ano, calculado só com jogos que têm ano (G2); ranking recalculado (G6) |
| RF05 | Soma das vendas por gênero e região bate com a silver (G4) |
| RF06 | Soma das vendas por publisher bate com a silver (G4); os 58 sem publisher aparecem agrupados como "Desconhecido" |
| RF07 | Cada gráfico lê de uma tabela gold (G1) e os totais do dashboard batem com a silver |
| RF08 | Repositório com pastas `bronze`, `silver` e `gold` dentro de `medalhao`, contrato em `docs` e README com prints do dashboard |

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
