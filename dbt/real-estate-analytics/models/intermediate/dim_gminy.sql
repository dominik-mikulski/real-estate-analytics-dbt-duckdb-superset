-- depends_on: {{ ref('stg_terc') }}
{{ config(materialized='table') }}

with gminy as (select * from {{ ref('stg_terc') }} where gmi is not null)
,wojewodztwa as (select * from {{ ref('stg_terc') }} where gmi is null and pow is null)
,powiaty as (select * from {{ ref('stg_terc') }} where gmi is null and pow is not null)
select 
    concat(tg.woj,tg.pow,tg.gmi) as kod,
    concat(tg.woj,tg.pow,tg.gmi) as kod,
    array_to_string(
        list_transform(
            string_split(
                lower(trim(tw.nazwa)),
                ' '
            ),
            x -> upper(substr(x, 1, 1)) || substr(x, 2)
        ),
        ' '
    ) as woj_nazwa,
    array_to_string(
        list_transform(
            string_split(
                lower(trim(tp.nazwa)),
                ' '
            ),
            x -> upper(substr(x, 1, 1)) || substr(x, 2)
        ),
        ' '
    ) as pow_nazwa, 
    array_to_string(
        list_transform(
            string_split(
                lower(trim(tg.nazwa)),
                ' '
            ),
            x -> upper(substr(x, 1, 1)) || substr(x, 2)
        ),
        ' '
    ) as gmi_nazwa, 
    tg.stan_na stan_na
        from gminy tg 
            join wojewodztwa tw on tg.woj = tw.woj
            join powiaty tp on tg.pow = tp.pow and tg.woj = tp.woj
    where tg.rodz in (1,2,3,8,9) -- only gminy and cities with powiat rights