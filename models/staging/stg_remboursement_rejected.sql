{{ config(
    materialized = 'incremental',
    unique_key = ['rejection_id']
) }}

select
    {{ dbt_utils.generate_surrogate_key(['id_remboursement_brut', 'dt_remboursement_brut', 'mt_rembourse_brut', 'id_pret', 'rn']) }} as rejection_id,
    id_remboursement_brut, dt_remboursement_brut, mt_rembourse_brut, mt_capital_paye, mt_interet_paye, cd_mode_remboursement, id_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_remboursement is null then 'missing or invalid remboursement id'
        when dt_remboursement is null then 'invalid remboursement date'
        when mt_rembourse is null then 'invalid repaid amount'
        when mt_capital_paye is null then 'invalid capital amount'
        when mt_interet_paye is null then 'invalid interest amount'
        when cd_mode_remboursement is null then 'missing mode remboursement'
        when id_pret is null then 'missing pret id'
        when rn > 1 then 'deduplicate key'
    end as rejected_reason
from {{ ref('_stg_remboursement_deduplicated') }}
where id_remboursement is null
   or dt_remboursement is null
   or mt_rembourse is null
   or mt_capital_paye is null
   or mt_interet_paye is null
   or cd_mode_remboursement is null
   or id_pret is null
   or rn > 1
