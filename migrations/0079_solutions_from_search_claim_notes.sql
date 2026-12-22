-- Solutions that were only written in the notes of two search claims.
--
-- David Curran's claim on (10, 6, 6) of 16 December 2026 lists eight solutions
-- of (10, 6, 7) found by the same search, and iamreddave's claim on (10, 5, 7)
-- of 15 December 2026 lists one of (10, 5, 8). Neither category existed then;
-- both do since migration 0070. The first of the eight was contributed through
-- the form on 22 December; the other seven and the (10, 5, 8) one are added
-- here, credited to the name on the claim, dated by the claim, and linked to
-- the program the claim names. The row from the form gets the same date, since
-- the claim shows the solution was known on 16 December.
--
-- Recomputed with exact integers; all primitive; none holds for a lower power.
-- Inserts are guarded by category and terms, with deterministic ids.

CREATE TABLE import_0079 (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL,
  contributor TEXT NOT NULL,
  left_terms TEXT NOT NULL,
  right_terms TEXT NOT NULL,
  discovered_at TEXT NOT NULL,
  tool_url TEXT NOT NULL
);

INSERT INTO import_0079 VALUES
  ('curran-10-6-7-100', '10-6-7', 'David Curran', '[100,75,75,57,40,40]', '[101,61,58,42,42,36,33]', '2026-12-16T00:00:00Z', 'https://github.com/cavedave/diophantine/tree/main/equal-sums'),
  ('curran-10-6-7-106', '10-6-7', 'David Curran', '[106,87,51,35,17,8]', '[107,77,38,31,10,10,1]', '2026-12-16T00:00:00Z', 'https://github.com/cavedave/diophantine/tree/main/equal-sums'),
  ('curran-10-6-7-111', '10-6-7', 'David Curran', '[111,91,61,34,28,7]', '[104,98,98,81,35,11,9]', '2026-12-16T00:00:00Z', 'https://github.com/cavedave/diophantine/tree/main/equal-sums'),
  ('curran-10-6-7-119', '10-6-7', 'David Curran', '[119,109,68,68,24,1]', '[115,111,102,44,39,18,6]', '2026-12-16T00:00:00Z', 'https://github.com/cavedave/diophantine/tree/main/equal-sums'),
  ('curran-10-6-7-126', '10-6-7', 'David Curran', '[126,117,58,41,29,24]', '[131,61,60,31,28,22,4]', '2026-12-16T00:00:00Z', 'https://github.com/cavedave/diophantine/tree/main/equal-sums'),
  ('curran-10-6-7-136', '10-6-7', 'David Curran', '[136,107,94,74,62,53]', '[132,114,114,97,39,20,8]', '2026-12-16T00:00:00Z', 'https://github.com/cavedave/diophantine/tree/main/equal-sums'),
  ('curran-10-6-7-137', '10-6-7', 'David Curran', '[137,115,111,97,60,2]', '[133,120,113,112,99,59,12]', '2026-12-16T00:00:00Z', 'https://github.com/cavedave/diophantine/tree/main/equal-sums'),
  ('curran-10-6-7-142', '10-6-7', 'David Curran', '[142,123,76,57,45,39]', '[145,85,68,66,62,51,17]', '2026-12-16T00:00:00Z', 'https://github.com/cavedave/diophantine/tree/main/equal-sums'),
  ('iamreddave-10-5-8-239', '10-5-8', 'iamreddave', '[239,199,190,112,25]', '[230,216,205,121,88,54,45,22]', '2026-12-15T00:00:00Z', 'https://github.com/cavedave/diophantine/tree/equal-sums-v4/equal-sums');

INSERT OR IGNORE INTO contributors (name) VALUES ('David Curran'), ('iamreddave');

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at)
SELECT i.id, i.category_id, c.id, i.left_terms, i.right_terms, NULL, i.discovered_at
FROM import_0079 i
JOIN contributors c ON c.name = i.contributor
WHERE EXISTS (SELECT 1 FROM categories g WHERE g.id = i.category_id)
  AND NOT EXISTS (
    SELECT 1 FROM submissions s
    WHERE s.category_id = i.category_id AND s.left_terms = i.left_terms AND s.right_terms = i.right_terms
  );

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT i.id, r.id, 'tool'
FROM import_0079 i
JOIN submissions s ON s.id = i.id
JOIN resources r ON r.url = i.tool_url;

-- The row that came through the form on 22 December: same solution, same date.
UPDATE submissions SET discovered_at = '2026-12-16T00:00:00Z'
WHERE category_id = '10-6-7'
  AND left_terms = '[100,75,75,57,40,40]'
  AND right_terms = '[101,61,58,42,42,36,33]'
  AND discovered_at >= '2026-12-22'
  AND contributor_id IN (SELECT id FROM contributors WHERE name = 'David Curran');

DROP TABLE import_0079;
