select sp.dbt_scd_id, sp.id_pret, sp.cd_type_pret, sp.cd_statut_pret, sp.cd_periodicite_remboursement,
       sp.dbt_valid_from as valid_from, sp.dbt_valid_to as valid_to,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
           when tp.id_dim_type_pret is null then 'missing type pret'
           when stp.id_dim_statut_pret is null then 'missing statut pret'
           when pr.id_dim_periodicite_remboursement is null then 'missing periodicite remboursement'
       end as rejected_reason
from {{ ref('snap_pret') }} sp
left outer join {{ ref('dim_type_pret') }} tp
    on tp.cd_type_pret = sp.cd_type_pret
left outer join {{ ref('dim_statut_pret') }} stp
    on stp.cd_statut_pret = sp.cd_statut_pret
left outer join {{ ref('dim_periodicite_remboursement') }} pr
    on pr.cd_periodicite_remboursement = sp.cd_periodicite_remboursement
where tp.id_dim_type_pret is null
   or stp.id_dim_statut_pret is null
   or pr.id_dim_periodicite_remboursement is null
