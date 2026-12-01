select
    row_number() over (order by se.dbt_scd_id) as id_dim_emprunteur,
    se.dbt_valid_from as valid_from,
    se.dbt_valid_to as valid_to,
    case when se.dbt_valid_to is null then 1 else 0 end as is_current_version,
    se.id_emprunteur,
    se.lb_civilite_emprunteur,
    se.lb_nom_emprunteur,
    se.lb_prenom_emprunteur,
    se.dt_naissance_emprunteur,
    se.lb_email_emprunteur,
    coalesce(pc.id_dim_postal_code, -1) as id_dim_postal_code,
    te.id_dim_type_emprunteur,
    st.id_dim_statut_emprunteur
from {{ ref('snap_emprunteur') }} se
left outer join {{ ref('dim_postal_code') }} pc
    on se.cd_postal_emprunteur = pc.cd_postal
left outer join {{ ref('dim_type_emprunteur') }} te
    on se.cd_type_emprunteur = te.cd_type_emprunteur
left outer join {{ ref('dim_statut_emprunteur') }} st
    on se.cd_statut_emprunteur = st.cd_statut_emprunteur
where te.cd_type_emprunteur is not null
  and st.cd_statut_emprunteur is not null