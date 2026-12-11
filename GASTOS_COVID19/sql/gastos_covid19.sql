-- ============================================================
-- PROYECTO: ANALISIS DEL GASTO PUBLICO COVID-19 EN PERU
-- Periodo de datos: 2024-2026
-- Motor: SQLite
-- Version revisada y ampliada
--
-- IMPORTANTE:
-- 1. DEPARTAMENTO_EJECUTORA_NOMBRE es TEXTO por diseño: identifica
--    el departamento. No se debe sumar ni convertir a numero.
-- 2. Las operaciones se realizan sobre MONTO_DEVENGADO, MONTO_PIM,
--    MONTO_CERTIFICADO, MONTO_COMPROMETIDO y MONTO_GIRADO.
-- 3. Se usa NULLIF para evitar división entre cero.
-- 4. El año 2026 tiene información solo hasta marzo en esta base;
--    no comparar sus acumulados directamente con anios completos.
-- 5. MES_EJE=0 aparece en los datos: revisar su significado antes de
--    excluirlo de un analisis mensual.
-- ============================================================

-- ============================================================
-- 0. CONTROL DE COBERTURA Y CALIDAD
-- ============================================================

-- 0.1 Volumen, meses, departamentos y valores faltantes por anio.
SELECT '2024' AS anio, COUNT(*) AS registros,
       MIN(MES_EJE) AS mes_minimo, MAX(MES_EJE) AS mes_maximo,
       COUNT(DISTINCT MES_EJE) AS cantidad_meses,
       COUNT(DISTINCT DEPARTAMENTO_EJECUTORA_NOMBRE) AS departamentos,
       SUM(CASE WHEN DEPARTAMENTO_EJECUTORA_NOMBRE IS NULL
                 OR TRIM(DEPARTAMENTO_EJECUTORA_NOMBRE) = '' THEN 1 ELSE 0 END) AS depto_faltante,
       SUM(CASE WHEN MONTO_PIM IS NULL THEN 1 ELSE 0 END) AS pim_nulo,
       SUM(CASE WHEN MONTO_DEVENGADO IS NULL THEN 1 ELSE 0 END) AS devengado_nulo
FROM gasto_2024
UNION ALL
SELECT '2025', COUNT(*), MIN(MES_EJE), MAX(MES_EJE), COUNT(DISTINCT MES_EJE),
       COUNT(DISTINCT DEPARTAMENTO_EJECUTORA_NOMBRE),
       SUM(CASE WHEN DEPARTAMENTO_EJECUTORA_NOMBRE IS NULL OR TRIM(DEPARTAMENTO_EJECUTORA_NOMBRE)='' THEN 1 ELSE 0 END),
       SUM(CASE WHEN MONTO_PIM IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN MONTO_DEVENGADO IS NULL THEN 1 ELSE 0 END)
FROM gasto_2025
UNION ALL
SELECT '2026', COUNT(*), MIN(MES_EJE), MAX(MES_EJE), COUNT(DISTINCT MES_EJE),
       COUNT(DISTINCT DEPARTAMENTO_EJECUTORA_NOMBRE),
       SUM(CASE WHEN DEPARTAMENTO_EJECUTORA_NOMBRE IS NULL OR TRIM(DEPARTAMENTO_EJECUTORA_NOMBRE)='' THEN 1 ELSE 0 END),
       SUM(CASE WHEN MONTO_PIM IS NULL THEN 1 ELSE 0 END),
       SUM(CASE WHEN MONTO_DEVENGADO IS NULL THEN 1 ELSE 0 END)
FROM gasto_2026;

-- 0.2 Distribucion de registros por mes (permite detectar MES_EJE=0).
SELECT '2024' AS anio, MES_EJE, COUNT(*) AS registros
FROM gasto_2024 GROUP BY MES_EJE
UNION ALL
SELECT '2025', MES_EJE, COUNT(*) FROM gasto_2025 GROUP BY MES_EJE
UNION ALL
SELECT '2026', MES_EJE, COUNT(*) FROM gasto_2026 GROUP BY MES_EJE
ORDER BY anio, MES_EJE;

-- 0.3 Registros con presupuesto PIM igual a cero.
SELECT '2024' AS anio, COUNT(*) AS registros_pim_cero
FROM gasto_2024 WHERE COALESCE(MONTO_PIM,0)=0
UNION ALL
SELECT '2025', COUNT(*) FROM gasto_2025 WHERE COALESCE(MONTO_PIM,0)=0
UNION ALL
SELECT '2026', COUNT(*) FROM gasto_2026 WHERE COALESCE(MONTO_PIM,0)=0;

-- 0.4 Montos negativos: deben investigarse, no borrarse automaticamente.
SELECT '2024' AS anio, COUNT(*) AS devengados_negativos,
       ROUND(SUM(CASE WHEN MONTO_DEVENGADO<0 THEN MONTO_DEVENGADO ELSE 0 END),2) AS suma_negativa
FROM gasto_2024
UNION ALL
SELECT '2025', COUNT(*), ROUND(SUM(CASE WHEN MONTO_DEVENGADO<0 THEN MONTO_DEVENGADO ELSE 0 END),2)
FROM gasto_2025
UNION ALL
SELECT '2026', COUNT(*), ROUND(SUM(CASE WHEN MONTO_DEVENGADO<0 THEN MONTO_DEVENGADO ELSE 0 END),2)
FROM gasto_2026;

-- ============================================================
-- 1. RESUMEN GENERAL POR ANIO
-- ============================================================
SELECT '2024' AS anio, COUNT(*) AS registros,
       ROUND(SUM(CAST(MONTO_PIA AS REAL)),2) AS pia,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(SUM(CAST(MONTO_GIRADO AS REAL)),2) AS girado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2) AS ejecucion_pct
FROM gasto_2024
UNION ALL
SELECT '2025', COUNT(*), ROUND(SUM(CAST(MONTO_PIA AS REAL)),2),
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2), ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2),
       ROUND(SUM(CAST(MONTO_GIRADO AS REAL)),2),
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2)
FROM gasto_2025
UNION ALL
SELECT '2026', COUNT(*), ROUND(SUM(CAST(MONTO_PIA AS REAL)),2),
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2), ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2),
       ROUND(SUM(CAST(MONTO_GIRADO AS REAL)),2),
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2)
FROM gasto_2026;

-- ============================================================
-- 2. EJECUCION POR DEPARTAMENTO (cada anio)
--    El nombre del departamento se usa como categoria de agrupacion.
-- ============================================================

-- 2.1 2024
SELECT DEPARTAMENTO_EJECUTORA_NOMBRE AS departamento,
       COUNT(*) AS registros,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS presupuesto_pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(SUM(CAST(MONTO_PIM AS REAL))-SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS saldo_no_devengado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2) AS ejecucion_pct
FROM gasto_2024
WHERE DEPARTAMENTO_EJECUTORA_NOMBRE IS NOT NULL
  AND TRIM(DEPARTAMENTO_EJECUTORA_NOMBRE)<>''
GROUP BY DEPARTAMENTO_EJECUTORA_NOMBRE
ORDER BY ejecucion_pct ASC;

-- 2.2 2025
SELECT DEPARTAMENTO_EJECUTORA_NOMBRE AS departamento,
       COUNT(*) AS registros,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS presupuesto_pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(SUM(CAST(MONTO_PIM AS REAL))-SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS saldo_no_devengado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2) AS ejecucion_pct
FROM gasto_2025
WHERE DEPARTAMENTO_EJECUTORA_NOMBRE IS NOT NULL
  AND TRIM(DEPARTAMENTO_EJECUTORA_NOMBRE)<>''
GROUP BY DEPARTAMENTO_EJECUTORA_NOMBRE
ORDER BY ejecucion_pct ASC;

-- 2.3 2026 (acumulado parcial; revisar fecha de corte)
SELECT DEPARTAMENTO_EJECUTORA_NOMBRE AS departamento,
       COUNT(*) AS registros,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS presupuesto_pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(SUM(CAST(MONTO_PIM AS REAL))-SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS saldo_no_devengado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2) AS ejecucion_pct
FROM gasto_2026
WHERE DEPARTAMENTO_EJECUTORA_NOMBRE IS NOT NULL
  AND TRIM(DEPARTAMENTO_EJECUTORA_NOMBRE)<>''
GROUP BY DEPARTAMENTO_EJECUTORA_NOMBRE
ORDER BY ejecucion_pct ASC;

-- 2.4 Top 5 con mayor presupuesto PIM en 2024.
SELECT DEPARTAMENTO_EJECUTORA_NOMBRE AS departamento,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2) AS ejecucion_pct
FROM gasto_2024
GROUP BY DEPARTAMENTO_EJECUTORA_NOMBRE
ORDER BY pim DESC LIMIT 5;

-- ============================================================
-- 3. ANALISIS POR SECTOR Y NIVEL DE GOBIERNO
-- ============================================================

-- 3.1 Sectores con mayor devengado en 2024.
SELECT SECTOR, SECTOR_NOMBRE,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2) AS ejecucion_pct
FROM gasto_2024
GROUP BY SECTOR, SECTOR_NOMBRE
ORDER BY devengado DESC;

-- 3.2 Distribucion del devengado por nivel de gobierno en 2024.
SELECT NIVEL_GOBIERNO_NOMBRE,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF((SELECT SUM(CAST(MONTO_DEVENGADO AS REAL)) FROM gasto_2024),0),2) AS participacion_pct
FROM gasto_2024
GROUP BY NIVEL_GOBIERNO_NOMBRE
ORDER BY devengado DESC;

-- ============================================================
-- 4. COMPARACION INTERANUAL DE DEPARTAMENTOS
-- ============================================================

WITH datos AS (
 SELECT 2024 AS anio, DEPARTAMENTO_EJECUTORA_NOMBRE AS departamento,
        SUM(CAST(MONTO_PIM AS REAL)) AS pim,
        SUM(CAST(MONTO_DEVENGADO AS REAL)) AS devengado
 FROM gasto_2024 GROUP BY DEPARTAMENTO_EJECUTORA_NOMBRE
 UNION ALL
 SELECT 2025, DEPARTAMENTO_EJECUTORA_NOMBRE,
        SUM(CAST(MONTO_PIM AS REAL)), SUM(CAST(MONTO_DEVENGADO AS REAL))
 FROM gasto_2025 GROUP BY DEPARTAMENTO_EJECUTORA_NOMBRE
 UNION ALL
 SELECT 2026, DEPARTAMENTO_EJECUTORA_NOMBRE,
        SUM(CAST(MONTO_PIM AS REAL)), SUM(CAST(MONTO_DEVENGADO AS REAL))
 FROM gasto_2026 GROUP BY DEPARTAMENTO_EJECUTORA_NOMBRE
)
SELECT departamento,
       ROUND(SUM(CASE WHEN anio=2024 THEN devengado END),2) AS devengado_2024,
       ROUND(SUM(CASE WHEN anio=2025 THEN devengado END),2) AS devengado_2025,
       ROUND(SUM(CASE WHEN anio=2026 THEN devengado END),2) AS devengado_2026_parcial,
       ROUND(100.0*(SUM(CASE WHEN anio=2025 THEN devengado END)-
                    SUM(CASE WHEN anio=2024 THEN devengado END))/
             NULLIF(SUM(CASE WHEN anio=2024 THEN devengado END),0),2) AS variacion_24_25_pct
FROM datos
GROUP BY departamento
ORDER BY devengado_2025 DESC;

-- ============================================================
-- 5. EVOLUCION MENSUAL
--    Se conserva MES_EJE=0 para no ocultar registros.
-- ============================================================
SELECT '2024' AS anio, MES_EJE AS mes,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS pim,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2) AS ejecucion_pct
FROM gasto_2024 GROUP BY MES_EJE
UNION ALL
SELECT '2025', MES_EJE, ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2),
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2),
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2)
FROM gasto_2025 GROUP BY MES_EJE
UNION ALL
SELECT '2026', MES_EJE, ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2),
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2),
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2)
FROM gasto_2026 GROUP BY MES_EJE
ORDER BY anio, mes;

-- ============================================================
-- 6. ANALISIS DE LA CADENA DEL GASTO
-- ============================================================

-- 6.1 PIA, PIM, certificado, compromiso, devengado y girado (2024).
SELECT
 ROUND(SUM(CAST(MONTO_PIA AS REAL)),2) AS pia,
 ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS pim,
 ROUND(SUM(CAST(MONTO_CERTIFICADO AS REAL)),2) AS certificado,
 ROUND(SUM(CAST(MONTO_COMPROMETIDO_ANUAL AS REAL)),2) AS comprometido_anual,
 ROUND(SUM(CAST(MONTO_COMPROMETIDO AS REAL)),2) AS comprometido,
 ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
 ROUND(SUM(CAST(MONTO_GIRADO AS REAL)),2) AS girado
FROM gasto_2024;

-- 6.2 Diferencia entre devengado y girado por sector (2024).
SELECT SECTOR_NOMBRE,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(SUM(CAST(MONTO_GIRADO AS REAL)),2) AS girado,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL))-SUM(CAST(MONTO_GIRADO AS REAL)),2) AS brecha_devengado_girado
FROM gasto_2024
GROUP BY SECTOR_NOMBRE
ORDER BY brecha_devengado_girado DESC;

-- ============================================================
-- 7. PROGRAMAS PRESUPUESTALES Y CLASIFICACION DEL GASTO
-- ============================================================

-- 7.1 Top 10 programas por devengado en 2024.
SELECT PROGRAMA_PPTO, PROGRAMA_PPTO_NOMBRE,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2) AS ejecucion_pct
FROM gasto_2024
GROUP BY PROGRAMA_PPTO, PROGRAMA_PPTO_NOMBRE
ORDER BY devengado DESC LIMIT 10;

-- 7.2 Composicion por categoria de gasto en 2024.
SELECT CATEGORIA_GASTO_NOMBRE,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF((SELECT SUM(CAST(MONTO_DEVENGADO AS REAL)) FROM gasto_2024),0),2) AS participacion_pct
FROM gasto_2024
GROUP BY CATEGORIA_GASTO_NOMBRE
ORDER BY devengado DESC;

-- 7.3 Composicion por fuente de financiamiento en 2024.
SELECT FUENTE_FINANCIAMIENTO_NOMBRE,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado
FROM gasto_2024
GROUP BY FUENTE_FINANCIAMIENTO_NOMBRE
ORDER BY devengado DESC;

-- ============================================================
-- 8. EJECUTORAS: IDENTIFICAR QUIENES CONCENTRAN EL GASTO
-- ============================================================

-- 8.1 Top 10 unidades ejecutoras por devengado en 2024.
SELECT SEC_EJEC, EJECUTORA_NOMBRE, DEPARTAMENTO_EJECUTORA_NOMBRE,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado,
       ROUND(100.0*SUM(CAST(MONTO_DEVENGADO AS REAL))/
             NULLIF(SUM(CAST(MONTO_PIM AS REAL)),0),2) AS ejecucion_pct
FROM gasto_2024
GROUP BY SEC_EJEC, EJECUTORA_NOMBRE, DEPARTAMENTO_EJECUTORA_NOMBRE
ORDER BY devengado DESC LIMIT 10;

-- 8.2 Partidas con mayor devengado en 2024.
SELECT GENERICA_NOMBRE, SUBGENERICA_NOMBRE, ESPECIFICA_NOMBRE,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado
FROM gasto_2024
GROUP BY GENERICA_NOMBRE, SUBGENERICA_NOMBRE, ESPECIFICA_NOMBRE
ORDER BY devengado DESC LIMIT 15;

-- ============================================================
-- 9. CASOS PARA AUDITORIA / REVISION
-- ============================================================

-- 9.1 Registros cuyo devengado supera el PIM (no necesariamente error;
--     puede requerir revisar modificaciones, cortes o granularidad).
SELECT DEPARTAMENTO_EJECUTORA_NOMBRE, EJECUTORA_NOMBRE, MES_EJE,
       MONTO_PIM, MONTO_DEVENGADO
FROM gasto_2024
WHERE MONTO_DEVENGADO > MONTO_PIM
ORDER BY (MONTO_DEVENGADO-MONTO_PIM) DESC
LIMIT 50;

-- 9.2 Departamentos sin presupuesto PIM agregado (porcentaje indefinido).
SELECT DEPARTAMENTO_EJECUTORA_NOMBRE,
       SUM(CAST(MONTO_PIM AS REAL)) AS pim,
       SUM(CAST(MONTO_DEVENGADO AS REAL)) AS devengado
FROM gasto_2024
GROUP BY DEPARTAMENTO_EJECUTORA_NOMBRE
HAVING SUM(CAST(MONTO_PIM AS REAL))=0;

-- 9.3 Verificacion puntual de Puno y Tumbes (no asumir nulos).
SELECT DEPARTAMENTO_EJECUTORA_NOMBRE, COUNT(*) AS registros,
       SUM(CASE WHEN MONTO_PIM IS NULL THEN 1 ELSE 0 END) AS pim_nulo,
       SUM(CASE WHEN MONTO_DEVENGADO IS NULL THEN 1 ELSE 0 END) AS devengado_nulo,
       ROUND(SUM(CAST(MONTO_PIM AS REAL)),2) AS pim,
       ROUND(SUM(CAST(MONTO_DEVENGADO AS REAL)),2) AS devengado
FROM gasto_2024
WHERE UPPER(TRIM(DEPARTAMENTO_EJECUTORA_NOMBRE)) IN ('PUNO','TUMBES')
GROUP BY DEPARTAMENTO_EJECUTORA_NOMBRE;

-- FIN DEL SCRIPT
