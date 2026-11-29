with cleaned_remboursement as (
    select
        try_to_number(trim(id_remboursement))::integer as id_remboursement,
        case
            when trim(dt_remboursement) rlike '^[0-9]{2}/[0-9]{2}/[0-9]{4}$'
                then try_to_date(trim(dt_remboursement), 'DD/MM/YYYY')
            when trim(dt_remboursement) rlike '^[0-9]{4}-[0-9]{2}-[0-9]{2}$'
                then try_to_date(trim(dt_remboursement), 'YYYY-MM-DD')
            when trim(dt_remboursement) rlike '^[0-9]{2}-[0-9]{2}-[0-9]{4}$'
                then try_to_date(trim(dt_remboursement), 'DD-MM-YYYY')
            when trim(dt_remboursement) rlike '^[0-9]{2}[.][0-9]{2}[.][0-9]{4}$'
                then try_to_date(trim(dt_remboursement), 'DD.MM.YYYY')
            when trim(dt_remboursement) rlike '^[0-9]{2}/[0-9]{2}/[0-9]{2}$'
                then try_to_date(left(trim(dt_remboursement), 6) || '20' || right(trim(dt_remboursement), 2), 'DD/MM/YYYY')
        end as dt_remboursement,
        try_to_decimal(
            replace(regexp_replace(trim(mt_rembourse), '[[:space:]€]', ''), ',', '.'),
            16, 2
        ) as mt_rembourse,
        try_to_decimal(
            replace(regexp_replace(trim(mt_capital_paye), '[[:space:]€]', ''), ',', '.'),
            16, 2
        ) as mt_capital_paye,
        try_to_decimal(
            replace(regexp_replace(trim(mt_interet_paye), '[[:space:]€]', ''), ',', '.'),
            16, 2
        ) as mt_interet_paye,
        nullif(upper(trim(cd_mode_remboursement)), '') as cd_mode_remboursement,
        try_to_number(trim(id_pret))::integer as id_pret
    from {{ source('bronze', 'remboursement') }}
)

select
    *,
    row_number() over (
        partition by id_remboursement
        order by dt_remboursement
    ) as rn
from cleaned_remboursement