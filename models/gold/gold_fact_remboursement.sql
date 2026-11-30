{{ config(alias='fact_remboursement') }}
-- Fait remboursement de l'étoile : un remboursement par ligne, 7 dimensions (repris du fait silver)
select id_remboursement, id_pret, id_dim_calendar, id_dim_calendar_pret, id_dim_mode_remboursement,
       id_dim_type_pret, id_dim_statut_pret, id_dim_periodicite_remboursement, id_dim_emprunteur,
       mt_rembourse, mt_capital_paye, mt_interet_paye
from {{ ref('fact_remboursement') }}
