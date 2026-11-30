select coin_id, price_date, count(*) as n
from {{ ref('fct_daily_metrics') }}
group by 1, 2
having count(*) > 1
