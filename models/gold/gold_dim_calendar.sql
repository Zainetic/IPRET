{{ config(alias='dim_calendar') }}

with all_fact_dates as (
    select id_dim_calendar from {{ ref('fact_pret') }}
    union all
    select id_dim_calendar from {{ ref('fact_remboursement') }}
),

min_max_date as (
    select
        min(id_dim_calendar) as min_dt,
        max(id_dim_calendar) as max_dt
    from all_fact_dates
)

select
    c.id_dim_calendar,
    c.dt_calendar,
    c.nb_jour,
    c.lb_jour,
    c.nb_mois,
    c.lb_mois,
    c.lb_mois_court,
    c.nb_trimestre,
    c.lb_trimestre,
    c.nb_semestre,
    c.lb_semestre,
    c.nb_annee
from {{ ref('dim_calendar') }} c
inner join min_max_date m
    on c.id_dim_calendar between m.min_dt and m.max_dt