with region as (
    select distinct code_region, region_name
    from {{ ref('stg_file_zone_geographique') }}
),
region_dedup as (
    select *, row_number() over (partition by code_region order by region_name) as rn
    from region
)
select row_number() over (order by code_region) as id_dim_region,
       code_region as cd_region,
       region_name,
       1 as id_dim_country
from region_dedup
where rn = 1
