with cleaned_emprunteur as (
    select
        try_to_number(trim(id_emprunteur))::integer as id_emprunteur,
        case
            when upper(trim(lb_civilite_emprunteur)) in ('', '-', 'N/A', 'NULL') then null
            else trim(lb_civilite_emprunteur)
        end as lb_civilite_emprunteur,
        nullif(regexp_replace(trim(lb_nom_emprunteur), '[[:space:]]+', ' '), '') as lb_nom_emprunteur,
        nullif(regexp_replace(trim(lb_prenom_emprunteur), '[[:space:]]+', ' '), '') as lb_prenom_emprunteur,
        try_to_date(trim(dt_naissance_emprunteur), 'DD/MM/YYYY') as dt_naissance_emprunteur,
        case
            when upper(trim(lb_email_emprunteur)) in ('', '-', 'N/A', 'NULL') then null
            else lower(trim(lb_email_emprunteur))
        end as lb_email_emprunteur,
        case
            when upper(trim(cd_postal_emprunteur)) in ('', '-', 'N/A', 'NULL') then null
            else lpad(trim(cd_postal_emprunteur), 5, '0')
        end as cd_postal_emprunteur,
        nullif(upper(trim(cd_type_emprunteur)), '') as cd_type_emprunteur,
        nullif(upper(trim(cd_statut_emprunteur)), '') as cd_statut_emprunteur
    from {{ source('bronze', 'emprunteur') }}
)

select
    *,
    row_number() over (
        partition by id_emprunteur
        order by lb_nom_emprunteur, lb_prenom_emprunteur
    ) as rn
from cleaned_emprunteur