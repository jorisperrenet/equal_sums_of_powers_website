-- (6, 3, 4): the five solutions that also hold for squares (k = 2, 6) were
-- published by Tito Piezas on 2010-02-22, in section 6.3 of page 024 ("Sixth
-- Powers (6 or 8 terms)") of his Collection of Algebraic Identities:
--
--   "In response to a post in sci.math, Giovanni Resta made a search and found
--    that there are no solns with terms < 845. James Waldby would later extend
--    the search radius to < 1280 with still no soln. However, there are a few
--    that are good only for k = 2,6, namely,
--      [73, 58, 41]    = [70, 65, 32, 15]
--      [85, 74, 61]    = [87, 71, 56, 26]
--      [218, 167, 29]  = [224, 107, 102, 65]
--      [351, 265, 221] = [336, 309, 169, 73]
--      [493, 335, 65]  = [497, 297, 155, 16]"
--
-- The site held these under the people who entered them in December 2026.
-- Following the rule of the earliest documented date, all five are credited to
-- Giovanni Resta and James Waldby and dated 2010-02-22, the date of Piezas's
-- update (the sci.math posts themselves could not be found, and the page does
-- not say which of the two found which solution). Migration 0042 had already
-- moved the fifth row to them with an unknown date; this gives it the date.
--
-- Guarded by category and terms, so it only touches these five rows. Their tool
-- links are removed because the 2000s searches did not use those programs, and
-- Piezas's page (Wayback Machine copy, the live page now needs a sign-in) is
-- attached as the source. Nothing is deleted from submissions.

INSERT OR IGNORE INTO contributors (name) VALUES ('Giovanni Resta and James Waldby');

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('Piezas: Sixth Powers (6 or 8 terms), A Collection of Algebraic Identities, page 024',
   'https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/024');

CREATE TABLE fix_0043 (left_terms TEXT, right_terms TEXT);
INSERT INTO fix_0043 (left_terms, right_terms) VALUES
  ('[73,58,41]', '[70,65,32,15]'),
  ('[85,74,61]', '[87,71,56,26]'),
  ('[218,167,29]', '[224,107,102,65]'),
  ('[351,265,221]', '[336,309,169,73]'),
  ('[493,335,65]', '[497,297,155,16]');

DELETE FROM submission_resources
WHERE role = 'tool'
  AND submission_id IN (
    SELECT s.id FROM submissions s
    JOIN fix_0043 f ON f.left_terms = s.left_terms AND f.right_terms = s.right_terms
    WHERE s.category_id = '6-3-4'
  );

UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Giovanni Resta and James Waldby'),
    discovered_at = '2010-02-22T00:00:00Z',
    tool_text = NULL
WHERE category_id = '6-3-4'
  AND EXISTS (
    SELECT 1 FROM fix_0043 f
    WHERE f.left_terms = submissions.left_terms AND f.right_terms = submissions.right_terms
  );

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s
JOIN fix_0043 f ON f.left_terms = s.left_terms AND f.right_terms = s.right_terms
JOIN resources r ON r.url = 'https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/024'
WHERE s.category_id = '6-3-4';

DROP TABLE fix_0043;
