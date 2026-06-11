"""
Seed the DuckDB database with upstream conformed tables so that
dbt run can resolve sources from the finance_foundation project.
Uses CSV seeds to simulate the upstream project's output.
"""
import duckdb
import os

DB_PATH = "finance.duckdb"
SEEDS_DIR = "seeds"

con = duckdb.connect(DB_PATH)
con.execute("CREATE SCHEMA IF NOT EXISTS finance.FINANCE")

seed_to_view = {
    "raw_customers.csv": ("dim_customer", """
        CREATE OR REPLACE VIEW finance.FINANCE.dim_customer AS
        SELECT
            customer_id,
            first_name,
            last_name,
            first_name || ' ' || last_name as full_name,
            date_of_birth,
            date_diff('year', date_of_birth::DATE, current_date) as age,
            segment,
            onboarded_date,
            date_diff('month', onboarded_date::DATE, current_date) as tenure_months
        FROM read_csv_auto('seeds/raw_customers.csv')
    """),
    "raw_accounts.csv": ("dim_account", """
        CREATE OR REPLACE VIEW finance.FINANCE.dim_account AS
        SELECT
            account_id,
            customer_id,
            account_type,
            status,
            branch_code,
            open_date
        FROM read_csv_auto('seeds/raw_accounts.csv')
    """),
    "raw_transactions.csv": ("fct_transaction", """
        CREATE OR REPLACE VIEW finance.FINANCE.fct_transaction AS
        SELECT
            transaction_id,
            account_id,
            transaction_date::DATE as transaction_date,
            amount,
            CASE WHEN amount > 0 THEN 'CREDIT' WHEN amount < 0 THEN 'DEBIT' ELSE 'ZERO' END as debit_credit_flag,
            ABS(amount) as absolute_amount,
            channel,
            transaction_type
        FROM read_csv_auto('seeds/raw_transactions.csv')
    """),
    "raw_balances.csv": ("fct_daily_balance", """
        CREATE OR REPLACE VIEW finance.FINANCE.fct_daily_balance AS
        SELECT
            account_id,
            balance_date::DATE as balance_date,
            closing_balance,
            closing_balance - available_balance as hold_amount
        FROM read_csv_auto('seeds/raw_balances.csv')
    """),
}

for csv_file, (view_name, sql) in seed_to_view.items():
    csv_path = os.path.join(SEEDS_DIR, csv_file)
    if os.path.exists(csv_path):
        con.execute(sql)
        print(f"  Created finance.FINANCE.{view_name}")

con.close()
print("Upstream seeding complete")
