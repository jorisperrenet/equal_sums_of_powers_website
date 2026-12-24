-- "Vepir" on Math.SE and MathOverflow is Matej Veselovac, who asked to be credited
-- under his name everywhere. The site had him under both names: two contributors,
-- eight parameterizations titled "Vepir (k, m, n)", the tool of the multigrades
-- found by his method, and the text of some forty research pages.
--
-- Nothing is deleted. Solutions move to the contributor "Matej Veselovac"; the
-- contributor row "Vepir" stays, without solutions. Research pages get a new
-- revision with the name replaced, so their history keeps the old text. Where a
-- page already says "Matej Veselovac (Vepir)" or "Matej Veselovac (Vepir on Stack
-- Exchange)" that wording is kept: it credits him by name and tells which
-- account the posts are under. Addresses (slugs such as family-vepir-9-7-7) do
-- not change, so links keep working.

UPDATE submissions
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Matej Veselovac')
WHERE contributor_id = (SELECT id FROM contributors WHERE name = 'Vepir')
  AND EXISTS (SELECT 1 FROM contributors WHERE name = 'Matej Veselovac');

UPDATE multigrades
SET contributor_id = (SELECT id FROM contributors WHERE name = 'Matej Veselovac')
WHERE contributor_id = (SELECT id FROM contributors WHERE name = 'Vepir')
  AND EXISTS (SELECT 1 FROM contributors WHERE name = 'Matej Veselovac');

UPDATE submissions
SET date_note = replace(date_note, 'Vepir', 'Matej Veselovac')
WHERE date_note GLOB '*Vepir*';

UPDATE submissions
SET tool_text = replace(tool_text, 'Vepir', 'Matej Veselovac')
WHERE tool_text GLOB '*Vepir*';

UPDATE multigrades
SET tool_text = replace(tool_text, 'Vepir', 'Matej Veselovac')
WHERE tool_text GLOB '*Vepir*';

UPDATE multigrades
SET date_note = replace(date_note, 'Vepir', 'Matej Veselovac')
WHERE date_note GLOB '*Vepir*';

UPDATE resources
SET title = replace(title, 'Vepir', 'Matej Veselovac')
WHERE title GLOB '*Vepir*' AND title NOT GLOB '*Matej Veselovac*';

-- GLOB is used because it is case-sensitive: LIKE would also match the lower-case
-- "vepir" in addresses such as /research/family-vepir-9-7-7/, which stay.
--
-- Research pages: one new revision for each page whose current text names him
-- as Vepir outside the two wordings that are kept. char(1) and char(2) stand in
-- for those wordings while the name is replaced. A title "Vepir (9, 7, 7)" is a
-- family named after its discoverer, which the site writes by surname.
INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT r.post_id, 'Claude Fable 5.2 (AI)',
  replace(replace(replace(replace(replace(replace(r.title,
    'Matej Veselovac (Vepir on Stack Exchange)', char(1)), 'Matej Veselovac (Vepir)', char(2)),
    'Vepir $(', 'Veselovac $('), 'Vepir', 'Matej Veselovac'),
    char(1), 'Matej Veselovac (Vepir on Stack Exchange)'), char(2), 'Matej Veselovac (Vepir)'),
  replace(replace(replace(replace(replace(replace(r.body,
    'Matej Veselovac (Vepir on Stack Exchange)', char(1)), 'Matej Veselovac (Vepir)', char(2)),
    'Vepir $(', 'Veselovac $('), 'Vepir', 'Matej Veselovac'),
    char(1), 'Matej Veselovac (Vepir on Stack Exchange)'), char(2), 'Matej Veselovac (Vepir)'),
  replace(replace(replace(replace(replace(replace(r.sources,
    'Matej Veselovac (Vepir on Stack Exchange)', char(1)), 'Matej Veselovac (Vepir)', char(2)),
    'Vepir $(', 'Veselovac $('), 'Vepir', 'Matej Veselovac'),
    char(1), 'Matej Veselovac (Vepir on Stack Exchange)'), char(2), 'Matej Veselovac (Vepir)'),
  replace(replace(replace(replace(replace(replace(r.further,
    'Matej Veselovac (Vepir on Stack Exchange)', char(1)), 'Matej Veselovac (Vepir)', char(2)),
    'Vepir $(', 'Veselovac $('), 'Vepir', 'Matej Veselovac'),
    char(1), 'Matej Veselovac (Vepir on Stack Exchange)'), char(2), 'Matej Veselovac (Vepir)'),
  'Credit Matej Veselovac under his name'
FROM posts p
JOIN post_revisions r ON r.id = p.current_revision_id
WHERE replace(replace(r.title || r.body || r.sources || r.further,
        'Matej Veselovac (Vepir on Stack Exchange)', ''), 'Matej Veselovac (Vepir)', '') GLOB '*Vepir*';

UPDATE posts
SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id)
WHERE id IN (
  SELECT post_id FROM post_revisions WHERE comment = 'Credit Matej Veselovac under his name'
);
