-- Prêts écartés du fait : une des 5 dimensions est introuvable
select id_pret, dt_pret, id_emprunteur, cd_type_pret, cd_statut_pret, cd_periodicite_remboursement,
       mt_pret, tx_interet_pret, nb_duree_remboursement,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
           when id_dim_calendar is null then 'missing calendar date'
           when id_dim_type_pret is null then 'missing type pret'
           when id_dim_statut_pret is null then 'missing statut pret'
           when id_dim_periodicite_remboursement is null then 'missing periodicite remboursement'
           when id_dim_emprunteur is null then 'missing emprunteur'
       end as rejected_reason
from {{ ref('_fact_pret_joined') }}
where id_dim_calendar is null
   or id_dim_type_pret is null
   or id_dim_statut_pret is null
   or id_dim_periodicite_remboursement is null
   or id_dim_emprunteur is null
