-- GOLD: vendas por publisher (RF06)
-- Lê só da silver (G1), vendas em milhões com 2 casas (G3), uma linha por publisher
-- Os jogos sem publisher na fonte ficam agrupados como 'Desconhecido'
CREATE OR REPLACE TABLE workspace.default.gold_vendas_publisher AS
SELECT
  COALESCE(Publisher, 'Desconhecido') AS Publisher,
  COUNT(*) AS qtd_jogos,
  ROUND(SUM(NA_Sales), 2) AS vendas_na,
  ROUND(SUM(EU_Sales), 2) AS vendas_eu,
  ROUND(SUM(JP_Sales), 2) AS vendas_jp,
  ROUND(SUM(Other_Sales), 2) AS vendas_outros,
  ROUND(SUM(Global_Sales), 2) AS vendas_globais
FROM workspace.default.silver_vgsales
GROUP BY COALESCE(Publisher, 'Desconhecido');

-- Os 58 jogos sem publisher têm que aparecer aqui (qtd_jogos = 58)
SELECT * FROM workspace.default.gold_vendas_publisher WHERE Publisher = 'Desconhecido';

-- Uma linha por publisher: as duas colunas têm que dar o mesmo número
SELECT COUNT(*) AS linhas, COUNT(DISTINCT Publisher) AS publishers
FROM workspace.default.gold_vendas_publisher;

-- O total da gold tem que bater com o da silver (8.920,42, diferença de até 0,05 por arredondamento)
SELECT
  (SELECT ROUND(SUM(vendas_globais), 2) FROM workspace.default.gold_vendas_publisher) AS total_gold,
  (SELECT ROUND(SUM(Global_Sales), 2) FROM workspace.default.silver_vgsales) AS total_silver;
