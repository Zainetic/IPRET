with distinct_department as (
    select distinct
        code_departement,
        nom_departement,
        code_region
    from {{ ref('stg_file_zone_geographique') }}
),

deduplicated_department as (
    select
        code_departement,
        nom_departement,
        code_region,
        row_number() over (
            partition by code_departement
            order by nom_departement
        ) as rn
    from distinct_department
)

select
    row_number() over (order by d.code_departement) as id_dim_department,
    d.code_departement as cd_department,
    d.nom_departement as name_department,
    r.id_dim_region
from deduplicated_department d
inner join {{ ref('dim_region') }} r
    on d.code_region = r.cd_region
where d.rn = 1
UNION ALL
SELECT
    -1              AS id_dim_department,
    '-1'            AS cd_department,
    'Non renseigné' AS name_department,
    -1              AS id_dim_region