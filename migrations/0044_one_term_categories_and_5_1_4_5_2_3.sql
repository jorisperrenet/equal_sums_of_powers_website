-- Suggested by Anders (email of 2026-12-12).
--
-- 1. (5, 1, 4) and (5, 2, 3) as categories of their own. Their four known
--    solutions were only on the site as N = 0 rows of (5, 5; N), where nobody
--    looks for them. Those rows stay; each is copied here with its contributor,
--    date and links.
--
-- 2. One-term categories (d, 1, n) for degrees 9 to 13, running from the open
--    cases already on the site up to the smallest n with a known solution in
--    the Euler database (http://euler.free.fr/database.txt), so that the best
--    result so far is shown next to the open ones:
--      (9, 1, 10); (10, 1, 12); (11, 1, 14) open, (11, 1, 15);
--      (12, 1, 16..18) open, (12, 1, 19); (13, 1, 18..20) open.
--    The four solutions are all by Jaroslaw Wroblewski; each was recomputed
--    with exact integers and is primitive. The smallest solved degree-13 case,
--    (13, 1, 21), follows in migration 0045: it needs 21 terms on a side.
--
-- Purely additive: submission counts and the site version follow from the triggers.

INSERT OR IGNORE INTO categories (id, exponent, left_count, right_count, format, notation)
VALUES
  ('5-1-4', 5, 1, 4, 'equality', NULL),
  ('5-2-3', 5, 2, 3, 'equality', NULL),
  ('9-1-10', 9, 1, 10, 'equality', NULL),
  ('10-1-12', 10, 1, 12, 'equality', NULL),
  ('11-1-14', 11, 1, 14, 'equality', NULL),
  ('11-1-15', 11, 1, 15, 'equality', NULL),
  ('12-1-16', 12, 1, 16, 'equality', NULL),
  ('12-1-17', 12, 1, 17, 'equality', NULL),
  ('12-1-18', 12, 1, 18, 'equality', NULL),
  ('12-1-19', 12, 1, 19, 'equality', NULL),
  ('13-1-18', 13, 1, 18, 'equality', NULL),
  ('13-1-19', 13, 1, 19, 'equality', NULL),
  ('13-1-20', 13, 1, 20, 'equality', NULL);

-- Fifth powers: copy the four N = 0 rows of (5, 5; N).
CREATE TABLE import_0044 (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL,
  left_terms TEXT NOT NULL,
  right_terms TEXT NOT NULL,
  target_left_terms TEXT NOT NULL
);

INSERT INTO import_0044 (id, category_id, left_terms, right_terms, target_left_terms) VALUES
  ('lander-parkin-514-144', '5-1-4', '[144]', '[133,110,84,27]', '[144,-133,-110,-84,-27]'),
  ('frye-514-85359', '5-1-4', '[85359]', '[85282,28969,3183,55]', '[85359,-85282,-28969,-3183,-55]'),
  ('scher-seidl-523-14132', '5-2-3', '[14132,220]', '[14068,6237,5027]', '[14132,-14068,-6237,-5027,220]'),
  ('braun-523-1956878', '5-2-3', '[1956878,1340632]', '[1956213,1331622,719115]', '[1956878,-1956213,1340632,-1331622,-719115]');

INSERT OR IGNORE INTO submissions (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at)
SELECT i.id, i.category_id, t.contributor_id, i.left_terms, i.right_terms, t.tool_text, t.discovered_at
FROM import_0044 i
JOIN submissions t
  ON t.category_id = '5-5-n' AND t.left_terms = i.target_left_terms AND t.right_terms = '[0]'
WHERE NOT EXISTS (
  SELECT 1 FROM submissions s
  WHERE s.category_id = i.category_id AND s.left_terms = i.left_terms AND s.right_terms = i.right_terms
);

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT i.id, sr.resource_id, sr.role
FROM import_0044 i
JOIN submissions s ON s.id = i.id
JOIN submissions t
  ON t.category_id = '5-5-n' AND t.left_terms = i.target_left_terms AND t.right_terms = '[0]'
JOIN submission_resources sr ON sr.submission_id = t.id;

DROP TABLE import_0044;

INSERT OR IGNORE INTO category_resources (category_id, resource_id)
SELECT c.id, r.id
FROM categories c
JOIN resources r ON r.url = 'https://mathworld.wolfram.com/DiophantineEquation5thPowers.html'
WHERE c.id IN ('5-1-4', '5-2-3');

-- Degrees 9 to 13: the smallest known one-term solutions.
WITH incoming(id, category_id, left_terms, right_terms, discovered_at) AS (VALUES
  ('euler-9110-917', '9-1-10', '[917]', '[851,822,668,625,574,542,475,179,99,42]', '2002-11-07T00:00:00Z'),
  ('euler-10112-1772', '10-1-12', '[1772]', '[1684,1603,1234,1011,927,689,533,295,245,172,115,62]', '2005-01-11T00:00:00Z'),
  ('euler-11115-249', '11-1-15', '[249]', '[237,215,210,182,173,170,135,125,68,68,42,42,39,32,29]', '2003-11-29T00:00:00Z'),
  ('euler-12119-1051', '12-1-19', '[1051]', '[942,936,932,910,806,758,646,636,588,572,504,436,426,250,208,120,62,42,27]', '2005-02-21T00:00:00Z')
)
INSERT OR IGNORE INTO submissions (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at)
SELECT incoming.id, incoming.category_id, c.id, incoming.left_terms, incoming.right_terms, NULL, incoming.discovered_at
FROM incoming
JOIN contributors c ON c.name = 'Jaroslaw Wroblewski'
WHERE NOT EXISTS (
  SELECT 1 FROM submissions s
  WHERE s.category_id = incoming.category_id
    AND s.left_terms = incoming.left_terms AND s.right_terms = incoming.right_terms
);

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s
JOIN resources r ON r.url = 'http://euler.free.fr/database.txt'
WHERE s.id IN ('euler-9110-917', 'euler-10112-1772', 'euler-11115-249', 'euler-12119-1051');

INSERT OR IGNORE INTO category_resources (category_id, resource_id)
SELECT c.id, r.id
FROM categories c
JOIN resources r ON r.url = 'http://euler.free.fr/database.txt'
WHERE c.id IN ('9-1-10', '10-1-12', '11-1-14', '11-1-15', '12-1-16', '12-1-17', '12-1-18', '12-1-19',
               '13-1-18', '13-1-19', '13-1-20');
