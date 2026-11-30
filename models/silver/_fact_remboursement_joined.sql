{{ config(materialized='ephemeral') }}
-- Modèle intermédiaire éphémère partagé par fact_remboursement et fact_remboursement_rejected.
-- Grain : un remboursement.
with join_pret as (
    -- version du prêt (snapshot SCD2) valide à la date du remboursement :
    -- c'est elle qui donne le type, le statut, la périodicité et l'emprunteur de l'époque
    select r.id_remboursement, r.dt_remboursement, r.id_pret, r.cd_mode_remboursement,
           r.mt_rembourse, r.mt_capital_paye, r.mt_interet_paye,
           sp.dt_pret, sp.id_emprunteur, sp.cd_type_pret, sp.cd_statut_pret, sp.cd_periodicite_remboursement
    from {{ ref('stg_remboursement') }} r
    left outer join {{ ref('snap_pret') }} sp
        on sp.id_pret = r.id_pret
        -- and r.dt_remboursement >= sp.dbt_valid_from  -- désactivé : le premier snapshot est postérieur aux remboursements
        and (r.dt_remboursement < sp.dbt_valid_to or sp.dbt_valid_to is null)
    qualify row_number() over (partition by r.id_remboursement order by sp.dbt_valid_from) = 1
)
select j.*,
       cal.id_dim_calendar,
       calp.id_dim_calendar as id_dim_calendar_pret,
       m.id_dim_mode_remboursement,
       tp.id_dim_type_pret,
       stp.id_dim_statut_pret,
       pr.id_dim_periodicite_remboursement,
       e.id_dim_emprunteur
from join_pret j
left outer join {{ ref('dim_calendar') }} cal                    -- rôle 1 : date du remboursement
    on cal.dt_calendar = j.dt_remboursement
left outer join {{ ref('dim_calendar') }} calp                   -- rôle 2 : date du prêt
    on calp.dt_calendar = j.dt_pret
left outer join {{ ref('dim_mode_remboursement') }} m
    on m.cd_mode_remboursement = j.cd_mode_remboursement
left outer join {{ ref('dim_type_pret') }} tp
    on tp.cd_type_pret = j.cd_type_pret
left outer join {{ ref('dim_statut_pret') }} stp
    on stp.cd_statut_pret = j.cd_statut_pret
left outer join {{ ref('dim_periodicite_remboursement') }} pr
    on pr.cd_periodicite_remboursement = j.cd_periodicite_remboursement
-- version de l'emprunteur valide à la date du remboursement
left outer join {{ ref('dim_emprunteur') }} e
    on e.id_emprunteur = j.id_emprunteur
   and (j.dt_remboursement < e.valid_to or e.valid_to is null)
qualify row_number() over (partition by j.id_remboursement order by e.valid_from) = 1
