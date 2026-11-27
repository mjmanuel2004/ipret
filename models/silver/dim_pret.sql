-- dimension prêt historisée (SCD2). id_emprunteur reste la clé naturelle :
-- la version d'emprunteur valide est résolue dans le fait, à la date du remboursement.
with pret as (
    select sp.dbt_scd_id,
           sp.dbt_valid_from as valid_from,
           sp.dbt_valid_to   as valid_to,
           case when sp.dbt_valid_to is null then 1 else 0 end as is_current_version,
           sp.id_pret, sp.dt_pret, sp.mt_pret, sp.nb_duree_remboursement, sp.tx_interet_pret,
           sp.id_emprunteur,
           tp.id_dim_type_pret,
           stp.id_dim_statut_pret,
           pr.id_dim_periodicite_remboursement
    from {{ ref('snap_pret') }} sp
    left outer join {{ ref('dim_type_pret') }} tp
        on tp.cd_type_pret = sp.cd_type_pret
    left outer join {{ ref('dim_statut_pret') }} stp
        on stp.cd_statut_pret = sp.cd_statut_pret
    left outer join {{ ref('dim_periodicite_remboursement') }} pr
        on pr.cd_periodicite_remboursement = sp.cd_periodicite_remboursement
)
select row_number() over (order by id_pret, valid_from) as id_dim_pret, *
from pret
where id_dim_type_pret is not null
  and id_dim_statut_pret is not null
  and id_dim_periodicite_remboursement is not null
