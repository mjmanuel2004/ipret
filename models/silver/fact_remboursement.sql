-- Fait REMBOURSEMENT (modèle en flocon) — grain : un remboursement.
-- 7 dimensions : date du remboursement, mode, date du prêt, type, statut, périodicité, emprunteur.
-- La date du prêt réutilise la dimension calendrier (dimension « à rôles multiples »).
-- id_pret est gardé comme dimension dégénérée.
select id_remboursement,
       id_pret,
       id_dim_calendar,
       id_dim_calendar_pret,
       id_dim_mode_remboursement,
       id_dim_type_pret,
       id_dim_statut_pret,
       id_dim_periodicite_remboursement,
       id_dim_emprunteur,
       mt_rembourse,
       mt_capital_paye,
       mt_interet_paye
from {{ ref('_fact_remboursement_joined') }}
where id_dim_calendar is not null
  and id_dim_calendar_pret is not null
  and id_dim_mode_remboursement is not null
  and id_dim_type_pret is not null
  and id_dim_statut_pret is not null
  and id_dim_periodicite_remboursement is not null
  and id_dim_emprunteur is not null
