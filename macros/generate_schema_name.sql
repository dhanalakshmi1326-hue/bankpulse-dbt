{# Use the custom schema EXACTLY as written (staging, marts...) instead of
   dbt's default <target_schema>_<custom_schema>. Fine for a single-dev sandbox;
   real teams prefix schemas per developer/environment. #}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema | trim }}
    {%- else -%}
        {{ custom_schema_name | trim }}
    {%- endif -%}
{%- endmacro %}
