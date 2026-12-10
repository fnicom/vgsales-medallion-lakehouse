-- GOLD: vendas por ano (apoia o dashboard, RF07)
-- Lê só da silver (G1), ignora jogos sem ano (G2), vendas em milhões com 2 casas (G3), uma linha por ano
-- Limitação conhecida da fonte: o ano 2020 vem de um único jogo, fora do período da base
CREATE OR REPLACE TABLE workspace.default.gold_vendas_ano AS
SELECT
  Year,
  COUNT(*) AS qtd_jogos,
  ROUND(SUM(NA_Sales), 2) AS vendas_na,
  ROUND(SUM(EU_Sales), 2) AS vendas_eu,
  ROUND(SUM(JP_Sales), 2) AS vendas_jp,
  ROUND(SUM(Other_Sales), 2) AS vendas_outros,
  ROUND(SUM(Global_Sales), 2) AS vendas_globais
FROM workspace.default.silver_vgsales
WHERE Year IS NOT NULL
GROUP BY Year;

-- Uma linha por ano: as duas colunas têm que dar o mesmo número (39)
SELECT COUNT(*) AS linhas, COUNT(DISTINCT Year) AS anos
FROM workspace.default.gold_vendas_ano;

-- Aqui o total é menor que o da silver, porque os jogos sem ano ficam de fora.
-- A soma das duas primeiras colunas tem que bater com a terceira (diferença de até 0,05)
SELECT
  (SELECT ROUND(SUM(vendas_globais), 2) FROM workspace.default.gold_vendas_ano) AS total_gold,
  (SELECT ROUND(SUM(Global_Sales), 2) FROM workspace.default.silver_vgsales WHERE Year IS NULL) AS total_sem_ano,
  (SELECT ROUND(SUM(Global_Sales), 2) FROM workspace.default.silver_vgsales) AS total_silver;
