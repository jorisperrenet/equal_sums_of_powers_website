-- Five identities that Chen Shuwen's site (https://eslpower.org, read
-- 2026-12-21) dates earlier than the archive did. All five were stored with
-- 1 January 2006, the placeholder date of the rows taken from Wroblewski's
-- tables, which is only an upper bound.
--
--   (6,3,3)  4283, 2531, 1237 = 4253, 2837, 379   Aloril, 2002 (EulerNet)
--   (6,3,3)  405, 307, 140 = 372, 371, 43         Chen Shuwen, 1997
--   (6,3,3)  303, 185, 124 = 300, 211, 83         Ajai Choudhry, 1999
--   (6,3,3)  496, 393, 127 = 479, 432, 23         Ajai Choudhry, 1999
--   (7,4,4)  3476, 3004, 2435, 1741 = 3328, 3280, 2111, 1937   Ajai Choudhry, 1999 (date only)
--
-- Every update matches its row by category and terms and only applies while the
-- row still has the placeholder date, so it does nothing on a database without
-- these rows or where they were corrected already. Nothing is deleted; the
-- existing links to Wroblewski's tables stay.

INSERT OR IGNORE INTO contributors (name) VALUES ('Aloril'), ('Chen Shuwen');

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('Chen Shuwen, Equal Sums of Like Powers', 'https://eslpower.org/eslp.htm'),
  ('Chen Shuwen, Integer solutions of the system (h = 1, 2, 6)', 'https://eslpower.org/h126.htm'),
  ('Chen Shuwen, Non-negative integer solutions of the system (k = 1, 3, 7)', 'https://eslpower.org/k137.htm');

UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Aloril'),
    discovered_at = '2002-01-01T00:00:00Z',
    date_note = 'Found by Aloril in 2002 with Meyrignac''s EulerNet program, according to Chen Shuwen (eslpower.org, ideal prime solutions), who noticed in 2016 that it also holds for squares. Previously credited to Jarosław Wróblewski with a placeholder date.'
WHERE category_id = '6-3-3' AND left_terms = '[4283,2531,1237]' AND right_terms = '[4253,2837,379]'
  AND discovered_at = '2006-01-01T00:00:00Z';

UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Chen Shuwen'),
    discovered_at = '1997-01-01T00:00:00Z',
    date_note = 'Found by Chen Shuwen in 1997 as the first solution of the system h = 1, 2, 6 (with signs: -372, 43, 371 and -405, 140, 307), according to his site eslpower.org. Previously credited to Jarosław Wróblewski with a placeholder date.'
WHERE category_id = '6-3-3' AND left_terms = '[405,307,140]' AND right_terms = '[372,371,43]'
  AND discovered_at = '2006-01-01T00:00:00Z';

UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Ajai Choudhry'),
    discovered_at = '1999-01-01T00:00:00Z',
    date_note = 'A numerical example of Choudhry''s 1999 method for the system h = 1, 2, 6, according to Chen Shuwen (eslpower.org). Previously credited to Jarosław Wróblewski with a placeholder date.'
WHERE category_id = '6-3-3'
  AND ((left_terms = '[303,185,124]' AND right_terms = '[300,211,83]')
    OR (left_terms = '[496,393,127]' AND right_terms = '[479,432,23]'))
  AND discovered_at = '2006-01-01T00:00:00Z';

UPDATE submissions
SET discovered_at = '1999-01-01T00:00:00Z',
    date_note = 'Obtained by Choudhry in early 1999 as the first solution of the system k = 1, 3, 7, according to Chen Shuwen (eslpower.org). The date shown before, 2006, was a placeholder.'
WHERE category_id = '7-4-4' AND left_terms = '[3476,3004,2435,1741]' AND right_terms = '[3328,3280,2111,1937]'
  AND discovered_at = '2006-01-01T00:00:00Z';

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s
JOIN resources r ON r.url = CASE
  WHEN s.category_id = '7-4-4' THEN 'https://eslpower.org/k137.htm'
  WHEN s.left_terms = '[4283,2531,1237]' THEN 'https://eslpower.org/eslp.htm'
  ELSE 'https://eslpower.org/h126.htm'
END
WHERE (s.category_id = '6-3-3' AND (
        (s.left_terms = '[4283,2531,1237]' AND s.right_terms = '[4253,2837,379]')
     OR (s.left_terms = '[405,307,140]' AND s.right_terms = '[372,371,43]')
     OR (s.left_terms = '[303,185,124]' AND s.right_terms = '[300,211,83]')
     OR (s.left_terms = '[496,393,127]' AND s.right_terms = '[479,432,23]')))
   OR (s.category_id = '7-4-4' AND s.left_terms = '[3476,3004,2435,1741]'
       AND s.right_terms = '[3328,3280,2111,1937]');

-- date_note is not watched by the cache trigger on submissions.
UPDATE site_version SET version = version + 1 WHERE id = 1;
