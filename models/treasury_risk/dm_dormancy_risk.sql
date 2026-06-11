with last_activity as (
    select
        account_id,
        max(transaction_date) as last_transaction_date
    from {{ source('conformed_finance', 'fct_transaction') }}
    group by 1
)

select
    a.account_id,
    a.customer_id,
    a.account_type,
    a.status,
    la.last_transaction_date,
    date_diff('day', la.last_transaction_date, current_date) as days_since_last_transaction,
    case
        when date_diff('day', la.last_transaction_date, current_date) > 365 then 'CRITICAL'
        when date_diff('day', la.last_transaction_date, current_date) > 180 then 'HIGH'
        when date_diff('day', la.last_transaction_date, current_date) > 90 then 'MEDIUM'
        else 'LOW'
    end as dormancy_risk_category
from {{ source('conformed_finance', 'dim_account') }} a
left join last_activity la
    on a.account_id = la.account_id
where a.status = 'ACTIVE'
