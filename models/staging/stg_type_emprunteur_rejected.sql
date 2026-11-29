{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
    {{ dbt_utils.generate_surrogate_key(['cd_type_emprunteur', 'lb_type_emprunteur', 'rn']) }} as rejection_id,
    cd_type_emprunteur,
    lb_type_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when cd_type_emprunteur is null then 'missing_type_emprunteur_code'
        when lb_type_emprunteur is null then 'missing_type_emprunteur_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from {{ ref('_stg_type_emprunteur_deduplicated') }}
where cd_type_emprunteur is null
   or lb_type_emprunteur is null
   or rn > 1
