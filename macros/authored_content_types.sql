{# The authored_content_types variable as a quoted, comma-separated SQL list. #}
{% macro authored_content_types() -%}
    '{{ var("authored_content_types") | join("', '") }}'
{%- endmacro %}
