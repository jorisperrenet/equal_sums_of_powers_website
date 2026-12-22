-- The (13, 9, 10) solution of Anders Høyer Berg:
--   79^13 + 67^13 + 66^13 + 62^13 + 51^13 + 51^13 + 45^13 + 17^13 + 17^13
--   = 76^13 + 76^13 + 60^13 + 57^13 + 54^13 + 53^13 + 41^13 + 28^13 + 6^13 + 4^13.
-- He posted it on 21 December 2026 in a comment on Math.SE question 5158923, as
-- "the smallest (13, 9, 10)". The comment names no program, so the tool is left
-- empty. The site owner confirmed the credit on 22 December 2026.
--
-- Recomputed with exact integers; primitive; it also holds for first powers
-- (src/lib/multigrade.ts). One insert, guarded by category and terms.

INSERT OR IGNORE INTO contributors (name) VALUES ('Anders Høyer Berg');

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('MSE: Equal sums of like powers, a new infinite family (comment by Anders Høyer Berg with the smallest (13, 9, 10))',
   'https://math.stackexchange.com/questions/5158923/equal-sums-of-like-powers-a-new-infinite-family#comment11143762_5158923');

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at, also_exponents)
SELECT 'anders-13-9-10-79', '13-9-10', c.id,
       '[79,67,66,62,51,51,45,17,17]', '[76,76,60,57,54,53,41,28,6,4]',
       NULL, '2026-12-21T00:00:00Z', ',1,'
FROM contributors c
WHERE c.name = 'Anders Høyer Berg'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '13-9-10')
  AND NOT EXISTS (
    SELECT 1 FROM submissions s
    WHERE s.category_id = '13-9-10'
      AND s.left_terms = '[79,67,66,62,51,51,45,17,17]'
      AND s.right_terms = '[76,76,60,57,54,53,41,28,6,4]'
  );

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s
JOIN resources r
  ON r.url = 'https://math.stackexchange.com/questions/5158923/equal-sums-of-like-powers-a-new-infinite-family#comment11143762_5158923'
WHERE s.id = 'anders-13-9-10-79';
