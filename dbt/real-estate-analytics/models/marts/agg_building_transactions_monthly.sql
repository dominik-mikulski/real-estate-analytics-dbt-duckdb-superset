-- depends_on: {{ ref('mart_building_transaction') }}
{{ config(materialized='table') }}

select

    -- =========================
    -- 🔹 TIME
    -- =========================
    date_trunc('month', dok_data) as month_date,

    -- =========================
    -- 🔹 LOCATION
    -- =========================
    woj_nazwa,
    pow_nazwa,
    gmi_nazwa,

    -- =========================
    -- 🔹 BUSINESS DIMS
    -- =========================
    nier_rodzaj,
    tran_rodzaj_rynku,

    -- =========================
    -- 🔹 CORE METRICS
    -- =========================
    count(*) as transaction_count,

    sum(tran_cena_brutto) as transaction_value,

    avg(tran_cena_brutto) as avg_price,

    median(tran_cena_brutto) as median_price,

    -- =========================
    -- 🔹 PRICE PER M2
    -- =========================
    median(price_per_m2) as median_price_per_m2,

    avg(price_per_m2) as avg_price_per_m2,

    -- =========================
    -- 🔹 DATA QUALITY
    -- =========================
    count(*) as valid_transactions

from {{ ref('mart_building_transaction') }}

where is_valid_for_analysis = 1   -- 🔥 kluczowe

group by
    1,2,3,4,5,6