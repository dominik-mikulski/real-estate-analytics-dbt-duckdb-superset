-- depends_on: {{ ref('stg_flats_transaction') }}
{{ config(materialized='view') }}

select

    sft.*,

    -- 🔥 jedna spójna definicja
    case 
        when flag_price_null = 0
            and flag_price_non_positive = 0
            and flag_future_date = 0
            and flag_old_date = 0
            and flag_price_extreme = 0
            and flag_lok_id_lokalu_null = 0
            and flag_lok_id_lokalu_empty = 0
            and flag_lok_id_lokalu_non_numeric = 0
            and flag_price_per_m2_too_low= 0
            and flag_price_per_m2_too_high = 0
            and flag_area_zero = 0
            and flag_area_too_small = 0
            and flag_area_too_large = 0
        then 1 else 0
    end as is_valid_basic

from {{ ref('stg_flats_transaction') }} sft