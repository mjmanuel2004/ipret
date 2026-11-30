-- Fait PRÊT (modèle en flocon) — grain : un prêt accordé.
-- 5 dimensions : date du prêt, type, statut, périodicité, emprunteur.
-- id_pret est gardé comme dimension dégénérée (identifiant sans table de dimension).
select id_pret,
       id_dim_calendar,
       id_dim_type_pret,
       id_dim_statut_pret,
       id_dim_periodicite_remboursement,
       id_dim_emprunteur,
       mt_pret,
       tx_interet_pret,
       nb_duree_remboursement
from {{ ref('_fact_pret_joined') }}
where id_dim_calendar is not null
  and id_dim_type_pret is not null
  and id_dim_statut_pret is not null
  and id_dim_periodicite_remboursement is not null
  and id_dim_emprunteur is not null
