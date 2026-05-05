{{ config(materialized='table') }}

select *,
    date_trunc('month', dok_data) as month_date,
    extract(year from dok_data) as year,
    extract(month from dok_data) as month,
    case 
        when lok_pow_uzyt > 0 
        then round(tran_cena_brutto / lok_pow_uzyt ,0)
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

from {{ ref('int_flats_enriched') }}
    where is_valid_basic = 1 and is_valid_location_fk = 1 and month_date < date_trunc('month', current_date - interval '3 month')