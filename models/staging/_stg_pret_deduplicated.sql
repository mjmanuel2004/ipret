with cleaned_pret as
(
select
    try_to_number(trim(id_pret)) as id_pret,
    trim(id_pret) as id_pret_brut,
    case
            when regexp_like(trim(dt_pret), '^[0-9]{2}/[0-9]{2}/[0-9]{4}$')     then try_to_date(trim(dt_pret), 'DD/MM/YYYY')
            when regexp_like(trim(dt_pret), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')     then try_to_date(trim(dt_pret), 'YYYY-MM-DD')
            when regexp_like(trim(dt_pret), '^[0-9]{2}-[0-9]{2}-[0-9]{4}$')     then try_to_date(trim(dt_pret), 'DD-MM-YYYY')
            when regexp_like(trim(dt_pret), '^[0-9]{2}[.][0-9]{2}[.][0-9]{4}$') then try_to_date(trim(dt_pret), 'DD.MM.YYYY')
            when regexp_like(trim(dt_pret), '^[0-9]{2}/[0-9]{2}/[0-9]{2}$')     then try_to_date(trim(dt_pret), 'DD/MM/YY')
        end as dt_pret,
    trim(dt_pret) as dt_pret_brut,
    try_to_number(replace(regexp_replace(mt_pret, '[^0-9,.-]', ''), ',', '.'), 18, 2) as mt_pret,
    trim(mt_pret) as mt_pret_brut,
    try_to_number(trim(nb_duree_remboursement)) as nb_duree_remboursement,
    try_to_number(replace(regexp_replace(tx_interet_pret, '[^0-9,.-]', ''), ',', '.'), 9, 4) as tx_interet_pret,
    trim(tx_interet_pret) as tx_interet_pret_brut,
    nullif(upper(trim(cd_type_pret)), '') as cd_type_pret,
    try_to_number(trim(id_emprunteur)) as id_emprunteur,
    nullif(upper(trim(cd_statut_pret)), '') as cd_statut_pret,
    nullif(upper(trim(cd_periodicite_remboursement)), '') as cd_periodicite_remboursement
from {{ source('bronze', 'TB_PRET') }}
)
select *,
    row_number() over (
        partition by id_pret
        order by dt_pret
    ) as rn
from cleaned_pret
