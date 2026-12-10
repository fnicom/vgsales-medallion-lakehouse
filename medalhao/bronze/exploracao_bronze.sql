-- Exploração da camada bronze: workspace.default.bronze_vgsales
-- Origem: upload manual do vgsales.csv (Kaggle)

-- 1. Total de registros (deu 16.598)
SELECT COUNT(*) FROM workspace.default.bronze_vgsales;

-- 2. Anos distintos, em ordem, para achar valor estranho (apareceu 'N/A')
SELECT DISTINCT Year FROM workspace.default.bronze_vgsales ORDER BY Year;

-- 3. Jogos com ano 'N/A' (deu 271)
SELECT COUNT(*) FROM workspace.default.bronze_vgsales WHERE Year = 'N/A';

-- 4. Jogos com ano nulo de verdade (deu 0)
SELECT COUNT(*) FROM workspace.default.bronze_vgsales WHERE Year IS NULL;

-- 5. Amostra das colunas
SELECT * FROM workspace.default.bronze_vgsales LIMIT 10;

-- 6. Varredura: conta nulo, vazio ou 'N/A' em cada coluna
-- Resultado: só Year (271) e Publisher (58) têm problema; demais colunas zeradas
SELECT
  COUNT_IF(Rank IS NULL) AS rank_problema,
  COUNT_IF(Name IS NULL OR TRIM(Name) IN ('', 'N/A')) AS name_problema,
  COUNT_IF(Platform IS NULL OR TRIM(Platform) IN ('', 'N/A')) AS platform_problema,
  COUNT_IF(Year IS NULL OR TRIM(Year) IN ('', 'N/A')) AS year_problema,
  COUNT_IF(Genre IS NULL OR TRIM(Genre) IN ('', 'N/A')) AS genre_problema,
  COUNT_IF(Publisher IS NULL OR TRIM(Publisher) IN ('', 'N/A')) AS publisher_problema,
  COUNT_IF(NA_Sales IS NULL) AS na_sales_problema,
  COUNT_IF(EU_Sales IS NULL) AS eu_sales_problema,
  COUNT_IF(JP_Sales IS NULL) AS jp_sales_problema,
  COUNT_IF(Other_Sales IS NULL) AS other_sales_problema,
  COUNT_IF(Global_Sales IS NULL) AS global_sales_problema
FROM workspace.default.bronze_vgsales;

-- 7. Duplicatas por nome, plataforma e ano
-- Resultado: 2 casos reais (Madden NFL 13 no PS3 e Wii de Asobu: Metroid Prime, sem ano)
SELECT Name, Platform, Year, COUNT(*) AS qtd
FROM workspace.default.bronze_vgsales
GROUP BY Name, Platform, Year
HAVING COUNT(*) > 1;
