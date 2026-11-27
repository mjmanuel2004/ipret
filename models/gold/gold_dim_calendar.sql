{{ config(alias='dim_calendar') }}
select *
from {{ ref('dim_calendar') }}
where id_dim_calendar between (select min(id_dim_calendar) from {{ ref('fact_remboursement') }})
                          and (select max(id_dim_calendar) from {{ ref('fact_remboursement') }})
