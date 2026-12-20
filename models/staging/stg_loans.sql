{# Grain: one row per loan per daily snapshot. #}
select
    md5(trim(loan_id) || '|' || snapshot_date::string)     as loan_snapshot_key,
    trim(loan_id)                                          as loan_id,
    trim(customer_id)                                      as customer_id,
    upper(trim(loan_type))                                 as loan_type,
    try_to_number(principal, 18, 2)                        as principal,
    try_to_number(interest_rate, 5, 2)                     as interest_rate,
    try_to_number(tenure_months)                           as tenure_months,
    try_to_number(emi_amount, 18, 2)                       as emi_amount,
    try_to_number(outstanding_principal, 18, 2)            as outstanding_principal,
    try_to_number(days_past_due)                           as days_past_due,
    try_to_date(disbursed_date)                            as disbursed_date,
    upper(trim(status))                                    as status,
    try_to_date(snapshot_date)                             as snapshot_date,
    _file_name,
    _loaded_at
from {{ source('silver', 'loans') }}
qualify row_number() over (
    partition by loan_id, snapshot_date
    order by _loaded_at desc
) = 1
