{# Grain: one row per customer per daily snapshot (history is kept for SCD2 later).
   Exact duplicate rows inside a file are removed. #}
with source as (

    select
        *,
        to_date(regexp_substr(_file_name, '[0-9]{8}'), 'YYYYMMDD') as snapshot_date
    from {{ source('silver', 'customers') }}

),

cleaned as (

    select
        md5(trim(customer_id) || '|' || snapshot_date::string)  as customer_snapshot_key,
        trim(customer_id)                                       as customer_id,
        snapshot_date,
        initcap(trim(first_name))                               as first_name,
        initcap(trim(last_name))                                as last_name,
        coalesce(try_to_date(dob, 'YYYY-MM-DD'),
                 try_to_date(dob, 'DD/MM/YYYY'))                as date_of_birth,
        upper(trim(gender))                                     as gender,
        lower(trim(email))                                      as email,
        trim(phone)                                             as phone,
        upper(trim(pan_number))                                 as pan_number,
        initcap(trim(city))                                     as city,
        initcap(trim(state))                                    as state,
        upper(trim(segment))                                    as segment,
        upper(trim(kyc_status))                                 as kyc_status,
        trim(branch_id)                                         as branch_id,
        try_to_date(created_date)                               as created_date,
        try_to_date(updated_at)                                 as updated_date,
        _file_name,
        _loaded_at
    from source

)

select * from cleaned
qualify row_number() over (
    partition by customer_id, snapshot_date
    order by _loaded_at desc
) = 1
