select
    row_number() over (order by sp.dbt_scd_id) as id_dim_pret,
    sp.dbt_valid_from as valid_from,
    sp.dbt_valid_to as valid_to,
    case when sp.dbt_valid_to is null then 1 else 0 end as is_current_version,
    sp.id_pret,
    sp.dt_pret,
    sp.mt_pret,
    sp.nb_duree_remboursement,
    sp.tx_interet_pret,
    tp.id_dim_type_pret,
    stp.id_dim_statut_pret,
    pr.id_dim_periodicite_remboursement
from {{ ref('snap_pret') }} sp
left outer join {{ ref('dim_type_pret') }} tp
    on sp.cd_type_pret = tp.cd_type_pret
left outer join {{ ref('dim_statut_pret') }} stp
    on sp.cd_statut_pret = stp.cd_statut_pret
left outer join {{ ref('dim_periodicite_remboursement') }} pr
    on sp.cd_periodicite_remboursement = pr.cd_periodicite_remboursement
where tp.cd_type_pret is not null
  and stp.cd_statut_pret is not null
  and pr.cd_periodicite_remboursement is not null