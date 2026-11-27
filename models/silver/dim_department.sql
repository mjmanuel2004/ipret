with department as (
    select distinct code_department, department_name, code_region
    from {{ ref('stg_file_zone_geographique') }}
),
department_dedup as (
    select *, row_number() over (partition by code_department order by department_name) as rn
    from department
)
select row_number() over (order by d.code_department) as id_dim_department,
       d.code_department as cd_department,
       d.department_name,
       r.id_dim_region
from department_dedup d
inner join {{ ref('dim_region') }} r
    on d.code_region = r.cd_region
where d.rn = 1
