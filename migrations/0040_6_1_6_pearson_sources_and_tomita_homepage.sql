-- (6, 1, 6): the first known solution, found by John Pearson,
--   10874440^6 + 14329791^6 + 16860816^6 + 17333484^6 + 21743400^6 + 31884216^6 = 32673727^6
-- (checked with exact integers; primitive). It was submitted through the form on
-- 2026-12-05 and stored with the submission time as its date. Tito Piezas
-- (email of 2026-12) and the Math.SE thread date the discovery to 2026-12-04.
--
-- Additive: one guarded date update on that row, a clearer title for its Zenodo
-- tool link, and two new sources. Every statement matches the row by its
-- category and terms, so it does nothing on a database without it.
--
-- Also adds Seiji Tomita's homepage (Computational Number Theory) as a
-- reference; he agreed in December 2026 to have his results included.

UPDATE submissions
SET discovered_at = '2026-12-04T00:00:00Z'
WHERE category_id = '6-1-6'
  AND left_terms = '[32673727]'
  AND right_terms = '[31884216,21743400,17333484,16860816,14329791,10874440]'
  AND discovered_at > '2026-12-04T00:00:00Z';

UPDATE resources
SET title = 'John Pearson, Zenodo record of the (6, 1, 6) solution (found with AI agents, Claude Fable 5.2)'
WHERE url = 'https://zenodo.org/records/24809896'
  AND title = 'agents AI (Claude Fable 5.2)';

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('John Pearson, mathematics page', 'https://johnpphd.com/math'),
  ('MSE: On sixth powers x1^6 + x2^6 + ... + x6^6 = z^6', 'https://math.stackexchange.com/questions/392857'),
  ('Seiji Tomita, Computational Number Theory', 'http://www.maroon.dti.ne.jp/fermat/eindex.html');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s
JOIN resources r ON r.url IN ('https://johnpphd.com/math', 'https://math.stackexchange.com/questions/392857')
WHERE s.category_id = '6-1-6'
  AND s.left_terms = '[32673727]'
  AND s.right_terms = '[31884216,21743400,17333484,16860816,14329791,10874440]';

-- The search behind Pearson's find had a known lower bound: Resta and
-- Meyrignac (Math. Comp. 72, 2003; online 2002) report no (6, 1, 6) solution
-- whose largest term is at most 730000.
INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, comment, created_at)
SELECT 'resta-meyrignac-616-radius-730000', '6-1-6', id, '0', '730000', 'exhaustive',
       'No solution with largest term at most 730000 (Resta and Meyrignac, Math. Comp. 72 (2003) 1051-1054).',
       '2002-06-06T00:00:00Z'
FROM contributors WHERE name = 'Resta and Meyrignac 2003';

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT 'resta-meyrignac-616-radius-730000', id
FROM resources WHERE url = 'https://doi.org/10.1090/S0025-5718-02-01445-X';

-- Tomita's homepage is cited by the two categories holding his solutions.
INSERT OR IGNORE INTO category_resources (category_id, resource_id)
SELECT c.id, r.id
FROM categories c
JOIN resources r ON r.url = 'http://www.maroon.dti.ne.jp/fermat/eindex.html'
WHERE c.id IN ('4-1-3', '4-1-4');
