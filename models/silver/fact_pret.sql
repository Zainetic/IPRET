with joined as (
    select
        p.id_pret,
        p.dt_pret,
        cal.id_dim_calendar,
        e.id_dim_emprunteur,
        dp.id_dim_pret,
        p.mt_pret,
        p.nb_duree_remboursement,
        p.tx_interet_pret,
        1 as pret_count
    from {{ ref('stg_pret') }} p
    left join {{ ref('dim_emprunteur') }} e
        on p.id_emprunteur = e.id_emprunteur
        -- and p.dt_pret >= e.valid_from
        -- and (p.dt_pret < e.valid_to or e.valid_to is null)
    left join {{ ref('dim_pret') }} dp
        on p.id_pret = dp.id_pret
        -- and p.dt_pret >= dp.valid_from
        -- and (p.dt_pret < dp.valid_to or dp.valid_to is null)
    left join {{ ref('dim_calendar') }} cal
        on p.dt_pret = cal.dt_calendar
    qualify row_number() over (
        partition by p.id_pret
        order by e.valid_from desc, dp.valid_from desc
    ) = 1
)

select
    id_pret,
    id_dim_calendar,
    id_dim_emprunteur,
    id_dim_pret,
    mt_pret,
    nb_duree_remboursement,
    tx_interet_pret,
    pret_count
from joined
where id_dim_calendar is not null
  and id_dim_emprunteur is not null
  and id_dim_pret is not null