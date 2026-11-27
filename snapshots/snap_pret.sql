{% snapshot snap_pret %}
{{
    config(
        target_schema='silver',
        unique_key='id_pret',
        strategy='check',
        check_cols=['mt_pret', 'nb_duree_remboursement', 'tx_interet_pret', 'cd_type_pret',
                    'cd_statut_pret', 'cd_periodicite_remboursement', 'id_emprunteur']
    )
}}
-- SCD2 : cas typique = le statut du prêt évolue (en cours -> soldé -> contentieux...)
select id_pret, dt_pret, mt_pret, nb_duree_remboursement, tx_interet_pret, cd_type_pret,
       id_emprunteur, cd_statut_pret, cd_periodicite_remboursement
from {{ ref('stg_pret') }}
{% endsnapshot %}
