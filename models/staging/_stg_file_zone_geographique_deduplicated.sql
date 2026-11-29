with cleaned_zone_geo as (
    select
        nullif(lpad(trim(code_commune_postal), 5, '0'), '') as code_commune_postal,
        nullif(regexp_replace(trim(nom_commune_postal), '[[:space:]]+', ' '), '') as nom_commune_postal,
        nullif(lpad(trim(code_postal), 5, '0'), '') as code_postal,
        nullif(regexp_replace(trim(nom_commune_complet), '[[:space:]]+', ' '), '') as nom_commune_complet,
        case
            when nullif(trim(code_departement), '') is null then null
            when length(trim(code_departement)) = 1 then lpad(trim(code_departement), 2, '0')
            else upper(trim(code_departement))
        end as code_departement,
        nullif(regexp_replace(trim(nom_departement), '[[:space:]]+', ' '), '') as nom_departement,
        nullif(trim(code_region), '') as code_region,
        nullif(regexp_replace(trim(nom_region), '[[:space:]]+', ' '), '') as nom_region
    from {{ ref('file_zone_geographique') }}
)

select
    *,
    row_number() over (
        partition by code_commune_postal, code_postal
        order by nom_commune_complet
    ) as rn
from cleaned_zone_geo