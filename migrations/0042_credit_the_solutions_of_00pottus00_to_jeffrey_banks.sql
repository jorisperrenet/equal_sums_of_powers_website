-- The 16 solutions of (3, 3; N) credited to 00Pottus00, the name on the pages of Lowcator96,
-- are credited to Jeffrey Banks, the name the same contributor uses in the solutions directory
-- of sumofthreecubes.com. Their dates, date notes and sources stay as they are. The
-- contributor 00Pottus00 is kept, without solutions.

UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Jeffrey Banks')
WHERE contributor_id = (SELECT id FROM contributors WHERE name = '00Pottus00')
  AND EXISTS (SELECT 1 FROM contributors WHERE name = 'Jeffrey Banks');
