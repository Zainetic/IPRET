{{
    config(
        materialized='incremental',
        unique_key='rejection_id'
    )
}}

select
    {{ dbt_utils.generate_surrogate_key([
        'code_commune_postal',
        'code_postal',
        'nom_commune_complet',
        'code_departement',
        'code_region',
        'rn'
    ]) }} as rejection_id,
    code_commune_postal,
    nom_commune_postal,
    code_postal,
    nom_commune_complet,
    code_departement,
    nom_departement,
    code_region,
    nom_region,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when code_commune_postal is null then 'missing_commune_code'
        when code_postal is null then 'missing_postal_code'
        when nom_commune_complet is null or nom_commune_postal is null then 'missing_commune_name'
        when code_departement is null or nom_departement is null then 'missing_department'
        when code_region is null or nom_region is null then 'missing_region'
        when rn > 1 then 'duplicate_key'
    end as rejected_reason
from {{ ref('_stg_file_zone_geographique_deduplicated') }}
where code_commune_postal is null
   or nom_commune_postal is null
   or code_postal is null
   or nom_commune_complet is null
   or code_departement is null
   or nom_departement is null
   or code_region is null
   or nom_region is null
   or rn > 1