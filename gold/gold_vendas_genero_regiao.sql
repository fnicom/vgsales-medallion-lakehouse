-- GOLD: vendas por gênero e região (RF05)
-- Lê só da silver (G1), vendas em milhões com 2 casas (G3), uma linha por gênero
CREATE OR REPLACE TABLE workspace.default.gold_vendas_genero_regiao AS
SELECT
  Genre,
  COUNT(*) AS qtd_jogos,
  ROUND(SUM(NA_Sales), 2) AS vendas_na,
  ROUND(SUM(EU_Sales), 2) AS vendas_eu,
  ROUND(SUM(JP_Sales), 2) AS vendas_jp,
  ROUND(SUM(Other_Sales), 2) AS vendas_outros,
  ROUND(SUM(Global_Sales), 2) AS vendas_globais
FROM workspace.default.silver_vgsales
GROUP BY Genre;

-- Uma linha por gênero: as duas colunas têm que dar o mesmo número
SELECT COUNT(*) AS linhas, COUNT(DISTINCT Genre) AS generos
FROM workspace.default.gold_vendas_genero_regiao;

-- O total da gold tem que bater com o da silver (diferença de até 0,05 por arredondamento)
SELECT
  (SELECT ROUND(SUM(vendas_globais), 2) FROM workspace.default.gold_vendas_genero_regiao) AS total_gold,
  (SELECT ROUND(SUM(Global_Sales), 2) FROM workspace.default.silver_vgsales) AS total_silver;
