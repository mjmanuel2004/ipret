-- dimension emprunteur historisée (SCD2). Le code postal est FACULTATIF en staging :
-- un emprunteur sans code postal est conservé (id_dim_postal_code null), il n'est rejeté
-- que si un code postal est fourni mais inconnu du référentiel.
with emprunteur as (
    select se.dbt_scd_id,
           se.dbt_valid_from as valid_from,
           se.dbt_valid_to   as valid_to,
           case when se.dbt_valid_to is null then 1 else 0 end as is_current_version,
           se.id_emprunteur, se.lb_civilite_emprunteur, se.lb_nom_emprunteur, se.lb_prenom_emprunteur,
           se.dt_naissance_emprunteur, se.lb_email_emprunteur, se.cd_postal_emprunteur,
           pc.id_dim_postal_code,
           te.id_dim_type_emprunteur,
           st.id_dim_statut_emprunteur
    from {{ ref('snap_emprunteur') }} se
    left outer join {{ ref('dim_postal_code') }} pc
        on pc.cd_postal = lpad(regexp_replace(se.cd_postal_emprunteur, '[^0-9]', ''), 5, '0')
    left outer join {{ ref('dim_type_emprunteur') }} te
        on te.cd_type_emprunteur = se.cd_type_emprunteur
    left outer join {{ ref('dim_statut_emprunteur') }} st
        on st.cd_statut_emprunteur = se.cd_statut_emprunteur
)
select row_number() over (order by id_emprunteur, valid_from) as id_dim_emprunteur, *
from emprunteur
where id_dim_type_emprunteur is not null
  and id_dim_statut_emprunteur is not null
  and (cd_postal_emprunteur is null or id_dim_postal_code is not null)
