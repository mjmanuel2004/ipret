{{ config(alias='fact_pret') }}
-- Deuxième fait de la constellation : un prêt accordé par ligne (construit en silver)
select id_pret, id_dim_calendar, id_dim_pret, id_dim_emprunteur,
       mt_pret, tx_interet_pret, nb_duree_remboursement
from {{ ref('fact_pret') }}
