-- SILVER: trata 'N/A', converte ano pra número e resolve duplicatas
-- Regra 1: 'N/A' em Year e Publisher vira nulo
-- Regra 2: linhas idênticas (ex.: Metroid Prime no Wii) ficam só uma (DISTINCT)
-- Regra 3: mesmo jogo, plataforma e ano com vendas diferentes (ex.: Madden NFL 13) tem as vendas somadas
CREATE OR REPLACE TABLE workspace.default.silver_vgsales AS
WITH tratado AS (
  SELECT DISTINCT
    TRIM(Name) AS Name,
    Platform,
    CAST(NULLIF(TRIM(Year), 'N/A') AS INT) AS Year,
    Genre,
    NULLIF(TRIM(Publisher), 'N/A') AS Publisher,
    NA_Sales, EU_Sales, JP_Sales, Other_Sales, Global_Sales
  FROM workspace.default.bronze_vgsales
)
SELECT
  Name, Platform, Year,
  MAX(Genre) AS Genre,
  MAX(Publisher) AS Publisher,
  SUM(NA_Sales) AS NA_Sales,
  SUM(EU_Sales) AS EU_Sales,
  SUM(JP_Sales) AS JP_Sales,
  SUM(Other_Sales) AS Other_Sales,
  SUM(Global_Sales) AS Global_Sales
FROM tratado
GROUP BY Name, Platform, Year;
