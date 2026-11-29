with remb_detail as (
    select
        r.id_remboursement,
        r.dt_remboursement,
        r.id_pret,
        p.id_emprunteur,
        r.cd_mode_remboursement,
        r.mt_rembourse
    from {{ ref('stg_remboursement') }} r
    left join {{ ref('stg_pret') }} p
        on r.id_pret = p.id_pret
),

joined as (
    select
        rd.id_remboursement,
        rd.dt_remboursement,
        rd.id_pret,
        rd.id_emprunteur,
        rd.mt_rembourse,
        cal.id_dim_calendar,
        e.id_dim_emprunteur,
        dp.id_dim_pret,
        mr.id_dim_mode_remboursement
    from remb_detail rd
    left join {{ ref('dim_emprunteur') }} e
        on rd.id_emprunteur = e.id_emprunteur
    left join {{ ref('dim_pret') }} dp
        on rd.id_pret = dp.id_pret
    left join {{ ref('dim_mode_remboursement') }} mr
        on rd.cd_mode_remboursement = mr.cd_mode_remboursement
    left join {{ ref('dim_calendar') }} cal
        on rd.dt_remboursement = cal.dt_calendar
    qualify row_number() over (
        partition by rd.id_remboursement
        order by e.valid_from desc, dp.valid_from desc
    ) = 1
)

select
    id_remboursement,
    dt_remboursement,
    id_pret,
    id_emprunteur,
    mt_rembourse,
    convert_timezone('Europe/Paris', current_timestamp()) as rejected_at,
    case
        when id_dim_calendar is null then 'missing_calendar_key'
        when id_dim_emprunteur is null then 'missing_emprunteur_key'
        when id_dim_pret is null then 'missing_pret_key'
        when id_dim_mode_remboursement is null then 'missing_mode_remboursement_key'
    end as rejected_reason
from joined
where id_dim_calendar is null
   or id_dim_emprunteur is null
   or id_dim_pret is null
   or id_dim_mode_remboursement is null