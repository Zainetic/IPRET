with cleaned_periodicite_remboursement as (
    select
        nullif(upper(trim(cd_periodicite_remboursement)), '') as cd_periodicite_remboursement,
        nullif(regexp_replace(trim(lb_periodicite_remboursement), '[[:space:]]+', ' '), '') as lb_periodicite_remboursement
    from {{ source('bronze', 'periodicite_remboursement') }}
)

select
    *,
    row_number() over (
        partition by cd_periodicite_remboursement
        order by lb_periodicite_remboursement
    ) as rn
from cleaned_periodicite_remboursement
