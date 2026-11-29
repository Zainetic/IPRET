{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
    {{ dbt_utils.generate_surrogate_key(['cd_type_pret', 'lb_type_pret', 'rn']) }} as rejection_id,
    cd_type_pret,
    lb_type_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when cd_type_pret is null then 'missing_type_pret_code'
        when lb_type_pret is null then 'missing_type_pret_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from {{ ref('_stg_type_pret_deduplicated') }}
where cd_type_pret is null
   or lb_type_pret is null
   or rn > 1
