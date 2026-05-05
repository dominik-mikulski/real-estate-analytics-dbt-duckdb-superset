{% test dq_check(model, expression) %}

SELECT *
FROM {{ model }}
WHERE NOT ({{ render(expression) }})

{% endtest %}