{{ config(materialized='table') }}

select *
from {{ source('raw','terc') }}