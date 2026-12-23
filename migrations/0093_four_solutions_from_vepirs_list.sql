-- Four categories with one solution each, from Vepir's list of the smallest
-- known solution per power and total number of terms, the supplementary
-- document "equal_powers_smallest_solutions.txt" to his Math.SE question
-- 5158923 of 21 December 2026:
--
--   (9, 7, 8)    30, 24, 21, 19, 18, 6, 3 | 28, 27, 26, 12, 10, 9, 7, 2
--   (10, 8, 9)   36, 35, 28, 23, 17, 9, 5, 3 | 37, 32, 31, 13, 12, 11, 10, 7, 1
--   (11, 7, 11)  36, 20, 17, 10, 10, 10, 10 | 34, 32, 31, 19, 19, 13, 11, 5, 5, 5, 5
--   (11, 9, 10)  53, 39, 33, 31, 26, 14, 7, 4, 2 | 51, 46, 45, 35, 29, 25, 20, 13, 6, 5
--
-- They are the only totals of terms (15 for ninth powers, 17 for tenth, 18 and
-- 19 for eleventh) for which that list has a solution and the site had no
-- category. The list marks each as "found by a computer search" and names
-- nobody else, so they are credited to Vepir; it gives no date, so they carry
-- the date of the question, with a note saying so.
--
-- Every identity was recomputed with exact integers and is stored in the form
-- the site's verifier gives (fewer terms on the left, each side descending).
-- The first also holds for k = 1 and k = 3; the others for no lower power
-- (src/lib/multigrade.ts does not test signs beyond ten terms).
--
-- These shapes are outside the category plan of migration 0070: with terms
-- this small they are likely to have many more solutions. The categories are
-- therefore closed, see below.
--
-- Inserts only, guarded by id and by category and terms. max_term,
-- identity_key and the category counts are filled by triggers.

INSERT OR IGNORE INTO categories (id, exponent, left_count, right_count, format) VALUES
  ('9-7-8', 9, 7, 8, 'equality'),
  ('10-8-9', 10, 8, 9, 'equality'),
  ('11-7-11', 11, 7, 11, 'equality'),
  ('11-9-10', 11, 9, 10, 'equality');

-- The four are closed: each keeps this one solution and takes no more
-- (CLOSED_CATEGORIES in src/lib/category-conditions.ts refuses submissions).
UPDATE categories
SET note = 'Closed: this category records the smallest known solution only. No further solutions are accepted.'
WHERE id IN ('9-7-8', '10-8-9', '11-7-11', '11-9-10') AND note IS NULL;

CREATE TABLE import_0093 (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL,
  left_terms TEXT NOT NULL,
  right_terms TEXT NOT NULL,
  also_exponents TEXT
);

INSERT INTO import_0093 VALUES
  ('known-9-7-8-30-24-21-19-18-6-3-28', '9-7-8', '[30,24,21,19,18,6,3]', '[28,27,26,12,10,9,7,2]', ',1,3,'),
  ('known-10-8-9-36-35-28-23-17-9-5-3-37', '10-8-9', '[36,35,28,23,17,9,5,3]', '[37,32,31,13,12,11,10,7,1]', NULL),
  ('known-11-7-11-36-20-17-10-10-10-10-34', '11-7-11', '[36,20,17,10,10,10,10]', '[34,32,31,19,19,13,11,5,5,5,5]', NULL),
  ('known-11-9-10-53-39-33-31-26-14-7-4-2-51', '11-9-10', '[53,39,33,31,26,14,7,4,2]', '[51,46,45,35,29,25,20,13,6,5]', NULL);

INSERT OR IGNORE INTO contributors (name) VALUES ('Vepir');

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('Vepir: smallest known solution per power and number of terms, supplementary document to Math.SE question 5158923',
   'https://drive.google.com/file/d/1tPnAPKbOnj5tlbSW6PH3jJsdvtuSCjYg/view');

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at, date_note, also_exponents)
SELECT i.id, i.category_id, c.id, i.left_terms, i.right_terms, 'computer search',
       '2026-12-21T00:00:00Z',
       'In Vepir''s list for his Math.SE question of 21 December 2026, which gives no date, so found by then.',
       i.also_exponents
FROM import_0093 i
JOIN contributors c ON c.name = 'Vepir'
WHERE EXISTS (SELECT 1 FROM categories g WHERE g.id = i.category_id)
  AND NOT EXISTS (
    SELECT 1 FROM submissions s
    WHERE s.category_id = i.category_id AND s.left_terms = i.left_terms AND s.right_terms = i.right_terms
  );

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT i.id, r.id, 'source'
FROM import_0093 i
JOIN submissions s ON s.id = i.id
JOIN resources r ON r.url = 'https://drive.google.com/file/d/1tPnAPKbOnj5tlbSW6PH3jJsdvtuSCjYg/view';

DROP TABLE import_0093;
