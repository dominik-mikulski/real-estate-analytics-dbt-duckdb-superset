-- depends_on: {{ ref('dim_gminy') }}
{{ config(materialized='view') }}

select 
    ifc.*, 
    dim_gminy.woj_nazwa, 
    dim_gminy.pow_nazwa, 
    dim_gminy.gmi_nazwa,
    case
            when woj_nazwa is not null and pow_nazwa is not null and gmi_nazwa is not null then 1 else 0
    end as is_valid_location_fk,
    lower(trim(regexp_extract(lok_adres, 'NR_PORZ:([^;]+)', 1))) as numer,
    array_to_string(
        list_transform(
            string_split(
                lower(trim(regexp_extract(lok_adres, 'MSC:([^;]+)', 1))),
                ' '
            ),
            x -> upper(substr(x, 1, 1)) || substr(x, 2)
        ),
        ' '
    ) as miasto,

    array_to_string(
        list_transform(
            string_split(
                lower(trim(regexp_extract(lok_adres, 'UL:([^;]+)', 1))),
                ' '
            ),
            x -> upper(substr(x, 1, 1)) || substr(x, 2)
        ),
        ' '
    ) as ulica

from {{ ref('int_flats_clean') }} ifc
LEFT join {{ ref('dim_gminy') }} on ifc.lok_id_prefix = dim_gminy.kod