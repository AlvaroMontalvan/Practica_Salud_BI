-- Modelo estrella

CREATE TABLE raw_salud (
    visit_id INT, visit_date DATE, patient_id INT, patient_age INT,
    patient_gender CHAR(1), city VARCHAR(50), hospital_department VARCHAR(50),
    doctor_id INT, specialty VARCHAR(50), diagnosis_group VARCHAR(50),
    procedure_type VARCHAR(50), insurance_type VARCHAR(50), is_emergency INT,
    length_of_stay_days INT, cost_medicine NUMERIC(10,2),
    cost_procedure NUMERIC(10,2), total_cost NUMERIC(10,2), outcome VARCHAR(50)
);

-- Dimensiones
CREATE TABLE dim_date (
    date_key DATE PRIMARY KEY, year INT, month INT, day INT, quarter INT
);
CREATE TABLE dim_patient (
    patient_key SERIAL PRIMARY KEY, patient_id INT, patient_age INT,
    patient_gender CHAR(1)
);
CREATE TABLE dim_city (
    city_key SERIAL PRIMARY KEY, city VARCHAR(50)
);
CREATE TABLE dim_specialty (
    specialty_key SERIAL PRIMARY KEY, hospital_department VARCHAR(50),
    specialty VARCHAR(50)
);
CREATE TABLE dim_diagnosis (
    diagnosis_key SERIAL PRIMARY KEY, diagnosis_group VARCHAR(50)
);
CREATE TABLE dim_procedure (
    procedure_key SERIAL PRIMARY KEY, procedure_type VARCHAR(50)
);
CREATE TABLE dim_insurance (
    insurance_key SERIAL PRIMARY KEY, insurance_type VARCHAR(50)
);
CREATE TABLE dim_outcome (
    outcome_key SERIAL PRIMARY KEY, outcome VARCHAR(50)
);

-- Tabla de hechos: una fila por visita
CREATE TABLE fact_visit (
    visit_key SERIAL PRIMARY KEY, visit_id INT, doctor_id INT,
    date_key DATE REFERENCES dim_date(date_key),
    patient_key INT REFERENCES dim_patient(patient_key),
    city_key INT REFERENCES dim_city(city_key),
    specialty_key INT REFERENCES dim_specialty(specialty_key),
    diagnosis_key INT REFERENCES dim_diagnosis(diagnosis_key),
    procedure_key INT REFERENCES dim_procedure(procedure_key),
    insurance_key INT REFERENCES dim_insurance(insurance_key),
    outcome_key INT REFERENCES dim_outcome(outcome_key),
    is_emergency INT, length_of_stay_days INT,
    cost_medicine NUMERIC(10,2), cost_procedure NUMERIC(10,2),
    total_cost NUMERIC(10,2)
);
