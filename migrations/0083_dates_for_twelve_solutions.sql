-- Dates for twelve solutions that had none, and "Trivial" for three of them.
--
-- Researched on 22 December 2026 from archived copies of the EulerNet pages
-- (euler.free.fr), Ekl's paper, Piezas's updates page and the literature on
-- sums of three cubes. Where no discovery date is printed anywhere, the date
-- is that of the earliest place the solution is found, and the note says so.
--
-- Evidence per solution:
--   (8,3,6) Chase, (8,2,8) Kuosa, (8,3,7) Hays: in the earliest archived copies
--     of database.txt and resta.htm, 16 August 2000, undated there.
--   (10,1,13) and (10,5,9) Chase: EulerNet news item of 14 August 2000, "Scott
--     Chase sent solutions to (8,1,8), (8,3,5), (10,1,13), (10,4,11) and (10,5,9)".
--   (8,3,6) Kuosa: not in the database.txt copy of 12 June 2006; in the copy of
--     1 July 2007 it stands between rows dated 15 and 21 November 2006.
--   (8,2,8) Ekl: marked "New" in Table 1 of R. L. Ekl, New results in equal sums
--     of like powers, Math. Comp. 67 (1998), 1309-1315.
--   (9,5,7) Wroblewski: in the entry "(Update, 7/16/10)" of Piezas's Updates
--     Page 07.
--   4^3 + 4^3 - 5^3 = 3: Booker and Sutherland, On a question of Mordell
--     (arXiv:2007.01209), cite Mordell, J. London Math. Soc. 28 (1953), who
--     treats it as known. Mordell's paper itself was not read.
--   N = 1029, 1536, 2187: the triples are 7, 8 and 9 times (-5, 4, 4).
--
-- The large representation of N = 2 keeps its unknown date: the earliest place
-- found that prints it is a Wikipedia revision of 22 March 2019, which names no
-- source for it.

UPDATE submissions
SET discovered_at = '2000-08-16T00:00:00Z',
    date_note = 'In the earliest archived copy of the EulerNet database, of 16 August 2000, so found by then.'
WHERE id IN ('euler-836-710', 'known-8-2-8-251-165-242', 'known-8-3-7-125-100-31-120')
  AND discovered_at = '0001-01-01T00:00:00Z';

UPDATE submissions
SET discovered_at = '2000-08-14T00:00:00Z',
    date_note = 'Reported in the EulerNet news of 14 August 2000.'
WHERE id IN ('known-10-1-13-228-210', 'known-10-5-9-139-127-124-87-67-137')
  AND discovered_at = '0001-01-01T00:00:00Z';

UPDATE submissions
SET discovered_at = '2006-11-01T00:00:00Z',
    date_note = 'Undated in the EulerNet database, where it stands between entries of 15 and 21 November 2006.'
WHERE id = 'euler-836-1675' AND discovered_at = '0001-01-01T00:00:00Z';

UPDATE submissions
SET discovered_at = '1998-01-01T00:00:00Z',
    date_note = 'Marked as new in Table 1 of Ekl, Math. Comp. 67 (1998), p. 1310.'
WHERE id = 'known-8-2-8-129-95-128' AND discovered_at = '0001-01-01T00:00:00Z';

UPDATE submissions
SET discovered_at = '2010-07-16T00:00:00Z',
    date_note = 'In the entry of 16 July 2010 on Piezas''s updates page, so found by then.'
WHERE id = 'known-9-5-7-899-821-713-331-319-877' AND discovered_at = '0001-01-01T00:00:00Z';

UPDATE submissions
SET discovered_at = '1953-01-01T00:00:00Z',
    date_note = 'Treated as known by Mordell, J. London Math. Soc. 28 (1953).'
WHERE id = 'cubes-n0003-0002' AND discovered_at = '0001-01-01T00:00:00Z';

UPDATE submissions
SET tool_text = 'Trivial'
WHERE id IN ('cubes-n1029-0002', 'cubes-n1536-0002', 'cubes-n2187-0002') AND tool_text IS NULL;
