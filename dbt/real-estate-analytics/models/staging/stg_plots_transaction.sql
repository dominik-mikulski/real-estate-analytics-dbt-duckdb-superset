{{ config(materialized='view') }}

select *
from {{ source('raw','transakcje_dzialki') }}
