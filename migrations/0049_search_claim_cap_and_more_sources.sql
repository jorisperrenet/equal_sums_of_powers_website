-- Follow-up to 0048, after the site owner's answers of 12 December 2026:
--   1. the cap on search claims goes from 20 to 500 rows (the form in
--      src/routes/+page.server.ts uses the same number);
--   2. the (6,1,6) claim of 730000 is removed: Resta and Meyrignac (2003) only
--      report the state of a distributed search and do not call it exhaustive;
--   3. the historical search ranges that 0048 left out because of the cap, and
--      the ranges and dates that rest on a page or thread that was read
--      (Berg's Math.SE answers, the euler413 project page, Moore's file of 2009);
--   4. the original paper becomes a tool link on every row that 0048 corrected,
--      next to the later work that was there; the archive page now shows all
--      tool and source references of a row.
-- No solution is added: Berg's 160 (7,4,4) and 16 (7,1,7) solutions, the 25 of
-- Table 1 of Resta and Meyrignac, and the tables of Ekl (1998) and of Lander,
-- Parkin and Selfridge (1967) for the categories of the site were compared
-- with the archive by identity key, and all are present.
--
-- Rows are located by category and identity key, never by id; every statement
-- does nothing where its row is absent or already changed, so the file can be
-- applied twice. One trigger is recreated and one search claim is deleted, as
-- described below; nothing else is dropped or deleted.

-- 1. The cap. The trigger is the only object dropped; it is recreated at once
--    with the higher limit.
DROP TRIGGER IF EXISTS search_claims_maximum_rows;

CREATE TRIGGER search_claims_maximum_rows
BEFORE INSERT ON search_claims
WHEN (SELECT COUNT(*) FROM search_claims) >= 500
BEGIN
  SELECT RAISE(ABORT, 'search coverage limit reached');
END;

-- 2. The single DELETE of this migration, asked for by the site owner: the
--    claim "(6,1,6), radius 730000, Resta and Meyrignac 2003". It is matched by
--    category, radius and contributor, and its link rows go first so that no
--    orphan is left where foreign keys are not enforced.
DELETE FROM search_claim_resources
WHERE search_claim_id IN (
  SELECT sc.id FROM search_claims sc
  JOIN contributors c ON c.id = sc.contributor_id
  WHERE sc.category_id = '6-1-6' AND sc.lower_radius = '0' AND sc.upper_radius = '730000'
    AND c.name = 'Resta and Meyrignac 2003');

DELETE FROM search_claims
WHERE category_id = '6-1-6' AND lower_radius = '0' AND upper_radius = '730000'
  AND contributor_id IN (SELECT id FROM contributors WHERE name = 'Resta and Meyrignac 2003');

-- 3. Contributors and references.
INSERT OR IGNORE INTO contributors (name) VALUES
  ('Morgan Ward'),
  ('Roger Frye'),
  ('Anders Høyer Berg'),
  ('Robert Gerbicz, Leonid Durman, Yuri Radaev, Alexey Zubkov'),
  ('Kermit Rose and Simcha Brudno'),
  ('L. J. Lander and T. R. Parkin'),
  ('L. J. Lander, T. R. Parkin and J. L. Selfridge'),
  ('D.J. Bernstein'),
  ('Resta and Meyrignac 2003');

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('MSE: Did they miss a counter-example to Euler''s sum of powers conjecture for 7th powers? (Piezas)', 'https://math.stackexchange.com/questions/5130571/did-they-miss-a-counter-example-to-eulers-sum-of-powers-conjecture-for-7th-po'),
  ('MSE: Exhaustive search for (7, 1, 7) with all terms below 20000 (Berg)', 'https://math.stackexchange.com/a/5150055'),
  ('MSE: Exhaustive search for (7, 4, 4) with all terms below 20000 (Berg)', 'https://math.stackexchange.com/a/5143606'),
  ('Durman: Euler Quartic Conjecture, project page of the (4, 1, 3) search (euler413)', 'http://euler413.narod.ru/'),
  ('Duncan Moore: (5, 3, 3) solutions, file 3_3_5.txt of 1 September 2009', 'https://web.archive.org/web/20160324155057/http://homepage.ntlworld.com/duncan-moore/taxicab/3_3_5.txt');

-- 4. Search claims. The site reads a claim as x_i < upper, so "z ≤ N" is
--    stored as N + 1. Only bounds stated on the largest term, or on the sum of
--    an equation with one term on the left, are taken; a bound on the left
--    terms of (6,2,n) is used as a bound on all terms, which it implies.
--    The first five repeat 0048, which skips them on a database that already
--    held 18 claims.

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'bernstein-413-radius-21000001', '4-1-3', c.id, '0', '21000001', 'exhaustive', NULL,
       'Bernstein, Math. Comp. 70 (2001), section 9: the only primitive solutions with d ≤ 2.1·10^7 are the seven with d = 422481, 2813001, 8707481, 12197457, 16003017, 16430513 and 20615673. Dated by the preprint of 28 September 1999.',
       '1999-09-28T00:00:00Z'
FROM contributors c
WHERE c.name = 'D.J. Bernstein'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '4-1-3')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'bernstein-413-radius-21000001')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '4-1-3' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '21000001' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://cr.yp.to/papers/sortedsums-19990928-retypeset20220327.pdf'
WHERE sc.id = 'bernstein-413-radius-21000001'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'resta-meyrignac-624-radius-30400', '6-2-4', c.id, '0', '30400', 'exhaustive', NULL,
       'Resta and Meyrignac, Math. Comp. 72 (2003), p. 1054: no solution of the (6,2,4) equation "exists below 30,400"; the (6,2,5) search of the same paper covered a_1, a_2 ≤ 30400.',
       '2002-06-06T00:00:00Z'
FROM contributors c
WHERE c.name = 'Resta and Meyrignac 2003'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '6-2-4')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'resta-meyrignac-624-radius-30400')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '6-2-4' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '30400' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-02-01445-X'
WHERE sc.id = 'resta-meyrignac-624-radius-30400'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-514-radius-766', '5-1-4', c.id, '0', '766', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 450 and Table VII: 144^5 = 133^5 + 110^5 + 84^5 + 27^5 is the only primitive solution with common sum up to 765^5 (Lander and Parkin, Math. Comp. 21 (1967), p. 102, state y ≤ 750).',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '5-1-4')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-514-radius-766')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '5-1-4' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '766' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-514-radius-766'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-616-radius-38315', '6-1-6', c.id, '0', '38315', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 455: no solution with largest term at most 38314 (Table VII: range 3.16·10^27 on the common sum).',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '6-1-6')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-616-radius-38315')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '6-1-6' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '38315' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-616-radius-38315'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-717-radius-111', '7-1-7', c.id, '0', '111', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table VII, p. 453: no (7,1,n) solution with n ≤ 7, range 1.95·10^14 on the common sum z^7, that is z ≤ 110.',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '7-1-7')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-717-radius-111')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '7-1-7' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '111' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-717-radius-111'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'resta-meyrignac-625-radius-30401', '6-2-5', c.id, '0', '30401', 'exhaustive', NULL,
       'Resta and Meyrignac, Math. Comp. 72 (2003), p. 1054: all solutions with a_1, a_2 ≤ 30400 computed (25 primitive ones below 20000 in Table 1).',
       '2002-06-06T00:00:00Z'
FROM contributors c
WHERE c.name = 'Resta and Meyrignac 2003'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '6-2-5')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'resta-meyrignac-625-radius-30401')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '6-2-5' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '30401' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-02-01445-X'
WHERE sc.id = 'resta-meyrignac-625-radius-30401'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lander-parkin-515-radius-251', '5-1-5', c.id, '0', '251', 'exhaustive', NULL,
       'Lander and Parkin, Math. Comp. 21 (1967), Table 2, p. 102: the primitive solutions with y ≤ 250 are y = 72, 94 and 107 (and 144 with a zero term).',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander and T. R. Parkin'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '5-1-5')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lander-parkin-515-radius-251')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '5-1-5' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '251' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0220669-3'
WHERE sc.id = 'lander-parkin-515-radius-251'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-515-radius-600', '5-1-5', c.id, '0', '600', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table III, p. 449: the twelve primitive solutions with common sum up to 599^5.',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '5-1-5')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-515-radius-600')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '5-1-5' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '600' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-515-radius-600'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lander-parkin-514-radius-751', '5-1-4', c.id, '0', '751', 'exhaustive', NULL,
       'Lander and Parkin, Math. Comp. 21 (1967), p. 102: no primitive solution other than 144^5 = 133^5 + 110^5 + 84^5 + 27^5 with y ≤ 750.',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander and T. R. Parkin'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '5-1-4')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lander-parkin-514-radius-751')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '5-1-4' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '751' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0220669-3'
WHERE sc.id = 'lander-parkin-514-radius-751'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'ward-413-radius-10001', '4-1-3', c.id, '0', '10001', 'exhaustive', NULL,
       'No solution with d ≤ 10000: Ward, as reported in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 446. Ward''s paper (Duke Math. J. 15 (1948), 827–837) was not read; the claim is dated by it.',
       '1948-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'Morgan Ward'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '4-1-3')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'ward-413-radius-10001')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '4-1-3' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '10001' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'ward-413-radius-10001'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-413-radius-220001', '4-1-3', c.id, '0', '220001', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 446: no solution with d ≤ 220000.',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '4-1-3')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-413-radius-220001')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '4-1-3' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '220001' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-413-radius-220001'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'frye-413-radius-1000000', '4-1-3', c.id, '0', '1000000', 'exhaustive', NULL,
       'Postscript of Elkies, Math. Comp. 51 (1988), p. 835: Frye''s solution d = 422481 "is unique in the range D < 10^6" (about 100 hours on Connection Machines).',
       '1988-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'Roger Frye'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '4-1-3')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'frye-413-radius-1000000')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '4-1-3' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '1000000' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1988-0930224-9'
WHERE sc.id = 'frye-413-radius-1000000'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'frye-413-radius-2000001', '4-1-3', c.id, '0', '2000001', 'exhaustive', NULL,
       'No solution other than d = 422481 with d ≤ 2·10^6: Frye, as reported in Bernstein, Math. Comp. 70 (2001), section 9. Bernstein gives no date for it; the claim is dated by his preprint.',
       '1999-09-28T00:00:00Z'
FROM contributors c
WHERE c.name = 'Roger Frye'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '4-1-3')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'frye-413-radius-2000001')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '4-1-3' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '2000001' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://cr.yp.to/papers/sortedsums-19990928-retypeset20220327.pdf'
WHERE sc.id = 'frye-413-radius-2000001'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'euler413-413-radius-2000000000', '4-1-3', c.id, '0', '2000000000', 'exhaustive', NULL,
       'Project page of the distributed search (program by Gerbicz), update of 1 April 2009: "Completed search for N<2 000 000 000", 19 solutions in all, four of them new.',
       '2009-04-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'Robert Gerbicz, Leonid Durman, Yuri Radaev, Alexey Zubkov'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '4-1-3')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'euler413-413-radius-2000000000')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '4-1-3' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '2000000000' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'http://euler413.narod.ru/'
WHERE sc.id = 'euler413-413-radius-2000000000'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-414-radius-8003', '4-1-4', c.id, '0', '8003', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table I, p. 447: the 23 primitive solutions with e ≤ 8002, by an exhaustive search. This counts all solutions; the category lists only those of the elliptic families.',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '4-1-4')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-414-radius-8003')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '4-1-4' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '8003' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-414-radius-8003'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'rose-brudno-414-radius-20470', '4-1-4', c.id, '0', '20470', 'exhaustive', NULL,
       'Rose and Brudno, Math. Comp. 27 (1973), Table 1, pp. 492–494: the first 82 primitive solutions, e = 353 to 20469, stated to be consecutive. This counts all solutions; the category lists only those of the elliptic families.',
       '1973-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'Kermit Rose and Simcha Brudno'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '4-1-4')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'rose-brudno-414-radius-20470')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '4-1-4' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '20470' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1973-0329184-2'
WHERE sc.id = 'rose-brudno-414-radius-20470'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-617-radius-1537', '6-1-7-coprime-7', c.id, '0', '1537', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 451: for (6,1,7) without the condition 7 ∤ a, 1141^6 = 1077^6 + 894^6 + 702^6 + 474^6 + 402^6 + 234^6 + 74^6 is the only solution with a ≤ 1536. 1141 is divisible by 7, so this category has none in that range.',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '6-1-7-coprime-7')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-617-radius-1537')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '6-1-7-coprime-7' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '1537' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-617-radius-1537'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'berg-744-radius-20000', '7-4-4', c.id, '0', '20000', 'exhaustive', NULL,
       'Exhaustive for primitive solutions with all terms below 20000: 160 solutions. Part of a combined search for (7,1,7), (7,2,6), (7,3,5) and (7,4,4) on RTX 5090 GPUs, about 300 GPU-hours in all (Math.SE answer, update of September 2026).',
       '2026-09-22T00:00:00Z'
FROM contributors c
WHERE c.name = 'Anders Høyer Berg'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '7-4-4')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'berg-744-radius-20000')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '7-4-4' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '20000' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://math.stackexchange.com/a/5143606'
WHERE sc.id = 'berg-744-radius-20000'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'berg-717-radius-20000', '7-1-7', c.id, '0', '20000', 'exhaustive', NULL,
       'Exhaustive for primitive solutions with all terms below 20000: 16 solutions. Zero was allowed as a term, so there is no (7,1,6) solution in this range (Math.SE answer of 22 September 2026).',
       '2026-09-22T00:00:00Z'
FROM contributors c
WHERE c.name = 'Anders Høyer Berg'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '7-1-7')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'berg-717-radius-20000')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '7-1-7' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '20000' AND x.search_type = 'exhaustive');

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://math.stackexchange.com/a/5150055'
WHERE sc.id = 'berg-717-radius-20000'
  AND NOT EXISTS (SELECT 1 FROM search_claim_resources x WHERE x.search_claim_id = sc.id);

-- 5. Dates that rest on a page or thread that was read.
-- (7,1,7), z = 6320: found in October 2025; only the month is known, so the
-- first of the month is stored and the note says so.
UPDATE submissions
SET discovered_at = '2025-10-01T00:00:00Z',
    date_note = 'Found in October 2025 and posted on Reddit, as stated in Piezas''s Math.SE question 5130571 of 28 March 2026. The date shown before, 21 September 2026, was the date of entry on this site.'
WHERE category_id = '7-1-7' AND identity_key = '6320=6219,4478,3438,2741,1164,692,524'
  AND discovered_at >= '2026-01-01';

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://math.stackexchange.com/questions/5130571/did-they-miss-a-counter-example-to-eulers-sum-of-powers-conjecture-for-7th-po'
WHERE s.category_id = '7-1-7' AND s.identity_key = '6320=6219,4478,3438,2741,1164,692,524';

-- (5,3,2; +1): the seven other +1 solutions with terms below 17700 are lines of
-- Moore's file of 1 September 2009.
UPDATE submissions
SET discovered_at = '2009-09-01T00:00:00Z',
    date_note = 'In Moore''s file 3_3_5.txt of (5,3,3) solutions, last modified 1 September 2009 (archived copy), so found by then. The date shown before, June or July 2026, was the date of entry on this site.'
WHERE category_id = '5-3-2-pm1' AND identity_key IN (
    '412,310,16=430,127,1',
    '705,388,5=709,328,1',
    '791,511,59=772,588,1',
    '1146,616,401=1151,561,1',
    '2306,686,379=2297,1073,1',
    '4811,2601,1039=4283,4167,1',
    '6611,3501,1089=6377,4823,1')
  AND contributor_id IN (SELECT id FROM contributors WHERE name = 'Duncan Moore')
  AND discovered_at >= '2026-01-01';

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://web.archive.org/web/20160324155057/http://homepage.ntlworld.com/duncan-moore/taxicab/3_3_5.txt'
WHERE s.category_id = '5-3-2-pm1' AND s.identity_key IN (
    '412,310,16=430,127,1',
    '705,388,5=709,328,1',
    '791,511,59=772,588,1',
    '1146,616,401=1151,561,1',
    '2306,686,379=2297,1073,1',
    '4811,2601,1039=4283,4167,1',
    '6611,3501,1089=6377,4823,1');

-- (4,1,3), d = 638523249: MacLeod, 1998 according to Durman's list.
UPDATE submissions
SET discovered_at = '1998-01-01T00:00:00Z',
    date_note = '1998 in Durman''s list of the known solutions (euler413.narod.ru, update of 1 April 2009), which gives 1997 for MacLeod''s other solution, 2813001. Dated 1997 here before; no primary source located.'
WHERE category_id = '4-1-3' AND identity_key = '638523249=630662624,275156240,219076465'
  AND discovered_at = '1997-01-01T00:00:00Z';

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'http://euler413.narod.ru/'
WHERE s.category_id = '4-1-3' AND s.identity_key = '638523249=630662624,275156240,219076465';

-- 6. The original paper as a tool link on every row corrected in 0048, also
--    where a later work is already a tool link. The archive page lists every
--    tool link of a row, the one attached last first.

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-02-01445-X'
WHERE (s.category_id = '6-2-5' AND s.identity_key = '1117,770=1092,861,602,212,84')
   OR (s.category_id = '6-2-5' AND s.identity_key IN (
    '2041,691=1893,1468,1407,1302,1246',
    '2441,752=2184,2096,1484,1266,1239',
    '2827,151=2653,2296,1488,1281,390',
    '2959,2470=2954,2481,850,798,420'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-96-00768-5'
WHERE (s.category_id = '7-4-4' AND s.identity_key = '194,150,105,23=192,152,132,38')
   OR (s.category_id = '7-4-4' AND s.identity_key = '149,123,14,10=146,129,90,15');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-98-00979-X'
WHERE (s.category_id = '7-4-4' AND s.identity_key = '354,112,52,19=343,281,46,35')
   OR (s.category_id = '7-3-5' AND s.identity_key = '96,41,17=86,77,77,68,56')
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '218,167,29=224,107,102,65',
    '351,265,221=336,309,169,73'))
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '130,44,23=119,108,86,38',
    '125,114,38=126,104,93,68'))
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '205,113,18=198,148,133,39',
    '211,123,34=210,134,73,39',
    '212,164,103=217,130,114,8',
    '222,34,25=217,156,96,68',
    '226,110,17=224,143,72,34',
    '244,123,112=238,180,91,72',
    '241,172,156=246,145,132,56',
    '257,155,6=252,181,143,114',
    '265,147,12=231,221,210,114',
    '260,218,185=276,152,112,25',
    '305,85,66=273,267,172,122',
    '312,241,33=315,228,99,2',
    '331,234,59=306,294,151,95',
    '332,243,43=338,177,168,95',
    '365,137,126=360,234,175,133',
    '360,265,200=336,318,212,169',
    '348,325,36=357,276,276,82',
    '373,288,104=363,292,266,120',
    '386,113,62=378,260,209,88'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1988-0930224-9'
WHERE (s.category_id = '4-1-3' AND s.left_terms = '["9161781830035436847832452398267266038227002962257243662070370888722169"]');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0220669-3'
WHERE (s.category_id = '5-1-5' AND s.identity_key IN (
    '72=67,47,46,43,19',
    '94=84,79,37,23,21'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE (s.category_id = '5-1-5' AND s.identity_key = '107=100,80,57,43,7')
   OR (s.category_id = '5-2-4' AND s.identity_key = '29,3=28,20,10,4')
   OR (s.category_id = '5-2-4' AND s.identity_key = '38,12=37,25,13,5')
   OR (s.category_id = '5-3-2-pm1' AND s.identity_key = '123,47,38=118,89,1')
   OR (s.category_id = '6-3-3' AND s.identity_key = '23,15,10=22,19,3')
   OR (s.category_id = '6-3-3' AND s.identity_key IN (
    '67,37,36=65,52,15',
    '74,47,33=73,54,23',
    '81,43,32=80,55,3',
    '81,50,37=78,65,11',
    '138,62,25=135,92,82',
    '136,113,51=129,125,40',
    '230,121,111=225,169,26',
    '245,142,75=243,163,14'))
   OR (s.category_id = '6-3-2-pm1' AND s.identity_key = '147,92,71=133,132,1')
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '73,58,41=70,65,32,15',
    '85,74,61=87,71,56,26'))
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '85,62,61=83,69,56,52',
    '90,88,11=92,78,74,21',
    '95,83,26=101,28,24,23'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'http://www.bdim.eu/item?id=BUMI_1951_3_6_2_117_0'
WHERE (s.category_id = '5-2-4' AND s.identity_key = '10971,8677=11566,4036,2304,1742');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1976-0406923-6'
WHERE (s.category_id = '6-3-3' AND s.identity_key IN (
    '249,148,103=243,188,11',
    '276,169,65=275,179,36',
    '326,243,107=311,282,23',
    '372,271,127=356,317,27',
    '528,293,271=512,409,93',
    '775,431,426=729,655,86',
    '891,590,389=831,775,46'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.46298/hrj.2008.161'
WHERE (s.category_id = '10-6-6' AND s.identity_key IN (
    '1511,1138,1075,700,622,107=1510,1180,953,886,413,293',
    '14770,12638,11632,7115,7043,929=14693,13165,10112,9718,4054,3455',
    '23742,18687,18372,12734,9611,349=23708,19653,16426,14714,7713,3309'))
   OR (s.category_id = '10-6-6' AND s.identity_key = '2058,1896,1618,1109,891,257=2037,1947,1514,1294,639,472')
   OR (s.category_id = '10-6-6' AND s.identity_key IN (
    '1019171,774217,712866,447858,428496,102257=1018599,795069,652598,570049,264662,224448',
    '11603875,8959475,7853834,5070974,4404977,1984396=11601341,9033773,7641076,5725910,3305329,2713630',
    '22263723,19802832,17523186,11318686,10177351,2111827=22095904,20464122,15829981,14318021,6084678,5604633',
    '107581333,80295173,77895430,52219540,43290994,4600567=107505355,84106267,66766060,65824631,30945298,18205658'));

UPDATE site_version SET version = version + 1 WHERE id = 1;
