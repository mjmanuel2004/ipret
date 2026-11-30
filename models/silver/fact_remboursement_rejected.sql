-- Remboursements écartés du fait : prêt inconnu ou une des 7 dimensions introuvable
select id_remboursement, dt_remboursement, id_pret, id_emprunteur, cd_mode_remboursement,
       mt_rembourse, mt_capital_paye, mt_interet_paye,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
           when dt_pret is null then 'missing pret'
           when id_dim_calendar is null then 'missing calendar date'
           when id_dim_calendar_pret is null then 'missing calendar date pret'
           when id_dim_mode_remboursement is null then 'missing mode remboursement'
           when id_dim_type_pret is null then 'missing type pret'
           when id_dim_statut_pret is null then 'missing statut pret'
           when id_dim_periodicite_remboursement is null then 'missing periodicite remboursement'
           when id_dim_emprunteur is null then 'missing emprunteur'
       end as rejected_reason
from {{ ref('_fact_remboursement_joined') }}
where id_dim_calendar is null
   or id_dim_calendar_pret is null
   or id_dim_mode_remboursement is null
   or id_dim_type_pret is null
   or id_dim_statut_pret is null
   or id_dim_periodicite_remboursement is null
   or id_dim_emprunteur is null
