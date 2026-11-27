{{ config(
    materialized = 'incremental',
    unique_key = ['rejection_id']
) }}

select
    {{ dbt_utils.generate_surrogate_key(['id_pret_brut', 'dt_pret_brut', 'mt_pret_brut', 'id_emprunteur', 'rn']) }} as rejection_id,
    id_pret_brut, dt_pret_brut, mt_pret_brut, tx_interet_pret_brut, nb_duree_remboursement, cd_type_pret, id_emprunteur, cd_statut_pret, cd_periodicite_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_pret is null then 'missing or invalid pret id'
        when dt_pret is null then 'invalid pret date'
        when mt_pret is null then 'invalid pret amount'
        when nb_duree_remboursement is null then 'invalid duration'
        when tx_interet_pret is null then 'invalid interest rate'
        when cd_type_pret is null then 'missing type pret'
        when id_emprunteur is null then 'missing emprunteur id'
        when cd_statut_pret is null then 'missing statut pret'
        when cd_periodicite_remboursement is null then 'missing periodicite'
        when rn > 1 then 'deduplicate key'
    end as rejected_reason
from {{ ref('_stg_pret_deduplicated') }}
where id_pret is null
   or dt_pret is null
   or mt_pret is null
   or nb_duree_remboursement is null
   or tx_interet_pret is null
   or cd_type_pret is null
   or id_emprunteur is null
   or cd_statut_pret is null
   or cd_periodicite_remboursement is null
   or rn > 1
