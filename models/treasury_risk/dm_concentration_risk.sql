with total_book as (
    select sum(closing_balance) as total_balance
    from {{ source('conformed_finance', 'fct_daily_balance') }}
    where balance_date = (select max(balance_date) from {{ source('conformed_finance', 'fct_daily_balance') }})
),

latest_balances as (
    select
        b.account_id,
        a.customer_id,
        a.account_type,
        b.closing_balance
    from {{ source('conformed_finance', 'fct_daily_balance') }} b
    join {{ source('conformed_finance', 'dim_account') }} a
        on b.account_id = a.account_id
    where b.balance_date = (select max(balance_date) from {{ source('conformed_finance', 'fct_daily_balance') }})
)

select
    lb.account_id,
    lb.customer_id,
    lb.account_type,
    lb.closing_balance,
    tb.total_balance,
    round(lb.closing_balance / nullif(tb.total_balance, 0) * 100, 4) as pct_of_total_book,
    case
        when lb.closing_balance / nullif(tb.total_balance, 0) > 0.05 then 'HIGH'
        when lb.closing_balance / nullif(tb.total_balance, 0) > 0.02 then 'MEDIUM'
        else 'LOW'
    end as risk_flag
from latest_balances lb
cross join total_book tb
