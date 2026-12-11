-- Pergunta de negócio: Como o tempo médio de atendimento varia entre os turnos?
-- Métrica: fato_chamado.tempo_atendimento_min
-- Categoria da tabela nova: dim_atendente.turno
-- Decisão: escolher em qual turno investigar atendimentos mais demorados.

-- Consulta 01
USE db_atendimento_cliente;
SHOW TABLES;

-- Consulta 02
DESCRIBE fato_chamado;
DESCRIBE dim_cliente;
DESCRIBE dim_atendente;

-- Consulta 03
SELECT 'dim_cliente' AS tabela, COUNT(*) AS linhas
FROM dim_cliente
UNION ALL
SELECT 'dim_atendente', COUNT(*)
FROM dim_atendente
UNION ALL
SELECT 'fato_chamado', COUNT(*)
FROM fato_chamado;

-- Consulta 04
SELECT 'dim_cliente' AS tabela,
       COUNT(*) AS linhas,
       COUNT(DISTINCT cliente_id) AS ids_distintos
FROM dim_cliente
UNION ALL
SELECT 'dim_atendente', COUNT(*), COUNT(DISTINCT atendente_id)
FROM dim_atendente
UNION ALL
SELECT 'fato_chamado', COUNT(*), COUNT(DISTINCT chamado_id)
FROM fato_chamado;

-- Consulta 05
SELECT 'cliente_id' AS chave,
       SUM(CASE WHEN f.cliente_id IS NULL THEN 1 ELSE 0 END) AS fk_vazia,
       SUM(CASE
               WHEN f.cliente_id IS NOT NULL AND c.cliente_id IS NULL THEN 1
               ELSE 0
           END) AS fk_sem_cadastro
FROM fato_chamado AS f
LEFT JOIN dim_cliente AS c ON f.cliente_id = c.cliente_id

UNION ALL

SELECT 'atendente_id',
       SUM(CASE WHEN f.atendente_id IS NULL THEN 1 ELSE 0 END),
       SUM(CASE
               WHEN f.atendente_id IS NOT NULL AND a.atendente_id IS NULL THEN 1
               ELSE 0
           END)
FROM fato_chamado AS f
LEFT JOIN dim_atendente AS a ON f.atendente_id = a.atendente_id;

-- Consulta 06
SELECT COUNT(*) AS total,
       COUNT(tempo_atendimento_min) AS tempos_preenchidos,
       COUNT(*) - COUNT(tempo_atendimento_min) AS tempos_ausentes
FROM fato_chamado;

-- Consulta 07a: cinco atendentes com mais chamados
SELECT atendente_id, COUNT(*) AS total_chamados
FROM fato_chamado
GROUP BY atendente_id
ORDER BY total_chamados DESC, atendente_id
LIMIT 5;

-- Consulta 07b: cinco clientes com mais chamados
SELECT cliente_id, COUNT(*) AS total_chamados
FROM fato_chamado
GROUP BY cliente_id
ORDER BY total_chamados DESC, cliente_id
LIMIT 5;

-- Consulta 08: contagem antes e depois de cada INNER JOIN
SELECT
    (SELECT COUNT(*) FROM fato_chamado) AS linhas_fato,
    (
        SELECT COUNT(*)
        FROM fato_chamado AS f
        INNER JOIN dim_atendente AS a
            ON f.atendente_id = a.atendente_id
    ) AS linhas_apos_join_atendente,
    (
        SELECT COUNT(*)
        FROM fato_chamado AS f
        INNER JOIN dim_cliente AS c
            ON f.cliente_id = c.cliente_id
    ) AS linhas_apos_join_cliente;
    
-- Leitura da cardinalidade
-- A fato tem 42.000 chamados. Cada INNER JOIN, com dim_atendente
-- e com dim_cliente, retornou os mesmos 42.000 chamados.
-- A Consulta 07 mostrou vários chamados por atendente e por cliente.
-- Com as chaves conferidas, os resultados confirmam as duas relações 1:N do DER.

-- Generated-by: AI (ChatGPT)
-- AI-Generated-Date: 2026-12-10
-- SPDX-SnippetCopyrightText: AI-Assisted Code
-- SPDX-License-Identifier: MIT

-- Consulta 09: tempo de atendimento por turno do atendente
SELECT
    a.turno,
    COUNT(*) AS total_chamados,
    ROUND(AVG(f.tempo_atendimento_min), 2) AS media_min,
    ROUND(STDDEV_SAMP(f.tempo_atendimento_min), 2) AS desvio_padrao_min
FROM fato_chamado AS f
INNER JOIN dim_atendente AS a
    ON f.atendente_id = a.atendente_id
GROUP BY a.turno
ORDER BY media_min DESC, a.turno;

SELECT atendente_id
FROM dim_atendente
WHERE turno = 'tarde'
ORDER BY atendente_id;

-- Conferência manual da Consulta 09: turno da tarde
SELECT
    COUNT(*) AS total_chamados,
    ROUND(AVG(tempo_atendimento_min), 2) AS media_min
FROM fato_chamado
WHERE atendente_id IN (1, 8, 9, 15, 17, 21, 22, 26, 28, 31, 32, 35, 39);

-- Insight da primeira consulta
-- A tarde teve a maior média, 15,78 min, contra 15,47 min pela manhã.
-- A diferença foi de 0,31 min, cerca de 19 segundos.
-- Na tarde, os 14.155 chamados tiveram desvio padrão de 11,34 min.
-- A variação entre chamados foi bem maior que a diferença entre as médias dos turnos.
-- Decisão: analisar os tempos por canal e motivo dentro dos turnos antes de propor mudanças na escala.

-- Consulta 10: clientes sem chamados com LEFT JOIN
SELECT
    c.cliente_id,
    COUNT(f.chamado_id) AS total_chamados
FROM dim_cliente AS c
LEFT JOIN fato_chamado AS f
    ON c.cliente_id = f.cliente_id
GROUP BY c.cliente_id
HAVING COUNT(f.chamado_id) = 0
ORDER BY c.cliente_id;

-- Consulta 11: clientes sem chamados com RIGHT JOIN
SELECT
    c.cliente_id,
    COUNT(f.chamado_id) AS total_chamados
FROM fato_chamado AS f
RIGHT JOIN dim_cliente AS c
    ON f.cliente_id = c.cliente_id
GROUP BY c.cliente_id
HAVING COUNT(f.chamado_id) = 0
ORDER BY c.cliente_id;

-- Leitura das Consultas 10 e 11
-- As duas consultas retornaram os mesmos 171 clientes sem chamados.
-- Esses clientes existem no cadastro, mas não têm chamados registrados na base.

-- Consulta 12: tempo por segmento do cliente e turno do atendente
SELECT
    c.segmento,
    a.turno,
    COUNT(*) AS total_chamados,
    ROUND(AVG(f.tempo_atendimento_min), 2) AS media_min,
    ROUND(STDDEV_SAMP(f.tempo_atendimento_min), 2) AS desvio_padrao_min
FROM fato_chamado AS f
INNER JOIN dim_cliente AS c
    ON f.cliente_id = c.cliente_id
INNER JOIN dim_atendente AS a
    ON f.atendente_id = a.atendente_id
GROUP BY c.segmento, a.turno
HAVING COUNT(*) >= 10
ORDER BY media_min DESC, c.segmento, a.turno;

-- Consulta 13: média e mediana do tempo de atendimento por turno
WITH tempos_ordenados AS (
    SELECT
        a.turno,
        f.tempo_atendimento_min,
        ROW_NUMBER() OVER (
            PARTITION BY a.turno
            ORDER BY f.tempo_atendimento_min, f.chamado_id
        ) AS posicao,
        COUNT(*) OVER (PARTITION BY a.turno) AS total_turno
    FROM fato_chamado AS f
    INNER JOIN dim_atendente AS a
        ON f.atendente_id = a.atendente_id
    WHERE f.tempo_atendimento_min IS NOT NULL
)
SELECT
    turno,
    COUNT(*) AS total_chamados,
    ROUND(AVG(tempo_atendimento_min), 2) AS media_min,
    ROUND(AVG(
        CASE
            WHEN posicao IN (
                FLOOR((total_turno + 1) / 2),
                CEIL((total_turno + 1) / 2)
            )
            THEN tempo_atendimento_min
        END
    ), 2) AS mediana_min
FROM tempos_ordenados
GROUP BY turno
ORDER BY media_min DESC, turno;

-- Consulta 14: dez chamados com maior duração acima da média geral
SELECT
    f.chamado_id,
    f.tempo_atendimento_min,
    f.canal,
    f.motivo
FROM fato_chamado AS f
WHERE f.tempo_atendimento_min > (
    SELECT AVG(tempo_atendimento_min)
    FROM fato_chamado
)
ORDER BY f.tempo_atendimento_min DESC, f.chamado_id
LIMIT 10;

-- Consulta 15: turnos com média acima da média geral
SELECT
    g.turno,
    g.total_chamados,
    ROUND(g.media_min, 2) AS media_min
FROM (
    SELECT
        a.turno,
        COUNT(*) AS total_chamados,
        AVG(f.tempo_atendimento_min) AS media_min
    FROM fato_chamado AS f
    INNER JOIN dim_atendente AS a
        ON f.atendente_id = a.atendente_id
    GROUP BY a.turno
) AS g
WHERE g.media_min > (
    SELECT AVG(tempo_atendimento_min)
    FROM fato_chamado
)
ORDER BY g.media_min DESC, g.turno;

-- Consulta 16: base de análise com uma linha por chamado
SELECT
    f.chamado_id,
    f.data_hora_abertura,
    f.tempo_atendimento_min,
    f.canal,
    f.motivo,
    c.segmento,
    a.turno
FROM fato_chamado AS f
LEFT JOIN dim_cliente AS c
    ON f.cliente_id = c.cliente_id
LEFT JOIN dim_atendente AS a
    ON f.atendente_id = a.atendente_id;
    
    -- Consulta 17a: total da fato comparado ao total da análise
SELECT
    (SELECT COUNT(*) FROM fato_chamado) AS linhas_fato,
    (
        SELECT COUNT(*)
        FROM fato_chamado AS f
        LEFT JOIN dim_cliente AS c
            ON f.cliente_id = c.cliente_id
        LEFT JOIN dim_atendente AS a
            ON f.atendente_id = a.atendente_id
    ) AS linhas_analise;
    
    -- Consulta 17b: contagem e média por turno a partir da base de análise
SELECT
    analise.turno,
    COUNT(*) AS total_chamados,
    ROUND(AVG(analise.tempo_atendimento_min), 2) AS media_min
FROM (
    SELECT
        f.chamado_id,
        f.data_hora_abertura,
        f.tempo_atendimento_min,
        f.canal,
        f.motivo,
        c.segmento,
        a.turno
    FROM fato_chamado AS f
    LEFT JOIN dim_cliente AS c
        ON f.cliente_id = c.cliente_id
    LEFT JOIN dim_atendente AS a
        ON f.atendente_id = a.atendente_id
) AS analise
GROUP BY analise.turno
ORDER BY media_min DESC, analise.turno;

-- Consulta 19a: contagem, média e desvio padrão amostral
SELECT
    COUNT(tempo_atendimento_min) AS tempos_preenchidos,
    ROUND(AVG(tempo_atendimento_min), 2) AS media_min,
    ROUND(STDDEV_SAMP(tempo_atendimento_min), 2) AS desvio_padrao_min
FROM fato_chamado;

-- Consulta 19b: mediana geral do tempo de atendimento
SELECT
    ROUND(AVG(tempo_atendimento_min), 2) AS mediana_min
FROM (
    SELECT
        tempo_atendimento_min,
        ROW_NUMBER() OVER (
            ORDER BY tempo_atendimento_min, chamado_id
        ) AS posicao,
        COUNT(*) OVER () AS total
    FROM fato_chamado
    WHERE tempo_atendimento_min IS NOT NULL
) AS tempos_ordenados
WHERE posicao IN (
    FLOOR((total + 1) / 2),
    CEIL((total + 1) / 2)
);

-- Reconciliação com o Notebook do Desafio 02
-- Medida comparada: média do tempo de atendimento, em minutos.
-- Recorte: 42.000 chamados com duração preenchida, incluindo os casos extremos.
-- Notebook, Célula 10: 15,60 min.
-- MySQL, Consulta 19a: 15,60 min.
-- Resultado: a média coincidiu com duas casas decimais.
