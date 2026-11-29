{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
    {{ dbt_utils.generate_surrogate_key(['cd_statut_emprunteur', 'lb_statut_emprunteur', 'rn']) }} as rejection_id,
    cd_statut_emprunteur,
    lb_statut_emprunteur,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when cd_statut_emprunteur is null then 'missing_statut_emprunteur_code'
        when lb_statut_emprunteur is null then 'missing_statut_emprunteur_label'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from {{ ref('_stg_statut_emprunteur_deduplicated') }}
where cd_statut_emprunteur is null
   or lb_statut_emprunteur is null
   or rn > 1
