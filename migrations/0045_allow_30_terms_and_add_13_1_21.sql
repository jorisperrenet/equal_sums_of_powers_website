-- (13, 1, 21), the smallest solved one-term case for 13th powers (Jaroslaw
-- Wroblewski, 2003, from http://euler.free.fr/database.txt), needs 21 terms on
-- one side, beyond CHECK (... BETWEEN 1 AND 20). SQLite cannot alter a CHECK in
-- place, so the categories table is rebuilt with a limit of 30 per side, the
-- same way migration 0028 raised it from 12 to 20.
--
-- The rebuild keeps every row and every link:
--   * Foreign keys are deferred, so submissions, search_claims and
--     target_coverage may point at the briefly absent table; they are checked
--     at commit, when the rebuilt table holds the same ids.
--   * DROP TABLE runs an implicit DELETE, which would cascade into
--     category_resources and post_categories (ON DELETE CASCADE) and empty
--     them, so those links are copied aside first and restored afterwards.
--     post_categories comes from migration 0043_research_posts_and_editors,
--     which must therefore be applied before this one.
--   * The table is recreated under its own name rather than renamed into
--     place, so the triggers and the view on other tables that name it stay
--     valid untouched.
--   * DROP TABLE also drops the site_version triggers on categories; they are
--     recreated below, before the insert that should bump the version.
PRAGMA defer_foreign_keys = true;

CREATE TABLE categories_backup AS SELECT * FROM categories;
CREATE TABLE category_resources_backup AS SELECT * FROM category_resources;
CREATE TABLE post_categories_backup AS SELECT * FROM post_categories;

DROP TABLE categories;

CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  exponent INTEGER NOT NULL CHECK (exponent BETWEEN 2 AND 20),
  left_count INTEGER NOT NULL CHECK (left_count BETWEEN 1 AND 30),
  right_count INTEGER NOT NULL CHECK (right_count BETWEEN 1 AND 30),
  format TEXT NOT NULL CHECK (format IN ('equality', 'near_miss', 'target')),
  notation TEXT,
  submission_count INTEGER NOT NULL DEFAULT 0
);

INSERT INTO categories (id, exponent, left_count, right_count, format, notation, submission_count)
SELECT id, exponent, left_count, right_count, format, notation, submission_count
FROM categories_backup;

INSERT OR IGNORE INTO category_resources SELECT * FROM category_resources_backup;
INSERT OR IGNORE INTO post_categories SELECT * FROM post_categories_backup;

DROP TABLE categories_backup;
DROP TABLE category_resources_backup;
DROP TABLE post_categories_backup;

CREATE TRIGGER site_version_after_categories_insert AFTER INSERT ON categories
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER site_version_after_categories_update AFTER UPDATE OF id, exponent, left_count, right_count, format, notation ON categories
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER site_version_after_categories_delete AFTER DELETE ON categories
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

INSERT OR IGNORE INTO categories (id, exponent, left_count, right_count, format, notation)
VALUES ('13-1-21', 13, 1, 21, 'equality', NULL);

-- Recomputed with exact integers; primitive.
INSERT OR IGNORE INTO submissions (id, category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at)
SELECT 'euler-13121-274', '13-1-21', c.id, '[274]',
       '[259,247,235,210,210,208,205,180,175,162,157,150,149,106,100,80,58,45,26,26,16]',
       NULL, '2003-04-20T00:00:00Z'
FROM contributors c
WHERE c.name = 'Jaroslaw Wroblewski';

INSERT OR IGNORE INTO submission_resources (submission_id, resource_id, role)
SELECT s.id, r.id, 'source'
FROM submissions s
JOIN resources r ON r.url = 'http://euler.free.fr/database.txt'
WHERE s.id = 'euler-13121-274';

INSERT OR IGNORE INTO category_resources (category_id, resource_id)
SELECT '13-1-21', id FROM resources WHERE url = 'http://euler.free.fr/database.txt';
