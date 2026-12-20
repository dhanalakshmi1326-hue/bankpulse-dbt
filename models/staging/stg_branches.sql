select
    trim(branch_id)                 as branch_id,
    trim(branch_name)               as branch_name,
    trim(city)                      as city,
    trim(state)                     as state,
    upper(trim(ifsc_code))          as ifsc_code,
    try_to_date(opened_date)        as opened_date
from {{ source('silver', 'branches') }}
qualify row_number() 
over (partition by branch_id order by _loaded_at desc) = 1
