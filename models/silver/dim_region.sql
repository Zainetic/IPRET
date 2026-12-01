with distinct_region as (
    select distinct
        code_region,
        nom_region
    from {{ ref('stg_file_zone_geographique') }}
),

deduplicated_region as (
    select
        code_region,
        nom_region,
        row_number() over (
            partition by code_region
            order by nom_region
        ) as rn
    from distinct_region
)

select
    row_number() over (order by code_region) as id_dim_region,
    code_region as cd_region,
    nom_region as region_name,
    1 as id_dim_country
from deduplicated_region
where rn = 1
UNION ALL
SELECT
    -1              AS id_dim_region,
    '-1'            AS cd_region,
    'Non renseigné' AS region_name,
    -1              AS id_dim_country