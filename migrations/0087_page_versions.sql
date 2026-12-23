-- Versions for two things that change far less often than the site as a whole.
--
-- Cached results are kept under a version of the data and read again when it
-- rises. Under site_version (migration 0027), which rises with every change,
-- the sitemap and the Multigrade page were read again from the database after
-- every new solution, although most solutions change neither.
--
--   'categories'  which categories exist and which of them have a solution:
--                 the sitemap (it lists the categories with solutions) and the
--                 category lists of the search coverage and Multigrade pages.
--                 It rises when a category is added, removed or renamed, or
--                 gets its first solution or loses its last.
--   'multigrade'  what the Multigrade page shows: it rises when a multigrade is
--                 added, removed or changed, in a category or in the
--                 multigrades table, or when a credit shown there changes.

CREATE TABLE page_versions (
  name TEXT PRIMARY KEY,
  version INTEGER NOT NULL DEFAULT 1
);

INSERT INTO page_versions (name) VALUES ('categories'), ('multigrade');

CREATE TRIGGER page_version_categories_after_insert
AFTER INSERT ON categories
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'categories'; END;

CREATE TRIGGER page_version_categories_after_delete
AFTER DELETE ON categories
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'categories'; END;

CREATE TRIGGER page_version_categories_after_update
AFTER UPDATE OF id, exponent, left_count, right_count, format, notation ON categories
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'categories'; END;

-- The first solution of a category, or the loss of its last.
CREATE TRIGGER page_version_categories_after_count
AFTER UPDATE OF submission_count ON categories
WHEN (OLD.submission_count = 0) <> (NEW.submission_count = 0)
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'categories'; END;

-- Every multigrade has one row for power 0 in the index (migration 0081), which
-- is written whenever the multigrade is added, removed or changed.
CREATE TRIGGER page_version_multigrade_after_index_insert
AFTER INSERT ON multigrade_powers
WHEN NEW.power = 0
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

CREATE TRIGGER page_version_multigrade_after_index_delete
AFTER DELETE ON multigrade_powers
WHEN OLD.power = 0
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- Credits and references shown on the Multigrade page.
CREATE TRIGGER page_version_multigrade_after_submission_credit
AFTER UPDATE OF contributor_id, tool_text, date_note, left_terms, right_terms ON submissions
WHEN NEW.also_exponents IS NOT NULL
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

CREATE TRIGGER page_version_multigrade_after_multigrade_update
AFTER UPDATE ON multigrades
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

CREATE TRIGGER page_version_multigrade_after_reference_insert
AFTER INSERT ON multigrade_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

CREATE TRIGGER page_version_multigrade_after_reference_update
AFTER UPDATE ON multigrade_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

CREATE TRIGGER page_version_multigrade_after_reference_delete
AFTER DELETE ON multigrade_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- A renamed contributor or a changed reference may be shown on either.
CREATE TRIGGER page_version_after_contributor_update
AFTER UPDATE OF name ON contributors
BEGIN UPDATE page_versions SET version = version + 1; END;

CREATE TRIGGER page_version_after_resource_update
AFTER UPDATE ON resources
BEGIN UPDATE page_versions SET version = version + 1; END;

CREATE TRIGGER page_version_after_resource_delete
AFTER DELETE ON resources
BEGIN UPDATE page_versions SET version = version + 1; END;
