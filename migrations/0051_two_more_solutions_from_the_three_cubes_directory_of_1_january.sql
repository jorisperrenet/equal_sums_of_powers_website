-- 3 solutions of (3, 3; N) from the solutions directory of sumofthreecubes.com.
--
-- 2 primitive solutions with terms of 16 digits, for N = 97 and N = 790, which the What's New
--   page of the directory lists under 1 January 2027 as contributed by Chris Stevens. The
--   directory names who contributed a solution and gives the date it was submitted, not a date
--   of discovery. Read on 1 January 2027 and checked in exact arithmetic.
-- 1 multiple, twice the solution of 97, the one factor that keeps N at most 2500. It carries the
--   contributor, date and source of the solution it is a multiple of, and no date note.
--
-- Written by a script kept locally, from the searchable list of the directory of 1 January 2027.

INSERT OR IGNORE INTO contributors (name) VALUES ('Chris Stevens');
INSERT OR IGNORE INTO resources (title, url) VALUES ('Sum of Three Cubes: solutions directory', 'https://sumofthreecubes.com/sum-of-three-cubes-solutions-list/');

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, max_term, identity_key,
   date_note, discovered_at)
SELECT v.column1, '3-3-n', c.id, v.column2, v.column3, v.column4, v.column5,
       'The date it was submitted to the solutions directory of sumofthreecubes.com, which gives no date of discovery.', v.column6
FROM (VALUES
  ('cubes-n0097-0040', '[2416309263885662,-2159182350832711,-1592870321435160]', '[97]', 2416309263885662, '2416309263885662,-2159182350832711,-1592870321435160=97', '2027-01-01T00:00:00Z'),
  ('cubes-n0790-0029', '[8456468051586684,-7549540267610797,-5587551310591981]', '[790]', 8456468051586684, '8456468051586684,-7549540267610797,-5587551310591981=790', '2027-01-01T00:00:00Z')
) AS v
JOIN contributors c ON c.name = 'Chris Stevens';

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT v.column1, r.id, 'source'
FROM (VALUES
  ('cubes-n0097-0040'),
  ('cubes-n0790-0029')
) AS v
JOIN resources r ON r.url = 'https://sumofthreecubes.com/sum-of-three-cubes-solutions-list/'
JOIN submissions s ON s.id = v.column1;

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, max_term, identity_key,
   date_note, discovered_at)
SELECT v.column1, '3-3-n', b.contributor_id, v.column2, v.column3, v.column4, v.column5,
       NULL, b.discovered_at
FROM (VALUES
  ('cubes-n0776-0058', '[4832618527771324,-4318364701665422,-3185740642870320]', '[776]', 4832618527771324, '4832618527771324,-4318364701665422,-3185740642870320=776', 'cubes-n0097-0040')
) AS v
JOIN submissions b ON b.id = v.column6;

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT v.column1, sr.resource_id, sr.role
FROM (VALUES
  ('cubes-n0776-0058', 'cubes-n0097-0040')
) AS v
JOIN submissions s ON s.id = v.column1
JOIN submission_resources sr ON sr.submission_id = v.column2;
