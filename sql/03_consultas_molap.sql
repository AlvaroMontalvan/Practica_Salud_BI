-- Roll-up
SELECT hospital_department, SUM(total_cost) AS total_cost
FROM mv_salud_cubo
GROUP BY hospital_department
ORDER BY hospital_department;

-- Drill-down
SELECT hospital_department, specialty, SUM(total_cost) AS total_cost
FROM mv_salud_cubo
GROUP BY hospital_department, specialty
ORDER BY hospital_department, specialty;

-- Slice
SELECT diagnosis_group, city, month, SUM(total_cost) AS total_cost
FROM mv_salud_cubo
WHERE diagnosis_group = 'Fractura'
GROUP BY diagnosis_group, city, month
ORDER BY city, month;

-- Dice
SELECT city, insurance_type, SUM(visits) AS visits, SUM(total_cost) AS total_cost
FROM mv_salud_cubo
WHERE city IN ('Quito', 'Guayaquil')
  AND insurance_type IN ('Publico', 'Privado')
GROUP BY city, insurance_type
ORDER BY city, insurance_type;

-- Pivot
SELECT city,
  SUM(CASE WHEN patient_gender = 'F' THEN emergencies ELSE 0 END) AS emergencias_f,
  SUM(CASE WHEN patient_gender = 'M' THEN emergencies ELSE 0 END) AS emergencias_m
FROM mv_salud_cubo
GROUP BY city
ORDER BY city;
