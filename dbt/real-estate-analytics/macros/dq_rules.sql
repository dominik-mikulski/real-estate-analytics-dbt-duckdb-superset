{% macro dq_building_id_not_null() %}
    bud_id_budynku IS NOT NULL
{% endmacro %}

{% macro dq_building_id_not_blank() %}
    TRIM(bud_id_budynku) != ''
{% endmacro %}

{% macro dq_building_id_valid_pattern() %}
   regexp_matches(substring(bud_id_budynku, 1, 6), '^[0-9]{6}$')
{% endmacro %}