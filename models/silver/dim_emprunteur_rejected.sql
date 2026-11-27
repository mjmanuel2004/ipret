select se.dbt_scd_id, se.id_emprunteur, se.lb_nom_emprunteur, se.lb_prenom_emprunteur,
       se.cd_postal_emprunteur, se.cd_type_emprunteur, se.cd_statut_emprunteur,
       se.dbt_valid_from as valid_from, se.dbt_valid_to as valid_to,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
           when te.id_dim_type_emprunteur is null then 'missing type emprunteur'
           when st.id_dim_statut_emprunteur is null then 'missing statut emprunteur'
           when pc.id_dim_postal_code is null then 'unknown postal code'
       end as rejected_reason
from {{ ref('snap_emprunteur') }} se
left outer join {{ ref('dim_postal_code') }} pc
    on pc.cd_postal = lpad(regexp_replace(se.cd_postal_emprunteur, '[^0-9]', ''), 5, '0')
left outer join {{ ref('dim_type_emprunteur') }} te
    on te.cd_type_emprunteur = se.cd_type_emprunteur
left outer join {{ ref('dim_statut_emprunteur') }} st
    on st.cd_statut_emprunteur = se.cd_statut_emprunteur
where te.id_dim_type_emprunteur is null
   or st.id_dim_statut_emprunteur is null
   or (se.cd_postal_emprunteur is not null and pc.id_dim_postal_code is null)
