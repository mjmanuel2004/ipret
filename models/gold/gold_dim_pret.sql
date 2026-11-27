{{ config(alias='dim_pret') }}
-- étoile : prêt dénormalisé avec type, statut et périodicité
select p.id_dim_pret, p.id_pret, p.dt_pret, p.mt_pret, p.nb_duree_remboursement, p.tx_interet_pret,
       tp.cd_type_pret, tp.lb_type_pret,
       stp.cd_statut_pret, stp.lb_statut_pret,
       pr.cd_periodicite_remboursement, pr.lb_periodicite_remboursement,
       p.valid_from, p.valid_to, p.is_current_version
from {{ ref('dim_pret') }} p
left outer join {{ ref('dim_type_pret') }} tp   on p.id_dim_type_pret = tp.id_dim_type_pret
left outer join {{ ref('dim_statut_pret') }} stp on p.id_dim_statut_pret = stp.id_dim_statut_pret
left outer join {{ ref('dim_periodicite_remboursement') }} pr
    on p.id_dim_periodicite_remboursement = pr.id_dim_periodicite_remboursement
