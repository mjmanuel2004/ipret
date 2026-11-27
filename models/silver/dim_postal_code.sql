-- ipret : l'emprunteur porte un CODE POSTAL (pas un code commune INSEE).
-- Un code postal couvre plusieurs communes => grain = code_postal, on garde une commune de référence.
with postal as (
    select code_postal, full_commune_name, code_department,
           row_number() over (partition by code_postal order by full_commune_name) as rn
    from {{ ref('stg_file_zone_geographique') }}
)
select row_number() over (order by p.code_postal) as id_dim_postal_code,
       p.code_postal as cd_postal,
       p.full_commune_name,
       d.id_dim_department
from postal p
inner join {{ ref('dim_department') }} d
    on p.code_department = d.cd_department
where p.rn = 1
