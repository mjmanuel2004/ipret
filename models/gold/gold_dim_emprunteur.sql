{{ config(alias='dim_emprunteur') }}
with geography as (
    select pc.id_dim_postal_code, pc.cd_postal, pc.full_commune_name,
           d.cd_department, d.department_name,
           r.cd_region, r.region_name,
           co.cd_country, co.lb_country
    from {{ ref('dim_postal_code') }} pc
    inner join {{ ref('dim_department') }} d on pc.id_dim_department = d.id_dim_department
    inner join {{ ref('dim_region') }} r     on d.id_dim_region = r.id_dim_region
    inner join {{ ref('dim_country') }} co   on r.id_dim_country = co.id_dim_country
)
select e.id_dim_emprunteur, e.id_emprunteur, e.lb_civilite_emprunteur, e.lb_nom_emprunteur,
       e.lb_prenom_emprunteur, e.dt_naissance_emprunteur, e.lb_email_emprunteur,
       te.cd_type_emprunteur, te.lb_type_emprunteur,
       st.cd_statut_emprunteur, st.lb_statut_emprunteur,
       g.cd_postal, g.full_commune_name, g.cd_department, g.department_name,
       g.cd_region, g.region_name, g.cd_country, g.lb_country,
       e.valid_from, e.valid_to, e.is_current_version
from {{ ref('dim_emprunteur') }} e
left outer join {{ ref('dim_type_emprunteur') }} te   on e.id_dim_type_emprunteur = te.id_dim_type_emprunteur
left outer join {{ ref('dim_statut_emprunteur') }} st on e.id_dim_statut_emprunteur = st.id_dim_statut_emprunteur
left outer join geography g                            on e.id_dim_postal_code = g.id_dim_postal_code -- code postal facultatif
