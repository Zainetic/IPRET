with remb_detail as (
    select
        r.id_remboursement,
        r.dt_remboursement,
        r.id_pret,
        p.id_emprunteur,
        r.cd_mode_remboursement,
        r.mt_rembourse,
        r.mt_capital_paye,
        r.mt_interet_paye
    from {{ ref('stg_remboursement') }} r
    left join {{ ref('stg_pret') }} p
        on r.id_pret = p.id_pret
),

joined as (
    select
        rd.id_remboursement,
        rd.id_pret,
        cal.id_dim_calendar,
        e.id_dim_emprunteur,
        dp.id_dim_pret,
        mr.id_dim_mode_remboursement,
        rd.mt_rembourse,
        rd.mt_capital_paye,
        rd.mt_interet_paye,
        1 as remboursement_count
    from remb_detail rd
    left join {{ ref('dim_emprunteur') }} e
        on rd.id_emprunteur = e.id_emprunteur
        -- and rd.dt_remboursement >= e.valid_from
        -- and (rd.dt_remboursement < e.valid_to or e.valid_to is null)
    left join {{ ref('dim_pret') }} dp
        on rd.id_pret = dp.id_pret
        -- and rd.dt_remboursement >= dp.valid_from
        -- and (rd.dt_remboursement < dp.valid_to or dp.valid_to is null)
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
    id_pret,
    id_dim_calendar,
    id_dim_emprunteur,
    id_dim_pret,
    id_dim_mode_remboursement,
    mt_rembourse,
    mt_capital_paye,
    mt_interet_paye,
    remboursement_count
from joined
where id_dim_calendar is not null
  and id_dim_emprunteur is not null
  and id_dim_pret is not null
  and id_dim_mode_remboursement is not null