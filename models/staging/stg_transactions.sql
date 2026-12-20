{# Grain: one row per transaction id. Duplicates are removed; invalid amounts
   are KEPT but flagged so the business can see them (never silently drop). #}
with typed as (

    select
        trim(txn_id)                                as txn_id,
        trim(account_id)                            as account_id,
        try_to_timestamp(txn_ts)                    as txn_ts,
        upper(trim(txn_type))                       as txn_type,
        upper(trim(channel))                        as channel,
        try_to_number(amount, 18, 2)                as amount,
        upper(trim(currency))                       as currency,
        upper(trim(merchant_category))              as merchant_category,
        upper(trim(status))                         as status,
        _file_name,
        _loaded_at
    from {{ source('silver', 'transactions') }}

)

select
    *,
    coalesce(amount > 0, false)                     as is_amount_valid
from typed
qualify row_number() over (partition by txn_id order by _loaded_at desc) = 1
