{# Grain: one row per account per daily snapshot. #}
select
    md5(trim(account_id) || '|' || snapshot_date::string)  as account_snapshot_key,
    trim(account_id)                                       as account_id,
    trim(customer_id)                                      as customer_id,
    upper(trim(account_type))                              as account_type,
    trim(branch_id)                                        as branch_id,
    try_to_date(open_date)                                 as open_date,
    upper(trim(status))                                    as status,
    try_to_number(balance, 18, 2)                          as balance,
    upper(trim(currency))                                  as currency,
    try_to_date(snapshot_date)                             as snapshot_date,
    _file_name,
    _loaded_at
from {{ source('silver', 'accounts') }}
qualify row_number() over ( partition by account_id, snapshot_date order by _loaded_at desc) = 1
