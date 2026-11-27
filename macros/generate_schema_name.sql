{#- Sans cette macro, dbt crée BRONZE_SILVER / BRONZE_GOLD (schéma du profil + schéma du modèle).
    Avec : SILVER et GOLD. Les modèles sans +schema restent dans BRONZE. -#}
{% macro generate_schema_name(custom_schema_name, node) -%}
    {%- if custom_schema_name is none -%}
        {{ target.schema }}
    {%- else -%}
        {{ custom_schema_name | trim | upper }}
    {%- endif -%}
{%- endmacro %}
