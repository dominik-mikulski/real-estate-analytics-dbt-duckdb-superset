-- depends_on: {{ ref('dim_gminy') }}
{{ config(materialized='view') }}

select 
    spt.*, 
    dim_gminy.woj_nazwa, 
    dim_gminy.pow_nazwa, 
    dim_gminy.gmi_nazwa
from {{ ref('stg_plots_transaction') }} spt
LEFT join {{ ref('dim_gminy') }} on substring(dzi_id_dzialki, 1, 6) = dim_gminy.kod
where dok_data between '1900-01-01' and current_date