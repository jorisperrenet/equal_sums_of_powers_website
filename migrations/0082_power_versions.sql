-- A version per power, so that a change rebuilds only the pages it touches.
--
-- Finished pages are kept in the cache under a version number, and a page is
-- rebuilt when that number changes. With the one number of site_version
-- (migration 0027) every new solution threw away every page of the site: some
-- two thousand category pages, each rebuilt from the database on its next
-- visit. A category page shows only its own power: its solutions, the grid of
-- that power's categories, their search coverage and references. So the pages
-- of a power are now kept under that power's version, which rises only when
-- something they show changes.
--
-- site_version stays as it is and still rises with every change. The pages
-- that show the whole site (the home page, References, Multigrade, the
-- sitemap) keep using it.
--
-- solution_count is the number of solutions of the power, for the bar of
-- powers, where a power without solutions is tinted. When it moves between
-- zero and one, every power's version rises, since that bar is on every page.
--
-- What raises a power's version: its solutions and their references, its
-- categories and their references, and its search claims. A changed
-- contributor name or reference raises every power's version; both are rare.

CREATE TABLE power_versions (
  exponent INTEGER PRIMARY KEY,
  version INTEGER NOT NULL DEFAULT 1,
  solution_count INTEGER NOT NULL DEFAULT 0
);

INSERT INTO power_versions (exponent, solution_count)
SELECT exponent, SUM(submission_count) FROM categories GROUP BY exponent;

-- A page reads the categories of one power; without this index that would go
-- through all of them.
CREATE INDEX categories_by_exponent ON categories(exponent);

-- Solutions.

CREATE TRIGGER power_version_after_submissions_insert
AFTER INSERT ON submissions
BEGIN
  UPDATE power_versions SET version = version + 1, solution_count = solution_count + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
  UPDATE power_versions SET version = version + 1
  WHERE (SELECT p.solution_count FROM power_versions p JOIN categories c ON c.exponent = p.exponent
         WHERE c.id = NEW.category_id) = 1;
END;

CREATE TRIGGER power_version_after_submissions_delete
AFTER DELETE ON submissions
BEGIN
  UPDATE power_versions SET version = version + 1, solution_count = solution_count - 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = OLD.category_id);
  UPDATE power_versions SET version = version + 1
  WHERE (SELECT p.solution_count FROM power_versions p JOIN categories c ON c.exponent = p.exponent
         WHERE c.id = OLD.category_id) = 0;
END;

CREATE TRIGGER power_version_after_submissions_update
AFTER UPDATE OF category_id, contributor_id, left_terms, right_terms, tool_text,
  discovered_at, date_note, family_k, also_exponents ON submissions
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

CREATE TRIGGER power_version_after_submissions_move
AFTER UPDATE OF category_id ON submissions
WHEN OLD.category_id IS NOT NEW.category_id
BEGIN
  UPDATE power_versions SET version = version + 1, solution_count = solution_count - 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = OLD.category_id);
  UPDATE power_versions SET solution_count = solution_count + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

-- The references of a solution.

CREATE TRIGGER power_version_after_submission_resources_insert
AFTER INSERT ON submission_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM submissions s JOIN categories c ON c.id = s.category_id
                    WHERE s.id = NEW.submission_id);
END;

CREATE TRIGGER power_version_after_submission_resources_update
AFTER UPDATE ON submission_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM submissions s JOIN categories c ON c.id = s.category_id
                    WHERE s.id = NEW.submission_id);
END;

CREATE TRIGGER power_version_after_submission_resources_delete
AFTER DELETE ON submission_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM submissions s JOIN categories c ON c.id = s.category_id
                    WHERE s.id = OLD.submission_id);
END;

-- Categories. A new one may be the first of its power, and it adds a cell to
-- the grid of that power.

CREATE TRIGGER power_version_after_categories_insert
AFTER INSERT ON categories
BEGIN
  INSERT OR IGNORE INTO power_versions (exponent) VALUES (NEW.exponent);
  UPDATE power_versions SET version = version + 1;
END;

CREATE TRIGGER power_version_after_categories_update
AFTER UPDATE OF id, exponent, left_count, right_count, format, notation, note ON categories
BEGIN
  UPDATE power_versions SET version = version + 1 WHERE exponent IN (OLD.exponent, NEW.exponent);
END;

CREATE TRIGGER power_version_after_categories_delete
AFTER DELETE ON categories
BEGIN
  UPDATE power_versions SET version = version + 1 WHERE exponent = OLD.exponent;
END;

-- The references of a category.

CREATE TRIGGER power_version_after_category_resources_insert
AFTER INSERT ON category_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

CREATE TRIGGER power_version_after_category_resources_update
AFTER UPDATE ON category_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

CREATE TRIGGER power_version_after_category_resources_delete
AFTER DELETE ON category_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = OLD.category_id);
END;

-- Search claims and their references.

CREATE TRIGGER power_version_after_search_claims_insert
AFTER INSERT ON search_claims
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

CREATE TRIGGER power_version_after_search_claims_update
AFTER UPDATE ON search_claims
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

CREATE TRIGGER power_version_after_search_claims_delete
AFTER DELETE ON search_claims
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = OLD.category_id);
END;

CREATE TRIGGER power_version_after_search_claim_resources_insert
AFTER INSERT ON search_claim_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM search_claims k JOIN categories c ON c.id = k.category_id
                    WHERE k.id = NEW.search_claim_id);
END;

CREATE TRIGGER power_version_after_search_claim_resources_delete
AFTER DELETE ON search_claim_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM search_claims k JOIN categories c ON c.id = k.category_id
                    WHERE k.id = OLD.search_claim_id);
END;

-- A renamed contributor or a changed reference may be shown on any page.

CREATE TRIGGER power_version_after_contributors_update
AFTER UPDATE OF name ON contributors
BEGIN
  UPDATE power_versions SET version = version + 1;
END;

CREATE TRIGGER power_version_after_resources_update
AFTER UPDATE ON resources
BEGIN
  UPDATE power_versions SET version = version + 1;
END;

CREATE TRIGGER power_version_after_resources_delete
AFTER DELETE ON resources
BEGIN
  UPDATE power_versions SET version = version + 1;
END;
