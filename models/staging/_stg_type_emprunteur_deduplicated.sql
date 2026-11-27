with cleaned_type_emprunteur as
(
select nullif(upper(trim(cd_type_emprunteur)), '') as cd_type_emprunteur,
       nullif(trim(regexp_replace(lb_type_emprunteur, '\\s+', ' ')), '') as lb_type_emprunteur
from {{ source('bronze', 'TB_TYPE_EMPRUNTEUR') }}
)
select *,
    row_number() over (
        partition by cd_type_emprunteur
        order by lb_type_emprunteur
    ) as rn
from cleaned_type_emprunteur
