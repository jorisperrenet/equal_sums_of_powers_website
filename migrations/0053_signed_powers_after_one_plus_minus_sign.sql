-- Signed powers in one notation, site wide: the powers that hold as written, then after a
-- semicolon under one plus-minus sign the powers that hold only with one shared choice of signs,
-- as in ((k=2,4,6; +-1,3), 5, 5). The stored lists (",1s,2,3s,4,6,") do not change.
--
-- 1. The paper of Melanova, Sturmfels and Winter, Recovery from power sums (arXiv:2106.13981),
--    becomes a reference; its Proposition 24 gives the bound of the research note
--    multigrade-fewest-terms-for-m-powers (migration 0052).
-- 2. Seven family shapes listed powers that hold only with signs as if they held as written; no
--    positive solution can have those shapes (same note). They are relabelled, and the pages of
--    the six families get titles in the new notation.
-- 3. The family of ((k=2,4; +-1,3,5), 4, 6) gets its positive shape ((k=1,...,5), 5, 6), and its
--    page a correct account of how its solutions are made positive.
-- 4. Every other research page that writes a shape in the old notation gets a revision with the
--    new one. The text is changed with replace() on the revision that is current, so that any
--    edit made since is kept.
-- Inserts, and updates of the powers of seven family shapes.

INSERT OR IGNORE INTO resources (title, url)
VALUES ('Melánová, Sturmfels and Winter: Recovery from power sums (arXiv:2106.13981)',
        'https://arxiv.org/abs/2106.13981');

UPDATE parameterization_shapes SET powers = ',1s,2,4,'
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-unattributed-4-2-3-conic')
  AND powers = ',1,2,4,' AND left_count = 2 AND right_count = 3;
UPDATE parameterization_shapes SET powers = ',1s,2,4,'
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-unattributed-4-3-3-k124')
  AND powers = ',1,2,4,' AND left_count = 2 AND right_count = 3;
UPDATE parameterization_shapes SET powers = ',1s,2,4,'
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-unattributed-4-3-3-k124')
  AND powers = ',1,2,4,' AND left_count = 3 AND right_count = 3;
UPDATE parameterization_shapes SET powers = ',1s,2,4,'
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-choudhry-4-3-3-unit-term')
  AND powers = ',1,2,4,' AND left_count = 3 AND right_count = 3;
UPDATE parameterization_shapes SET powers = ',2,3s,4,'
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-choudhry-4-3-3')
  AND powers = ',2,3,4,' AND left_count = 3 AND right_count = 3;
UPDATE parameterization_shapes SET powers = ',1s,2,3s,5s,'
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-piezas-5-4-4')
  AND powers = ',1,2,3,5,' AND left_count = 4 AND right_count = 4;
UPDATE parameterization_shapes SET powers = ',1s,2,3s,4,5s,'
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-unattributed-5-4-6')
  AND powers = ',1,2,3,4,5,' AND left_count = 4 AND right_count = 6;

INSERT OR IGNORE INTO parameterization_shapes
  (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-unattributed-5-4-6'), ',1,2,3,4,5,', 5, 6,
        '["3","5","11","13","16"]', '["1","1","8","8","15","15"]', 'Two terms $0$ on the shorter side, then $b+c-a$ added to every term: $b^k+c^k+(2b+c)^k+(b+2c)^k+(2b+2c)^k=2(b+c-a)^k+2(b+c)^k+2(a+b+c)^k$.');
INSERT OR IGNORE INTO parameterization_shapes
  (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-unattributed-5-4-6'), ',1,3,5,', 5, 5,
        '["1","7","7","14","14"]', '["2","4","10","12","15"]', 'The negative term $y_6$ moved to the other side: $x_1,\dots,x_4,\,b+c-a$ against $y_1,\dots,y_5$.');
INSERT OR IGNORE INTO parameterization_shapes
  (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-4'), ',1,3,5,', 4, 4,
        '["1","13","17","23"]', '["3","9","21","21"]', 'The negative terms moved to the other side, where two terms of each side are negative; $(a,b,c,d)=(0,-2,-6,-1)$, divided by 48.');
INSERT OR IGNORE INTO parameterization_shapes
  (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-4'), ',1,3,5,', 3, 5,
        '["21","28","44"]', '["2","6","9","33","43"]', 'The negative terms moved to the other side, where one term of one side and two of the other are negative; $(a,b,c,d)=(-6,2,-4,1)$, divided by 6400.');

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', replace(r.title, '$((k=1,2,4),\,2,\,3)$', '$((k=2,4;\,\pm 1),\,2,\,3)$'), r.body, r.sources, r.further, 'Signed powers written after one plus-minus sign'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-unattributed-4-2-3-conic';
INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', replace(r.title, '$((k=1,2,4),\,3,\,3)$', '$((k=2,4;\,\pm 1),\,3,\,3)$'), r.body, r.sources, r.further, 'Signed powers written after one plus-minus sign'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-unattributed-4-3-3-k124';
INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', replace(r.title, '$((k=1,2,4),\,3,\,3)$', '$((k=2,4;\,\pm 1),\,3,\,3)$'), r.body, r.sources, r.further, 'Signed powers written after one plus-minus sign'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-choudhry-4-3-3-unit-term';
INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', replace(r.title, '$((k=2,3,4),\,3,\,3)$', '$((k=2,4;\,\pm 3),\,3,\,3)$'), r.body, r.sources, r.further, 'Signed powers written after one plus-minus sign'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-choudhry-4-3-3';
INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', replace(r.title, '$((k=1,2,3,5),\,4,\,4)$', '$((k=2;\,\pm 1,3,5),\,4,\,4)$'), r.body, r.sources, r.further, 'Signed powers written after one plus-minus sign'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-piezas-5-4-4';
INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', replace(r.title, '$((k=1,2,3,4,5),\,4,\,6)$', '$((k=2,4;\,\pm 1,3,5),\,4,\,6)$'), replace(r.body, '**In positive whole numbers.** The identity holds with signed terms. Adding a common constant to all ten terms keeps $k=1,\dots,5$ and makes them positive.', '**In positive whole numbers.** $y_6=a-b-c$ is the only negative term, since $(b+c)^2=a^2+bc>a^2$. Taking absolute values keeps $k=2,4$; moving $y_6$ to the other side keeps $k=1,3,5$ with 5 against 5 terms; two terms $0$ on the shorter side and $b+c-a$ added to every term keep all five powers with 5 against 6 terms. No positive solution for five powers has 4 against 6 terms ([proof](/research/multigrade-fewest-terms-for-m-powers/)).'), r.sources, r.further, 'Signed powers written after one plus-minus sign; the positive shape (5, 6)'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-unattributed-5-4-6';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', replace(replace(replace(replace(replace(replace(r.title, 'k=\pm 1,2,\pm 3,4,6', 'k=2,4,6;\,\pm 1,3'), 'k=\pm 1,\pm 3,4', 'k=4;\,\pm 1,3'), 'k=\pm 1,2,4,6', 'k=2,4,6;\,\pm 1'), 'k=\pm1,2,4,6', 'k=2,4,6;\,\pm 1'), 'k=\pm 1,2,6', 'k=2,6;\,\pm 1'), 'k=\pm 1,2,4', 'k=2,4;\,\pm 1'), replace(replace(replace(replace(replace(replace(r.body, 'k=\pm 1,2,\pm 3,4,6', 'k=2,4,6;\,\pm 1,3'), 'k=\pm 1,\pm 3,4', 'k=4;\,\pm 1,3'), 'k=\pm 1,2,4,6', 'k=2,4,6;\,\pm 1'), 'k=\pm1,2,4,6', 'k=2,4,6;\,\pm 1'), 'k=\pm 1,2,6', 'k=2,6;\,\pm 1'), 'k=\pm 1,2,4', 'k=2,4;\,\pm 1'), replace(replace(replace(replace(replace(replace(r.sources, 'k=\pm 1,2,\pm 3,4,6', 'k=2,4,6;\,\pm 1,3'), 'k=\pm 1,\pm 3,4', 'k=4;\,\pm 1,3'), 'k=\pm 1,2,4,6', 'k=2,4,6;\,\pm 1'), 'k=\pm1,2,4,6', 'k=2,4,6;\,\pm 1'), 'k=\pm 1,2,6', 'k=2,6;\,\pm 1'), 'k=\pm 1,2,4', 'k=2,4;\,\pm 1'), replace(replace(replace(replace(replace(replace(r.further, 'k=\pm 1,2,\pm 3,4,6', 'k=2,4,6;\,\pm 1,3'), 'k=\pm 1,\pm 3,4', 'k=4;\,\pm 1,3'), 'k=\pm 1,2,4,6', 'k=2,4,6;\,\pm 1'), 'k=\pm1,2,4,6', 'k=2,4,6;\,\pm 1'), 'k=\pm 1,2,6', 'k=2,6;\,\pm 1'), 'k=\pm 1,2,4', 'k=2,4;\,\pm 1'),
       'Signed powers written after one plus-minus sign'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE (instr(r.title, 'k=\pm 1,2,\pm 3,4,6') > 0 OR instr(r.title, 'k=\pm 1,\pm 3,4') > 0 OR instr(r.title, 'k=\pm 1,2,4,6') > 0 OR instr(r.title, 'k=\pm1,2,4,6') > 0 OR instr(r.title, 'k=\pm 1,2,6') > 0 OR instr(r.title, 'k=\pm 1,2,4') > 0 OR instr(r.body, 'k=\pm 1,2,\pm 3,4,6') > 0 OR instr(r.body, 'k=\pm 1,\pm 3,4') > 0 OR instr(r.body, 'k=\pm 1,2,4,6') > 0 OR instr(r.body, 'k=\pm1,2,4,6') > 0 OR instr(r.body, 'k=\pm 1,2,6') > 0 OR instr(r.body, 'k=\pm 1,2,4') > 0 OR instr(r.sources, 'k=\pm 1,2,\pm 3,4,6') > 0 OR instr(r.sources, 'k=\pm 1,\pm 3,4') > 0 OR instr(r.sources, 'k=\pm 1,2,4,6') > 0 OR instr(r.sources, 'k=\pm1,2,4,6') > 0 OR instr(r.sources, 'k=\pm 1,2,6') > 0 OR instr(r.sources, 'k=\pm 1,2,4') > 0 OR instr(r.further, 'k=\pm 1,2,\pm 3,4,6') > 0 OR instr(r.further, 'k=\pm 1,\pm 3,4') > 0 OR instr(r.further, 'k=\pm 1,2,4,6') > 0 OR instr(r.further, 'k=\pm1,2,4,6') > 0 OR instr(r.further, 'k=\pm 1,2,6') > 0 OR instr(r.further, 'k=\pm 1,2,4') > 0)
  AND p.slug NOT IN ('family-unattributed-4-2-3-conic', 'family-unattributed-4-3-3-k124', 'family-choudhry-4-3-3-unit-term', 'family-choudhry-4-3-3', 'family-piezas-5-4-4', 'family-unattributed-5-4-6');

UPDATE posts
SET current_revision_id = (SELECT max(id) FROM post_revisions WHERE post_id = posts.id AND author_name = 'Claude Opus 5.5 (AI)' AND comment LIKE 'Signed powers written after one plus-minus sign%')
WHERE id IN (SELECT post_id FROM post_revisions WHERE author_name = 'Claude Opus 5.5 (AI)' AND comment LIKE 'Signed powers written after one plus-minus sign%');
