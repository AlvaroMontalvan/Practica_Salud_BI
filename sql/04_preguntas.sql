-- Pregunta 1
SELECT specialty, city,
  SUM(CASE WHEN month = 1 THEN total_cost ELSE 0 END) AS enero,
  SUM(CASE WHEN month = 2 THEN total_cost ELSE 0 END) AS febrero,
  SUM(CASE WHEN month = 3 THEN total_cost ELSE 0 END) AS marzo,
  SUM(total_cost) AS total
FROM mv_salud_cubo
GROUP BY specialty, city
ORDER BY specialty, city;

-- Pregunta 2
WITH e AS (
  SELECT month, patient_gender, city, SUM(emergencies) AS emergencias
  FROM mv_salud_cubo
  GROUP BY month, patient_gender, city),
r AS (
  SELECT *, RANK() OVER (PARTITION BY month, patient_gender
                         ORDER BY emergencias DESC) AS pos
  FROM e)
SELECT month, patient_gender, city, emergencias
FROM r
WHERE pos = 1
ORDER BY month, patient_gender, city;

-- Pregunta 3
WITH g AS (
  SELECT diagnosis_group, insurance_type, city,
         SUM(total_cost) AS costo, SUM(visits) AS visitas
  FROM mv_salud_cubo
  GROUP BY diagnosis_group, insurance_type, city),
r AS (
  SELECT *,
         RANK() OVER (PARTITION BY diagnosis_group, insurance_type
                      ORDER BY costo / visitas DESC) AS pos,
         ROUND(SUM(costo) OVER (PARTITION BY diagnosis_group, insurance_type)
             / SUM(visitas) OVER (PARTITION BY diagnosis_group, insurance_type), 2)
             AS promedio_visita
  FROM g)
SELECT diagnosis_group, insurance_type, promedio_visita,
       city AS ciudad_mas_alta, ROUND(costo / visitas, 2) AS promedio_ciudad
FROM r
WHERE pos = 1
ORDER BY diagnosis_group, insurance_type, city;
