-- agg_flats_median_by_geography.sql
{{ config(materialized='table') }}

with base as (
    select
        date_trunc('quarter', dok_data)  as period,
        woj_nazwa,
        pow_nazwa,
        gmi_nazwa,
        miasto,
        ulica,
        price_per_m2
    from {{ ref('mart_flats_transaction') }}
    where is_valid_for_analysis = 1
),

woj as (
    select
        period,
        woj_nazwa,
        null::varchar as pow_nazwa,
        null::varchar as gmi_nazwa,
        null::varchar as miasto,
        null::varchar as ulica,
        'wojewodztwo'        as level,
        count(*)             as n,
        median(price_per_m2) as median_price_per_m2
    from base
    group by 1, 2
),

pow as (
    select
        period, woj_nazwa, pow_nazwa,
        null::varchar, null::varchar, null::varchar,
        'powiat', count(*), median(price_per_m2)
    from base
    group by 1, 2, 3
    having count(*) >= 20
),

gmi as (
    select
        period, woj_nazwa, pow_nazwa, gmi_nazwa,
        null::varchar, null::varchar,
        'gmina', count(*), median(price_per_m2)
    from base
    group by 1, 2, 3, 4
    having count(*) >= 10
),

mia as (
    select
        period, woj_nazwa, pow_nazwa, gmi_nazwa, miasto,
        null::varchar,
        'miasto', count(*), median(price_per_m2)
    from base
    group by 1, 2, 3, 4, 5
    having count(*) >= 10
),

ul as (
    select
        period, woj_nazwa, pow_nazwa, gmi_nazwa, miasto, ulica,
        'ulica', count(*), median(price_per_m2)
    from base
    group by 1, 2, 3, 4, 5, 6
    having count(*) >= 5
),

unioned as (
    select * from woj
    union all select * from pow
    union all select * from gmi
    union all select * from mia
    union all select * from ul
),

with_lags as (
    select
        *,
        lag(median_price_per_m2, 1) over (
            partition by level, woj_nazwa, pow_nazwa, gmi_nazwa, miasto, ulica
            order by period
        ) as median_prev_quarter,

        lag(median_price_per_m2, 4) over (
            partition by level, woj_nazwa, pow_nazwa, gmi_nazwa, miasto, ulica
            order by period
        ) as median_prev_year,

        lag(n, 1) over (
            partition by level, woj_nazwa, pow_nazwa, gmi_nazwa, miasto, ulica
            order by period
        ) as n_prev_quarter,

        lag(n, 4) over (
            partition by level, woj_nazwa, pow_nazwa, gmi_nazwa, miasto, ulica
            order by period
        ) as n_prev_year
    from unioned
)

select
    period,
    woj_nazwa,
    pow_nazwa,
    gmi_nazwa,
    miasto,
    ulica,
    level,
    n,
    median_price_per_m2,

    -- =========================
    -- 🔹 KW/KW
    -- =========================
    median_prev_quarter,
    n_prev_quarter,
    round(
        (median_price_per_m2 - median_prev_quarter)
        / nullif(median_prev_quarter, 0) * 100
    , 2) as change_pct_qoq,

    -- =========================
    -- 🔹 R/R
    -- =========================
    median_prev_year,
    n_prev_year,
    round(
        (median_price_per_m2 - median_prev_year)
        / nullif(median_prev_year, 0) * 100
    , 2) as change_pct_yoy

from with_lags