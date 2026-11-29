{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
    {{ dbt_utils.generate_surrogate_key([
        'id_pret',
        'dt_pret',
        'mt_pret',
        'id_emprunteur',
        'cd_type_pret',
        'cd_statut_pret',
        'rn'
    ]) }} as rejection_id,
    id_pret,
    dt_pret,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    cd_type_pret,
    id_emprunteur,
    cd_statut_pret,
    cd_periodicite_remboursement,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_pret is null then 'missing_pret_id'
        when dt_pret is null then 'invalid_or_missing_date'
        when mt_pret is null or mt_pret <= 0 then 'invalid_or_missing_amount'
        when nb_duree_remboursement is null or nb_duree_remboursement <= 0 then 'invalid_or_missing_duration'
        when tx_interet_pret is null then 'missing_interest_rate'
        when cd_type_pret is null then 'missing_type_pret'
        when id_emprunteur is null then 'missing_emprunteur_id'
        when cd_statut_pret is null then 'missing_statut_pret'
        when cd_periodicite_remboursement is null then 'missing_periodicite'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from {{ ref('_stg_pret_deduplicated') }}
where id_pret is null
   or dt_pret is null
   or mt_pret is null
   or mt_pret <= 0
   or nb_duree_remboursement is null
   or nb_duree_remboursement <= 0
   or tx_interet_pret is null
   or cd_type_pret is null
   or id_emprunteur is null
   or cd_statut_pret is null
   or cd_periodicite_remboursement is null
   or rn > 1