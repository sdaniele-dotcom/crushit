-- 0077_fix_condo_unit_counts.sql
--
-- Repair unit counts that are really association sizes.
--
-- WHAT HAPPENED. A CRMLS condo export carries a units column counting the
-- units in the ASSOCIATION, and the CSV parser matched it on names like
-- "total units" and "number of units". Five listings in one batch came back
-- as 9, 203, 260, 2 and 1 units. 700 E Ocean Blvd is a high-rise with 203
-- apartments in it; one of them was for sale.
--
-- Two consequences, one visible and one blocking:
--
--   The flyer prints "N units" in place of beds and baths whenever units > 1
--   (ReportDocument line ~490), so that listing's flyer said "203 units".
--
--   Units drives the loan limit and the insurance estimate, which are defined
--   for 1-4 unit residential only. make_listings.py refuses anything outside
--   that range, so the pricing runner stopped rather than quoting something
--   wrong — the one part of this that behaved.
--
-- The parser is fixed (lib/listings/bulkParse.ts, unitCount) and the queue
-- endpoint clamps as well. This repairs the rows already stored.
--
-- NULL, NOT 1. Null means "no unit count applies", which is what a condo is,
-- and it is what the flyer reads to show beds and baths again. Writing 1
-- would assert a fact nobody established.
--
-- Safe to run more than once.

-- Any single dwelling: a condo is one home whatever the building holds.
update public.listing_flyers
   set units = null
 where units is not null
   and property_type ~* '(condo|townhome|town home|townhouse|single family|single-family|sfr|pud|manufactured|mobile)';

-- Anything above 4, whatever its type: nothing in this pipeline prices a
-- 5-unit building, so a number there is noise rather than data.
update public.listing_flyers
   set units = null
 where units is not null
   and units > 4;

-- 1 and 0 are the default and a non-answer; neither is worth storing.
update public.listing_flyers
   set units = null
 where units is not null
   and units < 2;

-- What is left, for a look.
select coalesce(property_type, '(none)') as property_type,
       units,
       count(*) as listings
  from public.listing_flyers
 where units is not null
 group by 1, 2
 order by 1, 2;
