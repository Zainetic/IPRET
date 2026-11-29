{{ config(alias='fact_pret') }}

select
    id_pret,
    id_dim_calendar,
    id_dim_emprunteur,
    id_dim_pret,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    pret_count
from {{ ref('fact_pret') }}