-- {{ config(materialized='view') }}

-- select 
--     sbp.*, 
--     dim_gminy.woj_nazwa, 
--     dim_gminy.pow_nazwa, 
--     dim_gminy.gmi_nazwa
-- from {{ ref('stg_building_transaction') }} sbp
-- LEFT join {{ ref('dim_gminy') }} on sbp.bud_id_prefix = dim_gminy.kod
-- where 
-- dok_data between '1900-01-01' and current_date
-- and sbp.tran_cena_brutto > 0

-- depends_on: {{ ref('int_building_clean') }}
{{ config(materialized='view') }}

select 
    t.*,
    dim.woj_nazwa,
    dim.pow_nazwa,
    dim.gmi_nazwa,
    case 
        when woj_nazwa is not null and pow_nazwa is not null and gmi_nazwa is not null then 1 else 0
    end as is_valid_location_fk

from {{ ref('int_building_clean') }} t

left join {{ ref('dim_gminy') }} dim 
    on t.bud_id_prefix = dim.kod
