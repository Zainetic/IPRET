with cleaned_type_pret as (
    select
        nullif(upper(trim(cd_type_pret)), '') as cd_type_pret,
        nullif(regexp_replace(trim(lb_type_pret), '[[:space:]]+', ' '), '') as lb_type_pret
    from {{ source('bronze', 'type_pret') }}
)

select
    *,
    row_number() over (
        partition by cd_type_pret
        order by lb_type_pret
    ) as rn
from cleaned_type_pret
