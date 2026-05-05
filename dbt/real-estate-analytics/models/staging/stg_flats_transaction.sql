{{ config(materialized='view') }}

select 
    -- 🔹 wszystko poza geometrią
    * EXCLUDE (geometry),
    -- safe for Superset
    CAST(ST_AsText(geometry) AS VARCHAR) as geometry_wkt,

    -- even better
  ST_X(ST_Transform(ST_FlipCoordinates(geometry), 'EPSG:2180', 'EPSG:4326')) AS latitude,
  ST_Y(ST_Transform(ST_FlipCoordinates(geometry), 'EPSG:2180', 'EPSG:4326')) AS longitude,
  case 
    when latitude is not null and longitude is not null
      then concat('{"type":"Point","coordinates":[',longitude, ',', latitude, ']}')
  end AS geometry_geojson,

    -- 🔹 derived: prefix budynku (6 cyfr jeśli poprawne)
    case 
        when length(trim(lok_id_lokalu)) >= 6 
             and substring(trim(lok_id_lokalu), 1, 6) ~ '^[0-9]{6}$'
        then substring(trim(lok_id_lokalu), 1, 6)
    end as lok_id_prefix,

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
    case when lok_id_lokalu is null then 1 else 0 end as flag_lok_id_lokalu_null,
    case when trim(lok_id_lokalu) = '' then 1 else 0 end as flag_lok_id_lokalu_empty,
    case when length(left(trim(lok_id_lokalu), 6)) = 6 and left(trim(lok_id_lokalu), 6) ~ '^[0-9]+$' then 0 else 1 end as flag_lok_id_lokalu_non_numeric,

    -- =========================
    -- 🔴 FLAGS: Unrealistic prices (i.e. below 500 or above 100000 per m2)
    -- =========================
    case when tran_cena_brutto / nullif(lok_pow_uzyt, 0) < 500    then 1 else 0 end as flag_price_per_m2_too_low,
    case when tran_cena_brutto / nullif(lok_pow_uzyt, 0) > 100000 then 1 else 0 end as flag_price_per_m2_too_high,

    -- =========================
    -- 🔴 FLAGS: Unrealistic areas (i.e. below 0 or above 1000)
    -- =========================

    case when lok_pow_uzyt <= 0   then 1 else 0 end as flag_area_zero,
    case when lok_pow_uzyt < 5    then 1 else 0 end as flag_area_too_small,
    case when lok_pow_uzyt > 1000 then 1 else 0 end as flag_area_too_large,
  --  case when bud_id_prefix is null then 1 else 0 end as flag_bad_building_id,
  --  case when bud_id_prefix is not null and bud_id_prefix !~ '^[0-9]{6}$' then 1 else 0 end as flag_building_id_nonstandard
from {{ source('raw','transakcje_lokale') }}