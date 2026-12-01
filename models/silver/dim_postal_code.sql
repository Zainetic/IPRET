with deduplicated_postal_code as (
    select
        code_postal,
        nom_commune_complet,
        code_departement,
        row_number() over (
            partition by code_postal
            order by code_commune_postal
        ) as rn
    from {{ ref('stg_file_zone_geographique') }}
)

select
    row_number() over (order by zg.code_postal) as id_dim_postal_code,
    zg.code_postal as cd_postal,
    zg.nom_commune_complet as postal_commune_name,
    d.id_dim_department
from deduplicated_postal_code zg
inner join {{ ref('dim_department') }} d
    on zg.code_departement = d.cd_department
where zg.rn = 1
UNION ALL
SELECT
    -1              AS id_dim_postal_code,
    '00000'         AS cd_postal,
    'Non renseigné' AS postal_commune,
    -1              AS id_dim_department