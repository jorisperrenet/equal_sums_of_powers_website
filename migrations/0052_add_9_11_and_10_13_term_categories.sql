-- New categories for 9th powers with 11 terms and 10th powers with 13 terms, every split, oriented like the
-- existing ones (fewer terms on the left). (9, 1, 10) and (10, 1, 12) already exist. Purely additive:
-- submission counts and target coverage are kept by the triggers of migration 0023.
INSERT INTO categories (id, exponent, left_count, right_count, format, notation)
VALUES
  ('9-5-6', 9, 5, 6, 'equality', NULL),
  ('9-4-7', 9, 4, 7, 'equality', NULL),
  ('9-3-8', 9, 3, 8, 'equality', NULL),
  ('9-2-9', 9, 2, 9, 'equality', NULL),
  ('10-6-7', 10, 6, 7, 'equality', NULL),
  ('10-5-8', 10, 5, 8, 'equality', NULL),
  ('10-4-9', 10, 4, 9, 'equality', NULL),
  ('10-3-10', 10, 3, 10, 'equality', NULL),
  ('10-2-11', 10, 2, 11, 'equality', NULL);

-- Import the 29 identities in the Euler database (Jean-Charles Meyrignac,
-- http://euler.free.fr/database.txt) that belong to these categories, as migration 0029 did for 0026. All are
-- by Jaroslaw Wroblewski (2002), who already exists as a contributor. Terms are stored sorted, and each row
-- keeps the source date.
WITH incoming(id, category_id, contributor, left_terms, right_terms, discovered_at) AS (VALUES
  ('euler-1058-267', '10-5-8', 'Jaroslaw Wroblewski', '[261,227,171,38,27]', '[267,151,136,132,115,52,44,33]', '2002-02-14T00:00:00Z'),
  ('euler-1049-1723', '10-4-9', 'Jaroslaw Wroblewski', '[1723,1477,1040,246]', '[1628,1542,1500,1221,1144,1130,1093,550,110]', '2002-11-19T00:00:00Z'),
  ('euler-956-1805', '9-5-6', 'Jaroslaw Wroblewski', '[1805,1660,1501,777,413]', '[1792,1716,1380,797,332,19]', '2002-08-21T00:00:00Z'),
  ('euler-956-1425', '9-5-6', 'Jaroslaw Wroblewski', '[1425,1399,1231,893,564]', '[1387,1364,1362,808,396,105]', '2002-08-21T00:00:00Z'),
  ('euler-956-1178', '9-5-6', 'Jaroslaw Wroblewski', '[1178,1053,794,787,66]', '[1121,1121,930,765,354,337]', '2002-08-21T00:00:00Z'),
  ('euler-956-1055', '9-5-6', 'Jaroslaw Wroblewski', '[1055,870,809,712,133]', '[1026,972,717,606,532,476]', '2002-08-21T00:00:00Z'),
  ('euler-956-415', '9-5-6', 'Jaroslaw Wroblewski', '[415,329,197,148,97]', '[412,334,275,270,190,155]', '2002-04-01T00:00:00Z'),
  ('euler-956-400', '9-5-6', 'Jaroslaw Wroblewski', '[400,266,217,193,49]', '[396,295,268,265,187,74]', '2002-03-26T00:00:00Z'),
  ('euler-956-379', '9-5-6', 'Jaroslaw Wroblewski', '[379,285,277,257,216]', '[357,354,264,226,110,73]', '2002-03-26T00:00:00Z'),
  ('euler-956-333', '9-5-6', 'Jaroslaw Wroblewski', '[317,281,268,165,56]', '[333,170,109,72,65,38]', '2002-03-26T00:00:00Z'),
  ('euler-956-297', '9-5-6', 'Jaroslaw Wroblewski', '[297,191,153,138,104]', '[296,207,171,170,39,30]', '2002-04-01T00:00:00Z'),
  ('euler-956-285', '9-5-6', 'Jaroslaw Wroblewski', '[279,236,159,83,14]', '[285,167,161,91,41,26]', '2002-04-01T00:00:00Z'),
  ('euler-956-283', '9-5-6', 'Jaroslaw Wroblewski', '[283,173,157,156,74]', '[266,232,229,225,159,122]', '2002-04-01T00:00:00Z'),
  ('euler-956-262', '9-5-6', 'Jaroslaw Wroblewski', '[262,198,197,133,74]', '[255,235,80,60,36,18]', '2002-04-01T00:00:00Z'),
  ('euler-956-260', '9-5-6', 'Jaroslaw Wroblewski', '[245,242,185,100,10]', '[260,202,171,164,163,92]', '2002-04-01T00:00:00Z'),
  ('euler-956-259', '9-5-6', 'Jaroslaw Wroblewski', '[259,126,80,48,18]', '[247,230,139,129,84,2]', '2002-04-01T00:00:00Z'),
  ('euler-956-194', '9-5-6', 'Jaroslaw Wroblewski', '[191,165,146,38,6]', '[194,155,138,73,14,2]', '2002-04-01T00:00:00Z'),
  ('euler-956-156', '9-5-6', 'Jaroslaw Wroblewski', '[156,141,74,66,27]', '[152,147,100,92,42,21]', '2002-04-01T00:00:00Z'),
  ('euler-956-113', '9-5-6', 'Jaroslaw Wroblewski', '[112,85,74,61,14]', '[113,73,64,49,39,38]', '2002-04-01T00:00:00Z'),
  ('euler-947-1939', '9-4-7', 'Jaroslaw Wroblewski', '[1939,1275,555,375]', '[1824,1748,1312,1270,903,265,152]', '2002-08-21T00:00:00Z'),
  ('euler-947-695', '9-4-7', 'Jaroslaw Wroblewski', '[668,627,105,100]', '[695,531,399,279,259,190,137]', '2002-08-21T00:00:00Z'),
  ('euler-947-589', '9-4-7', 'Jaroslaw Wroblewski', '[589,470,266,20]', '[582,498,364,152,122,120,77]', '2002-08-21T00:00:00Z'),
  ('euler-947-414', '9-4-7', 'Jaroslaw Wroblewski', '[408,368,115,57]', '[414,349,239,196,113,111,36]', '2002-03-26T00:00:00Z'),
  ('euler-947-219', '9-4-7', 'Jaroslaw Wroblewski', '[219,164,109,95]', '[207,189,184,78,62,50,27]', '2002-04-01T00:00:00Z'),
  ('euler-947-94', '9-4-7', 'Jaroslaw Wroblewski', '[94,48,42,28]', '[90,81,69,49,38,25,10]', '2002-04-01T00:00:00Z'),
  ('euler-938-408', '9-3-8', 'Jaroslaw Wroblewski', '[408,120,37]', '[406,271,245,229,209,107,48,10]', '2002-02-18T00:00:00Z'),
  ('euler-938-342', '9-3-8', 'Jaroslaw Wroblewski', '[342,145,79]', '[333,287,198,118,115,12,12,1]', '2002-03-24T00:00:00Z'),
  ('euler-938-336', '9-3-8', 'Jaroslaw Wroblewski', '[335,286,170]', '[336,258,248,242,133,111,91,32]', '2002-03-11T00:00:00Z'),
  ('euler-929-686', '9-2-9', 'Jaroslaw Wroblewski', '[686,429]', '[661,589,484,326,290,236,203,140,106]', '2002-07-08T00:00:00Z')
)
INSERT INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at)
SELECT incoming.id, incoming.category_id, contributor.id,
       incoming.left_terms, incoming.right_terms, NULL, incoming.discovered_at
FROM incoming
JOIN contributors AS contributor ON contributor.name = incoming.contributor;

INSERT INTO submission_resources (submission_id, resource_id, role)
SELECT submission.id, resource.id, 'source'
FROM submissions AS submission
JOIN resources AS resource ON resource.url = 'http://euler.free.fr/database.txt'
WHERE submission.id LIKE 'euler-%'
  AND submission.category_id IN ('9-5-6', '9-4-7', '9-3-8', '9-2-9', '10-6-7', '10-5-8', '10-4-9', '10-3-10', '10-2-11')
  AND NOT EXISTS (SELECT 1 FROM submission_resources sr WHERE sr.submission_id = submission.id);
