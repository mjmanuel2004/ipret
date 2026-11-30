{{ config(alias='dim_periodicite_remboursement') }}
-- dimension de l'étoile, reprise telle quelle du flocon silver
select id_dim_periodicite_remboursement, cd_periodicite_remboursement, lb_periodicite_remboursement
from {{ ref('dim_periodicite_remboursement') }}
