with cleaned_statut_pret as (
    select
        nullif(upper(trim(cd_statut_pret)), '') as cd_statut_pret,
        nullif(regexp_replace(trim(lb_statut_pret), '[[:space:]]+', ' '), '') as lb_statut_pret
    from {{ source('bronze', 'statut_pret') }}
)

select
    *,
    row_number() over (
        partition by cd_statut_pret
        order by lb_statut_pret
    ) as rn
from cleaned_statut_pret
