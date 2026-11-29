select
    code_commune_postal,
    nom_commune_postal,
    code_postal,
    nom_commune_complet,
    code_departement,
    nom_departement,
    code_region,
    nom_region
from {{ ref('_stg_file_zone_geographique_deduplicated') }}
where rn = 1
  and code_commune_postal is not null
  and nom_commune_postal is not null
  and code_postal is not null
  and nom_commune_complet is not null
  and code_departement is not null
  and nom_departement is not null
  and code_region is not null
  and nom_region is not null