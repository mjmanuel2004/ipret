-- Prêts écartés du fait : date d'octroi hors calendrier ou emprunteur introuvable
with pret as (
    select p.id_pret, p.dt_pret, p.id_emprunteur,
           p.mt_pret, p.tx_interet_pret, p.nb_duree_remboursement,
           cal.id_dim_calendar,
           e.id_dim_emprunteur
    from {{ ref('dim_pret') }} p
    left outer join {{ ref('dim_calendar') }} cal
        on cal.dt_calendar = p.dt_pret
    left outer join {{ ref('dim_emprunteur') }} e
        on e.id_emprunteur = p.id_emprunteur
       and e.is_current_version = 1
    where p.is_current_version = 1
)
select id_pret, dt_pret, id_emprunteur, mt_pret, tx_interet_pret, nb_duree_remboursement,
       convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
       case
           when id_dim_calendar is null then 'missing calendar date'
           when id_dim_emprunteur is null then 'missing emprunteur'
       end as rejected_reason
from pret
where id_dim_calendar is null
   or id_dim_emprunteur is null
