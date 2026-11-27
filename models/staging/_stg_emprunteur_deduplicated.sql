with cleaned_emprunteur as
(
select
    try_to_number(trim(id_emprunteur)) as id_emprunteur,
    trim(id_emprunteur) as id_emprunteur_brut,
    case when upper(trim(lb_civilite_emprunteur)) in ('', 'N/A', 'NULL', '-') then null else trim(lb_civilite_emprunteur) end as lb_civilite_emprunteur,
    nullif(trim(regexp_replace(lb_nom_emprunteur, '\\s+', ' ')), '') as lb_nom_emprunteur,
    nullif(trim(regexp_replace(lb_prenom_emprunteur, '\\s+', ' ')), '') as lb_prenom_emprunteur,
    case
            when regexp_like(trim(dt_naissance_emprunteur), '^[0-9]{2}/[0-9]{2}/[0-9]{4}$')     then try_to_date(trim(dt_naissance_emprunteur), 'DD/MM/YYYY')
            when regexp_like(trim(dt_naissance_emprunteur), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')     then try_to_date(trim(dt_naissance_emprunteur), 'YYYY-MM-DD')
            when regexp_like(trim(dt_naissance_emprunteur), '^[0-9]{2}-[0-9]{2}-[0-9]{4}$')     then try_to_date(trim(dt_naissance_emprunteur), 'DD-MM-YYYY')
            when regexp_like(trim(dt_naissance_emprunteur), '^[0-9]{2}[.][0-9]{2}[.][0-9]{4}$') then try_to_date(trim(dt_naissance_emprunteur), 'DD.MM.YYYY')
            when regexp_like(trim(dt_naissance_emprunteur), '^[0-9]{2}/[0-9]{2}/[0-9]{2}$')     then try_to_date(trim(dt_naissance_emprunteur), 'DD/MM/YY')
        end as dt_naissance_emprunteur,
    trim(dt_naissance_emprunteur) as dt_naissance_emprunteur_brut,
    lower(case when upper(trim(lb_email_emprunteur)) in ('', 'N/A', 'NULL', '-') then null else trim(lb_email_emprunteur) end) as lb_email_emprunteur,
    case when upper(trim(cd_postal_emprunteur)) in ('', 'N/A', 'NULL', '-') then null else trim(cd_postal_emprunteur) end as cd_postal_emprunteur,
    nullif(upper(trim(cd_type_emprunteur)), '') as cd_type_emprunteur,
    nullif(upper(trim(cd_statut_emprunteur)), '') as cd_statut_emprunteur
from {{ source('bronze', 'TB_EMPRUNTEUR') }}
)
select *,
    row_number() over (
        partition by id_emprunteur
        order by lb_nom_emprunteur, lb_prenom_emprunteur
    ) as rn
from cleaned_emprunteur
