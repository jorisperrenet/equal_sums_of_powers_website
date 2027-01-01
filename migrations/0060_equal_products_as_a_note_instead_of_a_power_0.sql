-- Equal products are no power: a power 0 would mean a sum of ones on this site. The pages that
-- wrote equal products as k = 0 say so in words instead; k = -1, equal sums of reciprocals, stays.
-- Each page gets a new revision.

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', replace(r.title, '$((k=-1,0,1,3),\,4,\,4)$: from Choudhry', '$((k=-1,1,3),\,4,\,4)$: from Choudhry, equal products'), replace(replace(replace(r.body, 'The power $k=0$ stands for equal products and $k=-1$ for equal sums of reciprocals.', 'The power $k=-1$ stands for equal sums of reciprocals.'), '$[-30,4,5,21]=[-28,3,10,15]$ for $k=-1,0,1,3$.', '$[-30,4,5,21]=[-28,3,10,15]$ for $k=-1,1,3$, with equal products.'), 'for $k=-1,0,1,3$, both arrangements', 'for $k=-1,1,3$ and the products, both arrangements'), r.sources, r.further, 'Equal products as a note, instead of a power 0'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-chen-k-1013-4-4';
UPDATE posts SET current_revision_id = (SELECT max(id) FROM post_revisions WHERE post_id = posts.id)
WHERE slug = 'family-chen-k-1013-4-4';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', replace(r.title, '$((k=-1,0,1,2,3,5),\,6,\,6)$: from Choudhry', '$((k=-1,1,2,3,5),\,6,\,6)$: from Choudhry, equal products'), replace(replace(replace(r.body, '**In positive whole numbers.** $k=0$ stands for equal products. In positive', '**In positive whole numbers.** In positive'), '$[-88,-65,6,14,28,105]=[-84,-70,7,10,33,104]$ for $k=-1,0,1,2,3,5$.', '$[-88,-65,6,14,28,105]=[-84,-70,7,10,33,104]$ for $k=-1,1,2,3,5$, with equal products.'), 'for $k=-1,0,1,2,3,5$', 'for $k=-1,1,2,3,5$ and the products'), r.sources, r.further, 'Equal products as a note, instead of a power 0'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-chen-k-101235-6-6';
UPDATE posts SET current_revision_id = (SELECT max(id) FROM post_revisions WHERE post_id = posts.id)
WHERE slug = 'family-chen-k-101235-6-6';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', r.title, replace(r.body, 'for $k=0,1,2,3$ ($k=0$ meaning equal products):', 'for $k=1,2,3$ with equal products:'), r.sources, r.further, 'Equal products as a note, instead of a power 0'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-chen-k123-5-5-equal-products';
UPDATE posts SET current_revision_id = (SELECT max(id) FROM post_revisions WHERE post_id = posts.id)
WHERE slug = 'family-chen-k123-5-5-equal-products';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', r.title, replace(r.body, 'for $k=0,1,2,3$:', 'for $k=1,2,3$ with equal products:'), r.sources, r.further, 'Equal products as a note, instead of a power 0'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-chen-k123-5-5-generating-functions';
UPDATE posts SET current_revision_id = (SELECT max(id) FROM post_revisions WHERE post_id = posts.id)
WHERE slug = 'family-chen-k123-5-5-generating-functions';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', r.title, replace(r.body, 'with signs for $k=-1,0,1,3$.', 'with signs for $k=-1,1,3$, with equal products.'), r.sources, r.further, 'Equal products as a note, instead of a power 0'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-choudhry-k123-4-4-reciprocals';
UPDATE posts SET current_revision_id = (SELECT max(id) FROM post_revisions WHERE post_id = posts.id)
WHERE slug = 'family-choudhry-k123-4-4-reciprocals';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT p.id, 'Claude Opus 5.5 (AI)', r.title, replace(r.body, 'with signs for $k=-1,0,1,2,3,5$.', 'with signs for $k=-1,1,2,3,5$, with equal products.'), r.sources, r.further, 'Equal products as a note, instead of a power 0'
FROM posts p JOIN post_revisions r ON r.id = p.current_revision_id
WHERE p.slug = 'family-choudhry-k12345-6-6-reciprocals';
UPDATE posts SET current_revision_id = (SELECT max(id) FROM post_revisions WHERE post_id = posts.id)
WHERE slug = 'family-choudhry-k12345-6-6-reciprocals';
