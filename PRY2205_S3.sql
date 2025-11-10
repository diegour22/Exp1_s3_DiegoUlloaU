-- ==========================================================
-- CASO 1: LISTADO DE CLIENTES CON RANGO DE RENTA
-- ==========================================================

DEFINE RENTA_MINIMA = &RENTA_MINIMA
DEFINE RENTA_MAXIMA = &RENTA_MAXIMA

SELECT 
    -- Formateo del RUT con puntos y guion (NUMRUT + DVRUT)
    SUBSTR(NUMRUT_CLI, 1, 2) || '.' || 
    SUBSTR(NUMRUT_CLI, 3, 3) || '.' || 
    SUBSTR(NUMRUT_CLI, 6, 3) || '-' || DVRUT_CLI AS "RUT_CLIENTE",

    -- Concatenación de nombre y apellidos en mayúsculas
    UPPER(NOMBRE_CLI || ' ' || APPATERNO_CLI || ' ' || APMATERNO_CLI) AS "NOMBRE_COMPLETO",

    -- Celular del cliente
    CELULAR_CLI AS "CELULAR_CLIENTE",

    -- Formato de renta con signo peso y separador de miles
    TO_CHAR(RENTA_CLI, '$999G999G999') AS "RENTA_CLIENTE",

    -- Clasificación por tramo de renta
    CASE
        WHEN RENTA_CLI > 500000 THEN 'TRAMO 1'
        WHEN RENTA_CLI BETWEEN 400000 AND 500000 THEN 'TRAMO 2'
        WHEN RENTA_CLI BETWEEN 200000 AND 399999 THEN 'TRAMO 3'
        ELSE 'TRAMO 4'
    END AS "CLASIFICACION"

FROM CLIENTE
WHERE 
    RENTA_CLI BETWEEN &RENTA_MINIMA AND &RENTA_MAXIMA
    AND CELULAR_CLI IS NOT NULL  -- Solo clientes con celular

ORDER BY "NOMBRE_COMPLETO" ASC;


-- ==========================================================
-- CASO 2: SUELDO PROMEDIO POR CATEGORÍA DE EMPLEADO
-- ==========================================================

-- Variable de sustitución para sueldo promedio mínimo
DEFINE SUELDO_PROMEDIO_MINIMO = &SUELDO_PROMEDIO_MINIMO

SELECT
    -- Nombre de la sucursal en mayúsculas
    UPPER(S.DESC_SUCURSAL) AS "SUCURSAL",

    -- Descripción de la categoría del empleado
    UPPER(C.DESC_CATEGORIA_EMP) AS "CATEGORIA_EMPLEADO",

    -- Promedio de sueldo formateado
    TO_CHAR(ROUND(AVG(E.SUELDO_EMP)), '$999G999G999') AS "SUELDO_PROMEDIO",

    -- Total de empleados por grupo
    COUNT(E.NUMRUT_EMP) AS "TOTAL_EMPLEADOS"

FROM EMPLEADO E
JOIN CATEGORIA_EMPLEADO C
    ON E.ID_CATEGORIA_EMP = C.ID_CATEGORIA_EMP
JOIN SUCURSAL S
    ON E.ID_SUCURSAL = S.ID_SUCURSAL

GROUP BY
    S.DESC_SUCURSAL,
    C.DESC_CATEGORIA_EMP

HAVING
    AVG(E.SUELDO_EMP) > &SUELDO_PROMEDIO_MINIMO

ORDER BY
    AVG(E.SUELDO_EMP) DESC;

-- ==========================================================
-- CASO 3: ARRIENDO PROMEDIO POR TIPO DE PROPIEDAD
-- ==========================================================

SELECT
    -- Código del tipo de propiedad (A, B, C…)
    T.ID_TIPO_PROPIEDAD     AS "CODIGO_TIPO",

    -- Descripción del tipo de propiedad
    UPPER(T.DESC_TIPO_PROPIEDAD) AS "DESCRIPCION_TIPO",

    -- Total de propiedades por tipo
    COUNT(P.NRO_PROPIEDAD)  AS "TOTAL_PROPIEDADES",

    -- Promedio del valor de arriendo formateado con $
    TO_CHAR(ROUND(AVG(P.VALOR_ARRIENDO)), '$999G999G999') AS "PROMEDIO_ARRIENDO",

    -- Promedio de superficie con 2 decimales
    TO_CHAR(ROUND(AVG(P.SUPERFICIE), 2), '999G999D99') AS "PROMEDIO_SUPERFICIE",

    -- Valor promedio de arriendo por m², formateado
    TO_CHAR(ROUND(AVG(P.VALOR_ARRIENDO) / AVG(P.SUPERFICIE)), '$999G999') AS "VALOR_ARRIENDO_M2",

    -- Clasificación según valor de arriendo/m²
    CASE
        WHEN (AVG(P.VALOR_ARRIENDO) / AVG(P.SUPERFICIE)) < 5000 THEN 'Económico'
        WHEN (AVG(P.VALOR_ARRIENDO) / AVG(P.SUPERFICIE)) BETWEEN 5000 AND 10000 THEN 'Medio'
        ELSE 'Alto'
    END AS "CLASIFICACION"

FROM PROPIEDAD P
JOIN TIPO_PROPIEDAD T
    ON P.ID_TIPO_PROPIEDAD = T.ID_TIPO_PROPIEDAD

GROUP BY
    T.ID_TIPO_PROPIEDAD,
    T.DESC_TIPO_PROPIEDAD

HAVING
    (AVG(P.VALOR_ARRIENDO) / AVG(P.SUPERFICIE)) > 1000

-- Orden obligatorio por valor de arriendo por m² (descendente)
ORDER BY
    (AVG(P.VALOR_ARRIENDO) / AVG(P.SUPERFICIE)) DESC;
