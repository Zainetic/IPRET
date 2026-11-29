with generate_date as (
    select
        dateadd(day, seq4(), '2015-01-01'::date) as dt_calendar
    from table(generator(rowcount => 4383))
)

select
    to_number(to_char(dt_calendar, 'YYYYMMDD')) as id_dim_calendar,
    dt_calendar,
    day(dt_calendar) as nb_jour,
    decode(dayofweek(dt_calendar),
        0, 'Dimanche',
        1, 'Lundi',
        2, 'Mardi',
        3, 'Mercredi',
        4, 'Jeudi',
        5, 'Vendredi',
        6, 'Samedi'
    ) as lb_jour,
    month(dt_calendar) as nb_mois,
    decode(month(dt_calendar),
        1, 'Janvier',
        2, 'Février',
        3, 'Mars',
        4, 'Avril',
        5, 'Mai',
        6, 'Juin',
        7, 'Juillet',
        8, 'Août',
        9, 'Septembre',
        10, 'Octobre',
        11, 'Novembre',
        12, 'Décembre'
    ) as lb_mois,
    decode(month(dt_calendar),
        1, 'Janv',
        2, 'Fév',
        3, 'Mars',
        4, 'Avril',
        5, 'Mai',
        6, 'Juin',
        7, 'Juil',
        8, 'Août',
        9, 'Sept',
        10, 'Oct',
        11, 'Nov',
        12, 'Déc'
    ) as lb_mois_court,
    quarter(dt_calendar) as nb_trimestre,
    'T' || quarter(dt_calendar) as lb_trimestre,
    case when quarter(dt_calendar) in (1, 2) then 1 else 2 end as nb_semestre,
    'S' || case when quarter(dt_calendar) in (1, 2) then 1 else 2 end as lb_semestre,
    year(dt_calendar) as nb_annee
from generate_date