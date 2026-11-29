with cleaned_mode_remboursement as (
    select
        nullif(upper(trim(cd_mode_remboursement)), '') as cd_mode_remboursement,
        nullif(regexp_replace(trim(lb_mode_remboursement), '[[:space:]]+', ' '), '') as lb_mode_remboursement
    from {{ source('bronze', 'mode_remboursement') }}
)

select
    *,
    row_number() over (
        partition by cd_mode_remboursement
        order by lb_mode_remboursement
    ) as rn
from cleaned_mode_remboursement
