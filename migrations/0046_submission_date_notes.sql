-- A short note on the date or credit of an identity, shown when the reader
-- points at the date in the tables. Used where sources disagree or where the
-- date is a report or publication date rather than the date of discovery.
--
-- Additive: one nullable column, notes on the rows listed below, and two date
-- corrections agreed on 2026-12-12:
--   * Chase's (8,1,8) and (8,3,5): reported to Meyrignac on 14 August 2000
--     (the (8,1,8) row had the unknown-date sentinel, the (8,3,5) row 1 January).
--   * Frye's second (5,1,4): 27 August 2004 (Meyrignac's database), was 1 January.
-- Every statement matches rows by category and terms, so it does nothing on a
-- database without them. The site version is bumped by hand because the cache
-- trigger on submissions does not watch the new column.

ALTER TABLE submissions ADD COLUMN date_note TEXT CHECK (date_note IS NULL OR length(date_note) <= 300);

UPDATE submissions SET date_note = 'Published 1988 (Math. Comp. 51). Found in 1986–87 according to secondary sources.'
WHERE category_id = '4-1-3' AND left_terms = '[20615673]';

UPDATE submissions SET date_note = '1998 in some sources; no primary source located.'
WHERE category_id = '4-1-3' AND left_terms = '[638523249]';

UPDATE submissions SET date_note = 'Date of the preprint; the paper was published in 2001 (Math. Comp. 70).'
WHERE category_id = '4-1-3' AND left_terms IN ('[8707481]', '[12197457]', '[16003017]', '[16430513]');

UPDATE submissions SET date_note = 'Unpublished. Dated 1997 in Meyrignac''s records.'
WHERE (category_id = '5-2-3' AND left_terms = '[14132,220]')
   OR (category_id = '5-5-n' AND left_terms = '[14132,-14068,-6237,-5027,220]');

UPDATE submissions
SET discovered_at = '2004-08-27T00:00:00Z',
    date_note = 'Date in Meyrignac''s database; announced on 5 September 2004.'
WHERE discovered_at = '2004-01-01T00:00:00Z'
  AND ((category_id = '5-1-4' AND left_terms = '[85359]')
    OR (category_id = '5-5-n' AND left_terms = '[85359,-85282,-28969,-3183,-55]'));

UPDATE submissions
SET discovered_at = '2000-08-14T00:00:00Z',
    date_note = 'Date it was reported to Meyrignac, who remarks that it may have been found years earlier.'
WHERE discovered_at IN ('0001-01-01T00:00:00Z', '2000-01-01T00:00:00Z')
  AND ((category_id = '8-1-8' AND left_terms = '[1409]')
    OR (category_id = '8-3-5' AND left_terms = '[966,539,81]'));

UPDATE submissions SET date_note = 'Found independently by Edward Brisse and Giovanni Resta in 1999 (Gerbicz, Meyrignac and Beckert; MathWorld). Greg Childers is the name in the paper''s BOINC appendix.'
WHERE category_id = '6-2-5' AND left_terms = '[1117,770]';

UPDATE submissions SET date_note = 'MathWorld attributes this solution to Lander, Parkin and Selfridge (1967) and also cites Rao (1934). 2010 is the date of the page by Piezas that lists it as a k = 2, 6 multigrade.'
WHERE category_id = '6-3-4' AND left_terms = '[73,58,41]';

UPDATE site_version SET version = version + 1 WHERE id = 1;
