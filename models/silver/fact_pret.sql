-- Deuxième fait de la constellation : grain = un prêt accordé.
-- On prend la version courante du prêt (SCD2) : une seule ligne par prêt,
-- sinon un prêt qui a changé serait compté deux fois dans les montants prêtés.
with pret as (
    select p.id_pret, p.dt_pret, p.id_emprunteur, p.id_dim_pret,
           p.mt_pret, p.tx_interet_pret, p.nb_duree_remboursement,
           cal.id_dim_calendar,
           e.id_dim_emprunteur
    from {{ ref('dim_pret') }} p
    left outer join {{ ref('dim_calendar') }} cal
        on cal.dt_calendar = p.dt_pret
    -- version courante de l'emprunteur (valid_from = date du premier snapshot,
    -- donc on ne peut pas retrouver la version valide à la date d'octroi)
    left outer join {{ ref('dim_emprunteur') }} e
        on e.id_emprunteur = p.id_emprunteur
       and e.is_current_version = 1
    where p.is_current_version = 1
)
select id_pret, id_dim_calendar, id_dim_pret, id_dim_emprunteur,
       mt_pret, tx_interet_pret, nb_duree_remboursement
from pret
where id_dim_calendar is not null
  and id_dim_emprunteur is not null
