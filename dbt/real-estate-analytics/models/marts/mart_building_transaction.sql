-- {{ config(materialized='view') }}

-- select
--     -- ids
--     gid,
--     tran_lokalny_id_iip,
--     bud_id_prefix,

--     -- time
--     dok_data,
--     extract(year from dok_data) as year,
--     extract(month from dok_data) as month,

--     -- location
--     teryt,

--     -- business dims
--     tran_rodzaj_trans,
--     tran_rodzaj_rynku,
--     nier_rodzaj,
--     nier_prawo,
--     bud_rodzaj,

--     -- measures
--     tran_cena_brutto,
--     bud_pow_uzyt,
--     nier_pow_gruntu,

--     -- derived
--     tran_cena_brutto / nullif(bud_pow_uzyt,0) as price_per_m2,
--     bud_id_prefix is not null as is_joinable,

--     -- other
--     woj_nazwa, 
--     pow_nazwa, 
--     gmi_nazwa

-- from {{ ref('int_building_enriched') }}

-- depends_on: {{ ref('int_building_enriched') }}
{{ config(materialized='view') }}

select
    -- =========================
    -- 🔹 IDS
    -- =========================
    gid,
    tran_lokalny_id_iip,
    bud_id_prefix,

    -- =========================
    -- 🔹 TIME
    -- =========================
    dok_data,
    date_trunc('month', dok_data) as month_date,
    extract(year from dok_data) as year,
    extract(month from dok_data) as month,

    -- =========================
    -- 🔹 LOCATION
    -- =========================
    teryt,
    woj_nazwa, 
    pow_nazwa, 
    gmi_nazwa,

    -- =========================
    -- 🔹 BUSINESS DIMS
    -- =========================
    tran_rodzaj_trans,
    tran_rodzaj_rynku,
    nier_rodzaj,
    nier_prawo,
    bud_rodzaj,

    -- =========================
    -- 🔹 MEASURES
    -- =========================
    tran_cena_brutto,
    bud_pow_uzyt,
    nier_pow_gruntu,

    -- =========================
    -- 🔹 DERIVED
    -- =========================
    case 
        when bud_pow_uzyt > 0 
        then round(tran_cena_brutto / bud_pow_uzyt,0)
    end as price_per_m2,

    -- =========================
    -- 🔹 DATA QUALITY
    -- =========================
    is_valid_basic,
    case 
        when is_valid_basic = 1 
        and is_valid_location_fk = 1
        then 1 else 0
    end as is_valid_for_analysis

from {{ ref('int_building_enriched') }}