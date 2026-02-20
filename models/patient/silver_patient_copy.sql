{{ config(materialized='table', alias='PATIENTS_SILVER_COPY') }}
 
with src as (
    select
        ID,
        BIRTHDATE,
        DEATHDATE,
        SSN,
        DRIVERS,
        PASSPORT,
        PREFIX,
        FIRST,
        LAST,
        SUFFIX,
        MAIDEN,
        MARITAL,
        RACE,
        ETHNICITY,
        GENDER,
        BIRTHPLACE,
        ADDRESS,
        CITY,
        STATE,
        COUNTY,
        ZIP,
        LAT,
        LON,
        HEALTHCARE_EXPENSES,
        HEALTHCARE_COVERAGE
    from {{ source('bronze', 'PATIENTS') }}
),
 
casted as (
    select
        ID,
        try_to_date(BIRTHDATE, 'DD-MM-YYYY') as BIRTHDATE,
        try_to_date(DEATHDATE, 'DD-MM-YYYY') as DEATHDATE,
        SSN,
        DRIVERS,
        PASSPORT,
        PREFIX,
        FIRST,
        LAST,
        SUFFIX,
        MAIDEN,
        MARITAL,
        RACE,
        ETHNICITY,
        GENDER,
        BIRTHPLACE,
        ADDRESS,
        CITY,
        STATE,
        COUNTY,
        ZIP,
        cast(LAT as number(10, 6)) as LAT,
        cast(LON as number(10, 6)) as LON,
        HEALTHCARE_EXPENSES,
        HEALTHCARE_COVERAGE
    from src
),
 
masked as (
    select
        ID,
        BIRTHDATE,
        DEATHDATE,
        right(SSN, 4) as SSN,
        case when PASSPORT is null then null else 'MASKED' end as PASSPORT,
        case when DRIVERS is null then null else 'MASKED' end as DRIVERS,
        PREFIX,
        FIRST,
        LAST,
        SUFFIX,
        MAIDEN,
        MARITAL,
        RACE,
        ETHNICITY,
        GENDER,
        BIRTHPLACE,
        ADDRESS,
        CITY,
        STATE,
        COUNTY,
        ZIP,
        LAT,
        LON,
        HEALTHCARE_EXPENSES,
        HEALTHCARE_COVERAGE,
        case when DEATHDATE is null then 'Y' else 'N' end as IS_ALIVE
    from casted
),
 
deduplicated as (
    select
        *,
        row_number() over (
            partition by ID
            order by coalesce(DEATHDATE, BIRTHDATE) desc
        ) as row_num
    from masked
),
 
final as (
    select
        ID,
        BIRTHDATE,
        DEATHDATE,
        SSN,
        DRIVERS,
        PASSPORT,
        PREFIX,
        FIRST,
        LAST,
        SUFFIX,
        MAIDEN,
        MARITAL,
        RACE,
        ETHNICITY,
        GENDER,
        BIRTHPLACE,
        ADDRESS,
        CITY,
        STATE,
        COUNTY,
        ZIP,
        LAT,
        LON,
        HEALTHCARE_EXPENSES,
        HEALTHCARE_COVERAGE,
        IS_ALIVE
    from deduplicated
    where row_num = 1
      and BIRTHDATE <= current_date
)
 
select * from final