-- calendrier généré : 18263 jours à partir du 01/01/2000 (jusqu'à fin 2049,
-- pour couvrir les prêts anciens et les échéances futures)
with dates as (
    select dateadd(day, row_number() over (order by seq4()) - 1, '2000-01-01'::date) as dt_calendar
    from table(generator(rowcount => 18263))
)
select to_number(to_char(dt_calendar, 'YYYYMMDD')) as id_dim_calendar,
       dt_calendar,
       day(dt_calendar)            as day_of_month,
       dayofweekiso(dt_calendar)   as day_of_week,
       decode(dayofweekiso(dt_calendar), 1,'Lundi', 2,'Mardi', 3,'Mercredi', 4,'Jeudi',
              5,'Vendredi', 6,'Samedi', 7,'Dimanche') as lb_day,
       case when dayofweekiso(dt_calendar) in (6, 7) then 1 else 0 end as is_weekend,
       weekiso(dt_calendar)        as week_of_year,
       month(dt_calendar)          as month_num,
       decode(month(dt_calendar), 1,'Janvier', 2,'Février', 3,'Mars', 4,'Avril', 5,'Mai', 6,'Juin',
              7,'Juillet', 8,'Août', 9,'Septembre', 10,'Octobre', 11,'Novembre', 12,'Décembre') as lb_month,
       quarter(dt_calendar)        as quarter_num,
       case when month(dt_calendar) <= 6 then 1 else 2 end as semester_num,
       year(dt_calendar)           as year_num
from dates
