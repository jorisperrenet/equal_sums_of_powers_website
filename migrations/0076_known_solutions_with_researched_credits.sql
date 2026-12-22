-- 51 known solutions that migration 0074 held back, now with their discoverers.
-- They are the first solutions on the site for 13 categories, among them
-- (8, 5, 5) with 20, (9, 6, 6) with 11 and (7, 4, 5) with 9.
--
-- The credit of each was looked up on 22 December 2026 by searching for its
-- terms and reading the page or paper that names the finder:
--   * Randy Ekl (30): rows of the tables of his own searches in Math. Comp.
--     67 (1998), Tables 4, 5 and 7, which mark the solutions published before;
--     dated 1996 like his other rows on the site (manuscript received 1996).
--   * L. J. Lander, T. R. Parkin and J. L. Selfridge (9): results of their own
--     computer searches in Math. Comp. 21 (1967), Table VII.
--   * Jaroslaw Wroblewski (4, 2009), Chen Shuwen (2000 and 2023), A. Letac (two
--     of 1942) and G. Palama (1950): stated on Chen Shuwen's eslpower.org pages
--     for the systems k = 1, 3, 5, 7; k = 1, 3, 5, 7, 9; and k = 2, 4, 6, 8.
--   * Peter Borwein, Petr Lisoněk and Colin Percival (2): "We found the two
--     solutions", Math. Comp. 72 (2003), p. 2069; the same page credits one
--     (8, 5, 5) solution to Letac "in the 1940s", which carries a date note.
-- A year without a day is stored as 1 January of that year.
--
-- Still held back, because no source says who found them: the smallest
-- (8, 5, 5) solution (Letac 1942 according to Ekl, Lander, Parkin and Selfridge
-- 1967 according to Piezas) and four solutions MathWorld cites as personal
-- communications, for (7, 2, 7), (7, 3, 6), (9, 2, 11) and (9, 4, 8).
--
-- Every identity was recomputed with exact integers and stored in the form the
-- site's verifier gives; lower exponents come from src/lib/multigrade.ts.
-- Inserts only, guarded by category and terms, with deterministic ids.

CREATE TABLE import_0076 (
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

INSERT INTO import_0076 VALUES
  ('known-7-1-9-62-59', '7-1-9', 'L. J. Lander, T. R. Parkin and J. L. Selfridge', '[62]', '[59,50,41,33,27,22,20,14,6]', '1967-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-1967-0222008-0', NULL),
  ('known-7-2-8-33-10-31', '7-2-8', 'L. J. Lander, T. R. Parkin and J. L. Selfridge', '[33,10]', '[31,28,20,15,15,7,6,5]', '1967-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-1967-0222008-0', NULL),
  ('known-7-4-5-104-96-60-14-102', '7-4-5', 'Randy Ekl', '[104,96,60,14]', '[102,95,81,57,23]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-7-4-5-111-102-40-29-112', '7-4-5', 'Randy Ekl', '[111,102,40,29]', '[112,96,82,55,21]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-7-4-5-113-102-86-23-120', '7-4-5', 'Randy Ekl', '[113,102,86,23]', '[120,81,58,55,10]', '1996-01-01T00:00:00Z', ',1,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-7-4-5-169-161-119-63-174', '7-4-5', 'A. Letac', '[169,161,119,63]', '[174,148,132,50,8]', '1942-01-01T00:00:00Z', ',1,3,5,', 'https://eslpower.org/k1357.htm', NULL),
  ('known-7-4-5-50-43-16-12-52', '7-4-5', 'L. J. Lander, T. R. Parkin and J. L. Selfridge', '[50,43,16,12]', '[52,29,26,11,3]', '1967-01-01T00:00:00Z', ',1,', 'https://doi.org/10.1090/S0025-5718-1967-0222008-0', NULL),
  ('known-7-4-5-81-58-19-9-77', '7-4-5', 'Randy Ekl', '[81,58,19,9]', '[77,68,56,48,2]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-7-4-5-87-74-69-40-82', '7-4-5', 'Randy Ekl', '[87,74,69,40]', '[82,79,75,25,9]', '1996-01-01T00:00:00Z', ',1,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-7-4-5-98-82-58-34-99', '7-4-5', 'A. Letac', '[98,82,58,34]', '[99,75,69,16,13]', '1942-01-01T00:00:00Z', ',1,3,5,', 'https://eslpower.org/k1357.htm', NULL),
  ('known-7-4-5-99-76-32-29-93', '7-4-5', 'Randy Ekl', '[99,76,32,29]', '[93,88,68,36,35]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-1-11-125-112', '8-1-11', 'L. J. Lander, T. R. Parkin and J. L. Selfridge', '[125]', '[112,106,96,93,92,70,66,44,44,18,14]', '1967-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-1967-0222008-0', NULL),
  ('known-8-1-12-65-63', '8-1-12', 'L. J. Lander, T. R. Parkin and J. L. Selfridge', '[65]', '[63,52,44,34,30,26,24,24,24,10,8,8]', '1967-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-1967-0222008-0', NULL),
  ('known-8-2-9-27-11-24', '8-2-9', 'L. J. Lander, T. R. Parkin and J. L. Selfridge', '[27,11]', '[24,24,20,20,17,16,8,7,2]', '1967-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-1967-0222008-0', NULL),
  ('known-8-3-8-50-17-8-47', '8-3-8', 'L. J. Lander, T. R. Parkin and J. L. Selfridge', '[50,17,8]', '[47,40,38,38,16,16,12,6]', '1967-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-1967-0222008-0', NULL),
  ('known-8-4-6-47-29-12-5-45', '8-4-6', 'Randy Ekl', '[47,29,12,5]', '[45,40,30,26,23,3]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-4-7-35-20-11-6-34', '8-4-7', 'L. J. Lander, T. R. Parkin and J. L. Selfridge', '[35,20,11,6]', '[34,28,22,22,16,9,7]', '1967-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-1967-0222008-0', NULL),
  ('known-8-5-5-104-73-36-17-3-103', '8-5-5', 'Randy Ekl', '[104,73,36,17,3]', '[103,78,68,11,9]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-104-78-69-62-9-103', '8-5-5', 'Randy Ekl', '[104,78,69,62,9]', '[103,86,58,11,8]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-116-59-46-15-3-108', '8-5-5', 'Randy Ekl', '[116,59,46,15,3]', '[108,101,88,45,1]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-116-92-79-33-25-113', '8-5-5', 'Randy Ekl', '[116,92,79,33,25]', '[113,103,60,44,31]', '1996-01-01T00:00:00Z', ',1s,2,4,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-121-109-71-70-40-120', '8-5-5', 'Randy Ekl', '[121,109,71,70,40]', '[120,104,99,75,61]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-125-77-48-37-26-123', '8-5-5', 'Randy Ekl', '[125,77,48,37,26]', '[123,97,71,10,2]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-127-43-26-10-3-123', '8-5-5', 'Randy Ekl', '[127,43,26,10,3]', '[123,105,69,42,14]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-23750-20667-20449-11857-436-23738', '8-5-5', 'A. Letac', '[23750,20667,20449,11857,436]', '[23738,20885,20231,11881,12]', '1942-01-01T00:00:00Z', ',1s,2,4,6,', 'https://doi.org/10.1090/S0025-5718-02-01504-1', 'Found in the 1940s according to Borwein, Lisoněk and Percival (2003); 1942 is the year of Letac''s paper.'),
  ('known-8-5-5-313-301-188-100-99-308', '8-5-5', 'Peter Borwein, Petr Lisoněk and Colin Percival', '[313,301,188,100,99]', '[308,307,180,131,71]', '2000-01-01T00:00:00Z', ',1s,2,4,6,', 'https://doi.org/10.1090/S0025-5718-02-01504-1', NULL),
  ('known-8-5-5-45-36-27-13-8-42', '8-5-5', 'Randy Ekl', '[45,36,27,13,8]', '[42,41,35,9,6]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-4827-4463-4017-3598-517-4787', '8-5-5', 'Chen Shuwen', '[4827,4463,4017,3598,517]', '[4787,4567,3783,3773,498]', '2023-01-01T00:00:00Z', ',1s,2,4,6,', 'https://eslpower.org/k2468.htm', NULL),
  ('known-8-5-5-515-452-366-189-103-508', '8-5-5', 'Peter Borwein, Petr Lisoněk and Colin Percival', '[515,452,366,189,103]', '[508,471,331,245,18]', '2000-01-01T00:00:00Z', ',1s,2,4,6,', 'https://doi.org/10.1090/S0025-5718-02-01504-1', NULL),
  ('known-8-5-5-529393533005-432967471212-338027122801-1-527907819623', '8-5-5', 'G. Palama', '[529393533005,432967471212,338027122801,189880696822,133225698289]', '[527907819623,441746154196,308520455907,243086774390,87647378809]', '1950-01-01T00:00:00Z', ',1s,2,4,6,', 'https://eslpower.org/k2468.htm', NULL),
  ('known-8-5-5-65-59-48-37-7-63', '8-5-5', 'Randy Ekl', '[65,59,48,37,7]', '[63,63,31,15,6]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-75-47-39-26-6-67', '8-5-5', 'Randy Ekl', '[75,47,39,26,6]', '[67,67,62,20,11]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-86-41-36-32-29-77', '8-5-5', 'Randy Ekl', '[86,41,36,32,29]', '[77,76,71,42,28]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-92-74-55-50-37-90', '8-5-5', 'Randy Ekl', '[92,74,55,50,37]', '[90,81,10,4,3]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-93-65-65-41-13-81', '8-5-5', 'Randy Ekl', '[93,65,65,41,13]', '[81,81,79,75,45]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-94-86-71-60-19-93', '8-5-5', 'Randy Ekl', '[94,86,71,60,19]', '[93,90,32,18,9]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-8-5-5-96-36-33-31-24-89', '8-5-5', 'Randy Ekl', '[96,36,33,31,24]', '[89,87,28,14,14]', '1996-01-01T00:00:00Z', ',1s,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-9-3-9-38-38-3-41', '9-3-9', 'Randy Ekl', '[38,38,3]', '[41,23,20,20,18,13,13,12,9]', '1996-01-01T00:00:00Z', ',3,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-9-5-7-1325-1115-1111-689-365-1319', '9-5-7', 'Jaroslaw Wroblewski', '[1325,1115,1111,689,365]', '[1319,1177,1037,731,305,23,13]', '2009-01-01T00:00:00Z', ',1,3,5,7,', 'https://eslpower.org/k13579.htm', NULL),
  ('known-9-5-7-35-26-15-15-12-33', '9-5-7', 'Randy Ekl', '[35,26,15,15,12]', '[33,32,24,16,14,8,6]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-9-6-6-1293-1167-995-679-399-57-1279', '9-6-6', 'Jaroslaw Wroblewski', '[1293,1167,995,679,399,57]', '[1279,1205,925,767,299,115]', '2009-01-01T00:00:00Z', ',1,3,5,7,', 'https://eslpower.org/k13579.htm', NULL),
  ('known-9-6-6-23-18-14-13-13-1-22', '9-6-6', 'L. J. Lander, T. R. Parkin and J. L. Selfridge', '[23,18,14,13,13,1]', '[22,21,15,10,9,5]', '1967-01-01T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-1967-0222008-0', NULL),
  ('known-9-6-6-31-23-21-14-9-2-29', '9-6-6', 'Randy Ekl', '[31,23,21,14,9,2]', '[29,29,15,11,10,6]', '1996-01-01T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-9-6-6-323-289-269-173-91-7-313', '9-6-6', 'Chen Shuwen', '[323,289,269,173,91,7]', '[313,311,247,193,59,29]', '2000-01-01T00:00:00Z', ',1,3,5,7,', 'https://eslpower.org/k13579.htm', NULL),
  ('known-9-6-6-407-347-341-181-163-23-403', '9-6-6', 'Jaroslaw Wroblewski', '[407,347,341,181,163,23]', '[403,371,311,221,119,37]', '2009-01-01T00:00:00Z', ',1,3,5,7,', 'https://eslpower.org/k13579.htm', NULL),
  ('known-9-6-6-463-391-335-217-161-43-461', '9-6-6', 'Jaroslaw Wroblewski', '[463,391,335,217,161,43]', '[461,403,287,283,91,85]', '2009-01-01T00:00:00Z', ',1,3,5,7,', 'https://eslpower.org/k13579.htm', NULL),
  ('known-9-6-6-48-39-23-15-13-12-46', '9-6-6', 'Randy Ekl', '[48,39,23,15,13,12]', '[46,44,27,27,27,9]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-9-6-6-50-39-35-13-10-7-47', '9-6-6', 'Randy Ekl', '[50,39,35,13,10,7]', '[47,47,22,22,12,4]', '1996-01-01T00:00:00Z', ',1,3,', 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-9-6-6-60-18-17-16-15-15-54', '9-6-6', 'Randy Ekl', '[60,18,17,16,15,15]', '[54,52,48,47,46,14]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-9-6-6-70-44-36-33-19-4-64', '9-6-6', 'Randy Ekl', '[70,44,36,33,19,4]', '[64,63,57,47,22,13]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL),
  ('known-9-6-6-70-48-26-25-23-18-68', '9-6-6', 'Randy Ekl', '[70,48,26,25,23,18]', '[68,58,50,46,41,7]', '1996-01-01T00:00:00Z', NULL, 'https://doi.org/10.1090/S0025-5718-98-00979-X', NULL);

INSERT OR IGNORE INTO contributors (name) VALUES
  ('A. Letac'),
  ('Chen Shuwen'),
  ('G. Palama'),
  ('Jaroslaw Wroblewski'),
  ('L. J. Lander, T. R. Parkin and J. L. Selfridge'),
  ('Peter Borwein, Petr Lisoněk and Colin Percival'),
  ('Randy Ekl');

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('Chen Shuwen, Non-negative integer solutions of the system (k = 1, 3, 5, 7)', 'https://eslpower.org/k1357.htm'),
  ('Chen Shuwen, Non-negative integer solutions of the system (k = 1, 3, 5, 7, 9)', 'https://eslpower.org/k13579.htm'),
  ('Chen Shuwen, Non-negative integer solutions of the system (k = 2, 4, 6, 8)', 'https://eslpower.org/k2468.htm');

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at, date_note, also_exponents)
SELECT i.id, i.category_id, c.id, i.left_terms, i.right_terms, NULL, i.discovered_at, i.date_note, i.also_exponents
FROM import_0076 i
JOIN contributors c ON c.name = i.contributor
WHERE EXISTS (SELECT 1 FROM categories g WHERE g.id = i.category_id)
  AND NOT EXISTS (
    SELECT 1 FROM submissions s
    WHERE s.category_id = i.category_id AND s.left_terms = i.left_terms AND s.right_terms = i.right_terms
  );

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT i.id, r.id, 'source'
FROM import_0076 i
JOIN submissions s ON s.id = i.id
JOIN resources r ON r.url = i.source_url;

DROP TABLE import_0076;
