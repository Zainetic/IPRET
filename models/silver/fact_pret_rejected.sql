with joined as (
    select
        p.id_pret,
        p.dt_pret,
        p.id_emprunteur,
        p.mt_pret,
        cal.id_dim_calendar,
        e.id_dim_emprunteur,
        dp.id_dim_pret
    from {{ ref('stg_pret') }} p
    left join {{ ref('dim_emprunteur') }} e
        on p.id_emprunteur = e.id_emprunteur
    left join {{ ref('dim_pret') }} dp
        on p.id_pret = dp.id_pret
    left join {{ ref('dim_calendar') }} cal
        on p.dt_pret = cal.dt_calendar
    qualify row_number() over (
        partition by p.id_pret
        order by e.valid_from desc, dp.valid_from desc
    ) = 1
)

select
    id_pret,
    dt_pret,
    id_emprunteur,
    mt_pret,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_dim_calendar is null then 'missing_calendar_key'
        when id_dim_emprunteur is null then 'missing_emprunteur_key'
        when id_dim_pret is null then 'missing_pret_key'
    end as rejected_reason
from joined
where id_dim_calendar is null
   or id_dim_emprunteur is null
   or id_dim_pret is null