select
    t.transaction_date as position_date,
    sum(case when t.debit_credit_flag = 'CREDIT' then t.absolute_amount else 0 end) as total_inflows,
    sum(case when t.debit_credit_flag = 'DEBIT' then t.absolute_amount else 0 end) as total_outflows,
    sum(case when t.debit_credit_flag = 'CREDIT' then t.absolute_amount else 0 end)
    - sum(case when t.debit_credit_flag = 'DEBIT' then t.absolute_amount else 0 end) as net_position,
    case
        when sum(case when t.debit_credit_flag = 'DEBIT' then t.absolute_amount else 0 end) = 0 then null
        else round(
            sum(case when t.debit_credit_flag = 'CREDIT' then t.absolute_amount else 0 end)
            / sum(case when t.debit_credit_flag = 'DEBIT' then t.absolute_amount else 0 end), 4)
    end as liquidity_ratio
from {{ source('conformed_finance', 'fct_transaction') }} t
group by 1
