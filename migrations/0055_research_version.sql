-- A version number for the research pages, like site_version (migration 0027)
-- for the archive: triggers raise it on every change to what a research page
-- or a list of research pages shows. Finished pages are cached under both
-- numbers (src/lib/server/page-cache.ts), so a cached page is never stale and
-- an edit to a note does not throw away the cached tables of the archive.
--
-- Storing a rendering (post_renderings, and the title_html, excerpt_html and
-- render_version columns of a revision) changes nothing a visitor sees, so
-- those writes are not watched.
--
-- Additive: one table with one row, and triggers.

CREATE TABLE IF NOT EXISTS research_version (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  version INTEGER NOT NULL
);
INSERT OR IGNORE INTO research_version (id, version) VALUES (1, 1);

CREATE TRIGGER research_version_after_posts_insert AFTER INSERT ON posts
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER research_version_after_posts_update AFTER UPDATE ON posts
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER research_version_after_posts_delete AFTER DELETE ON posts
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

CREATE TRIGGER research_version_after_post_revisions_insert AFTER INSERT ON post_revisions
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER research_version_after_post_revisions_update
AFTER UPDATE OF post_id, author_name, title, body, sources, further, comment, created_at ON post_revisions
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER research_version_after_post_revisions_delete AFTER DELETE ON post_revisions
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

CREATE TRIGGER research_version_after_post_categories_insert AFTER INSERT ON post_categories
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER research_version_after_post_categories_update AFTER UPDATE ON post_categories
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER research_version_after_post_categories_delete AFTER DELETE ON post_categories
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

CREATE TRIGGER research_version_after_post_files_insert AFTER INSERT ON post_files
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER research_version_after_post_files_update AFTER UPDATE ON post_files
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER research_version_after_post_files_delete AFTER DELETE ON post_files
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;
