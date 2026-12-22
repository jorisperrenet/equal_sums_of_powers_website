-- Integer-target categories (13, 13; N), (15, 15; N), (17, 17; N) and
-- (19, 19; N), with their trivial identities. Asked for by the site owner on
-- 22 December 2026.
--
-- The trivial identities are defined as in migration 0050: every representation
-- of an N in the range of the site (0 to 2500) by k signed k-th powers whose
-- bases all have absolute value at most 3, without a cancelling pair x, -x.
-- From the 13th power on, 2^k exceeds 2500 and no combination of bases 2 and 3
-- comes back into range, so the only ones are N = 1, ..., k, written as N ones
-- and k - N zeros: 13, 15, 17 and 19 identities, 64 in all.
--
-- Same convention as the trivial rows already in the archive: contributor Joris
-- Perrenet, tool_text 'Trivial', no resource links, dated 17 July 2026 so that
-- they do not fill "Recent results".
--
-- Inserts only, with deterministic ids; a second run adds nothing. max_term,
-- identity_key, the category counts and target_coverage are filled by triggers.

INSERT OR IGNORE INTO categories (id, exponent, left_count, right_count, format, notation) VALUES
  ('13-13-n', 13, 13, 1, 'target', '(13, 13; N)'),
  ('15-15-n', 15, 15, 1, 'target', '(15, 15; N)'),
  ('17-17-n', 17, 17, 1, 'target', '(17, 17; N)'),
  ('19-19-n', 19, 19, 1, 'target', '(19, 19; N)');

INSERT OR IGNORE INTO contributors (name) VALUES ('Joris Perrenet');

-- 13-13-n: 13 identities, N from 1 to 13.
INSERT OR IGNORE INTO submissions (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at)
SELECT v.column1, '13-13-n', c.id, v.column2, v.column3, 'Trivial', '2026-07-17T00:00:00Z'
FROM (VALUES
    ('trivial-13-13-n-n1', '[1,0,0,0,0,0,0,0,0,0,0,0,0]', '[1]'),
    ('trivial-13-13-n-n2', '[1,1,0,0,0,0,0,0,0,0,0,0,0]', '[2]'),
    ('trivial-13-13-n-n3', '[1,1,1,0,0,0,0,0,0,0,0,0,0]', '[3]'),
    ('trivial-13-13-n-n4', '[1,1,1,1,0,0,0,0,0,0,0,0,0]', '[4]'),
    ('trivial-13-13-n-n5', '[1,1,1,1,1,0,0,0,0,0,0,0,0]', '[5]'),
    ('trivial-13-13-n-n6', '[1,1,1,1,1,1,0,0,0,0,0,0,0]', '[6]'),
    ('trivial-13-13-n-n7', '[1,1,1,1,1,1,1,0,0,0,0,0,0]', '[7]'),
    ('trivial-13-13-n-n8', '[1,1,1,1,1,1,1,1,0,0,0,0,0]', '[8]'),
    ('trivial-13-13-n-n9', '[1,1,1,1,1,1,1,1,1,0,0,0,0]', '[9]'),
    ('trivial-13-13-n-n10', '[1,1,1,1,1,1,1,1,1,1,0,0,0]', '[10]'),
    ('trivial-13-13-n-n11', '[1,1,1,1,1,1,1,1,1,1,1,0,0]', '[11]'),
    ('trivial-13-13-n-n12', '[1,1,1,1,1,1,1,1,1,1,1,1,0]', '[12]'),
    ('trivial-13-13-n-n13', '[1,1,1,1,1,1,1,1,1,1,1,1,1]', '[13]')
) AS v
JOIN contributors c ON c.name = 'Joris Perrenet';

-- 15-15-n: 15 identities, N from 1 to 15.
INSERT OR IGNORE INTO submissions (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at)
SELECT v.column1, '15-15-n', c.id, v.column2, v.column3, 'Trivial', '2026-07-17T00:00:00Z'
FROM (VALUES
    ('trivial-15-15-n-n1', '[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[1]'),
    ('trivial-15-15-n-n2', '[1,1,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[2]'),
    ('trivial-15-15-n-n3', '[1,1,1,0,0,0,0,0,0,0,0,0,0,0,0]', '[3]'),
    ('trivial-15-15-n-n4', '[1,1,1,1,0,0,0,0,0,0,0,0,0,0,0]', '[4]'),
    ('trivial-15-15-n-n5', '[1,1,1,1,1,0,0,0,0,0,0,0,0,0,0]', '[5]'),
    ('trivial-15-15-n-n6', '[1,1,1,1,1,1,0,0,0,0,0,0,0,0,0]', '[6]'),
    ('trivial-15-15-n-n7', '[1,1,1,1,1,1,1,0,0,0,0,0,0,0,0]', '[7]'),
    ('trivial-15-15-n-n8', '[1,1,1,1,1,1,1,1,0,0,0,0,0,0,0]', '[8]'),
    ('trivial-15-15-n-n9', '[1,1,1,1,1,1,1,1,1,0,0,0,0,0,0]', '[9]'),
    ('trivial-15-15-n-n10', '[1,1,1,1,1,1,1,1,1,1,0,0,0,0,0]', '[10]'),
    ('trivial-15-15-n-n11', '[1,1,1,1,1,1,1,1,1,1,1,0,0,0,0]', '[11]'),
    ('trivial-15-15-n-n12', '[1,1,1,1,1,1,1,1,1,1,1,1,0,0,0]', '[12]'),
    ('trivial-15-15-n-n13', '[1,1,1,1,1,1,1,1,1,1,1,1,1,0,0]', '[13]'),
    ('trivial-15-15-n-n14', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,0]', '[14]'),
    ('trivial-15-15-n-n15', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]', '[15]')
) AS v
JOIN contributors c ON c.name = 'Joris Perrenet';

-- 17-17-n: 17 identities, N from 1 to 17.
INSERT OR IGNORE INTO submissions (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at)
SELECT v.column1, '17-17-n', c.id, v.column2, v.column3, 'Trivial', '2026-07-17T00:00:00Z'
FROM (VALUES
    ('trivial-17-17-n-n1', '[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[1]'),
    ('trivial-17-17-n-n2', '[1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[2]'),
    ('trivial-17-17-n-n3', '[1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[3]'),
    ('trivial-17-17-n-n4', '[1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[4]'),
    ('trivial-17-17-n-n5', '[1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0]', '[5]'),
    ('trivial-17-17-n-n6', '[1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0]', '[6]'),
    ('trivial-17-17-n-n7', '[1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0]', '[7]'),
    ('trivial-17-17-n-n8', '[1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0]', '[8]'),
    ('trivial-17-17-n-n9', '[1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0]', '[9]'),
    ('trivial-17-17-n-n10', '[1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0]', '[10]'),
    ('trivial-17-17-n-n11', '[1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0]', '[11]'),
    ('trivial-17-17-n-n12', '[1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0]', '[12]'),
    ('trivial-17-17-n-n13', '[1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0]', '[13]'),
    ('trivial-17-17-n-n14', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0]', '[14]'),
    ('trivial-17-17-n-n15', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0]', '[15]'),
    ('trivial-17-17-n-n16', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0]', '[16]'),
    ('trivial-17-17-n-n17', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]', '[17]')
) AS v
JOIN contributors c ON c.name = 'Joris Perrenet';

-- 19-19-n: 19 identities, N from 1 to 19.
INSERT OR IGNORE INTO submissions (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at)
SELECT v.column1, '19-19-n', c.id, v.column2, v.column3, 'Trivial', '2026-07-17T00:00:00Z'
FROM (VALUES
    ('trivial-19-19-n-n1', '[1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[1]'),
    ('trivial-19-19-n-n2', '[1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[2]'),
    ('trivial-19-19-n-n3', '[1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[3]'),
    ('trivial-19-19-n-n4', '[1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[4]'),
    ('trivial-19-19-n-n5', '[1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[5]'),
    ('trivial-19-19-n-n6', '[1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0,0]', '[6]'),
    ('trivial-19-19-n-n7', '[1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0,0]', '[7]'),
    ('trivial-19-19-n-n8', '[1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0,0]', '[8]'),
    ('trivial-19-19-n-n9', '[1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0,0]', '[9]'),
    ('trivial-19-19-n-n10', '[1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0,0]', '[10]'),
    ('trivial-19-19-n-n11', '[1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0,0]', '[11]'),
    ('trivial-19-19-n-n12', '[1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0,0]', '[12]'),
    ('trivial-19-19-n-n13', '[1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0,0]', '[13]'),
    ('trivial-19-19-n-n14', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0,0]', '[14]'),
    ('trivial-19-19-n-n15', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0,0]', '[15]'),
    ('trivial-19-19-n-n16', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0,0]', '[16]'),
    ('trivial-19-19-n-n17', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0,0]', '[17]'),
    ('trivial-19-19-n-n18', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,0]', '[18]'),
    ('trivial-19-19-n-n19', '[1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1,1]', '[19]')
) AS v
JOIN contributors c ON c.name = 'Joris Perrenet';
