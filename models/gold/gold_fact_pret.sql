{{ config(alias='fact_pret') }}
-- Fait prêt de l'étoile : un prêt accordé par ligne, 5 dimensions (repris du fait silver)
select id_pret, id_dim_calendar, id_dim_type_pret, id_dim_statut_pret,
       id_dim_periodicite_remboursement, id_dim_emprunteur,
       mt_pret, tx_interet_pret, nb_duree_remboursement
from {{ ref('fact_pret') }}
