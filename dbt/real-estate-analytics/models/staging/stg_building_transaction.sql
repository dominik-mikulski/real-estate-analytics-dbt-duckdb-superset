select 
    -- 🔹 wszystko poza geometrią
    * EXCLUDE (geometry, geometry_bbox),

    -- 🔹 derived: prefix budynku (6 cyfr jeśli poprawne)
    case 
        when length(trim(bud_id_budynku)) >= 6 
             and substring(trim(bud_id_budynku), 1, 6) ~ '^[0-9]{6}$'
        then substring(trim(bud_id_budynku), 1, 6)
    end as bud_id_prefix,

    -- =========================
    -- 🔴 FLAGS: PRICE
    -- =========================
    case when tran_cena_brutto is null then 1 else 0 end as flag_price_null,
    case when tran_cena_brutto <= 0 then 1 else 0 end as flag_price_non_positive,
    case when tran_cena_brutto > 10000000 then 1 else 0 end as flag_price_extreme,

    -- =========================
    -- 🔴 FLAGS: DATE
    -- =========================
    case when dok_data > current_date then 1 else 0 end as flag_future_date,
    case when dok_data < '2000-01-01' then 1 else 0 end as flag_old_date,

    -- =========================
    -- 🔴 FLAGS: BUILDING (informacyjne)
    -- =========================
    case when bud_id_budynku is null then 1 else 0 end as flag_building_id_null,
    case when trim(bud_id_budynku) = '' then 1 else 0 end as flag_building_id_empty,
    case when length(left(trim(bud_id_budynku), 6)) = 6 and left(trim(bud_id_budynku), 6) ~ '^[0-9]+$' then 0 else 1 end as flag_building_id_non_numeric,
  --  case when bud_id_prefix is null then 1 else 0 end as flag_bad_building_id,
  --  case when bud_id_prefix is not null and bud_id_prefix !~ '^[0-9]{6}$' then 1 else 0 end as flag_building_id_nonstandard

from {{ source('raw','transakcje_budynek') }}