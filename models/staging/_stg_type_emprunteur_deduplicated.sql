with cleaned_type_emprunteur as (
    select
        nullif(upper(trim(cd_type_emprunteur)), '') as cd_type_emprunteur,
        nullif(regexp_replace(trim(lb_type_emprunteur), '[[:space:]]+', ' '), '') as lb_type_emprunteur
    from {{ source('bronze', 'type_emprunteur') }}
)

select
    *,
    row_number() over (
        partition by cd_type_emprunteur
        order by lb_type_emprunteur
    ) as rn
from cleaned_type_emprunteur
