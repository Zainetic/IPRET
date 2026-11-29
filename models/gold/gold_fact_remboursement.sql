{{ config(alias='fact_remboursement') }}

select
    id_remboursement,
    id_pret,
    id_dim_calendar,
    id_dim_emprunteur,
    id_dim_pret,
    id_dim_mode_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    remboursement_count
from {{ ref('fact_remboursement') }}