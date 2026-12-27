-- 47 solutions from the multigrades in the dataset of Matej Veselovac (posted by him in the
-- Math.SE chat on 22 December 2026, https://pastebin.com/raw/yzuDcBa4) that the site did not have and
-- takes: 13 of the open categories (6, 3, 4), (7, 3, 5) and (7, 4, 4), and 34 multigrades
-- without a category that hold for two powers above 1. None of them is in
-- Meyrignac's database, so they are credited to the list. Each was checked in exact
-- arithmetic for every power it is listed under. Inserts only; the triggers count
-- them. Written by to-contribute/multigrades/veselovac-list/generate.mts (kept locally).

INSERT OR IGNORE INTO contributors (name) VALUES ('Matej Veselovac');

INSERT OR IGNORE INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, tool_text, also_exponents,
   max_term, discovered_at, identity_key)
SELECT v.column1, v.column2, c.id, v.column3, v.column4, v.column5, v.column6,
       v.column7, '2026-12-22T00:00:00Z', v.column8
FROM (VALUES
  ('veselovac-20261222-c01', '6-3-4', '[6473,5617,4336]', '[6467,5776,3315,868]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,', 6473, '6473,5617,4336=6467,5776,3315,868'),
  ('veselovac-20261222-c02', '7-3-5', '[523462,317446,256261]', '[519406,371038,77467,74957,54301]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 523462, '523462,317446,256261=519406,371038,77467,74957,54301'),
  ('veselovac-20261222-c03', '7-3-5', '[1078580,833580,614727]', '[1029022,966351,419285,78819,33410]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 1078580, '1078580,833580,614727=1029022,966351,419285,78819,33410'),
  ('veselovac-20261222-c04', '7-4-4', '[21635,14440,11201,6336]', '[21512,14563,13921,3616]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,', 21635, '21635,14440,11201,6336=21512,14563,13921,3616'),
  ('veselovac-20261222-c05', '7-4-4', '[131470,110506,73379,14531]', '[123926,123563,60322,22075]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 131470, '131470,110506,73379,14531=123926,123563,60322,22075'),
  ('veselovac-20261222-c06', '7-4-4', '[271541,223189,215751,134031]', '[269586,235554,203386,135986]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 271541, '271541,223189,215751,134031=269586,235554,203386,135986'),
  ('veselovac-20261222-c07', '7-4-4', '[314062,255463,162578,3710]', '[301150,284389,116891,33383]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 314062, '314062,255463,162578,3710=301150,284389,116891,33383'),
  ('veselovac-20261222-c08', '7-4-4', '[332495,326314,132578,106366]', '[331843,327037,131855,107018]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 332495, '332495,326314,132578,106366=331843,327037,131855,107018'),
  ('veselovac-20261222-c09', '7-4-4', '[389553,241476,138222,9185]', '[388883,252295,96546,40712]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 389553, '389553,241476,138222,9185=388883,252295,96546,40712'),
  ('veselovac-20261222-c10', '7-4-4', '[397622,321873,285877,98841]', '[394216,337724,270026,102247]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 397622, '397622,321873,285877,98841=394216,337724,270026,102247'),
  ('veselovac-20261222-c11', '7-4-4', '[519833,415087,406361,255979]', '[494659,486181,335267,281153]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 519833, '519833,415087,406361,255979=494659,486181,335267,281153'),
  ('veselovac-20261222-c12', '7-4-4', '[569003,518272,282683,69667]', '[559420,533210,267745,79250]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 569003, '569003,518272,282683,69667=559420,533210,267745,79250'),
  ('veselovac-20261222-c13', '7-4-4', '[1005731,780978,353935,13087]', '[998776,809220,209598,136137]', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', ',1,3,', 1005731, '1005731,780978,353935,13087=998776,809220,209598,136137')
) v JOIN contributors c ON c.name = 'Matej Veselovac';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms,
   exponents, tool_text, max_term, discovered_at)
SELECT v.column1, v.column2, v.column3, v.column4, c.id, v.column5, v.column6,
       v.column7, v.column8, v.column9, '2026-12-22T00:00:00Z'
FROM (VALUES
  ('veselovac-20261222-m01', 9, 4, 11, '[36,35,33,15]', '[39,29,23,22,19,17,17,13,13,9,8]', ',3,9,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 39),
  ('veselovac-20261222-m02', 9, 6, 7, '[64,60,47,44,23,13]', '[63,61,51,38,25,11,2]', ',1,3,9,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 64),
  ('veselovac-20261222-m03', 9, 6, 9, '[27,23,19,11,11,11]', '[26,25,20,8,8,7,5,2,1]', ',1,3,9,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 27),
  ('veselovac-20261222-m04', 9, 6, 9, '[32,26,25,19,14,7]', '[30,29,28,11,10,5,4,3,3]', ',1,3,9,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 32),
  ('veselovac-20261222-m05', 9, 6, 9, '[39,38,25,22,14,14]', '[40,36,29,21,11,6,4,3,2]', ',1,3,9,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 40),
  ('veselovac-20261222-m06', 9, 6, 9, '[42,33,29,19,13,4]', '[41,37,28,10,8,7,5,3,1]', ',1,3,9,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 42),
  ('veselovac-20261222-m07', 9, 6, 9, '[44,33,30,29,24,22]', '[42,38,37,20,18,13,11,2,1]', ',1,3,9,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 44),
  ('veselovac-20261222-m08', 10, 7, 8, '[50,49,43,37,29,20,13]', '[52,47,35,35,33,25,16,14]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 52),
  ('veselovac-20261222-m09', 10, 7, 9, '[38,29,29,25,24,17,6]', '[36,34,33,22,16,15,12,1,1]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 38),
  ('veselovac-20261222-m10', 10, 8, 8, '[44,37,28,27,21,10,7,4]', '[43,40,29,18,17,16,12,11]', ',2,4,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 44),
  ('veselovac-20261222-m11', 10, 8, 8, '[193,179,164,100,75,72,51,31]', '[191,184,159,109,68,60,53,45]', ',2,4,6,8,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 193),
  ('veselovac-20261222-m12', 10, 8, 8, '[2567,2339,2283,1544,1426,710,479,237]', '[2536,2449,2173,1654,1347,631,510,347]', ',2,4,6,8,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 2567),
  ('veselovac-20261222-m13', 10, 8, 10, '[34,34,26,20,20,14,12,4]', '[36,29,27,19,16,15,13,11,11,5]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 36),
  ('veselovac-20261222-m14', 10, 8, 10, '[35,31,29,28,10,10,9,2]', '[36,30,23,18,17,16,14,11,11,8]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 36),
  ('veselovac-20261222-m15', 10, 8, 10, '[37,31,31,23,14,10,4,2]', '[38,26,22,21,21,20,11,8,8,1]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 38),
  ('veselovac-20261222-m16', 10, 8, 10, '[39,32,32,31,31,24,12,8]', '[38,36,33,30,22,20,16,15,10,9]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 39),
  ('veselovac-20261222-m17', 10, 8, 10, '[40,28,19,19,17,16,15,3]', '[39,33,32,11,6,6,5,5,2,2]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 40),
  ('veselovac-20261222-m18', 10, 8, 10, '[40,31,28,24,23,17,14,5]', '[37,37,34,22,15,11,10,8,6,6]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 40),
  ('veselovac-20261222-m19', 10, 8, 10, '[37,37,34,32,25,25,12,5]', '[40,33,28,28,27,26,23,11,4,3]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 40),
  ('veselovac-20261222-m20', 10, 8, 10, '[39,37,37,36,21,21,10,5]', '[42,33,33,31,29,24,9,9,8,4]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 42),
  ('veselovac-20261222-m21', 10, 8, 10, '[40,38,36,31,25,16,5,3]', '[42,34,33,30,24,19,11,10,10,7]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 42),
  ('veselovac-20261222-m22', 10, 8, 10, '[41,41,41,32,27,27,14,8]', '[42,40,40,36,25,17,15,12,11,11]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 42),
  ('veselovac-20261222-m23', 10, 8, 10, '[43,29,27,26,25,25,15,8]', '[40,40,33,24,17,17,11,6,5,3]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 43),
  ('veselovac-20261222-m24', 10, 8, 10, '[43,34,29,24,23,20,13,2]', '[42,38,31,22,18,18,11,10,1,1]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 43),
  ('veselovac-20261222-m25', 10, 8, 10, '[43,35,35,27,20,16,11,10]', '[41,41,29,22,22,22,13,6,6,3]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 43),
  ('veselovac-20261222-m26', 10, 8, 10, '[41,41,37,36,28,20,16,5]', '[44,35,34,34,33,15,14,14,13,12]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 44),
  ('veselovac-20261222-m27', 10, 8, 10, '[42,39,38,35,31,29,20,14]', '[44,37,33,32,30,26,25,21,16,6]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 44),
  ('veselovac-20261222-m28', 10, 8, 10, '[41,35,31,30,26,25,21,20]', '[39,36,36,34,28,23,11,11,9,2]', ',1,2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 41),
  ('veselovac-20261222-m29', 10, 8, 10, '[36,30,23,21,17,17,14,13]', '[35,33,20,18,18,16,15,11,9,8]', ',2,4,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 36),
  ('veselovac-20261222-m30', 10, 8, 10, '[38,29,28,26,25,21,4,3]', '[36,35,31,20,18,12,12,11,11,10]', ',2,4,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 38),
  ('veselovac-20261222-m31', 10, 9, 9, '[40,34,30,24,20,19,15,8,5]', '[39,36,32,28,17,14,10,9,4]', ',2,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 40),
  ('veselovac-20261222-m32', 10, 9, 9, '[41,35,33,27,25,16,10,4,1]', '[40,38,31,29,20,15,11,9,7]', ',2,4,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 41),
  ('veselovac-20261222-m33', 10, 9, 9, '[39,34,33,30,23,17,13,7,4]', '[38,37,31,29,22,21,12,5,3]', ',2,4,6,10,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 39),
  ('veselovac-20261222-m34', 11, 9, 9, '[41,37,31,24,20,14,10,3,1]', '[40,39,30,21,21,18,6,4,2]', ',1,3,11,', 'Multigrades in the dataset of Matej Veselovac, Math.SE chat, 22 December 2026', 41)
) v JOIN contributors c ON c.name = 'Matej Veselovac';
