-- Did 0077 actually apply? Read-only.
--
-- The pricing endpoint clamps anything outside 1-4 down to 1, so a queue
-- listing showing "1" proves only that the clamp works — not that the stored
-- value was repaired. The flyer reads the STORED value, so this is the one
-- that matters for what prints.
--
-- WHAT YOU WANT: zero rows from the first query.

-- 1. Rows 0077 should have cleared and did not.
select id,
       street_address,
       property_type,
       units,
       case
         when property_type ~* '(condo|townhome|town home|townhouse|single family|single-family|sfr|pud|manufactured|mobile)'
           then 'single dwelling — should be null'
         when units > 4 then 'above 4 — should be null'
         when units < 2 then 'below 2 — should be null'
         else 'looks like genuine 2-4 unit'
       end as verdict
  from public.listing_flyers
 where units is not null
 order by units desc, street_address;

-- 2. Everything still carrying a unit count, summarised.
select coalesce(property_type, '(none)') as property_type,
       units,
       count(*) as listings
  from public.listing_flyers
 where units is not null
 group by 1, 2
 order by 1, 2;
