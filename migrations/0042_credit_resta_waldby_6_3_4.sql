-- (6, 3, 4): 493^6 + 335^6 + 65^6 = 497^6 + 297^6 + 155^6 + 16^6 was entered on
-- 2026-12-11 by Duncan Moore under his own name. He reported in the chat room
-- (2026-12-12) that it was found by Giovanni Resta and James Waldby in the
-- early 2000s and asked for the credit to be corrected. Tito Piezas describes
-- the find in https://math.stackexchange.com/a/5158272: it came out of their
-- searches for an unbalanced multigrade (k = 2, 4, 6) answering his sci.math
-- question, and holds for k = 2 and 6.
--
-- No source gives a date, so the row takes the unknown-date sentinel
-- 0001-01-01 used since migration 0017. Guarded by category and terms; the
-- tool link (Moore's program) is removed from this one row because the
-- original search did not use it. Nothing else is touched.

INSERT OR IGNORE INTO contributors (name) VALUES ('Giovanni Resta and James Waldby');

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('MSE: Piezas on (6, 3, 4) and the Resta–Waldby k = 2, 6 solution', 'https://math.stackexchange.com/a/5158272');

DELETE FROM submission_resources
WHERE role = 'tool'
  AND submission_id IN (
    SELECT s.id FROM submissions s
    JOIN contributors c ON c.id = s.contributor_id
    WHERE s.category_id = '6-3-4'
      AND s.left_terms = '[493,335,65]'
      AND s.right_terms = '[497,297,155,16]'
      AND c.name = 'Duncan Moore'
  );

UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Giovanni Resta and James Waldby'),
    discovered_at = '0001-01-01T00:00:00Z',
    tool_text = NULL
WHERE category_id = '6-3-4'
  AND left_terms = '[493,335,65]'
  AND right_terms = '[497,297,155,16]'
  AND contributor_id = (SELECT id FROM contributors WHERE name = 'Duncan Moore');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s
JOIN resources r ON r.url = 'https://math.stackexchange.com/a/5158272'
WHERE s.category_id = '6-3-4'
  AND s.left_terms = '[493,335,65]'
  AND s.right_terms = '[497,297,155,16]';
