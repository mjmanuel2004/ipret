{{ config(alias='dim_calendar') }}
-- couvre toutes les dates utilisées par les deux faits :
-- date du prêt, date du remboursement (et date du prêt vue depuis le remboursement)
with ids as (
    select id_dim_calendar from {{ ref('fact_pret') }}
    union all
    select id_dim_calendar from {{ ref('fact_remboursement') }}
    union all
    select id_dim_calendar_pret from {{ ref('fact_remboursement') }}
)
select *
from {{ ref('dim_calendar') }}
where id_dim_calendar between (select min(id_dim_calendar) from ids)
                          and (select max(id_dim_calendar) from ids)
