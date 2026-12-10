-- GOLD: jogo mais vendido de cada ano (RF04)
-- Lê só da silver (G1), ignora jogos sem ano (G2), ranking recalculado na gold (G6)
-- Em caso de empate nas vendas, desempata pelo nome
-- Limitação conhecida da fonte: o ano mais recente é 2020, vindo de um único jogo
-- (Imagine: Makeup Artist, DS), fora do período da base (até cerca de 2016).
-- Provável erro na fonte; dado mantido e documentado no contrato de dados.
CREATE OR REPLACE TABLE workspace.default.gold_jogo_mais_vendido_ano AS
WITH ranking AS (
  SELECT
    Year,
    Name,
    Platform,
    Genre,
    Publisher,
    ROUND(Global_Sales, 2) AS vendas_globais,
    ROW_NUMBER() OVER (PARTITION BY Year ORDER BY Global_Sales DESC, Name) AS posicao
  FROM workspace.default.silver_vgsales
  WHERE Year IS NOT NULL
)
SELECT Year, Name, Platform, Genre, Publisher, vendas_globais
FROM ranking
WHERE posicao = 1;
