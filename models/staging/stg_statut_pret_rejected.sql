{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
    {{ dbt_utils.generate_surrogate_key(['cd_statut_pret', 'lb_statut_pret', 'rn']) }} as rejection_id,
    cd_statut_pret,
    lb_statut_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when cd_statut_pret is null then 'missing_statut_pret_code'
        when lb_statut_pret is null then 'missing_statut_pret_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from {{ ref('_stg_statut_pret_deduplicated') }}
where cd_statut_pret is null
   or lb_statut_pret is null
   or rn > 1
