{{ config(alias='dim_statut_pret') }}
-- dimension de l'étoile, reprise telle quelle du flocon silver
select id_dim_statut_pret, cd_statut_pret, lb_statut_pret
from {{ ref('dim_statut_pret') }}
