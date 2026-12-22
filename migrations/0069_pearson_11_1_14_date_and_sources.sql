-- John Pearson's first solution of (11, 1, 14),
--   996^11 = 955^11 + 897^11 + 742^11 + 667^11 + 569^11 + 473^11 + 461^11
--          + 414^11 + 402^11 + 342^11 + 300^11 + 227^11 + 222^11 + 199^11,
-- was found on 20 December 2026 (his email of 22 December and sumsofpowers.com)
-- but entered through the form on 22 December, after an earlier attempt failed
-- with a server error, so it carried the submission date. This sets the date
-- of discovery and links his data set, and adds his paper on the (6, 1, 6)
-- search and his site to the references.
--
-- Additive apart from the one guarded date. Every statement matches rows by
-- category and terms, so it does nothing on a database without them.

UPDATE submissions
SET discovered_at = '2026-12-20T00:00:00Z'
WHERE category_id = '11-1-14'
  AND left_terms = '[996]'
  AND right_terms = '[955,897,742,667,569,473,461,414,402,342,300,227,222,199]'
  AND discovered_at > '2026-12-20T00:00:00Z';

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('John Pearson, data set of one-term solutions for degrees 11 to 15 (Zenodo, December 2026)', 'https://doi.org/10.5281/zenodo.25502561'),
  ('John Pearson, paper on the search for the (6, 1, 6) solution (Zenodo, December 2026)', 'https://doi.org/10.5281/zenodo.25503332'),
  ('John Pearson, Sums of Powers: which cells k.1.s have a known solution', 'https://www.sumsofpowers.com/');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s
JOIN resources r ON r.url = 'https://doi.org/10.5281/zenodo.25502561'
WHERE s.category_id = '11-1-14'
  AND s.left_terms = '[996]'
  AND s.right_terms = '[955,897,742,667,569,473,461,414,402,342,300,227,222,199]';

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s
JOIN resources r ON r.url = 'https://doi.org/10.5281/zenodo.25503332'
WHERE s.category_id = '6-1-6'
  AND s.left_terms = '[32673727]';

INSERT OR IGNORE INTO category_resources (category_id, resource_id)
SELECT '6-1-6', id FROM resources WHERE url = 'https://doi.org/10.5281/zenodo.25503332';

INSERT OR IGNORE INTO category_resources (category_id, resource_id)
SELECT c.id, r.id
FROM categories c
JOIN resources r ON r.url = 'https://www.sumsofpowers.com/'
WHERE c.id IN ('6-1-6', '11-1-14');
