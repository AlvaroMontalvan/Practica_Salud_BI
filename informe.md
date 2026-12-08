<div align="center">

# ESCUELA POLITÉCNICA NACIONAL
### Facultad de Ingeniería de Sistemas

**Asignatura:** Business Intelligence
**Paralelo:** GR2SW

## Práctica: modelo estrella, vista materializada y consultas MOLAP con datos de salud

**Integrantes:**
- Alvaro Montalvan
- Ruben Cuenca
- Jonathan Cuasapaz
- Jeremy Jimenez

**Fecha:** 08/12/2026

</div>

---

## Índice

1. [Objetivos](#1-objetivos)
2. [Modelo estrella y carga con Pentaho](#2-modelo-estrella-y-carga-con-pentaho)
3. [Vista materializada](#3-vista-materializada)
4. [Consultas MOLAP](#4-consultas-molap)
5. [Preguntas de negocio](#5-preguntas-de-negocio)
   - [5.1 Costo total por especialidad, ciudad y mes](#51-costo-total-por-especialidad-ciudad-y-mes)
   - [5.2 Ciudades con más emergencias por mes y género](#52-ciudades-con-más-emergencias-por-mes-y-género)
   - [5.3 Costo promedio por visita según diagnóstico y tipo de seguro](#53-costo-promedio-por-visita-según-diagnóstico-y-tipo-de-seguro)
6. [Conclusiones](#6-conclusiones)
7. [Declaración de uso de IA](#7-declaración-de-uso-de-ia)
8. [Referencias](#8-referencias)

**Índice de figuras**

- Figura 1. Job de Pentaho con la carga completada
- Figura 2. Modelo estrella de `dw_salud` en pgAdmin
- Figura 3. Script y resultado de la vista materializada `mv_salud_cubo`
- Figura 4. Roll-up: script y resultado
- Figura 5. Drill-down: script y resultado
- Figura 6. Slice: script y resultado
- Figura 7. Dice: script y resultado
- Figura 8. Pivot: script y resultado
- Figura 9. Pregunta 1: script y resultado
- Figura 10. Pregunta 2: script y resultado
- Figura 11. Pregunta 3: script y resultado


---

## 1. Objetivos

1. Construir un modelo estrella en PostgreSQL con los datos de `salud.csv` y cargarlo desde Pentaho.
2. Crear una vista materializada que sirva de cubo y consultarla con operaciones MOLAP.
3. Responder con esas consultas las tres preguntas de negocio sobre costos y emergencias.

---

## 2. Modelo estrella y carga con Pentaho

Los datos se pasaron tal cual a una tabla de paso (`raw_salud`) y de ahí a ocho dimensiones (fecha, paciente, ciudad, especialidad, diagnóstico, procedimiento, seguro y desenlace) y una tabla de hechos `fact_visit` con las medidas: emergencia, días de estadía, costo de medicina, costo de procedimiento y costo total. La base se creó con un script SQL y la carga la ejecuta el job `Job_ETL_Salud`, que corre el staging, luego cada dimensión y al final los hechos.

![Figura 1. Job de Pentaho con la carga completada](capturas/fig01_pentaho_carga.png)

*Figura 1. Todos los pasos del job terminaron sin errores.*

![Figura 2. Modelo estrella de dw_salud en pgAdmin](capturas/fig02_modelo_estrella.png)

*Figura 2. Diagrama generado por pgAdmin: `fact_visit` en el centro, con una llave foránea hacia cada dimensión.*

---

## 3. Vista materializada

La vista `mv_salud_cubo` junta los hechos con las dimensiones que usan las preguntas y agrupa por año, mes, ciudad, departamento, especialidad, diagnóstico, tipo de seguro y género. Guarda el número de visitas, las emergencias, los días de estadía y los costos.

![Figura 3a. Script de la vista materializada](capturas/fig03a_mv_script.png)

![Figura 3b. Resultado de la vista materializada](capturas/fig03b_mv_resultado.png)

*Figura 3. Contenido de `mv_salud_cubo`: 90 filas (en la captura se ven las primeras 29) que suman las 100 visitas y un costo total de 99 128,05, igual al del archivo original.*

---

## 4. Consultas MOLAP

Las cinco operaciones se hacen sobre `mv_salud_cubo`.

**Roll-up.** Sube de nivel y suma el costo por departamento. Cirugía concentra la mayor parte (72 284,75) y Emergencias va segundo con 12 392,40.

![Figura 4a. Script de roll-up](capturas/fig04a_rollup_script.png)

![Figura 4b. Resultado de roll-up](capturas/fig04b_rollup_resultado.png)

*Figura 4. Roll-up por departamento hospitalario.*

**Drill-down.** Baja un nivel y separa cada departamento por especialidad. Cirugía se reparte entre Traumatología (58 263,75) y Oncología (14 021,00).

![Figura 5a. Script de drill-down](capturas/fig05a_drilldown_script.png)

![Figura 5b. Resultado de drill-down](capturas/fig05b_drilldown_resultado.png)

*Figura 5. Drill-down de departamento a especialidad.*

**Slice.** Fija una dimensión, el diagnóstico Fractura, y muestra su costo por ciudad y mes. El mayor valor es Ambato en febrero, con 16 001,00.

![Figura 6a. Script de slice](capturas/fig06a_slice_script.png)

![Figura 6b. Resultado de slice](capturas/fig06b_slice_resultado.png)

*Figura 6. Slice del diagnóstico Fractura.*

**Dice.** Filtra dos dimensiones a la vez: Quito y Guayaquil, con seguro público y privado. Quito con seguro público tiene 12 visitas y 10 285,10 de costo.

![Figura 7a. Script de dice](capturas/fig07a_dice_script.png)

![Figura 7b. Resultado de dice](capturas/fig07b_dice_resultado.png)

*Figura 7. Dice por ciudad y tipo de seguro.*

**Pivot.** Pone el género en columnas y cuenta las emergencias por ciudad. Loja no tiene emergencias de mujeres y sí cuatro de hombres.

![Figura 8a. Script de pivot](capturas/fig08a_pivot_script.png)

![Figura 8b. Resultado de pivot](capturas/fig08b_pivot_resultado.png)

*Figura 8. Pivot de emergencias por ciudad y género.*

---

## 5. Preguntas de negocio

### 5.1 Costo total por especialidad, ciudad y mes

La consulta agrupa por especialidad y ciudad y reparte el costo en columnas de enero, febrero y marzo. El resultado completo, con 26 combinaciones, está en la Figura 9.

![Figura 9a. Script de la pregunta 1](capturas/fig09a_q1_script.png)

![Figura 9b. Resultado de la pregunta 1](capturas/fig09b_q1_resultado.png)

*Figura 9. Costo total por especialidad, ciudad y mes.*

Traumatología es la especialidad más cara, con casi el 59 % del costo total, y febrero es el mes con más gasto. La combinación individual más alta es Traumatología en Ambato en febrero (16 001,00). Oncología se concentra en enero y en Quito (10 136,00 de sus 14 766,00).

### 5.2 Ciudades con más emergencias por mes y género

Se suman las emergencias por mes, género y ciudad y se deja la posición 1 de cada grupo con `RANK()`. Si dos ciudades empatan, salen las dos.

![Figura 10a. Script de la pregunta 2](capturas/fig10a_q2_script.png)

![Figura 10b. Resultado de la pregunta 2](capturas/fig10b_q2_resultado.png)

*Figura 10. Ciudad o ciudades con más emergencias por mes y género.*

Quito aparece en tres de los seis grupos y tiene el máximo del estudio: 5 emergencias de hombres en febrero.

### 5.3 Costo promedio por visita según diagnóstico y tipo de seguro

Para cada diagnóstico y tipo de seguro se calcula el costo promedio por visita (costo total entre visitas) y se busca la ciudad donde ese promedio es más alto. Las ciudades con el mismo valor máximo salen todas.

![Figura 11a. Script de la pregunta 3](capturas/fig11a_q3_script.png)

![Figura 11b. Resultado de la pregunta 3](capturas/fig11b_q3_resultado.png)

*Figura 11. Costo promedio por visita y ciudad con el promedio más alto.*

Los promedios más altos son de Cáncer (2 393,75 con seguro privado) y de Fractura (2 329,44 con seguro público). La ciudad más cara para Fractura con seguro privado es Quito, con 3 610,00 por visita. Cuando un grupo tiene una sola ciudad, su promedio coincide con el general.

---

## 6. Conclusiones

1. Los registros pasaron a PostgreSQL con Pentaho, quedaron repartidos en ocho dimensiones y una tabla de hechos.
2. Reúne los datos en 90 filas que conservan las 100 visitas y el costo total, y con ella se resolvieron roll-up, drill-down, slice, dice y pivot.
3. Traumatología concentra el 59 % del costo y febrero es el mes de mayor gasto; Quito lidera las emergencias de hombres en febrero (5) y aparece en varios de los máximos por mes y género; y los mayores costos por visita son los de Cáncer y Fractura, con diferencias claras entre ciudades.

---

## 7. Declaración de uso de IA

Porcentaje de uso de IA en este trabajo: **20 %**. Se usó Claude (Anthropic) para armar el script del modelo, las consultas y el formato del informe.

---

## 8. Referencias

Kimball, R., & Ross, M. (2013). *The data warehouse toolkit: The definitive guide to dimensional modeling* (3.ª ed.). Wiley.

PostgreSQL Global Development Group. (2025). *CREATE MATERIALIZED VIEW*. PostgreSQL 18 Documentation. https://www.postgresql.org/docs/18/sql-creatematerializedview.html

PostgreSQL Global Development Group. (2025). *Window functions*. PostgreSQL 18 Documentation. https://www.postgresql.org/docs/18/tutorial-window.html
