-- Cubo MOLAP
CREATE MATERIALIZED VIEW mv_salud_cubo AS
SELECT t.year, t.month, c.city, e.hospital_department, e.specialty,
       d.diagnosis_group, i.insurance_type, p.patient_gender,
       COUNT(*)                   AS visits,
       SUM(f.is_emergency)        AS emergencies,
       SUM(f.length_of_stay_days) AS stay_days,
       SUM(f.cost_medicine)       AS cost_medicine,
       SUM(f.cost_procedure)      AS cost_procedure,
       SUM(f.total_cost)          AS total_cost
FROM fact_visit f
JOIN dim_date t       ON f.date_key = t.date_key
JOIN dim_city c       ON f.city_key = c.city_key
JOIN dim_specialty e  ON f.specialty_key = e.specialty_key
JOIN dim_diagnosis d  ON f.diagnosis_key = d.diagnosis_key
JOIN dim_insurance i  ON f.insurance_key = i.insurance_key
JOIN dim_patient p    ON f.patient_key = p.patient_key
GROUP BY t.year, t.month, c.city, e.hospital_department, e.specialty,
         d.diagnosis_group, i.insurance_type, p.patient_gender;

SELECT * FROM mv_salud_cubo;
