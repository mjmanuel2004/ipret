{{ config(alias='dim_type_pret') }}
-- dimension de l'étoile, reprise telle quelle du flocon silver
select id_dim_type_pret, cd_type_pret, lb_type_pret
from {{ ref('dim_type_pret') }}
