{{ config(
    materialized='view',
    alias='PATIENTS_DEMOGRAPHICS_GOLD'
) }}
 
with src as (
    select
        *
    from {{ ref('silver_patient') }}
),
 
aggregated as (
    select
        GENDER,
        STATE,
        count(*) as TOTAL_PATIENTS,
        sum(case when IS_ALIVE = 'Y' then 1 else 0 end) as LIVING_PATIENTS,
        avg(datediff(year, BIRTHDATE, current_date)) as AVERAGE_AGE,
        avg(HEALTHCARE_EXPENSES) as AVERAGE_HEALTHCARE_EXPENSE,
        avg(HEALTHCARE_COVERAGE) as AVERAGE_HEALTHCARE_COVERAGE,
        avg(HEALTHCARE_EXPENSES) / nullif(avg(HEALTHCARE_COVERAGE), 0) as COVERAGE_RATIO
    from src
    group by
        GENDER,
        STATE
)
 
select *
from aggregated