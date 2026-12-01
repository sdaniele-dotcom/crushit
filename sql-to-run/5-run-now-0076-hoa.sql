-- 0076_listing_flyers_hoa.sql
--
-- Monthly HOA dues on the LISTING, not only on its pricing rows.
--
-- WHY. The flyer's payment is PITI PLUS HOA (pricing spec §3a) and the printed
-- disclosure says so, so a condo priced with HOA 0 advertises a payment its own
-- footnote contradicts — and the condo is exactly where the dues are largest
-- relative to the payment. make_listings.py's docstring has said this all along.
--
-- Until now the only place dues existed was listing_pricing.hoa_monthly, which
-- the Loan Sifter runner fills in from a sixth field typed on the command line.
-- That was workable while a person typed every listing by hand. It stopped
-- being workable when /api/pricing/queue started feeding the runner from this
-- table: the queue had no dues to give, so make_listings defaulted them to 0
-- and every automated condo came out quietly wrong. The endpoint names those
-- listings and daily.py pauses on them, which makes the gap visible but does
-- not close it.
--
-- This closes it. Dues are a fact about the property, they arrive in the same
-- CRMLS export as the price, and they belong beside it.
--
-- NULL, NOT 0. "Nobody has told us" and "there are no dues" are different
-- facts, and only one of them is safe to print. A NULL reaches the runner as
-- an absent sixth field, which make_listings treats as 0 exactly as it does
-- today — no behaviour changes for a listing nobody has filled in. An explicit
-- 0 means someone looked and there are none.
--
-- Safe to run more than once.

alter table public.listing_flyers
  add column if not exists hoa_monthly numeric;

comment on column public.listing_flyers.hoa_monthly is
  'Monthly HOA dues for the property, in dollars. NULL = unknown (not zero). '
  'Feeds /api/pricing/queue so the runner prices condos with their real dues; '
  'the flyer prints PITI + HOA and its disclosure says so.';
