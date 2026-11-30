{{ config(materialized='ephemeral') }}
-- Modèle intermédiaire (éphémère : pas de table créée, dbt l'injecte en CTE)
-- partagé par fact_pret et fact_pret_rejected, pour écrire les jointures une seule fois.
-- Grain : un prêt accordé. On prend la version courante du prêt (SCD2, snapshot snap_pret) :
-- une seule ligne par prêt, sinon un prêt qui a changé serait compté deux fois.
with pret as (
    select sp.id_pret, sp.dt_pret, sp.id_emprunteur,
           sp.cd_type_pret, sp.cd_statut_pret, sp.cd_periodicite_remboursement,
           sp.mt_pret, sp.tx_interet_pret, sp.nb_duree_remboursement
    from {{ ref('snap_pret') }} sp
    where sp.dbt_valid_to is null
)
select p.*,
       cal.id_dim_calendar,
       tp.id_dim_type_pret,
       stp.id_dim_statut_pret,
       pr.id_dim_periodicite_remboursement,
       e.id_dim_emprunteur
from pret p
left outer join {{ ref('dim_calendar') }} cal
    on cal.dt_calendar = p.dt_pret
left outer join {{ ref('dim_type_pret') }} tp
    on tp.cd_type_pret = p.cd_type_pret
left outer join {{ ref('dim_statut_pret') }} stp
    on stp.cd_statut_pret = p.cd_statut_pret
left outer join {{ ref('dim_periodicite_remboursement') }} pr
    on pr.cd_periodicite_remboursement = p.cd_periodicite_remboursement
-- version de l'emprunteur valide à la date du prêt (la plus ancienne encore valide)
left outer join {{ ref('dim_emprunteur') }} e
    on e.id_emprunteur = p.id_emprunteur
   and (p.dt_pret < e.valid_to or e.valid_to is null)
qualify row_number() over (partition by p.id_pret order by e.valid_from) = 1
