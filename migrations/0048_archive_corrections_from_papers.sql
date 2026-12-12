-- Archive corrections established by papers read in full (December 2026), as
-- collected in .research/ARCHIVE_CORRECTIONS.md; the status of every entry is
-- in .research/ARCHIVE_CORRECTIONS_APPLIED.md. Per-paper records with the
-- pages quoted below: .research/library/papers/*.md.
--
-- What this does:
--   * credits: 63 rows move to the first documented discoverer (Lander and
--     Parkin; Lander, Parkin and Selfridge; Sastry; Subba Rao; Moessner;
--     Brudno; Elkies; Ekl; Resta; Resta and Brisse; Choudhry and Wróblewski).
--     Where the earlier credit was a rediscovery or the person who entered the
--     row, date_note keeps that name and date;
--   * dates: 7 further rows keep their contributor and get the year of the
--     paper instead of a placeholder or the day of entry on the site;
--   * date_note on every corrected row names the paper and the page;
--   * the paper is attached to each corrected row as 'source', and as 'tool'
--     (the column the tables show) when the row has no tool link;
--   * References: 25 papers that were read in full;
--   * search coverage: the wording of the (6,1,6) claim of 730000 and five
--     historical claims taken from the papers.
--
-- Dates follow the convention of the data: a year alone is stored as 1 January
-- of that year. The year is the one the corrections file gives: the year of
-- publication, or the year the manuscript was received when the file says so
-- (Ekl 1998, received 30 September 1996; Resta and Meyrignac 2003, received
-- 24 May 1999). The note carries the full dates.
--
-- Nothing is deleted or dropped. Rows are located by category and identity
-- key (or stored terms), never by id, and every UPDATE is guarded by the old
-- contributor or the old date, so a row that is absent or already corrected
-- is left alone and the file can be applied twice. Existing tool links are
-- not changed. The site version is bumped by hand at the end because the
-- cache trigger on submissions does not watch date_note.

-- 1. Contributors. The first five are new; the others exist already and are
--    listed so that no statement below can meet a missing name.

INSERT OR IGNORE INTO contributors (name) VALUES
  ('Giovanni Resta'),
  ('Giovanni Resta and Edward Brisse'),
  ('S. Sastry'),
  ('K. Subba Rao'),
  ('Alfred Moessner'),
  ('Randy Ekl'),
  ('Noam Elkies'),
  ('Simcha Brudno'),
  ('L. J. Lander and T. R. Parkin'),
  ('L. J. Lander, T. R. Parkin and J. L. Selfridge'),
  ('Choudhry and Wroblewski'),
  ('D.J. Bernstein'),
  ('Resta and Meyrignac 2003');

-- 2. References: papers read in full that the list did not have. Already
--    present under these or other addresses and therefore not repeated:
--    Lander, Parkin and Selfridge (1967), Rose and Brudno (1973), Bernstein
--    (2001, the author's copy), Resta and Meyrignac (2003), MacLeod (2017).

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('Lander and Parkin: Counterexample to Euler''s conjecture on sums of like powers (Bull. Amer. Math. Soc. 1966)', 'https://doi.org/10.1090/S0002-9904-1966-11654-3'),
  ('Lander and Parkin: A counterexample to Euler''s sum of powers conjecture (Math. Comp. 1967)', 'https://doi.org/10.1090/S0025-5718-1967-0220669-3'),
  ('Lander: Three thirteens (Math. Comp. 1973)', 'https://doi.org/10.1090/S0025-5718-1973-0325531-6'),
  ('Brudno: Triples of sixth powers with equal sums (Math. Comp. 1976)', 'https://doi.org/10.1090/S0025-5718-1976-0406923-6'),
  ('Zajta: Solutions of the Diophantine equation A^4+B^4=C^4+D^4 (Math. Comp. 1983)', 'https://doi.org/10.1090/S0025-5718-1983-0717709-0'),
  ('Elkies: On A^4+B^4+C^4=D^4 (Math. Comp. 1988)', 'https://doi.org/10.1090/S0025-5718-1988-0930224-9'),
  ('Smyth: Ideal 9th-order multigrades and Letac''s elliptic curve (Math. Comp. 1991)', 'https://doi.org/10.1090/S0025-5718-1991-1094960-9'),
  ('Delorme: On the Diophantine equation x1^6+x2^6+x3^6=y1^6+y2^6+y3^6 (Math. Comp. 1992)', 'https://doi.org/10.1090/S0025-5718-1992-1134725-3'),
  ('Ekl: Equal sums of four seventh powers (Math. Comp. 1996)', 'https://doi.org/10.1090/S0025-5718-96-00768-5'),
  ('Ekl: New results in equal sums of like powers (Math. Comp. 1998)', 'https://doi.org/10.1090/S0025-5718-98-00979-X'),
  ('Borwein, Lisoněk and Percival: Computational investigations of the Prouhet-Tarry-Escott problem (Math. Comp. 2003)', 'https://doi.org/10.1090/S0025-5718-02-01504-1'),
  ('Elsenhans and Jahnel: The Diophantine equation x^4+2y^4=z^4+4w^4 (Math. Comp. 2006)', 'https://doi.org/10.1090/S0025-5718-05-01805-3'),
  ('Bremner and Delorme: On equal sums of ninth powers (Math. Comp. 2010)', 'https://doi.org/10.1090/S0025-5718-09-02288-1'),
  ('Choudhry and Wróblewski: Ideal solutions of the Tarry-Escott problem of degree eleven with applications to sums of thirteenth powers (Hardy-Ramanujan J. 2008)', 'https://doi.org/10.46298/hrj.2008.161'),
  ('Bremner, Choudhry and Ulas: Constructions of diagonal quartic and sextic surfaces with infinitely many rational points (arXiv:1402.4583)', 'https://arxiv.org/abs/1402.4583'),
  ('Frolov: Égalités à deux degrés (Bull. Soc. Math. France 1889)', 'http://www.numdam.org/item/BSMF_1889__17__69_1.pdf'),
  ('Frolov: Égalités à deux et à trois degrés (Bull. Soc. Math. France 1892)', 'http://www.numdam.org/item/BSMF_1892__20__69_1.pdf'),
  ('Norrie: On the algebraical solution of indeterminate cubic and quartic equations (University of St Andrews Memorial Volume 1911)', 'https://archive.org/details/universityofsain00univrich'),
  ('Moessner: Einige numerische Identitäten (Proc. Indian Acad. Sci. Sect. A 1939)', 'https://doi.org/10.1007/BF03170454'),
  ('Moessner: Due sistemi diofantei (Boll. Un. Mat. Ital. 1951)', 'http://www.bdim.eu/item?id=BUMI_1951_3_6_2_117_0'),
  ('Moessner: Sopra alcune equazioni diofantee (Boll. Un. Mat. Ital. 1951)', 'http://www.bdim.eu/item?id=BUMI_1951_3_6_4_318_0'),
  ('Sinha: A relation between the coefficients and roots of two equations and its application to Diophantine problems (J. Res. Nat. Bur. Standards 1970)', 'https://doi.org/10.6028/jres.074B.002'),
  ('Brudno and Kaplansky: Equal sums of sixth powers (J. Number Theory 1974)', 'https://doi.org/10.1016/0022-314X(74)90036-5'),
  ('Bremner: A geometric approach to equal sums of fifth powers (J. Number Theory 1981)', 'https://doi.org/10.1016/0022-314X(81)90019-6'),
  ('Kuwata: Equal sums of sixth powers and quadratic line complexes (Rocky Mountain J. Math. 2007)', 'https://doi.org/10.1216/rmjm/1181068763');

-- 3. Credits, dates and notes.

-- (6,2,5): the smallest solution, Resta and (independently) Brisse, 1999.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Giovanni Resta and Edward Brisse'),
    tool_text = NULL,
    discovered_at = '1999-01-01T00:00:00Z',
    date_note = 'Found by Resta and, independently, by E. Brisse: Resta and Meyrignac, Math. Comp. 72 (2003), pp. 1053–1054 (manuscript received 24 May 1999). Previously credited to Greg Childers, the name in the BOINC list of 2011.'
WHERE category_id = '6-2-5' AND identity_key = '1117,770=1092,861,602,212,84'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Greg Childers'));

-- (6,2,5): the next four, Resta, 1999.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Giovanni Resta'),
    tool_text = NULL,
    discovered_at = '1999-01-01T00:00:00Z',
    date_note = 'Found by Resta''s first program: Resta and Meyrignac, Math. Comp. 72 (2003), p. 1054 (manuscript received 24 May 1999). Previously credited to Greg Childers, 6 June 2002, the name in the BOINC list of 2011.'
WHERE category_id = '6-2-5' AND identity_key IN (
    '2041,691=1893,1468,1407,1302,1246',
    '2441,752=2184,2096,1484,1266,1239',
    '2827,151=2653,2296,1488,1281,390',
    '2959,2470=2954,2481,850,798,420')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Greg Childers'));

-- (7,4,4): the second solution is Ekl's (1996).
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Randy Ekl'),
    tool_text = NULL,
    discovered_at = '1996-01-01T00:00:00Z',
    date_note = 'Printed as the second smallest solution in Ekl, Math. Comp. 65 (1996), p. 1755 (manuscript received 10 May 1995). Previously credited to Jarosław Wróblewski with a placeholder date.'
WHERE category_id = '7-4-4' AND identity_key = '194,150,105,23=192,152,132,38'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Jarosław Wróblewski', 'Jaroslaw Wroblewski'));

-- (7,4,4): the first solution, date only.
UPDATE submissions
SET discovered_at = '1996-01-01T00:00:00Z',
    date_note = 'Printed as the smallest solution in Ekl, Math. Comp. 65 (1996), p. 1755 (manuscript received 10 May 1995, published October 1996). The date shown before, 2006, was a placeholder.'
WHERE category_id = '7-4-4' AND identity_key = '149,123,14,10=146,129,90,15'
  AND discovered_at = '2006-01-01T00:00:00Z';

-- (7,4,4): the third solution is Ekl's (1998, received 1996); Lau 1999 is a rediscovery.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Randy Ekl'),
    tool_text = NULL,
    discovered_at = '1996-01-01T00:00:00Z',
    date_note = 'Printed in Ekl, Math. Comp. 67 (1998), Table 3, p. 1311 (manuscript received 30 September 1996). Rediscovered by Michael Lau on 12 May 1999 (Meyrignac''s AVL results page), to whom it was credited before.'
WHERE category_id = '7-4-4' AND identity_key = '354,112,52,19=343,281,46,35'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Michael Lau'));

-- (7,3,5): date only.
UPDATE submissions
SET discovered_at = '1996-01-01T00:00:00Z',
    date_note = 'Printed in Ekl, Math. Comp. 67 (1998), Table 1, p. 1310, marked New (manuscript received 30 September 1996). Ekl is the sole author; Sakellariou''s name is from Meyrignac''s records page. The date shown before, 2006, was a placeholder.'
WHERE category_id = '7-3-5' AND identity_key = '96,41,17=86,77,77,68,56'
  AND discovered_at = '2006-01-01T00:00:00Z';

-- (4,1,3): the 70-digit solution is Elkies's second solution (1988).
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Noam Elkies'),
    tool_text = NULL,
    discovered_at = '1988-01-01T00:00:00Z',
    date_note = 'Printed in full as the second solution in Elkies, Math. Comp. 51 (1988), p. 833 (manuscript received 14 October 1987). Previously credited to M. A. Fajjal, 31 May 2009.'
WHERE category_id = '4-1-3' AND left_terms = '["9161781830035436847832452398267266038227002962257243662070370888722169"]'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('M. A. Fajjal'));

-- (5,1,5): z = 72 and 94 are Lander and Parkin's.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'L. J. Lander and T. R. Parkin'),
    tool_text = NULL,
    discovered_at = '1967-01-01T00:00:00Z',
    date_note = 'Found by Lander and Parkin: Math. Comp. 21 (1967), Table 2, p. 102 (manuscript received 30 June 1966). Previously credited to Lander, Parkin and Selfridge, whose survey of 1967 lists it.'
WHERE category_id = '5-1-5' AND identity_key IN (
    '72=67,47,46,43,19',
    '94=84,79,37,23,21')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('L. J. Lander, T. R. Parkin and J. L. Selfridge'));

-- (5,1,5): z = 107 is Sastry's (1934).
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'S. Sastry'),
    tool_text = NULL,
    discovered_at = '1934-01-01T00:00:00Z',
    date_note = 'The case u = 2, v = 1 of Sastry''s identity of 1934; so credited in Lander and Parkin, Math. Comp. 21 (1967), p. 102, and in Lander, Parkin and Selfridge (1967), Table III, p. 449. Previously credited to the latter.'
WHERE category_id = '5-1-5' AND identity_key = '107=100,80,57,43,7'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('L. J. Lander, T. R. Parkin and J. L. Selfridge'));

-- (5,2,4): the smallest is Subba Rao's (1934).
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'K. Subba Rao'),
    tool_text = NULL,
    discovered_at = '1934-01-01T00:00:00Z',
    date_note = 'Credited to Subba Rao (1934) in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table IV, p. 450, to whom it was credited before.'
WHERE category_id = '5-2-4' AND identity_key = '29,3=28,20,10,4'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('L. J. Lander, T. R. Parkin and J. L. Selfridge'));

-- (5,2,4): the second comes from Sastry's identity (1934).
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'S. Sastry'),
    tool_text = NULL,
    discovered_at = '1934-01-01T00:00:00Z',
    date_note = 'Derived from Sastry''s identity of 1934 in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table IV, p. 450, to whom it was credited before.'
WHERE category_id = '5-2-4' AND identity_key = '38,12=37,25,13,5'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('L. J. Lander, T. R. Parkin and J. L. Selfridge'));

-- (5,2,4): Moessner's example of 1951.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Alfred Moessner'),
    tool_text = NULL,
    discovered_at = '1951-01-01T00:00:00Z',
    date_note = 'Example x = 2, y = 1 in Moessner, Boll. Un. Mat. Ital. (3) 6 (1951), p. 117, printed with signs as a solution of the system k = 1, 5. Previously credited to Seiji Tomita, 2 March 2012, whose page lists it.'
WHERE category_id = '5-2-4' AND identity_key = '10971,8677=11566,4036,2304,1742'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Seiji Tomita'));

-- (5,3,2; +1): the smallest is in the survey of 1967.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'),
    tool_text = NULL,
    discovered_at = '1967-01-01T00:00:00Z',
    date_note = 'No. 7 of Table VI of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 452, the 45 primitive (5,3,3) solutions with sum up to 8·10^12. Previously credited to Duncan Moore, 3 July 2026.'
WHERE category_id = '5-3-2-pm1' AND identity_key = '123,47,38=118,89,1'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Duncan Moore'));

-- (6,3,3): the smallest is Subba Rao's (1934).
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'K. Subba Rao'),
    tool_text = NULL,
    discovered_at = '1934-01-01T00:00:00Z',
    date_note = 'Subba Rao, J. London Math. Soc. 9 (1934), 172–173, as cited in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table IX, p. 456. Previously credited to Jarosław Wróblewski with the placeholder date 2006.'
WHERE category_id = '6-3-3' AND identity_key = '23,15,10=22,19,3'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Jarosław Wróblewski', 'Jaroslaw Wroblewski'));

-- (6,3,3): the other solutions of Table IX of the survey of 1967.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'),
    tool_text = NULL,
    discovered_at = '1967-01-01T00:00:00Z',
    date_note = 'In Table IX of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456: the ten primitive solutions with sum up to 2.5·10^14. Previously credited to Jarosław Wróblewski with the placeholder date 2006.'
WHERE category_id = '6-3-3' AND identity_key IN (
    '67,37,36=65,52,15',
    '74,47,33=73,54,23',
    '81,43,32=80,55,3',
    '81,50,37=78,65,11',
    '138,62,25=135,92,82',
    '136,113,51=129,125,40',
    '230,121,111=225,169,26',
    '245,142,75=243,163,14')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Jarosław Wróblewski', 'Jaroslaw Wroblewski'));

-- (6,3,2; +1): no. 8 of the same Table IX.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'),
    tool_text = NULL,
    discovered_at = '1967-01-01T00:00:00Z',
    date_note = 'No. 8 of Table IX of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456. Previously credited to Jarosław Wróblewski with the placeholder date 2006.'
WHERE category_id = '6-3-2-pm1' AND identity_key = '147,92,71=133,132,1'
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Jarosław Wróblewski', 'Jaroslaw Wroblewski'));

-- (6,3,3): members of Brudno's family printed in 1976 and not in the 1967 table.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Simcha Brudno'),
    tool_text = NULL,
    discovered_at = '1976-01-01T00:00:00Z',
    date_note = 'Printed in Brudno, Math. Comp. 30 (1976), Table 1, p. 647: the members of his family with terms below 1000 (manuscript received 28 July 1975). Previously credited to Jarosław Wróblewski with the placeholder date 2006.'
WHERE category_id = '6-3-3' AND identity_key IN (
    '249,148,103=243,188,11',
    '276,169,65=275,179,36',
    '326,243,107=311,282,23',
    '372,271,127=356,317,27',
    '528,293,271=512,409,93',
    '775,431,426=729,655,86',
    '891,590,389=831,775,46')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Jarosław Wróblewski', 'Jaroslaw Wroblewski'));

-- (6,3,4): nos. 1 and 3 of Table X of the survey of 1967.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'),
    tool_text = NULL,
    discovered_at = '1967-01-01T00:00:00Z',
    date_note = 'In Table X of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456: the five primitive solutions with sum up to 2.9·10^12. Credited before to Resta and Waldby, who noticed that it also holds for squares (Piezas, 22 February 2010).'
WHERE category_id = '6-3-4' AND identity_key IN (
    '73,58,41=70,65,32,15',
    '85,74,61=87,71,56,26')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Giovanni Resta and James Waldby'));

-- (6,3,4): nos. 2, 4 and 5 of Table X.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'),
    tool_text = NULL,
    discovered_at = '1967-01-01T00:00:00Z',
    date_note = 'In Table X of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456: the five primitive solutions with sum up to 2.9·10^12. Previously credited to Jarosław Wróblewski, 6 December 2026.'
WHERE category_id = '6-3-4' AND identity_key IN (
    '85,62,61=83,69,56,52',
    '90,88,11=92,78,74,21',
    '95,83,26=101,28,24,23')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Jarosław Wróblewski', 'Jaroslaw Wroblewski'));

-- (6,3,4): nos. 12 and 23 of Ekl's Table 2.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Randy Ekl'),
    tool_text = NULL,
    discovered_at = '1996-01-01T00:00:00Z',
    date_note = 'In Table 2 of Ekl, Math. Comp. 67 (1998), p. 1311: the 28 smallest primitive solutions (manuscript received 30 September 1996). Credited before to Resta and Waldby, who noticed that it also holds for squares (Piezas, 22 February 2010).'
WHERE category_id = '6-3-4' AND identity_key IN (
    '218,167,29=224,107,102,65',
    '351,265,221=336,309,169,73')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Giovanni Resta and James Waldby'));

-- (6,3,4): nos. 6 and 7 of Ekl's Table 2.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Randy Ekl'),
    tool_text = NULL,
    discovered_at = '1996-01-01T00:00:00Z',
    date_note = 'In Table 2 of Ekl, Math. Comp. 67 (1998), p. 1311: the 28 smallest primitive solutions (manuscript received 30 September 1996). Previously credited to Jarosław Wróblewski, 6 December 2026.'
WHERE category_id = '6-3-4' AND identity_key IN (
    '130,44,23=119,108,86,38',
    '125,114,38=126,104,93,68')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Jarosław Wróblewski', 'Jaroslaw Wroblewski'));

-- (6,3,4): nos. 8-11, 13-22 and 24-28 of Ekl's Table 2.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Randy Ekl'),
    tool_text = NULL,
    discovered_at = '1996-01-01T00:00:00Z',
    date_note = 'In Table 2 of Ekl, Math. Comp. 67 (1998), p. 1311: the 28 smallest primitive solutions (manuscript received 30 September 1996). Previously credited to Aleksandr, 8 December 2026.'
WHERE category_id = '6-3-4' AND identity_key IN (
    '205,113,18=198,148,133,39',
    '211,123,34=210,134,73,39',
    '212,164,103=217,130,114,8',
    '222,34,25=217,156,96,68',
    '226,110,17=224,143,72,34',
    '244,123,112=238,180,91,72',
    '241,172,156=246,145,132,56',
    '257,155,6=252,181,143,114',
    '265,147,12=231,221,210,114',
    '260,218,185=276,152,112,25',
    '305,85,66=273,267,172,122',
    '312,241,33=315,228,99,2',
    '331,234,59=306,294,151,95',
    '332,243,43=338,177,168,95',
    '365,137,126=360,234,175,133',
    '360,265,200=336,318,212,169',
    '348,325,36=357,276,276,82',
    '373,288,104=363,292,266,120',
    '386,113,62=378,260,209,88')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Aleksandr'));

-- (10,6,6): three solutions are joint results of Choudhry and Wróblewski.
UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Choudhry and Wroblewski'),
    tool_text = NULL,
    date_note = 'Printed as a joint result in Choudhry and Wróblewski, Hardy–Ramanujan J. 31 (2008), pp. 7–8. Previously credited to Jarosław Wróblewski alone, with the same date.'
WHERE category_id = '10-6-6' AND identity_key IN (
    '1511,1138,1075,700,622,107=1510,1180,953,886,413,293',
    '14770,12638,11632,7115,7043,929=14693,13165,10112,9718,4054,3455',
    '23742,18687,18372,12734,9611,349=23708,19653,16426,14714,7713,3309')
  AND contributor_id IN (SELECT id FROM contributors WHERE name IN ('Jarosław Wróblewski', 'Jaroslaw Wroblewski'));

-- (10,6,6): Broadhurst's solution, date only.
UPDATE submissions
SET discovered_at = '2007-01-01T00:00:00Z',
    date_note = 'Found by Broadhurst in 2007 (NMBRTHRY posting of September 2007), as cited in Choudhry and Wróblewski, Hardy–Ramanujan J. 31 (2008), p. 2. The date shown before, 22 November 2026, was the date of entry on this site.'
WHERE category_id = '10-6-6' AND identity_key = '2058,1896,1618,1109,891,257=2037,1947,1514,1294,639,472'
  AND discovered_at >= '2026-01-01';

-- (10,6,6): the four large solutions of the 2008 paper, date only.
UPDATE submissions
SET discovered_at = '2008-01-01T00:00:00Z',
    date_note = 'Printed in Choudhry and Wróblewski, Hardy–Ramanujan J. 31 (2008), pp. 6–8 (received 31 March 2008). The date shown before, 22 November 2026, was the date of entry on this site.'
WHERE category_id = '10-6-6' AND identity_key IN (
    '1019171,774217,712866,447858,428496,102257=1018599,795069,652598,570049,264662,224448',
    '11603875,8959475,7853834,5070974,4404977,1984396=11601341,9033773,7641076,5725910,3305329,2713630',
    '22263723,19802832,17523186,11318686,10177351,2111827=22095904,20464122,15829981,14318021,6084678,5604633',
    '107581333,80295173,77895430,52219540,43290994,4600567=107505355,84106267,66766060,65824631,30945298,18205658')
  AND discovered_at >= '2026-01-01';

-- (5,2,4): Moessner's example, for a database that does not hold it yet (the
-- local one has it from Tomita's page, and the statement above re-credits it).
-- 10971^5 + 8677^5 = 11566^5 + 4036^5 + 2304^5 + 1742^5 was checked with exact
-- integers; it is primitive and also holds for first powers. max_term and
-- identity_key are filled by the insert triggers, as for a row entered on the site.
INSERT INTO submissions (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at, date_note)
SELECT 'moessner-1951-524-10971-8677', '5-2-4', c.id, '[10971,8677]', '[11566,4036,2304,1742]', NULL,
       '1951-01-01T00:00:00Z', 'Example x = 2, y = 1 in Moessner, Boll. Un. Mat. Ital. (3) 6 (1951), p. 117, printed with signs as a solution of the system k = 1, 5.'
FROM contributors c
WHERE c.name = 'Alfred Moessner'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '5-2-4')
  AND NOT EXISTS (SELECT 1 FROM submissions WHERE category_id = '5-2-4' AND identity_key = '10971,8677=11566,4036,2304,1742');

-- (5,2,3) and its (5,5; 0) form: Scher and Seidl's solution. The year 1996 now
-- rests on a paper; a date already in 1996 is kept.
UPDATE submissions
SET discovered_at = CASE WHEN discovered_at LIKE '1996-%' THEN discovered_at ELSE '1996-01-01T00:00:00Z' END,
    date_note = 'Unpublished. Ekl, Math. Comp. 67 (1998), Table 1, p. 1310, cites personal correspondence of Scher and Seidl dated 19 September 1996; the Sandia project page is dated 8 January 1997. Dated 1997 in Meyrignac''s records.'
WHERE ((category_id = '5-2-3' AND identity_key = '14132,220=14068,6237,5027')
    OR (category_id = '5-5-n' AND identity_key = '14132,-14068,-6237,-5027,220=0'))
  AND date_note IS NOT 'Unpublished. Ekl, Math. Comp. 67 (1998), Table 1, p. 1310, cites personal correspondence of Scher and Seidl dated 19 September 1996; the Sandia project page is dated 8 January 1997. Dated 1997 in Meyrignac''s records.';

-- 4. Source papers. Each corrected row cites its paper as 'source'; the paper
--    also becomes the 'tool' link, which is what the tables show, on rows that
--    have none (the page joins one tool link per row, so a second one is never
--    added).

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-02-01445-X'
WHERE (s.category_id = '6-2-5' AND s.identity_key = '1117,770=1092,861,602,212,84')
   OR (s.category_id = '6-2-5' AND s.identity_key IN (
    '2041,691=1893,1468,1407,1302,1246',
    '2441,752=2184,2096,1484,1266,1239',
    '2827,151=2653,2296,1488,1281,390',
    '2959,2470=2954,2481,850,798,420'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-02-01445-X'
WHERE ((s.category_id = '6-2-5' AND s.identity_key = '1117,770=1092,861,602,212,84')
   OR (s.category_id = '6-2-5' AND s.identity_key IN (
    '2041,691=1893,1468,1407,1302,1246',
    '2441,752=2184,2096,1484,1266,1239',
    '2827,151=2653,2296,1488,1281,390',
    '2959,2470=2954,2481,850,798,420')))
  AND NOT EXISTS (SELECT 1 FROM submission_resources t WHERE t.submission_id = s.id AND t.role = 'tool');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-96-00768-5'
WHERE (s.category_id = '7-4-4' AND s.identity_key = '194,150,105,23=192,152,132,38')
   OR (s.category_id = '7-4-4' AND s.identity_key = '149,123,14,10=146,129,90,15');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-96-00768-5'
WHERE ((s.category_id = '7-4-4' AND s.identity_key = '194,150,105,23=192,152,132,38')
   OR (s.category_id = '7-4-4' AND s.identity_key = '149,123,14,10=146,129,90,15'))
  AND NOT EXISTS (SELECT 1 FROM submission_resources t WHERE t.submission_id = s.id AND t.role = 'tool');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-98-00979-X'
WHERE (s.category_id = '7-4-4' AND s.identity_key = '354,112,52,19=343,281,46,35')
   OR (s.category_id = '7-3-5' AND s.identity_key = '96,41,17=86,77,77,68,56')
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '218,167,29=224,107,102,65',
    '351,265,221=336,309,169,73'))
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '130,44,23=119,108,86,38',
    '125,114,38=126,104,93,68'))
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '205,113,18=198,148,133,39',
    '211,123,34=210,134,73,39',
    '212,164,103=217,130,114,8',
    '222,34,25=217,156,96,68',
    '226,110,17=224,143,72,34',
    '244,123,112=238,180,91,72',
    '241,172,156=246,145,132,56',
    '257,155,6=252,181,143,114',
    '265,147,12=231,221,210,114',
    '260,218,185=276,152,112,25',
    '305,85,66=273,267,172,122',
    '312,241,33=315,228,99,2',
    '331,234,59=306,294,151,95',
    '332,243,43=338,177,168,95',
    '365,137,126=360,234,175,133',
    '360,265,200=336,318,212,169',
    '348,325,36=357,276,276,82',
    '373,288,104=363,292,266,120',
    '386,113,62=378,260,209,88'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-98-00979-X'
WHERE ((s.category_id = '7-4-4' AND s.identity_key = '354,112,52,19=343,281,46,35')
   OR (s.category_id = '7-3-5' AND s.identity_key = '96,41,17=86,77,77,68,56')
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '218,167,29=224,107,102,65',
    '351,265,221=336,309,169,73'))
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '130,44,23=119,108,86,38',
    '125,114,38=126,104,93,68'))
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '205,113,18=198,148,133,39',
    '211,123,34=210,134,73,39',
    '212,164,103=217,130,114,8',
    '222,34,25=217,156,96,68',
    '226,110,17=224,143,72,34',
    '244,123,112=238,180,91,72',
    '241,172,156=246,145,132,56',
    '257,155,6=252,181,143,114',
    '265,147,12=231,221,210,114',
    '260,218,185=276,152,112,25',
    '305,85,66=273,267,172,122',
    '312,241,33=315,228,99,2',
    '331,234,59=306,294,151,95',
    '332,243,43=338,177,168,95',
    '365,137,126=360,234,175,133',
    '360,265,200=336,318,212,169',
    '348,325,36=357,276,276,82',
    '373,288,104=363,292,266,120',
    '386,113,62=378,260,209,88')))
  AND NOT EXISTS (SELECT 1 FROM submission_resources t WHERE t.submission_id = s.id AND t.role = 'tool');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1988-0930224-9'
WHERE (s.category_id = '4-1-3' AND s.left_terms = '["9161781830035436847832452398267266038227002962257243662070370888722169"]');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1988-0930224-9'
WHERE ((s.category_id = '4-1-3' AND s.left_terms = '["9161781830035436847832452398267266038227002962257243662070370888722169"]'))
  AND NOT EXISTS (SELECT 1 FROM submission_resources t WHERE t.submission_id = s.id AND t.role = 'tool');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0220669-3'
WHERE (s.category_id = '5-1-5' AND s.identity_key IN (
    '72=67,47,46,43,19',
    '94=84,79,37,23,21'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0220669-3'
WHERE ((s.category_id = '5-1-5' AND s.identity_key IN (
    '72=67,47,46,43,19',
    '94=84,79,37,23,21')))
  AND NOT EXISTS (SELECT 1 FROM submission_resources t WHERE t.submission_id = s.id AND t.role = 'tool');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE (s.category_id = '5-1-5' AND s.identity_key IN (
    '72=67,47,46,43,19',
    '94=84,79,37,23,21'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE (s.category_id = '5-1-5' AND s.identity_key = '107=100,80,57,43,7')
   OR (s.category_id = '5-2-4' AND s.identity_key = '29,3=28,20,10,4')
   OR (s.category_id = '5-2-4' AND s.identity_key = '38,12=37,25,13,5')
   OR (s.category_id = '5-3-2-pm1' AND s.identity_key = '123,47,38=118,89,1')
   OR (s.category_id = '6-3-3' AND s.identity_key = '23,15,10=22,19,3')
   OR (s.category_id = '6-3-3' AND s.identity_key IN (
    '67,37,36=65,52,15',
    '74,47,33=73,54,23',
    '81,43,32=80,55,3',
    '81,50,37=78,65,11',
    '138,62,25=135,92,82',
    '136,113,51=129,125,40',
    '230,121,111=225,169,26',
    '245,142,75=243,163,14'))
   OR (s.category_id = '6-3-2-pm1' AND s.identity_key = '147,92,71=133,132,1')
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '73,58,41=70,65,32,15',
    '85,74,61=87,71,56,26'))
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '85,62,61=83,69,56,52',
    '90,88,11=92,78,74,21',
    '95,83,26=101,28,24,23'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE ((s.category_id = '5-1-5' AND s.identity_key = '107=100,80,57,43,7')
   OR (s.category_id = '5-2-4' AND s.identity_key = '29,3=28,20,10,4')
   OR (s.category_id = '5-2-4' AND s.identity_key = '38,12=37,25,13,5')
   OR (s.category_id = '5-3-2-pm1' AND s.identity_key = '123,47,38=118,89,1')
   OR (s.category_id = '6-3-3' AND s.identity_key = '23,15,10=22,19,3')
   OR (s.category_id = '6-3-3' AND s.identity_key IN (
    '67,37,36=65,52,15',
    '74,47,33=73,54,23',
    '81,43,32=80,55,3',
    '81,50,37=78,65,11',
    '138,62,25=135,92,82',
    '136,113,51=129,125,40',
    '230,121,111=225,169,26',
    '245,142,75=243,163,14'))
   OR (s.category_id = '6-3-2-pm1' AND s.identity_key = '147,92,71=133,132,1')
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '73,58,41=70,65,32,15',
    '85,74,61=87,71,56,26'))
   OR (s.category_id = '6-3-4' AND s.identity_key IN (
    '85,62,61=83,69,56,52',
    '90,88,11=92,78,74,21',
    '95,83,26=101,28,24,23')))
  AND NOT EXISTS (SELECT 1 FROM submission_resources t WHERE t.submission_id = s.id AND t.role = 'tool');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0220669-3'
WHERE (s.category_id = '5-1-5' AND s.identity_key = '107=100,80,57,43,7');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'http://www.bdim.eu/item?id=BUMI_1951_3_6_2_117_0'
WHERE (s.category_id = '5-2-4' AND s.identity_key = '10971,8677=11566,4036,2304,1742');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'http://www.bdim.eu/item?id=BUMI_1951_3_6_2_117_0'
WHERE ((s.category_id = '5-2-4' AND s.identity_key = '10971,8677=11566,4036,2304,1742'))
  AND NOT EXISTS (SELECT 1 FROM submission_resources t WHERE t.submission_id = s.id AND t.role = 'tool');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1976-0406923-6'
WHERE (s.category_id = '6-3-3' AND s.identity_key IN (
    '249,148,103=243,188,11',
    '276,169,65=275,179,36',
    '326,243,107=311,282,23',
    '372,271,127=356,317,27',
    '528,293,271=512,409,93',
    '775,431,426=729,655,86',
    '891,590,389=831,775,46'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1976-0406923-6'
WHERE ((s.category_id = '6-3-3' AND s.identity_key IN (
    '249,148,103=243,188,11',
    '276,169,65=275,179,36',
    '326,243,107=311,282,23',
    '372,271,127=356,317,27',
    '528,293,271=512,409,93',
    '775,431,426=729,655,86',
    '891,590,389=831,775,46')))
  AND NOT EXISTS (SELECT 1 FROM submission_resources t WHERE t.submission_id = s.id AND t.role = 'tool');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.46298/hrj.2008.161'
WHERE (s.category_id = '10-6-6' AND s.identity_key IN (
    '1511,1138,1075,700,622,107=1510,1180,953,886,413,293',
    '14770,12638,11632,7115,7043,929=14693,13165,10112,9718,4054,3455',
    '23742,18687,18372,12734,9611,349=23708,19653,16426,14714,7713,3309'))
   OR (s.category_id = '10-6-6' AND s.identity_key = '2058,1896,1618,1109,891,257=2037,1947,1514,1294,639,472')
   OR (s.category_id = '10-6-6' AND s.identity_key IN (
    '1019171,774217,712866,447858,428496,102257=1018599,795069,652598,570049,264662,224448',
    '11603875,8959475,7853834,5070974,4404977,1984396=11601341,9033773,7641076,5725910,3305329,2713630',
    '22263723,19802832,17523186,11318686,10177351,2111827=22095904,20464122,15829981,14318021,6084678,5604633',
    '107581333,80295173,77895430,52219540,43290994,4600567=107505355,84106267,66766060,65824631,30945298,18205658'));

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'tool'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.46298/hrj.2008.161'
WHERE ((s.category_id = '10-6-6' AND s.identity_key IN (
    '1511,1138,1075,700,622,107=1510,1180,953,886,413,293',
    '14770,12638,11632,7115,7043,929=14693,13165,10112,9718,4054,3455',
    '23742,18687,18372,12734,9611,349=23708,19653,16426,14714,7713,3309'))
   OR (s.category_id = '10-6-6' AND s.identity_key = '2058,1896,1618,1109,891,257=2037,1947,1514,1294,639,472')
   OR (s.category_id = '10-6-6' AND s.identity_key IN (
    '1019171,774217,712866,447858,428496,102257=1018599,795069,652598,570049,264662,224448',
    '11603875,8959475,7853834,5070974,4404977,1984396=11601341,9033773,7641076,5725910,3305329,2713630',
    '22263723,19802832,17523186,11318686,10177351,2111827=22095904,20464122,15829981,14318021,6084678,5604633',
    '107581333,80295173,77895430,52219540,43290994,4600567=107505355,84106267,66766060,65824631,30945298,18205658')))
  AND NOT EXISTS (SELECT 1 FROM submission_resources t WHERE t.submission_id = s.id AND t.role = 'tool');

-- Source only, credit unchanged: Scher and Seidl's solution (Ekl 1998, Table 1)
-- and Chase's (8,3,5), printed with his name in Resta and Meyrignac (2003), p. 1054.
INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-98-00979-X'
WHERE (s.category_id = '5-2-3' AND s.identity_key = '14132,220=14068,6237,5027')
   OR (s.category_id = '5-5-n' AND s.identity_key = '14132,-14068,-6237,-5027,220=0');

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-02-01445-X'
WHERE s.category_id = '8-3-5' AND s.identity_key = '966,539,81=954,725,481,310,158';

-- 5. Search coverage.
--    The (6,1,6) claim of 730000: only the comment changes. The paper reports
--    the state of the distributed search of Meyrignac's project, with a strict
--    bound, and does not call it exhaustive. Contributor and search type are
--    left for the site owner to decide.
UPDATE search_claims
SET comment = 'No solution found for a_1 < 730000 by the distributed search of Meyrignac''s project (EulerNet), as reported in Resta and Meyrignac, Math. Comp. 72 (2003), p. 1054: "So far no solution has been found for a_1 < 730,000". It is not the authors'' own search and the paper does not call it exhaustive; state of mid 2001 at the latest.'
WHERE category_id = '6-1-6' AND upper_radius = '730000'
  AND contributor_id IN (SELECT id FROM contributors WHERE name = 'Resta and Meyrignac 2003')
  AND comment IS NOT 'No solution found for a_1 < 730000 by the distributed search of Meyrignac''s project (EulerNet), as reported in Resta and Meyrignac, Math. Comp. 72 (2003), p. 1054: "So far no solution has been found for a_1 < 730,000". It is not the authors'' own search and the paper does not call it exhaustive; state of mid 2001 at the latest.';

--    Historical ranges that the papers state on the largest term, or on the
--    common sum of an equation with one term on the left, where the largest
--    term is the root of the sum. The site reads a claim as x_i < upper, so
--    "z ≤ N" is stored as N + 1. The table is capped at 20 rows by a trigger
--    that aborts the insert; each statement therefore adds its claim only
--    while fewer than 18 exist, which leaves room for claims made on the site.

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'bernstein-413-radius-21000001', '4-1-3', c.id, '0', '21000001', 'exhaustive', NULL,
       'Bernstein, Math. Comp. 70 (2001), section 9: the only primitive solutions with d ≤ 2.1·10^7 are the seven with d = 422481, 2813001, 8707481, 12197457, 16003017, 16430513 and 20615673. Dated by the preprint of 28 September 1999.',
       '1999-09-28T00:00:00Z'
FROM contributors c
WHERE c.name = 'D.J. Bernstein'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '4-1-3')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'bernstein-413-radius-21000001')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '4-1-3' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '21000001' AND x.search_type = 'exhaustive')
  AND (SELECT COUNT(*) FROM search_claims) < 18;

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://cr.yp.to/papers/sortedsums-19990928-retypeset20220327.pdf'
WHERE sc.id = 'bernstein-413-radius-21000001';

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'resta-meyrignac-624-radius-30400', '6-2-4', c.id, '0', '30400', 'exhaustive', NULL,
       'Resta and Meyrignac, Math. Comp. 72 (2003), p. 1054: no solution of the (6,2,4) equation "exists below 30,400"; the (6,2,5) search of the same paper covered a_1, a_2 ≤ 30400.',
       '2002-06-06T00:00:00Z'
FROM contributors c
WHERE c.name = 'Resta and Meyrignac 2003'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '6-2-4')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'resta-meyrignac-624-radius-30400')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '6-2-4' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '30400' AND x.search_type = 'exhaustive')
  AND (SELECT COUNT(*) FROM search_claims) < 18;

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-02-01445-X'
WHERE sc.id = 'resta-meyrignac-624-radius-30400';

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-514-radius-766', '5-1-4', c.id, '0', '766', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 450 and Table VII: 144^5 = 133^5 + 110^5 + 84^5 + 27^5 is the only primitive solution with common sum up to 765^5 (Lander and Parkin, Math. Comp. 21 (1967), p. 102, state y ≤ 750).',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '5-1-4')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-514-radius-766')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '5-1-4' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '766' AND x.search_type = 'exhaustive')
  AND (SELECT COUNT(*) FROM search_claims) < 18;

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-514-radius-766';

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-616-radius-38315', '6-1-6', c.id, '0', '38315', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 455: no solution with largest term at most 38314 (Table VII: range 3.16·10^27 on the common sum).',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '6-1-6')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-616-radius-38315')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '6-1-6' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '38315' AND x.search_type = 'exhaustive')
  AND (SELECT COUNT(*) FROM search_claims) < 18;

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-616-radius-38315';

INSERT OR IGNORE INTO search_claims
  (id, category_id, contributor_id, lower_radius, upper_radius, search_type, tool_text, comment, created_at)
SELECT 'lps-717-radius-111', '7-1-7', c.id, '0', '111', 'exhaustive', NULL,
       'Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table VII, p. 453: no (7,1,n) solution with n ≤ 7, range 1.95·10^14 on the common sum z^7, that is z ≤ 110.',
       '1967-01-01T00:00:00Z'
FROM contributors c
WHERE c.name = 'L. J. Lander, T. R. Parkin and J. L. Selfridge'
  AND EXISTS (SELECT 1 FROM categories WHERE id = '7-1-7')
  AND NOT EXISTS (SELECT 1 FROM search_claims WHERE id = 'lps-717-radius-111')
  AND NOT EXISTS (SELECT 1 FROM search_claims x WHERE x.category_id = '7-1-7' AND x.contributor_id = c.id
                  AND x.lower_radius = '0' AND x.upper_radius = '111' AND x.search_type = 'exhaustive')
  AND (SELECT COUNT(*) FROM search_claims) < 18;

INSERT OR IGNORE INTO search_claim_resources (search_claim_id, resource_id)
SELECT sc.id, r.id FROM search_claims sc JOIN resources r ON r.url = 'https://doi.org/10.1090/S0025-5718-1967-0222008-0'
WHERE sc.id = 'lps-717-radius-111';

UPDATE site_version SET version = version + 1 WHERE id = 1;
