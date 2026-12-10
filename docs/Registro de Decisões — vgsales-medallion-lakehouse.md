# Registro de Decisões — vgsales-medallion-lakehouse

Dec 10, 2026 · @Francisco

O projeto tem 12 decisões registradas, da arquitetura ao dashboard. Cada linha diz o que foi decidido, por quê e onde a decisão aparece.

| ID | Decisão | Motivo | Onde aparece |
| --- | --- | --- | --- |
| D01 | Arquitetura medalhão em três camadas: bronze, silver e gold | Separar o dado cru, o dado tratado e o dado pronto para consumo | Todo o projeto |
| D02 | Nomes das camadas em inglês (bronze, silver, gold) | Padrão usado no mercado e nas vagas | Tabelas, README, documentos |
| D03 | Bronze é cópia crua do CSV, sem contrato de dados próprio | Só a silver consome a bronze; a origem está descrita no README | `bronze_vgsales` |
| D04 | Valores 'N/A' viram nulo em `Year` e `Publisher` | 'N/A' é texto e impede o `CAST` do ano para inteiro | `silver_vgsales` |
| D05 | Remover duplicatas exatas com `DISTINCT` antes de agrupar | Linhas idênticas (ex.: Metroid Prime sem ano) contariam duas vezes | `silver_vgsales` |
| D06 | Agrupar por `Name`, `Platform` e `Year` somando as vendas de duplicatas com valores diferentes | Garantir uma linha por jogo, plataforma e ano; `Genre` e `Publisher` pegam o `MAX` do grupo | `silver_vgsales` |
| D07 | Remover a coluna `Rank` | Ela depende do conjunto original e perde o sentido depois da deduplicação; o ranking é recalculado na gold | `silver_vgsales` |
| D08 | Manter os anos 2017 e 2020 da fonte e documentar o erro | Corrigir a fonte está fora do escopo; o dado fica rastreável | Contratos da silver e da gold |
| D09 | Dashboard filtra os anos até 2016 | Os anos 2017 e 2020 vêm de um jogo cada e distorcem os gráficos | Dashboard VG Sales |
| D10 | Publisher nulo vira 'Desconhecido' somente na gold; a silver mantém o nulo | A silver preserva o fato da fonte; a gold prepara o dado para o dashboard | `gold_vendas_publisher` |
| D11 | Gold recriada por completo com `CREATE OR REPLACE TABLE`, sempre lendo só da silver | Simples de reproduzir e sem carga incremental num projeto deste tamanho | Todas as gold |
| D12 | Contrato de dados para silver e gold, não para a bronze | O contrato vale onde há consumidor definido | Documentos do projeto |

Outras decisões menores: vendas em milhões com 2 casas (G3), jogos sem ano ficam fora das tabelas por ano (G2), ranking do jogo mais vendido recalculado na gold com desempate por nome (G6), e dashboard entregue em PDF porque o tema claro não pôde ser salvo na Free Edition.
