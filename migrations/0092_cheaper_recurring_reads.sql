-- Three recurring reads made cheaper.
--
-- In production these three queries were 39% of all rows read while nothing
-- was being changed (measured with `wrangler d1 insights` on 23 December 2026):
--
--   * The list of references (every row of resources), read by each category
--     page to number its references. It was cached under the version of the
--     page's power, so it was read again for each of the 18 powers and after
--     every new solution of a power, although references change rarely.
--   * The list of all search claims, read the same way by each category page,
--     which shows only the claims of its own category. The page now reads just
--     those (src/lib/server/search-claims.ts) and needs nothing from here.
--   * The category a power's address leads to, the one with the most
--     solutions: it sorted every category of the power to find one row.
--
-- 1. Versions of their own for the references and for the search claims, so
--    that the lists are read again only when they change. An update or removal
--    of a reference, and a renamed contributor, already raise every page
--    version (migration 0087); what is added here are the remaining changes.

INSERT INTO page_versions (name) VALUES ('references'), ('search-claims');

CREATE TRIGGER page_version_references_after_insert
AFTER INSERT ON resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'references'; END;

CREATE TRIGGER page_version_search_claims_after_insert
AFTER INSERT ON search_claims
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

CREATE TRIGGER page_version_search_claims_after_update
AFTER UPDATE ON search_claims
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

CREATE TRIGGER page_version_search_claims_after_delete
AFTER DELETE ON search_claims
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

CREATE TRIGGER page_version_search_claims_after_link_insert
AFTER INSERT ON search_claim_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

CREATE TRIGGER page_version_search_claims_after_link_update
AFTER UPDATE ON search_claim_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

CREATE TRIGGER page_version_search_claims_after_link_delete
AFTER DELETE ON search_claim_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

-- 2. The categories that have solutions, per power, in the order in which a
--    power's address picks one: the first entry is the answer. Categories
--    without solutions, most of the table, are not in it.

CREATE INDEX categories_top_of_power
  ON categories(exponent, submission_count DESC, left_count + right_count, left_count, id)
  WHERE submission_count > 0;
