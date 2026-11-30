{{ config(alias='dim_calendar') }}
-- couvre les dates des deux faits : octroi des prêts (fact_pret) et remboursements
with ids as (
    select id_dim_calendar from {{ ref('fact_remboursement') }}
    union all
    select id_dim_calendar from {{ ref('fact_pret') }}
)
select *
from {{ ref('dim_calendar') }}
where id_dim_calendar between (select min(id_dim_calendar) from ids)
                          and (select max(id_dim_calendar) from ids)
