-- GOLD: vendas por plataforma (RF03)
-- Lê só da silver (G1), vendas em milhões com 2 casas (G3), uma linha por plataforma (G5)
-- Resultado: 31 plataformas, PS2 lidera em vendas globais
CREATE OR REPLACE TABLE workspace.default.gold_vendas_plataforma AS
SELECT
  Platform,
  COUNT(*) AS qtd_jogos,
  ROUND(SUM(NA_Sales), 2) AS vendas_na,
  ROUND(SUM(EU_Sales), 2) AS vendas_eu,
  ROUND(SUM(JP_Sales), 2) AS vendas_jp,
  ROUND(SUM(Other_Sales), 2) AS vendas_outros,
  ROUND(SUM(Global_Sales), 2) AS vendas_globais
FROM workspace.default.silver_vgsales
GROUP BY Platform;
