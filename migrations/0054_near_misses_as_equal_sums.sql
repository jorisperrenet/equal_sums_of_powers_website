-- A near miss with residual 1 is also an equal sum with a term 1:
--   a^5 + b^5 + c^5 = d^5 + e^5 - 1   is   d^5 + e^5 = a^5 + b^5 + c^5 + 1^5, a (5, 2, 4) identity,
--   a^6 + b^6 + c^6 = d^6 + e^6 + 1   is   a (6, 3, 3) identity.
-- Until now such identities were kept only in the near-miss categories. From
-- this migration on they are in every category they belong to, which is also
-- what the contribute form does when no category is chosen
-- (src/lib/server/auto-category.ts). Agreed with the site owner on 2026-12-21.
--
-- 18 rows: 12 to (5, 2, 4), 1 to (5, 1, 5) and 5 to (6, 3, 3). Each was produced
-- from its near-miss row by the site's own verifier and keeps that row's
-- contributor, date, date note and links. The near-miss rows stay. Their forms
-- in (5, 5; N) for N = 1 were present already.
--
-- Inserts only, guarded by category and terms, with deterministic ids.
-- also_exponents (migration 0053) is given for the rows that have lower exponents.

CREATE TABLE import_0054 (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL,
  left_terms TEXT NOT NULL,
  right_terms TEXT NOT NULL,
  also_exponents TEXT,
  source_category TEXT NOT NULL,
  source_left TEXT NOT NULL,
  source_right TEXT NOT NULL
);

INSERT INTO import_0054 VALUES
  ('also-5-2-4-551-541', '5-2-4', '[551,541]', '[623,317,151,1]', ',1,', '5-3-2-pm1', '[151,317,623]', '[541,551,-1]'),
  ('also-5-2-4-675-571', '5-2-4', '[675,571]', '[707,475,63,1]', ',1,', '5-3-2-pm1', '[63,475,707]', '[571,675,-1]'),
  ('also-5-2-4-1783-1654', '5-2-4', '[1783,1654]', '[1974,763,699,1]', ',1,', '5-3-2-pm1', '[699,763,1974]', '[1654,1783,-1]'),
  ('also-5-2-4-2651-611', '5-2-4', '[2651,611]', '[2648,882,781,1]', NULL, '5-3-2-pm1', '[781,882,2648]', '[611,2651,-1]'),
  ('also-5-2-4-3249-2316', '5-2-4', '[3249,2316]', '[3299,2029,1286,1]', NULL, '5-3-2-pm1', '[1286,2029,3299]', '[2316,3249,-1]'),
  ('also-5-2-4-4573-355', '5-2-4', '[4573,355]', '[4044,3903,1660,1]', NULL, '5-3-2-pm1', '[1660,3903,4044]', '[355,4573,-1]'),
  ('also-5-2-4-10609-9317', '5-2-4', '[10609,9317]', '[11479,5509,2937,1]', ',1,', '5-3-2-pm1', '[2937,5509,11479]', '[9317,10609,-1]'),
  ('also-5-2-4-15112-12776', '5-2-4', '[15112,12776]', '[15357,12237,293,1]', ',1,', '5-3-2-pm1', '[293,12237,15357]', '[12776,15112,-1]'),
  ('also-5-2-4-17477-8183', '5-2-4', '[17477,8183]', '[17542,5659,3208,1]', NULL, '5-3-2-pm1', '[3208,5659,17542]', '[8183,17477,-1]'),
  ('also-5-2-4-24899-8451', '5-2-4', '[24899,8451]', '[24912,7104,1333,1]', ',1,', '5-3-2-pm1', '[1333,7104,24912]', '[8451,24899,-1]'),
  ('also-5-2-4-32919-24271', '5-2-4', '[32919,24271]', '[30965,27764,18410,1]', NULL, '5-3-2-pm1', '[30965,27764,18410]', '[32919,24271,-1]'),
  ('also-5-2-4-2615-1', '5-2-4', '[2615,1]', '[2506,1722,1523,645]', NULL, '5-4-1-pm1', '[645,1523,1722,2506]', '[2615,1]'),
  ('also-5-1-5-32386', '5-1-5', '[32386]', '[31810,19615,10896,3214,1]', NULL, '5-4-1-pm1', '[31810,19615,10896,3214]', '[32386,-1]'),
  ('also-6-3-3-147-92-71', '6-3-3', '[147,92,71]', '[133,132,1]', ',2,', '6-3-2-pm1', '[147,92,71]', '[133,132,1]'),
  ('also-6-3-3-295-154-75', '6-3-3', '[295,154,75]', '[294,173,1]', ',2,', '6-3-2-pm1', '[295,154,75]', '[294,173,1]'),
  ('also-6-3-3-330-55-1', '6-3-3', '[330,55,1]', '[311,268,159]', NULL, '6-3-2-pm1', '[311,268,159]', '[330,55,1]'),
  ('also-6-3-3-556-409-197', '6-3-3', '[556,409,197]', '[515,500,1]', ',2,', '6-3-2-pm1', '[556,409,197]', '[515,500,1]'),
  ('also-6-3-3-1255-815-573', '6-3-3', '[1255,815,573]', '[1143,1123,1]', ',2,', '6-3-2-pm1', '[1255,815,573]', '[1143,1123,1]');

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at, date_note, also_exponents)
SELECT i.id, i.category_id, t.contributor_id, i.left_terms, i.right_terms, t.tool_text, t.discovered_at,
       t.date_note, i.also_exponents
FROM import_0054 i
JOIN submissions t
  ON t.category_id = i.source_category AND t.left_terms = i.source_left AND t.right_terms = i.source_right
WHERE NOT EXISTS (
  SELECT 1 FROM submissions s
  WHERE s.category_id = i.category_id AND s.left_terms = i.left_terms AND s.right_terms = i.right_terms
);

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT i.id, sr.resource_id, sr.role
FROM import_0054 i
JOIN submissions s ON s.id = i.id
JOIN submissions t
  ON t.category_id = i.source_category AND t.left_terms = i.source_left AND t.right_terms = i.source_right
JOIN submission_resources sr ON sr.submission_id = t.id;

DROP TABLE import_0054;
