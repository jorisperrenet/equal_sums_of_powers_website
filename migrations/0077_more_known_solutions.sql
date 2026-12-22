-- 32 more known solutions for the new categories.
--
-- 27 were found by a second pass over the sources (22 December 2026), which
-- read what the first pass had skipped: signed lists of the system k = 1, 2, 3, 9
-- rearranged to positive terms, and three database lines.
--   * Andrew Bremner and Jean-Joël Delorme (11): Tables 2 and 3 of "On equal
--     sums of ninth powers", Math. Comp. 79 (2010), pp. 603-612, dated by the
--     day the editor received the manuscript, 3 March 2009.
--   * Seiji Tomita (11): listed on his page "On equal sums of ninth powers"
--     of 20 July 2010. The page names no finder, so these are credited by first
--     mention, with a note that says so.
--   * Jaroslaw Wroblewski: one (9, 5, 7) solution reported without a date in Tito
--     Piezas's updates of July 2010 (stored with the unknown-date value), and
--     two database lines of EulerNet of 2003; Fumitaka Yura: one line of 2000.
--   * Randy Ekl: the (7, 2, 8) solution of Table 10 of Math. Comp. 67 (1998). The
--     table prints "(61,53)=(63,42,35,32,29,28,27,6)", which is not an identity;
--     with 26 for 6 it is, and that form is stored.
--
-- 5 are the solutions migration 0076 held back. A search of the web for their
-- terms found no statement of who discovered them, so, as the site owner
-- decided, they are credited by first mention, each with a note:
--   * the smallest (8, 5, 5): Letac 1942, as Ekl reports;
--   * (7, 2, 7), (7, 3, 6), (9, 2, 11) and (9, 4, 8): the people whose personal
--     communications MathWorld cites (J. Glickman, S.-C. Lee, Z. Suimenbayeva).
--
-- Every identity was recomputed with exact integers and stored in the form the
-- site's verifier gives; lower exponents come from src/lib/multigrade.ts.
-- Inserts only, guarded by category and terms, with deterministic ids.

CREATE TABLE import_0077 (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL,
  contributor TEXT NOT NULL,
  left_terms TEXT NOT NULL,
  right_terms TEXT NOT NULL,
  discovered_at TEXT NOT NULL,
  also_exponents TEXT,
  source_url TEXT NOT NULL,
  date_note TEXT
);

INSERT INTO import_0077 VALUES
  ('known-7-2-7-126-44-109', '7-2-7', 'J. Glickman', '[126,44]', '[109,105,101,93,72,60,50]', '2026-07-24T00:00:00Z', NULL, 'https://mathworld.wolfram.com/DiophantineEquation7thPowers.html', 'A personal communication to MathWorld, which does not say who found it.'),
  ('known-7-2-8-61-53-63', '7-2-8', 'Randy Ekl', '[61,53]', '[63,42,35,32,29,28,27,26]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-7-3-6-119-66-62-116', '7-3-6', 'S.-C. Lee', '[119,66,62]', '[116,91,73,51,48,36]', '2022-07-16T00:00:00Z', NULL, 'https://mathworld.wolfram.com/DiophantineEquation7thPowers.html', 'A personal communication to MathWorld, which does not say who found it.'),
  ('known-8-5-5-43-20-11-10-1-41', '8-5-5', 'A. Letac', '[43,20,11,10,1]', '[41,35,32,28,5]', '1942-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', 'Published in Letac (1942) according to Ekl, Math. Comp. 67 (1998), p. 1312.'),
  ('known-9-2-11-76-70-73', '9-2-11', 'Z. Suimenbayeva', '[76,70]', '[73,71,60,55,55,45,37,33,24,15,8]', '2026-12-17T00:00:00Z', NULL, 'https://mathworld.wolfram.com/DiophantineEquation9thPowers.html', 'A personal communication to MathWorld, which does not say who found it.'),
  ('known-9-4-8-51-24-20-11-45', '9-4-8', 'Z. Suimenbayeva', '[51,24,20,11]', '[45,44,42,41,37,35,30,12]', '2026-12-17T00:00:00Z', NULL, 'https://mathworld.wolfram.com/DiophantineEquation9thPowers.html', 'A personal communication to MathWorld, which does not say who found it.'),
  ('known-9-5-7-1156-1025-965-921-291-1125', '9-5-7', 'Seiji Tomita', '[1156,1025,965,921,291]', '[1125,1081,996,865,131,116,44]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-5-7-14187-10945-9692-9157-7375-13825', '9-5-7', 'Andrew Bremner and Jean-Joël Delorme', '[14187,10945,9692,9157,7375]', '[13825,12037,11307,6812,4495,1788,1092]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-5-7-1800-1307-1217-1136-1015-1739', '9-5-7', 'Andrew Bremner and Jean-Joël Delorme', '[1800,1307,1217,1136,1015]', '[1739,1568,1368,785,583,261,171]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-5-7-232951931-168678401-154786818-146435931--225023305', '9-5-7', 'Andrew Bremner and Jean-Joël Delorme', '[232951931,168678401,154786818,146435931,134510017]', '[225023305,202780835,176607027,98441914,78165113,34102434,22242470]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-5-7-24520-19544-18405-16717-10499-23928', '9-5-7', 'Seiji Tomita', '[24520,19544,18405,16717,10499]', '[23928,21101,20136,14021,6115,2827,1557]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-5-7-26629-21890-21162-19149-9603-26026', '9-5-7', 'Seiji Tomita', '[26629,21890,21162,19149,9603]', '[26026,23285,22493,17026,5467,2741,1395]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-5-7-4927-3952-3147-3000-2807-4832', '9-5-7', 'Andrew Bremner and Jean-Joël Delorme', '[4927,3952,3147,3000,2807]', '[4832,4047,4027,2120,1927,805,75]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-5-7-541126-415401-342878-333993-319333-527601', '9-5-7', 'Andrew Bremner and Jean-Joël Delorme', '[541126,415401,342878,333993,319333]', '[527601,455078,428926,221793,207133,72523,39677]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-5-7-899-821-713-331-319-877', '9-5-7', 'Jaroslaw Wroblewski', '[899,821,713,331,319]', '[877,863,671,449,83,73,67]', '0001-01-01T00:00:00Z', ',1,3,5,7,', 'https://sites.google.com/view/tpiezas/updates-page-07-july', NULL),
  ('known-9-6-6-14272-11163-8533-8441-7256-1185-13865', '9-6-6', 'Seiji Tomita', '[14272,11163,8533,8441,7256,1185]', '[13865,12680,8848,6609,5739,3109]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-6-6-1629-1442-1211-1157-586-117-1610', '9-6-6', 'Seiji Tomita', '[1629,1442,1211,1157,586,117]', '[1610,1461,1325,1043,418,285]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-6-6-175511-154212-117995-105055-76243-12940-172939', '9-6-6', 'Andrew Bremner and Jean-Joël Delorme', '[175511,154212,117995,105055,76243,12940]', '[172939,159999,120567,99268,67884,21299]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-6-6-18943-15678-12363-11893-8985-470-18083', '9-6-6', 'Andrew Bremner and Jean-Joël Delorme', '[18943,15678,12363,11893,8985,470]', '[18083,17613,13223,9958,6190,3265]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-6-6-20157-14590-14327-11233-7675-3558-19993', '9-6-6', 'Seiji Tomita', '[20157,14590,14327,11233,7675,3558]', '[19993,16435,12318,11397,5830,5567]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-6-6-22875372856125011722630-2144930139886634-22743936423755344327842', '9-6-6', 'Andrew Bremner and Jean-Joël Delorme', '["22875372856125011722630","21449301398866340776666","16781116061381923831545","16462389629861590542927","7388891819632091442261","3692276744115746682563"]', '["22743936423755344327842","21580737831236008171454","17757024654750594094103","15486481036492920280369","6094256794743087891085","4986911769004750233739"]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-6-6-27443-24813-21798-20731-7973-1754-27141', '9-6-6', 'Seiji Tomita', '[27443,24813,21798,20731,7973,1754]', '[27141,25115,23059,19470,5645,4082]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-6-6-3245-2947-2265-2231-1252-444-3219', '9-6-6', 'Seiji Tomita', '[3245,2947,2265,2231,1252,444]', '[3219,2973,2503,1993,980,716]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-6-6-455-429-307-305-174-98-453', '9-6-6', 'Andrew Bremner and Jean-Joël Delorme', '[455,429,307,305,174,98]', '[453,431,331,281,150,122]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-6-6-487825971930557-358801103747676-29550381-456295433816476', '9-6-6', 'Andrew Bremner and Jean-Joël Delorme', '[487825971930557,358801103747676,295503813128476,292601097401919,289816488870881,2902715726557]', '[456295433816476,453392718089919,327034351242557,198009483059676,163694336414557,129024868182881]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-9-6-6-63560861593-59591479068-40208111671-3710-63297775068', '9-6-6', 'Seiji Tomita', '[63560861593,59591479068,40208111671,37102503172,30164654421,15677071397]', '[63297775068,59854565593,43914407671,33396207172,26458358421,19383367397]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-6-6-8219-7209-5286-4325-3930-961-8206', '9-6-6', 'Seiji Tomita', '[8219,7209,5286,4325,3930,961]', '[8206,7245,5299,4289,3881,1010]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-6-6-9679-7686-5761-5707-4717-990-9475', '9-6-6', 'Seiji Tomita', '[9679,7686,5761,5707,4717,990]', '[9475,8485,5911,4758,3918,1993]', '2010-07-20T00:00:00Z', ',1,3,', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html', 'First seen on Seiji Tomita''s page of 20 July 2010, which names no finder.'),
  ('known-9-6-6-991-842-643-626-501-63-978', '9-6-6', 'Andrew Bremner and Jean-Joël Delorme', '[991,842,643,626,501,63]', '[978,855,779,490,365,199]', '2009-03-03T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-09-02288-1', NULL),
  ('known-13-1-22-334-326', '13-1-22', 'Jaroslaw Wroblewski', '[334]', '[326,301,216,215,215,196,180,176,165,161,132,132,110,108,90,83,71,68,60,40,14,5]', '2003-02-21T00:00:00Z', NULL, 'http://euler.free.fr/database.txt', NULL),
  ('known-13-5-15-566-345-325-269-210-522', '13-5-15', 'Jaroslaw Wroblewski', '[566,345,325,269,210]', '[522,512,498,497,383,330,315,270,218,197,185,180,160,119,59]', '2003-04-22T00:00:00Z', NULL, 'http://euler.free.fr/database.txt', NULL),
  ('known-13-7-13-63-57-55-32-20-10-4-64', '13-7-13', 'Fumitaka Yura', '[63,57,55,32,20,10,4]', '[64,56,28,22,22,19,8,8,3,3,3,3,2]', '2000-11-19T00:00:00Z', ',1,', 'http://euler.free.fr/database.txt', NULL);

INSERT OR IGNORE INTO contributors (name) VALUES
  ('A. Letac'),
  ('Andrew Bremner and Jean-Joël Delorme'),
  ('Fumitaka Yura'),
  ('J. Glickman'),
  ('Jaroslaw Wroblewski'),
  ('Randy Ekl'),
  ('S.-C. Lee'),
  ('Seiji Tomita'),
  ('Z. Suimenbayeva');

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('Bremner and Delorme: On equal sums of ninth powers (Math. Comp. 2010)', 'https://doi.org/10.1090/S0025-5718-09-02288-1'),
  ('Tomita: On equal sums of ninth powers', 'http://www.maroon.dti.ne.jp/fermat/dioph77e.html'),
  ('Piezas: Updates Page 07: July, A Collection of Algebraic Identities', 'https://sites.google.com/view/tpiezas/updates-page-07-july'),
  ('Diophantine Equation--7th Powers', 'https://mathworld.wolfram.com/DiophantineEquation7thPowers.html'),
  ('Diophantine Equation--9th Powers', 'https://mathworld.wolfram.com/DiophantineEquation9thPowers.html');

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at, date_note, also_exponents)
SELECT i.id, i.category_id, c.id, i.left_terms, i.right_terms, NULL, i.discovered_at, i.date_note, i.also_exponents
FROM import_0077 i
JOIN contributors c ON c.name = i.contributor
WHERE EXISTS (SELECT 1 FROM categories g WHERE g.id = i.category_id)
  AND NOT EXISTS (
    SELECT 1 FROM submissions s
    WHERE s.category_id = i.category_id AND s.left_terms = i.left_terms AND s.right_terms = i.right_terms
  );

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT i.id, r.id, 'source'
FROM import_0077 i
JOIN submissions s ON s.id = i.id
JOIN resources r ON r.url = i.source_url;

DROP TABLE import_0077;
