-- grain : un remboursement
with join_pret as (
    select r.id_remboursement, r.dt_remboursement, r.id_pret, r.cd_mode_remboursement,
           r.mt_rembourse, r.mt_capital_paye, r.mt_interet_paye,
           cal.id_dim_calendar, p.id_dim_pret, p.id_emprunteur, m.id_dim_mode_remboursement
    from {{ ref('stg_remboursement') }} r
    left outer join {{ ref('dim_pret') }} p
        on p.id_pret = r.id_pret
        -- and r.dt_remboursement >= p.valid_from  -- désactivé : chargement postérieur aux remboursements
        and (r.dt_remboursement < p.valid_to or p.valid_to is null)
    left outer join {{ ref('dim_mode_remboursement') }} m
        on m.cd_mode_remboursement = r.cd_mode_remboursement
    left outer join {{ ref('dim_calendar') }} cal
        on cal.dt_calendar = r.dt_remboursement
    qualify row_number() over (partition by r.id_remboursement order by p.valid_from) = 1
),
join_detail as (
    -- version de l'emprunteur valide à la date du remboursement
    select j.*, e.id_dim_emprunteur
    from join_pret j
    left outer join {{ ref('dim_emprunteur') }} e
        on e.id_emprunteur = j.id_emprunteur
        and (j.dt_remboursement < e.valid_to or e.valid_to is null)
    qualify row_number() over (partition by j.id_remboursement order by e.valid_from) = 1
)
select id_remboursement, id_dim_calendar, id_dim_pret, id_dim_emprunteur, id_dim_mode_remboursement,
       mt_rembourse, mt_capital_paye, mt_interet_paye
from join_detail
where id_dim_calendar is not null
  and id_dim_pret is not null
  and id_dim_emprunteur is not null
  and id_dim_mode_remboursement is not null
