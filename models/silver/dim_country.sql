select
    1 as id_dim_country,
    'FR' as cd_country,
    'France' as lib_country
UNION ALL
SELECT
    -1              AS id_dim_country,
    'N/A'           AS cd_country,
    'Non renseigné' AS lib_country