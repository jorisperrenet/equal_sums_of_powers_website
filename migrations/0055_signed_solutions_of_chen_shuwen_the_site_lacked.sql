-- Signed solutions (integer solutions, h > 0) from the pages of Chen Shuwen at eslpower.org that the
-- site lacked, found by comparing every solution on those pages with the stored rows on 1 January 2027.
-- Each is stored in positive form, with its signs in signed_terms, and was checked in exact arithmetic:
-- the plain powers hold for the positive terms, the signed ones with the signs (and not without).
-- Credits follow the pages: A. Gloden, Mehrgradige Gleichungen (1944), Ajai Choudhry (1991, 2001) and
-- Chen Shuwen. Left out: eight solutions of k = 2, 4 with 3 against 3 terms, a shape the site closed
-- as too plentiful. Inserts only.

INSERT OR IGNORE INTO resources (title, url) VALUES ('Chen Shuwen, h = 1, 2, 3, 4, 5, 7', 'https://eslpower.org/h123457.htm');
INSERT OR IGNORE INTO resources (title, url) VALUES ('Chen Shuwen, h = 1, 2, 3, 4, 6', 'https://eslpower.org/h12346.htm');
INSERT OR IGNORE INTO resources (title, url) VALUES ('Chen Shuwen, h = 1, 2, 3, 5, 7', 'https://eslpower.org/h12357.htm');
INSERT OR IGNORE INTO resources (title, url) VALUES ('Chen Shuwen, h = 1, 2, 3, 5, 7, 9', 'https://eslpower.org/h123579.htm');
INSERT OR IGNORE INTO resources (title, url) VALUES ('Chen Shuwen, h = 1, 2, 4', 'https://eslpower.org/h124.htm');
INSERT OR IGNORE INTO resources (title, url) VALUES ('Chen Shuwen, h = 1, 3, 4', 'https://eslpower.org/h134.htm');
INSERT OR IGNORE INTO resources (title, url) VALUES ('Chen Shuwen, h = 1, 2, 3, 4, 5, 6, 7, 9', 'https://eslpower.org/h1to79.htm');
INSERT OR IGNORE INTO resources (title, url) VALUES ('Chen Shuwen, h = 2, 3, 4', 'https://eslpower.org/h234.htm');
INSERT OR IGNORE INTO contributors (name) VALUES ('A. Gloden');
INSERT OR IGNORE INTO contributors (name) VALUES ('Ajai Choudhry');
INSERT OR IGNORE INTO contributors (name) VALUES ('Chen Shuwen');

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-235', 4, 6, 6, c.id, '[89,83,45,41,33,31]', '[87,79,61,55,3,1]', ',1s,2,3s,4,5s,7s,', NULL, 89, '1944-01-01T00:00:00Z', '[[-89,83,45,-41,33,-31],[-87,79,61,-55,3,-1]]'
FROM contributors c WHERE c.name = 'A. Gloden';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-235', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h123457.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-236', 4, 6, 6, c.id, '[71,67,44,37,31,20]', '[68,61,55,53,4,1]', ',1s,2,3s,4,5s,7s,', NULL, 71, '1997-01-01T00:00:00Z', '[[-71,67,-44,37,31,-20],[-68,61,55,-53,4,1]]'
FROM contributors c WHERE c.name = 'Chen Shuwen';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-236', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h123457.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-237', 4, 6, 6, c.id, '[305,271,169,155,121,101]', '[299,241,235,191,55,41]', ',1s,2,3s,4,5s,7s,', NULL, 305, '1997-01-01T00:00:00Z', '[[305,-271,-169,155,-121,101],[299,-241,-235,191,-55,41]]'
FROM contributors c WHERE c.name = 'Chen Shuwen';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-237', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h123457.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-238', 4, 6, 6, c.id, '[311,295,199,149,107,73]', '[305,283,229,191,17,1]', ',1s,2,3s,4,5s,7s,', NULL, 311, '1997-01-01T00:00:00Z', '[[-311,295,199,-149,-107,73],[-305,283,229,-191,-17,1]]'
FROM contributors c WHERE c.name = 'Chen Shuwen';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-238', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h123457.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-239', 6, 5, 5, c.id, '[25,21,16,10,2]', '[24,23,14,10,5]', ',1s,2,3s,4,6,', NULL, 25, '1944-01-01T00:00:00Z', '[[25,-21,-16,10,2],[24,-23,14,-10,-5]]'
FROM contributors c WHERE c.name = 'A. Gloden';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-239', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h12346.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-240', 6, 5, 5, c.id, '[25,21,18,16,2]', '[24,23,18,14,5]', ',1s,2,3s,4,6,', 'A. Gloden (method)', 25, '2001-01-01T00:00:00Z', '[[-25,21,18,-16,2],[-24,23,-18,14,5]]'
FROM contributors c WHERE c.name = 'Chen Shuwen';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-240', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h12346.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-241', 2, 4, 5, c.id, '[99,98,34,13]', '[82,75,69,58,16]', ',1s,2,3s,5s,7s,', NULL, 99, '1997-01-01T00:00:00Z', '[[-99,98,34,-13],[-82,75,69,-58,16]]'
FROM contributors c WHERE c.name = 'Chen Shuwen';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-241', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h12357.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-242', 2, 5, 5, c.id, '[169,157,103,47,31]', '[163,143,121,71,17]', ',1s,2,3s,5s,7s,', NULL, 169, '1997-01-01T00:00:00Z', '[[-169,157,103,-47,-31],[-163,143,121,-71,-17]]'
FROM contributors c WHERE c.name = 'Chen Shuwen';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-242', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h12357.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-243', 2, 6, 6, c.id, '[323,289,247,193,91,59]', '[313,311,269,173,29,7]', ',1s,2,3s,5s,7s,9s,', NULL, 323, '2000-01-01T00:00:00Z', '[[323,289,-247,-193,91,-59],[313,311,-269,-173,29,-7]]'
FROM contributors c WHERE c.name = 'Chen Shuwen';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-243', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h123579.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-244', 4, 2, 3, c.id, '[7,7]', '[8,5,3]', ',1s,2,4,', NULL, 8, '1944-01-01T00:00:00Z', '[[-7,7],[-8,5,3]]'
FROM contributors c WHERE c.name = 'A. Gloden';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-244', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h124.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-245', 4, 2, 3, c.id, '[13,13]', '[15,8,7]', ',1s,2,4,', NULL, 15, '1944-01-01T00:00:00Z', '[[-13,13],[-15,8,7]]'
FROM contributors c WHERE c.name = 'A. Gloden';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-245', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h124.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-246', 4, 3, 3, c.id, '[6738,2578,1329]', '[5658,5583,3254]', ',1s,3s,4,', NULL, 6738, '1991-01-01T00:00:00Z', '[[6738,2578,-1329],[5658,5583,-3254]]'
FROM contributors c WHERE c.name = 'Ajai Choudhry';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-246', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h134.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-247', 6, 8, 8, c.id, '[49,47,42,33,32,26,4,1]', '[48,46,44,39,23,23,14,7]', ',1s,2,3s,4,5s,6,7s,9s,', NULL, 49, '1997-01-01T00:00:00Z', '[[-49,47,-42,33,32,-26,4,1],[-48,46,-44,39,-23,23,14,-7]]'
FROM contributors c WHERE c.name = 'Chen Shuwen';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-247', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h1to79.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-248', 6, 8, 8, c.id, '[325,317,275,239,207,153,19,7]', '[323,313,283,253,189,135,65,31]', ',1s,2,3s,4,5s,6,7s,9s,', NULL, 325, '1997-01-01T00:00:00Z', '[[-325,317,275,-239,-207,153,19,7],[-323,313,283,-253,-189,135,65,-31]]'
FROM contributors c WHERE c.name = 'Chen Shuwen';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-248', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h1to79.htm';

INSERT OR IGNORE INTO multigrades
  (id, exponent, left_count, right_count, contributor_id, left_terms, right_terms, exponents, tool_text, max_term, discovered_at, signed_terms)
SELECT 'chen-249', 4, 3, 3, c.id, '[1233,776,410]', '[1224,815,358]', ',2,3s,4,', NULL, 1233, '2001-01-01T00:00:00Z', '[[1233,-776,-410],[1224,-815,358]]'
FROM contributors c WHERE c.name = 'Ajai Choudhry';
INSERT OR IGNORE INTO multigrade_resources (multigrade_id, resource_id, role)
SELECT 'chen-249', id, 'source' FROM resources WHERE url = 'https://eslpower.org/h234.htm';
