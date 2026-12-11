# 🇵🇪 Análisis del Gasto Público COVID-19 en el Perú (2024-2026)

### Análisis de datos presupuestarios mediante SQL y SQLite

Proyecto de análisis de datos orientado al estudio del gasto público relacionado con la COVID-19 en el Perú durante el período 2024-2026, utilizando consultas SQL para identificar patrones presupuestarios, evaluar la ejecución del gasto y comparar resultados entre departamentos y sectores.

---

## 🌐 Visualización del proyecto

[[VER PÁGINA WEB DEL PROYECTO](https://github.com/rv239120-eng/Analisis_Gasto_Publico_Covid19/blob/main/GASTOS_COVID19/Gasto%20p%C3%BAblico%20COVID_19.html)
---](https://rv239120-eng.github.io/Analisis_Gasto_Publico_Covid19/GASTOS_COVID19/Gasto%20p%C3%BAblico%20COVID_19.html)
---
## 🎯 Objetivos del proyecto

- Analizar la distribución del gasto público por sectores.
- Evaluar los porcentajes de ejecución presupuestal.
- Identificar departamentos con menor y mayor ejecución.
- Comparar el comportamiento del gasto entre 2024, 2025 y 2026.
- Analizar la evolución mensual del gasto.
- Identificar posibles inconsistencias y problemas de calidad de datos.

## 🛠️ Tecnologías utilizadas

| Tecnología | Aplicación |
|---|---|
| SQLite | Gestión y almacenamiento de datos. |
| SQL | Consultas y análisis de información. |
| DB Browser for SQLite | Administración de la base de datos. |
| HTML | Presentación web del proyecto. |
| GitHub | Almacenamiento y documentación del proyecto. |

## 📊 Análisis SQL realizados

El proyecto incluye diferentes niveles de análisis:

1. Control y validación de calidad de datos.
2. Resumen general del gasto por año.
3. Ejecución presupuestal por departamento.
4. Comparación interanual.
5. Evolución mensual del gasto.
6. Análisis de la cadena del gasto.
7. Análisis de programas presupuestales.
8. Análisis de unidades ejecutoras.
9. Detección de posibles inconsistencias.

Se utilizan herramientas de SQL como:

- SELECT, WHERE y ORDER BY.
- GROUP BY y HAVING.
- JOIN y UNION ALL.
- Subconsultas.
- Common Table Expressions (CTE).
- CASE WHEN.
- Funciones de agregación.
- CAST y COALESCE.
- NULLIF.
- Cálculos de porcentajes y variaciones.

## 🗄️ Base de datos

La base de datos está desarrollada en SQLite y contiene información presupuestaria correspondiente a los años 2024, 2025 y 2026.

**Archivos disponibles:**

- Base de datos SQLite (.db).
- Archivos CSV originales.
- Consultas SQL de análisis.

## 📁 Estructura del proyecto

```text
GASTOS_COVID19/
│
├── data/
│   ├── 2024-Gasto-COVID-19.csv
│   ├── 2025-Gasto-COVID-19.csv
│   └── 2026-Gasto-COVID-19.csv
│
├── sql/
│   └── gastos_covid19_revisado_profundo.sql
│
├── gastos_covid.db
│
├── Gasto público COVID_19.html
│
├── Documentacion_Tecnica_Gasto_COVID19.pdf
│
└── README.md
```

## 🔍 Importancia del análisis

El análisis de la ejecución presupuestal permite examinar cómo se distribuyen los recursos públicos, identificar diferencias entre presupuestos asignados y montos ejecutados, y estudiar el comportamiento del gasto a nivel territorial e institucional.

Este proyecto busca demostrar la aplicación de herramientas de análisis de datos para transformar información presupuestaria en resultados útiles para la interpretación y evaluación del gasto público.

## 👨‍💻 Autor

**Ricardo Manuel Vargas Quispe**

Estudiante de Estadística | Data Analyst

**Tecnologías:** SQL · SQLite · R · Python · Excel · Power BI

---

*Proyecto académico de análisis de datos. Perú, 2026.*
