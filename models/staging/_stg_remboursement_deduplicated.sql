with cleaned_remboursement as
(
select
    try_to_number(trim(id_remboursement)) as id_remboursement,
    trim(id_remboursement) as id_remboursement_brut,
    case
            when regexp_like(trim(dt_remboursement), '^[0-9]{2}/[0-9]{2}/[0-9]{4}$')     then try_to_date(trim(dt_remboursement), 'DD/MM/YYYY')
            when regexp_like(trim(dt_remboursement), '^[0-9]{4}-[0-9]{2}-[0-9]{2}$')     then try_to_date(trim(dt_remboursement), 'YYYY-MM-DD')
            when regexp_like(trim(dt_remboursement), '^[0-9]{2}-[0-9]{2}-[0-9]{4}$')     then try_to_date(trim(dt_remboursement), 'DD-MM-YYYY')
            when regexp_like(trim(dt_remboursement), '^[0-9]{2}[.][0-9]{2}[.][0-9]{4}$') then try_to_date(trim(dt_remboursement), 'DD.MM.YYYY')
            when regexp_like(trim(dt_remboursement), '^[0-9]{2}/[0-9]{2}/[0-9]{2}$')     then try_to_date(trim(dt_remboursement), 'DD/MM/YY')
        end as dt_remboursement,
    trim(dt_remboursement) as dt_remboursement_brut,
    try_to_number(replace(regexp_replace(mt_rembourse, '[^0-9,.-]', ''), ',', '.'), 18, 2) as mt_rembourse,
    trim(mt_rembourse) as mt_rembourse_brut,
    try_to_number(replace(regexp_replace(mt_capital_paye, '[^0-9,.-]', ''), ',', '.'), 18, 2) as mt_capital_paye,
    try_to_number(replace(regexp_replace(mt_interet_paye, '[^0-9,.-]', ''), ',', '.'), 18, 2) as mt_interet_paye,
    nullif(upper(trim(cd_mode_remboursement)), '') as cd_mode_remboursement,
    try_to_number(trim(id_pret)) as id_pret
from {{ source('bronze', 'TB_REMBOURSEMENT') }}
)
select *,
    row_number() over (
        partition by id_remboursement
        order by dt_remboursement
    ) as rn
from cleaned_remboursement
