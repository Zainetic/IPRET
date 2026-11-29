{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
    {{ dbt_utils.generate_surrogate_key([
        'id_remboursement',
        'dt_remboursement',
        'mt_rembourse',
        'id_pret',
        'rn'
    ]) }} as rejection_id,
    id_remboursement,
    dt_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    cd_mode_remboursement,
    id_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_remboursement is null then 'missing_remboursement_id'
        when dt_remboursement is null then 'invalid_or_missing_date'
        when mt_rembourse is null or mt_rembourse <= 0 then 'invalid_or_missing_amount'
        when mt_capital_paye is null then 'missing_capital_amount'
        when mt_interet_paye is null then 'missing_interest_amount'
        when cd_mode_remboursement is null then 'missing_mode_remboursement'
        when id_pret is null then 'missing_pret_id'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from {{ ref('_stg_remboursement_deduplicated') }}
where id_remboursement is null
   or dt_remboursement is null
   or mt_rembourse is null
   or mt_rembourse <= 0
   or mt_capital_paye is null
   or mt_interet_paye is null
   or cd_mode_remboursement is null
   or id_pret is null
   or rn > 1