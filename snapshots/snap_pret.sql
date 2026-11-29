{% snapshot snap_pret %}

{{
    config(
        target_schema='silver',
        unique_key='id_pret',
        strategy='check',
        check_cols=[
            'dt_pret',
            'mt_pret',
            'nb_duree_remboursement',
            'tx_interet_pret',
            'cd_type_pret',
            'id_emprunteur',
            'cd_statut_pret',
            'cd_periodicite_remboursement'
        ]
    )
}}

select
    id_pret,
    dt_pret,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    cd_type_pret,
    id_emprunteur,
    cd_statut_pret,
    cd_periodicite_remboursement
from {{ ref('stg_pret') }}

{% endsnapshot %}