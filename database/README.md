# The database

Written by `scripts/describe-database.mjs` (`npm run db:describe`) from the migrations; do not edit.
It describes the database after migrations 0001 to 0001: 27 tables, 21 indexes, 114 triggers.
The full definitions are in [schema.sql](schema.sql).

## What a change sets in motion

For each table and each kind of change: the triggers that fire, the tables they write, and,
indented, what those writes fire in turn. An update names the columns it sets, and fires only the
triggers on those columns. A condition is given as the trigger states it.

### categories

**Insert**

- `page_version_categories_after_insert`: updates `page_versions` (version) (migration 0001)
- `power_version_after_categories_insert`: inserts `power_versions`, updates `power_versions` (version) (migration 0001)
- `site_version_after_categories_insert`: updates `site_version` (version) (migration 0001)

**Update**

- `page_version_categories_after_count` of `submission_count`: updates `page_versions` (version). Only when `(OLD.submission_count = 0) <> (NEW.submission_count = 0)` (migration 0001)
- `page_version_categories_after_update` of `id`, `exponent`, `left_count`, `right_count`, `format`, `notation`: updates `page_versions` (version) (migration 0001)
- `power_version_after_categories_update` of `id`, `exponent`, `left_count`, `right_count`, `format`, `notation`, `note`: updates `power_versions` (version) (migration 0001)
- `site_version_after_categories_note` of `note`: updates `site_version` (version) (migration 0001)
- `site_version_after_categories_update` of `id`, `exponent`, `left_count`, `right_count`, `format`, `notation`: updates `site_version` (version) (migration 0001)

**Delete**

- `page_version_categories_after_delete`: updates `page_versions` (version) (migration 0001)
- `power_version_after_categories_delete`: updates `power_versions` (version) (migration 0001)
- `site_version_after_categories_delete`: updates `site_version` (version) (migration 0001)

### category_resources

**Insert**

- `power_version_after_category_resources_insert`: updates `power_versions` (version) (migration 0001)
- `site_version_after_category_resources_insert`: updates `site_version` (version) (migration 0001)

**Update**

- `power_version_after_category_resources_update`: updates `power_versions` (version) (migration 0001)
- `site_version_after_category_resources_update`: updates `site_version` (version) (migration 0001)

**Delete**

- `power_version_after_category_resources_delete`: updates `power_versions` (version) (migration 0001)
- `site_version_after_category_resources_delete`: updates `site_version` (version) (migration 0001)

### contributors

**Insert**

- `site_version_after_contributors_insert`: updates `site_version` (version) (migration 0001)

**Update**

- `page_version_after_contributor_update` of `name`: updates `page_versions` (version) (migration 0001)
- `power_version_after_contributors_update` of `name`: updates `power_versions` (version) (migration 0001)
- `site_version_after_contributors_update`: updates `site_version` (version) (migration 0001)

**Delete**

- `site_version_after_contributors_delete`: updates `site_version` (version) (migration 0001)

### multigrade_powers

**Insert**

- `multigrade_groups_after_index_insert`: inserts `multigrade_groups`, updates `multigrade_groups` (count). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
- `page_version_multigrade_after_index_insert`: updates `page_versions` (version). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)

**Delete**

- `multigrade_groups_after_index_delete`: updates `multigrade_groups` (count), deletes `multigrade_groups`. Only when `OLD.power = 0` (migration 0001)
- `page_version_multigrade_after_index_delete`: updates `page_versions` (version). Only when `OLD.power = 0` (migration 0001)

### multigrade_resources

**Insert**

- `page_version_multigrade_after_reference_insert`: updates `page_versions` (version) (migration 0001)

**Update**

- `page_version_multigrade_after_reference_update`: updates `page_versions` (version) (migration 0001)

**Delete**

- `page_version_multigrade_after_reference_delete`: updates `page_versions` (version) (migration 0001)

### multigrades

**Insert**

- `multigrade_powers_after_multigrade_insert`: inserts `multigrade_powers` (migration 0001)
  - `multigrade_groups_after_index_insert`: inserts `multigrade_groups`, updates `multigrade_groups` (count). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
  - `page_version_multigrade_after_index_insert`: updates `page_versions` (version). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
- `multigrades_normalize_after_insert`: updates `multigrades` (max_term, discovered_at). Only when `NEW.max_term IS NULL OR strftime('%Y-%m-%dT%H:%M:%SZ', NEW.discovered_at) IS NOT NEW.discovered_at` (migration 0001)
  - `multigrade_powers_after_multigrade_update` of `exponent`, `left_count`, `right_count`, `exponents`, `discovered_at`, `max_term`: deletes `multigrade_powers`, inserts `multigrade_powers` (migration 0001)
    - `multigrade_groups_after_index_delete`: updates `multigrade_groups` (count), deletes `multigrade_groups`. Only when `OLD.power = 0` (migration 0001)
    - `page_version_multigrade_after_index_delete`: updates `page_versions` (version). Only when `OLD.power = 0` (migration 0001)
    - `multigrade_groups_after_index_insert`: inserts `multigrade_groups`, updates `multigrade_groups` (count). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
    - `page_version_multigrade_after_index_insert`: updates `page_versions` (version). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
  - `page_version_multigrade_after_multigrade_update`: updates `page_versions` (version) (migration 0001)
  - `site_version_after_multigrades_update`: updates `site_version` (version) (migration 0001)
- `site_version_after_multigrades_insert`: updates `site_version` (version). Only when `(SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)

**Update**

- `multigrade_powers_after_multigrade_update` of `exponent`, `left_count`, `right_count`, `exponents`, `discovered_at`, `max_term`: deletes `multigrade_powers`, inserts `multigrade_powers` (migration 0001)
  - `multigrade_groups_after_index_delete`: updates `multigrade_groups` (count), deletes `multigrade_groups`. Only when `OLD.power = 0` (migration 0001)
  - `page_version_multigrade_after_index_delete`: updates `page_versions` (version). Only when `OLD.power = 0` (migration 0001)
  - `multigrade_groups_after_index_insert`: inserts `multigrade_groups`, updates `multigrade_groups` (count). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
  - `page_version_multigrade_after_index_insert`: updates `page_versions` (version). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
- `page_version_multigrade_after_multigrade_update`: updates `page_versions` (version) (migration 0001)
- `site_version_after_multigrades_update`: updates `site_version` (version) (migration 0001)

**Delete**

- `multigrade_powers_after_multigrade_delete`: deletes `multigrade_powers` (migration 0001)
  - `multigrade_groups_after_index_delete`: updates `multigrade_groups` (count), deletes `multigrade_groups`. Only when `OLD.power = 0` (migration 0001)
  - `page_version_multigrade_after_index_delete`: updates `page_versions` (version). Only when `OLD.power = 0` (migration 0001)
- `site_version_after_multigrades_delete`: updates `site_version` (version) (migration 0001)

### parameterization_shapes

**Insert**

- `research_version_after_parameterization_shapes_insert`: updates `research_version` (version) (migration 0001)

**Update**

- `research_version_after_parameterization_shapes_update`: updates `research_version` (version) (migration 0001)

**Delete**

- `research_version_after_parameterization_shapes_delete`: updates `research_version` (version) (migration 0001)

### post_categories

**Insert**

- `research_version_after_post_categories_insert`: updates `research_version` (version) (migration 0001)

**Update**

- `research_version_after_post_categories_update`: updates `research_version` (version) (migration 0001)

**Delete**

- `research_version_after_post_categories_delete`: updates `research_version` (version) (migration 0001)

### post_files

**Insert**

- `research_version_after_post_files_insert`: updates `research_version` (version) (migration 0001)

**Update**

- `research_version_after_post_files_update`: updates `research_version` (version) (migration 0001)

**Delete**

- `research_version_after_post_files_delete`: updates `research_version` (version) (migration 0001)

### post_parameterizations

**Insert**

- `research_version_after_post_parameterizations_insert`: updates `research_version` (version) (migration 0001)

**Update**

- `research_version_after_post_parameterizations_update`: updates `research_version` (version) (migration 0001)

**Delete**

- `research_version_after_post_parameterizations_delete`: updates `research_version` (version) (migration 0001)

### post_revisions

**Insert**

- `research_version_after_post_revisions_insert`: updates `research_version` (version) (migration 0001)

**Update**

- `research_version_after_post_revisions_update` of `post_id`, `author_name`, `title`, `body`, `sources`, `further`, `comment`, `created_at`: updates `research_version` (version) (migration 0001)

**Delete**

- `research_version_after_post_revisions_delete`: updates `research_version` (version) (migration 0001)

### posts

**Insert**

- `research_version_after_posts_insert`: updates `research_version` (version) (migration 0001)

**Update**

- `research_version_after_posts_update`: updates `research_version` (version) (migration 0001)

**Delete**

- `research_version_after_posts_delete`: updates `research_version` (version) (migration 0001)

### resources

**Insert**

- `page_version_references_after_insert`: updates `page_versions` (version) (migration 0001)
- `resource_submission_counts_after_resource_insert`: inserts `resource_submission_counts` (migration 0001)
- `site_version_after_resources_insert`: updates `site_version` (version) (migration 0001)

**Update**

- `page_version_after_resource_update`: updates `page_versions` (version) (migration 0001)
- `power_version_after_resources_update`: updates `power_versions` (version) (migration 0001)
- `site_version_after_resources_update`: updates `site_version` (version) (migration 0001)

**Delete**

- `page_version_after_resource_delete`: updates `page_versions` (version) (migration 0001)
- `power_version_after_resources_delete`: updates `power_versions` (version) (migration 0001)
- `resource_submission_counts_after_resource_delete`: deletes `resource_submission_counts` (migration 0001)
- `site_version_after_resources_delete`: updates `site_version` (version) (migration 0001)

### search_claim_resources

**Insert**

- `page_version_search_claims_after_link_insert`: updates `page_versions` (version) (migration 0001)
- `power_version_after_search_claim_resources_insert`: updates `power_versions` (version) (migration 0001)
- `site_version_after_search_claim_resources_insert`: updates `site_version` (version) (migration 0001)

**Update**

- `page_version_search_claims_after_link_update`: updates `page_versions` (version) (migration 0001)
- `site_version_after_search_claim_resources_update`: updates `site_version` (version) (migration 0001)

**Delete**

- `page_version_search_claims_after_link_delete`: updates `page_versions` (version) (migration 0001)
- `power_version_after_search_claim_resources_delete`: updates `power_versions` (version) (migration 0001)
- `site_version_after_search_claim_resources_delete`: updates `site_version` (version) (migration 0001)

### search_claims

**Insert**

- `page_version_search_claims_after_insert`: updates `page_versions` (version) (migration 0001)
- `power_version_after_search_claims_insert`: updates `power_versions` (version) (migration 0001)
- `search_claims_maximum_rows`: can refuse the change. Only when `(SELECT COUNT(*) FROM search_claims) >= 500` (migration 0001)
- `site_version_after_search_claims_insert`: updates `site_version` (version) (migration 0001)

**Update**

- `page_version_search_claims_after_update`: updates `page_versions` (version) (migration 0001)
- `power_version_after_search_claims_update`: updates `power_versions` (version) (migration 0001)
- `site_version_after_search_claims_update`: updates `site_version` (version) (migration 0001)

**Delete**

- `page_version_search_claims_after_delete`: updates `page_versions` (version) (migration 0001)
- `power_version_after_search_claims_delete`: updates `power_versions` (version) (migration 0001)
- `site_version_after_search_claims_delete`: updates `site_version` (version) (migration 0001)

### submission_resources

**Insert**

- `power_version_after_submission_resources_insert`: updates `power_versions` (version) (migration 0001)
- `resource_submission_counts_after_link_insert`: updates `resource_submission_counts` (submission_count). Only when `(SELECT COUNT(*) FROM submission_resources WHERE submission_id = NEW.submission_id AND resource_id = NEW.resource_id) = 1` (migration 0001)
- `site_version_after_submission_resources_insert`: updates `site_version` (version) (migration 0001)

**Update**

- `power_version_after_submission_resources_update`: updates `power_versions` (version) (migration 0001)
- `resource_submission_counts_after_link_update` of `submission_id`, `resource_id`: updates `resource_submission_counts` (submission_count). Only when `OLD.submission_id IS NOT NEW.submission_id OR OLD.resource_id IS NOT NEW.resource_id` (migration 0001)
- `site_version_after_submission_resources_update`: updates `site_version` (version) (migration 0001)

**Delete**

- `power_version_after_submission_resources_delete`: updates `power_versions` (version) (migration 0001)
- `resource_submission_counts_after_link_delete`: updates `resource_submission_counts` (submission_count). Only when `NOT EXISTS (SELECT 1 FROM submission_resources WHERE submission_id = OLD.submission_id AND resource_id = OLD.resource_id)` (migration 0001)
- `site_version_after_submission_resources_delete`: updates `site_version` (version) (migration 0001)

### submissions

**Insert**

- `categories_count_after_submission_insert`: updates `categories` (submission_count). Only when `(SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
  - `page_version_categories_after_count` of `submission_count`: updates `page_versions` (version). Only when `(OLD.submission_count = 0) <> (NEW.submission_count = 0)` (migration 0001)
- `multigrade_powers_after_submission_insert`: inserts `multigrade_powers`. Only when `NEW.also_exponents IS NOT NULL` (migration 0001)
  - `multigrade_groups_after_index_insert`: inserts `multigrade_groups`, updates `multigrade_groups` (count). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
  - `page_version_multigrade_after_index_insert`: updates `page_versions` (version). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
- `power_version_after_submissions_insert`: updates `power_versions` (version, solution_count). Only when `(SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
- `site_version_after_submissions_insert`: updates `site_version` (version). Only when `(SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
- `submissions_identity_key_after_insert`: updates `submissions` (identity_key). Only when `NEW.identity_key IS NULL` (migration 0001)
- `submissions_normalize_after_insert`: updates `submissions` (max_term, discovered_at). Only when `NEW.max_term IS NULL OR strftime('%Y-%m-%dT%H:%M:%SZ', NEW.discovered_at) IS NOT NEW.discovered_at` (migration 0001)
  - `multigrade_powers_after_submission_update` of `category_id`, `discovered_at`, `max_term`, `also_exponents`: deletes `multigrade_powers`, inserts `multigrade_powers`. Only when `NEW.also_exponents IS NOT NULL OR OLD.also_exponents IS NOT NULL` (migration 0001)
    - `multigrade_groups_after_index_delete`: updates `multigrade_groups` (count), deletes `multigrade_groups`. Only when `OLD.power = 0` (migration 0001)
    - `page_version_multigrade_after_index_delete`: updates `page_versions` (version). Only when `OLD.power = 0` (migration 0001)
    - `multigrade_groups_after_index_insert`: inserts `multigrade_groups`, updates `multigrade_groups` (count). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
    - `page_version_multigrade_after_index_insert`: updates `page_versions` (version). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
  - `power_version_after_submissions_update` of `category_id`, `contributor_id`, `left_terms`, `right_terms`, `tool_text`, `discovered_at`, `date_note`, `family_k`, `also_exponents`: updates `power_versions` (version) (migration 0001)
  - `site_version_after_submissions_update` of `category_id`, `contributor_id`, `left_terms`, `right_terms`, `tool_text`, `discovered_at`, `family_k`: updates `site_version` (version) (migration 0001)
- `submissions_target_n_bounds`: can refuse the change. Only when `EXISTS ( SELECT 1 FROM categories WHERE id = NEW.category_id AND format = 'target' ) AND ( CAST(json_extract(NEW.right_terms, '$[0]') AS INTEGER) < 0 OR CAST(json_extract(NEW.right_terms, '$[0]') AS INTEGER) > 2500 )` (migration 0001)
- `target_coverage_after_insert`: inserts `target_coverage`, updates `target_coverage` (solution_count). Only when `(SELECT active FROM deferred_bookkeeping) = 0 AND (SELECT format FROM categories WHERE id = NEW.category_id) = 'target'` (migration 0001)

**Update**

- `categories_count_after_submission_move` of `category_id`: updates `categories` (submission_count). Only when `OLD.category_id IS NOT NEW.category_id` (migration 0001)
  - `page_version_categories_after_count` of `submission_count`: updates `page_versions` (version). Only when `(OLD.submission_count = 0) <> (NEW.submission_count = 0)` (migration 0001)
- `multigrade_powers_after_submission_update` of `category_id`, `discovered_at`, `max_term`, `also_exponents`: deletes `multigrade_powers`, inserts `multigrade_powers`. Only when `NEW.also_exponents IS NOT NULL OR OLD.also_exponents IS NOT NULL` (migration 0001)
  - `multigrade_groups_after_index_delete`: updates `multigrade_groups` (count), deletes `multigrade_groups`. Only when `OLD.power = 0` (migration 0001)
  - `page_version_multigrade_after_index_delete`: updates `page_versions` (version). Only when `OLD.power = 0` (migration 0001)
  - `multigrade_groups_after_index_insert`: inserts `multigrade_groups`, updates `multigrade_groups` (count). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
  - `page_version_multigrade_after_index_insert`: updates `page_versions` (version). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
- `page_version_multigrade_after_submission_credit` of `contributor_id`, `tool_text`, `date_note`, `left_terms`, `right_terms`: updates `page_versions` (version). Only when `NEW.also_exponents IS NOT NULL` (migration 0001)
- `power_version_after_submissions_move` of `category_id`: updates `power_versions` (version, solution_count). Only when `OLD.category_id IS NOT NEW.category_id` (migration 0001)
- `power_version_after_submissions_update` of `category_id`, `contributor_id`, `left_terms`, `right_terms`, `tool_text`, `discovered_at`, `date_note`, `family_k`, `also_exponents`: updates `power_versions` (version) (migration 0001)
- `site_version_after_submissions_update` of `category_id`, `contributor_id`, `left_terms`, `right_terms`, `tool_text`, `discovered_at`, `family_k`: updates `site_version` (version) (migration 0001)
- `submissions_identity_key_after_update` of `category_id`, `left_terms`, `right_terms`: updates `submissions` (identity_key) (migration 0001)
- `submissions_max_term_after_update` of `left_terms`, `right_terms`: updates `submissions` (max_term) (migration 0001)
  - `multigrade_powers_after_submission_update` of `category_id`, `discovered_at`, `max_term`, `also_exponents`: deletes `multigrade_powers`, inserts `multigrade_powers`. Only when `NEW.also_exponents IS NOT NULL OR OLD.also_exponents IS NOT NULL` (migration 0001)
    - `multigrade_groups_after_index_delete`: updates `multigrade_groups` (count), deletes `multigrade_groups`. Only when `OLD.power = 0` (migration 0001)
    - `page_version_multigrade_after_index_delete`: updates `page_versions` (version). Only when `OLD.power = 0` (migration 0001)
    - `multigrade_groups_after_index_insert`: inserts `multigrade_groups`, updates `multigrade_groups` (count). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
    - `page_version_multigrade_after_index_insert`: updates `page_versions` (version). Only when `NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0` (migration 0001)
- `target_coverage_after_update` of `category_id`, `right_terms`: updates `target_coverage` (solution_count), deletes `target_coverage`, inserts `target_coverage` (migration 0001)

**Delete**

- `categories_count_after_submission_delete`: updates `categories` (submission_count) (migration 0001)
  - `page_version_categories_after_count` of `submission_count`: updates `page_versions` (version). Only when `(OLD.submission_count = 0) <> (NEW.submission_count = 0)` (migration 0001)
- `multigrade_powers_after_submission_delete`: deletes `multigrade_powers`. Only when `OLD.also_exponents IS NOT NULL` (migration 0001)
  - `multigrade_groups_after_index_delete`: updates `multigrade_groups` (count), deletes `multigrade_groups`. Only when `OLD.power = 0` (migration 0001)
  - `page_version_multigrade_after_index_delete`: updates `page_versions` (version). Only when `OLD.power = 0` (migration 0001)
- `power_version_after_submissions_delete`: updates `power_versions` (version, solution_count) (migration 0001)
- `site_version_after_submissions_delete`: updates `site_version` (version) (migration 0001)
- `target_coverage_after_delete`: updates `target_coverage` (solution_count), deletes `target_coverage`. Only when `(SELECT format FROM categories WHERE id = OLD.category_id) = 'target'` (migration 0001)

## What keeps each table up to date

The tables that triggers write, with the triggers that write them. A table that is missing here
is written only by the site itself or by migrations.

### categories

- `categories_count_after_submission_delete` (update), on delete of `submissions`
- `categories_count_after_submission_insert` (update), on insert of `submissions`
- `categories_count_after_submission_move` (update), on update of `submissions`

### multigrade_groups

- `multigrade_groups_after_index_delete` (update, delete), on delete of `multigrade_powers`
- `multigrade_groups_after_index_insert` (insert, update), on insert of `multigrade_powers`

### multigrade_powers

- `multigrade_powers_after_multigrade_delete` (delete), on delete of `multigrades`
- `multigrade_powers_after_multigrade_insert` (insert), on insert of `multigrades`
- `multigrade_powers_after_multigrade_update` (delete, insert), on update of `multigrades`
- `multigrade_powers_after_submission_delete` (delete), on delete of `submissions`
- `multigrade_powers_after_submission_insert` (insert), on insert of `submissions`
- `multigrade_powers_after_submission_update` (delete, insert), on update of `submissions`

### multigrades

- `multigrades_normalize_after_insert` (update), on insert of `multigrades`

### page_versions

- `page_version_categories_after_count` (update), on update of `categories`
- `page_version_categories_after_delete` (update), on delete of `categories`
- `page_version_categories_after_insert` (update), on insert of `categories`
- `page_version_categories_after_update` (update), on update of `categories`
- `page_version_after_contributor_update` (update), on update of `contributors`
- `page_version_multigrade_after_index_delete` (update), on delete of `multigrade_powers`
- `page_version_multigrade_after_index_insert` (update), on insert of `multigrade_powers`
- `page_version_multigrade_after_reference_delete` (update), on delete of `multigrade_resources`
- `page_version_multigrade_after_reference_insert` (update), on insert of `multigrade_resources`
- `page_version_multigrade_after_reference_update` (update), on update of `multigrade_resources`
- `page_version_multigrade_after_multigrade_update` (update), on update of `multigrades`
- `page_version_after_resource_delete` (update), on delete of `resources`
- `page_version_after_resource_update` (update), on update of `resources`
- `page_version_references_after_insert` (update), on insert of `resources`
- `page_version_search_claims_after_link_delete` (update), on delete of `search_claim_resources`
- `page_version_search_claims_after_link_insert` (update), on insert of `search_claim_resources`
- `page_version_search_claims_after_link_update` (update), on update of `search_claim_resources`
- `page_version_search_claims_after_delete` (update), on delete of `search_claims`
- `page_version_search_claims_after_insert` (update), on insert of `search_claims`
- `page_version_search_claims_after_update` (update), on update of `search_claims`
- `page_version_multigrade_after_submission_credit` (update), on update of `submissions`

### power_versions

- `power_version_after_categories_delete` (update), on delete of `categories`
- `power_version_after_categories_insert` (insert, update), on insert of `categories`
- `power_version_after_categories_update` (update), on update of `categories`
- `power_version_after_category_resources_delete` (update), on delete of `category_resources`
- `power_version_after_category_resources_insert` (update), on insert of `category_resources`
- `power_version_after_category_resources_update` (update), on update of `category_resources`
- `power_version_after_contributors_update` (update), on update of `contributors`
- `power_version_after_resources_delete` (update), on delete of `resources`
- `power_version_after_resources_update` (update), on update of `resources`
- `power_version_after_search_claim_resources_delete` (update), on delete of `search_claim_resources`
- `power_version_after_search_claim_resources_insert` (update), on insert of `search_claim_resources`
- `power_version_after_search_claims_delete` (update), on delete of `search_claims`
- `power_version_after_search_claims_insert` (update), on insert of `search_claims`
- `power_version_after_search_claims_update` (update), on update of `search_claims`
- `power_version_after_submission_resources_delete` (update), on delete of `submission_resources`
- `power_version_after_submission_resources_insert` (update), on insert of `submission_resources`
- `power_version_after_submission_resources_update` (update), on update of `submission_resources`
- `power_version_after_submissions_delete` (update), on delete of `submissions`
- `power_version_after_submissions_insert` (update), on insert of `submissions`
- `power_version_after_submissions_move` (update), on update of `submissions`
- `power_version_after_submissions_update` (update), on update of `submissions`

### research_version

- `research_version_after_parameterization_shapes_delete` (update), on delete of `parameterization_shapes`
- `research_version_after_parameterization_shapes_insert` (update), on insert of `parameterization_shapes`
- `research_version_after_parameterization_shapes_update` (update), on update of `parameterization_shapes`
- `research_version_after_post_categories_delete` (update), on delete of `post_categories`
- `research_version_after_post_categories_insert` (update), on insert of `post_categories`
- `research_version_after_post_categories_update` (update), on update of `post_categories`
- `research_version_after_post_files_delete` (update), on delete of `post_files`
- `research_version_after_post_files_insert` (update), on insert of `post_files`
- `research_version_after_post_files_update` (update), on update of `post_files`
- `research_version_after_post_parameterizations_delete` (update), on delete of `post_parameterizations`
- `research_version_after_post_parameterizations_insert` (update), on insert of `post_parameterizations`
- `research_version_after_post_parameterizations_update` (update), on update of `post_parameterizations`
- `research_version_after_post_revisions_delete` (update), on delete of `post_revisions`
- `research_version_after_post_revisions_insert` (update), on insert of `post_revisions`
- `research_version_after_post_revisions_update` (update), on update of `post_revisions`
- `research_version_after_posts_delete` (update), on delete of `posts`
- `research_version_after_posts_insert` (update), on insert of `posts`
- `research_version_after_posts_update` (update), on update of `posts`

### resource_submission_counts

- `resource_submission_counts_after_resource_delete` (delete), on delete of `resources`
- `resource_submission_counts_after_resource_insert` (insert), on insert of `resources`
- `resource_submission_counts_after_link_delete` (update), on delete of `submission_resources`
- `resource_submission_counts_after_link_insert` (update), on insert of `submission_resources`
- `resource_submission_counts_after_link_update` (update), on update of `submission_resources`

### site_version

- `site_version_after_categories_delete` (update), on delete of `categories`
- `site_version_after_categories_insert` (update), on insert of `categories`
- `site_version_after_categories_note` (update), on update of `categories`
- `site_version_after_categories_update` (update), on update of `categories`
- `site_version_after_category_resources_delete` (update), on delete of `category_resources`
- `site_version_after_category_resources_insert` (update), on insert of `category_resources`
- `site_version_after_category_resources_update` (update), on update of `category_resources`
- `site_version_after_contributors_delete` (update), on delete of `contributors`
- `site_version_after_contributors_insert` (update), on insert of `contributors`
- `site_version_after_contributors_update` (update), on update of `contributors`
- `site_version_after_multigrades_delete` (update), on delete of `multigrades`
- `site_version_after_multigrades_insert` (update), on insert of `multigrades`
- `site_version_after_multigrades_update` (update), on update of `multigrades`
- `site_version_after_resources_delete` (update), on delete of `resources`
- `site_version_after_resources_insert` (update), on insert of `resources`
- `site_version_after_resources_update` (update), on update of `resources`
- `site_version_after_search_claim_resources_delete` (update), on delete of `search_claim_resources`
- `site_version_after_search_claim_resources_insert` (update), on insert of `search_claim_resources`
- `site_version_after_search_claim_resources_update` (update), on update of `search_claim_resources`
- `site_version_after_search_claims_delete` (update), on delete of `search_claims`
- `site_version_after_search_claims_insert` (update), on insert of `search_claims`
- `site_version_after_search_claims_update` (update), on update of `search_claims`
- `site_version_after_submission_resources_delete` (update), on delete of `submission_resources`
- `site_version_after_submission_resources_insert` (update), on insert of `submission_resources`
- `site_version_after_submission_resources_update` (update), on update of `submission_resources`
- `site_version_after_submissions_delete` (update), on delete of `submissions`
- `site_version_after_submissions_insert` (update), on insert of `submissions`
- `site_version_after_submissions_update` (update), on update of `submissions`

### submissions

- `submissions_identity_key_after_insert` (update), on insert of `submissions`
- `submissions_identity_key_after_update` (update), on update of `submissions`
- `submissions_max_term_after_update` (update), on update of `submissions`
- `submissions_normalize_after_insert` (update), on insert of `submissions`

### target_coverage

- `target_coverage_after_delete` (update, delete), on delete of `submissions`
- `target_coverage_after_insert` (insert, update), on insert of `submissions`
- `target_coverage_after_update` (update, delete, insert), on update of `submissions`

## Tables without triggers of their own

`deferred_bookkeeping`, `editors`, `multigrade_groups`, `page_versions`, `post_renderings`, `power_versions`, `research_version`, `resource_submission_counts`, `site_version`, `target_coverage`
