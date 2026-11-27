-- Règle métier : un remboursement = capital remboursé + intérêts payés (tolérance d'1 centime pour les arrondis).
-- Un test singulier renvoie les lignes en erreur : 0 ligne = test réussi.
select id_remboursement, mt_rembourse, mt_capital_paye, mt_interet_paye,
       mt_capital_paye + mt_interet_paye - mt_rembourse as ecart
from {{ ref('fact_remboursement') }}
where abs(mt_capital_paye + mt_interet_paye - mt_rembourse) > 0.01
