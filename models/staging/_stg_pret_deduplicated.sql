with cleaned_pret as (
    select
        try_to_number(trim(id_pret))::integer as id_pret,
        case
            when trim(dt_pret) rlike '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
                then try_to_date(trim(dt_pret), 'DD/MM/YYYY')
            when trim(dt_pret) rlike '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
                then try_to_date(trim(dt_pret), 'YYYY-MM-DD')
            when trim(dt_pret) rlike '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
                then try_to_date(trim(dt_pret), 'DD-MM-YYYY')
            when trim(dt_pret) rlike '^[0-9]{2}[.][0-9]{2}[.][0-9]{4}$'
                then try_to_date(trim(dt_pret), 'DD.MM.YYYY')
            when trim(dt_pret) rlike '^[0-9]{2}/[0-9]{2}/[0-9]{2}$'
                then try_to_date(left(trim(dt_pret), 6) || '20' || right(trim(dt_pret), 2), 'DD/MM/YYYY')
        end as dt_pret,
        try_to_decimal(
            replace(regexp_replace(trim(mt_pret), '[[:space:]€]', ''), ',', '.'),
            16, 2
        ) as mt_pret,
        try_to_number(trim(nb_duree_remboursement))::integer as nb_duree_remboursement,
        try_to_decimal(
            replace(regexp_replace(trim(tx_interet_pret), '[[:space:]%]', ''), ',', '.'),
            6, 2
        ) as tx_interet_pret,
        nullif(upper(trim(cd_type_pret)), '') as cd_type_pret,
        try_to_number(trim(id_emprunteur))::integer as id_emprunteur,
        nullif(upper(trim(cd_statut_pret)), '') as cd_statut_pret,
        nullif(upper(trim(cd_periodicite_remboursement)), '') as cd_periodicite_remboursement
    from {{ source('bronze', 'pret') }}
)

select
    *,
    row_number() over (
        partition by id_pret
        order by dt_pret
    ) as rn
from cleaned_pret