-- Three solutions from Chen Shuwen's survey of the Prouhet-Tarry-Escott problem.
--
-- Chen Shuwen, A survey of the Prouhet-Tarry-Escott problem and its
-- generalizations (arXiv:2506.11429), appendix, system k = 1, 2, 6 with signs:
-- "Chen Shuwen found a parametric solution in 2023. Numerical examples:" (the
-- two (6,3,3) solutions) and "By parametric method, Chen Shuwen found one
-- integer solution with a1 = 0 in 2023" (the (6,3,4) solution, where the zero
-- term is dropped). Each was checked exactly; the first powers agree after a
-- change of signs and the squares as written.

INSERT OR IGNORE INTO contributors (name) VALUES ('Chen Shuwen');
INSERT OR IGNORE INTO resources (title, url) VALUES
  ('Chen Shuwen, A survey of the Prouhet-Tarry-Escott problem and its generalizations (arXiv:2506.11429)',
   'https://arxiv.org/abs/2506.11429');

INSERT INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, discovered_at, also_exponents)
SELECT 'known-6-3-4-1713-1597-1105-1815', '6-3-4', id, '[1713,1597,1105]', '[1815,1323,1168,545]',
       '2023-01-01T00:00:00Z', ',1s,2,'
FROM contributors WHERE name = 'Chen Shuwen';
INSERT INTO submission_resources (submission_id, resource_id, role)
SELECT 'known-6-3-4-1713-1597-1105-1815', id, 'source' FROM resources WHERE url = 'https://arxiv.org/abs/2506.11429';

INSERT INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, discovered_at, also_exponents)
SELECT 'known-6-3-3-324087520-186060123-159828085-311397019', '6-3-3', id, '[324087520,186060123,159828085]', '[311397019,259460683,30135648]',
       '2023-01-01T00:00:00Z', ',1s,2,'
FROM contributors WHERE name = 'Chen Shuwen';
INSERT INTO submission_resources (submission_id, resource_id, role)
SELECT 'known-6-3-3-324087520-186060123-159828085-311397019', id, 'source' FROM resources WHERE url = 'https://arxiv.org/abs/2506.11429';

INSERT INTO submissions
  (id, category_id, contributor_id, left_terms, right_terms, discovered_at, also_exponents)
SELECT 'known-6-3-3-194087324-109486381-92153383-190161227', '6-3-3', id, '[194087324,109486381,92153383]', '[190161227,142855951,39752836]',
       '2023-01-01T00:00:00Z', ',1s,2,'
FROM contributors WHERE name = 'Chen Shuwen';
INSERT INTO submission_resources (submission_id, resource_id, role)
SELECT 'known-6-3-3-194087324-109486381-92153383-190161227', id, 'source' FROM resources WHERE url = 'https://arxiv.org/abs/2506.11429';
