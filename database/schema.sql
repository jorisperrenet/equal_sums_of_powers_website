-- The database after every migration. Written by scripts/describe-database.mjs;
-- do not edit. The migrations in migrations/ are the source of truth.
-- Migrations: 0001 to 0002.

-- ======================================================================
-- categories
-- ======================================================================

-- migration 0001
CREATE TABLE categories (
  id TEXT PRIMARY KEY,
  exponent INTEGER NOT NULL CHECK (exponent BETWEEN 2 AND 20),
  left_count INTEGER NOT NULL CHECK (left_count BETWEEN 1 AND 60),
  right_count INTEGER NOT NULL CHECK (right_count BETWEEN 1 AND 60),
  format TEXT NOT NULL CHECK (format IN ('equality', 'near_miss', 'target')),
  notation TEXT,
  submission_count INTEGER NOT NULL DEFAULT 0,
  note TEXT CHECK (note IS NULL OR length(note) <= 600)
);

-- migration 0001
CREATE INDEX categories_by_exponent ON categories(exponent);

-- migration 0001
CREATE INDEX categories_top_of_power
  ON categories(exponent, submission_count DESC, left_count + right_count, left_count, id)
  WHERE submission_count > 0;

-- ======================================================================
-- category_resources
-- ======================================================================

-- migration 0001
CREATE TABLE category_resources (
  category_id TEXT NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
  resource_id INTEGER NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
  PRIMARY KEY (category_id, resource_id)
);

-- ======================================================================
-- contributors
-- ======================================================================

-- migration 0001
CREATE TABLE contributors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE
);

-- ======================================================================
-- deferred_bookkeeping
-- ======================================================================

-- migration 0001
CREATE TABLE deferred_bookkeeping (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  active INTEGER NOT NULL DEFAULT 0 CHECK (active IN (0, 1))
);

-- ======================================================================
-- editors
-- ======================================================================

-- migration 0001
CREATE TABLE editors (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  name TEXT NOT NULL UNIQUE CHECK (length(name) BETWEEN 2 AND 80),
  token_hash TEXT NOT NULL UNIQUE CHECK (length(token_hash) = 64),
  role TEXT NOT NULL DEFAULT 'editor' CHECK (role IN ('editor', 'admin')),
  email TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  revoked_at TEXT
);

-- ======================================================================
-- multigrade_groups
-- ======================================================================

-- migration 0001
CREATE TABLE multigrade_groups (
  exponent INTEGER NOT NULL,
  left_count INTEGER NOT NULL,
  right_count INTEGER NOT NULL,
  powers TEXT NOT NULL,
  count INTEGER NOT NULL,
  PRIMARY KEY (exponent, left_count, right_count, powers)
) WITHOUT ROWID;

-- ======================================================================
-- multigrade_powers
-- ======================================================================

-- migration 0001
CREATE TABLE multigrade_powers (
  power INTEGER NOT NULL,
  max_term NOT NULL,
  discovered_at TEXT NOT NULL,
  id TEXT NOT NULL,
  source TEXT NOT NULL CHECK (source IN ('s', 'm')),
  exponent INTEGER NOT NULL,
  left_count INTEGER NOT NULL,
  right_count INTEGER NOT NULL,
  powers TEXT NOT NULL,
  PRIMARY KEY (power, max_term, discovered_at, id)
) WITHOUT ROWID;

-- ======================================================================
-- multigrade_resources
-- ======================================================================

-- migration 0001
CREATE TABLE multigrade_resources (
  multigrade_id TEXT NOT NULL REFERENCES multigrades(id) ON DELETE CASCADE,
  resource_id INTEGER NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('tool', 'source')),
  PRIMARY KEY (multigrade_id, resource_id, role)
);

-- ======================================================================
-- multigrades
-- ======================================================================

-- migration 0001
CREATE TABLE multigrades (
  id TEXT PRIMARY KEY,
  exponent INTEGER NOT NULL CHECK (exponent BETWEEN 2 AND 20),
  left_count INTEGER NOT NULL CHECK (left_count BETWEEN 1 AND 60),
  right_count INTEGER NOT NULL CHECK (right_count BETWEEN 1 AND 60),
  contributor_id INTEGER NOT NULL REFERENCES contributors(id),
  left_terms TEXT NOT NULL CHECK (json_valid(left_terms)),
  right_terms TEXT NOT NULL CHECK (json_valid(right_terms)),
  exponents TEXT NOT NULL CHECK (length(exponents) <= 120 AND exponents LIKE ',%,'),
  tool_text TEXT,
  discovered_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  date_note TEXT CHECK (date_note IS NULL OR length(date_note) <= 300),
  max_term INTEGER,
  -- The terms with the signs under which every power in `exponents` holds at
  -- once, as [[left], [right]], when some power holds only with signs.
  signed_terms TEXT CHECK (signed_terms IS NULL OR json_valid(signed_terms)),
  UNIQUE (left_terms, right_terms)
);

-- migration 0002
CREATE INDEX multigrades_by_date ON multigrades(discovered_at DESC, id DESC);

-- migration 0001
CREATE INDEX multigrades_by_size ON multigrades(max_term, discovered_at, id);

-- ======================================================================
-- page_versions
-- ======================================================================

-- migration 0001
CREATE TABLE page_versions (
  name TEXT PRIMARY KEY,
  version INTEGER NOT NULL DEFAULT 1
);

-- ======================================================================
-- parameterization_shapes
-- ======================================================================

-- migration 0001
CREATE TABLE parameterization_shapes (
  post_id INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
  powers TEXT NOT NULL CHECK (length(powers) <= 120 AND powers LIKE ',%,'),
  left_count INTEGER NOT NULL CHECK (left_count BETWEEN 1 AND 60),
  right_count INTEGER NOT NULL CHECK (right_count BETWEEN left_count AND 60),
  -- One solution of this shape from the family, as JSON lists of terms.
  example_left TEXT CHECK (example_left IS NULL OR json_valid(example_left)),
  example_right TEXT CHECK (example_right IS NULL OR json_valid(example_right)),
  -- How the family gives this shape, when its identity is written for another:
  -- which parameters, and the identity with the terms on their sides. Markdown.
  note TEXT NOT NULL DEFAULT '' CHECK (length(note) <= 4000),
  PRIMARY KEY (post_id, powers, left_count, right_count)
) WITHOUT ROWID;

-- migration 0001
CREATE INDEX parameterization_shapes_by_counts
  ON parameterization_shapes(left_count, right_count, powers, post_id);

-- ======================================================================
-- post_categories
-- ======================================================================

-- migration 0001
CREATE TABLE post_categories (
  post_id INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
  category_id TEXT NOT NULL REFERENCES categories(id) ON DELETE CASCADE,
  PRIMARY KEY (post_id, category_id)
);

-- migration 0001
CREATE INDEX post_categories_by_category ON post_categories(category_id);

-- ======================================================================
-- post_files
-- ======================================================================

-- migration 0001
CREATE TABLE post_files (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  post_id INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
  filename TEXT NOT NULL CHECK (length(filename) BETWEEN 1 AND 120 AND filename NOT GLOB '*[^A-Za-z0-9._-]*'),
  content TEXT NOT NULL CHECK (length(content) <= 1000000),
  editor_id INTEGER REFERENCES editors(id),
  author_name TEXT NOT NULL,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  removed_at TEXT
);

-- migration 0001
CREATE INDEX post_files_by_post ON post_files(post_id);

-- ======================================================================
-- post_parameterizations
-- ======================================================================

-- migration 0001
CREATE TABLE post_parameterizations (
  post_id INTEGER PRIMARY KEY REFERENCES posts(id) ON DELETE CASCADE,
  grade TEXT NOT NULL CHECK (grade IN ('family', 'elliptic'))
);

-- ======================================================================
-- post_renderings
-- ======================================================================

-- migration 0001
CREATE TABLE post_renderings (
	revision_id INTEGER NOT NULL REFERENCES post_revisions(id),
	part TEXT NOT NULL CHECK (part IN ('html', 'sources', 'further', 'meta')),
	seq INTEGER NOT NULL,
	version INTEGER NOT NULL,
	chunk TEXT NOT NULL,
	PRIMARY KEY (revision_id, part, seq)
);

-- ======================================================================
-- post_revisions
-- ======================================================================

-- migration 0001
CREATE TABLE post_revisions (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  post_id INTEGER NOT NULL REFERENCES posts(id) ON DELETE CASCADE,
  editor_id INTEGER REFERENCES editors(id),
  author_name TEXT NOT NULL CHECK (length(author_name) BETWEEN 2 AND 80),
  title TEXT NOT NULL CHECK (length(title) BETWEEN 3 AND 200),
  body TEXT NOT NULL CHECK (length(body) <= 200000),
  sources TEXT NOT NULL DEFAULT '' CHECK (length(sources) <= 50000),
  further TEXT NOT NULL DEFAULT '' CHECK (length(further) <= 50000),
  comment TEXT NOT NULL DEFAULT '' CHECK (length(comment) <= 300),
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP
, title_html TEXT, excerpt_html TEXT, render_version INTEGER);

-- migration 0001
CREATE INDEX post_revisions_by_post ON post_revisions(post_id, id DESC);

-- ======================================================================
-- posts
-- ======================================================================

-- migration 0001
CREATE TABLE posts (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  slug TEXT NOT NULL UNIQUE CHECK (length(slug) BETWEEN 3 AND 80 AND slug NOT GLOB '*[^a-z0-9-]*'),
  kind TEXT NOT NULL CHECK (kind IN ('note', 'news', 'problem')),
  state TEXT NOT NULL DEFAULT 'draft' CHECK (state IN ('draft', 'pending', 'published')),
  problem_status TEXT CHECK (problem_status IN ('open', 'partial', 'solved')),
  submitted_by TEXT CHECK (submitted_by IS NULL OR length(submitted_by) <= 80),
  current_revision_id INTEGER,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  published_at TEXT
);

-- migration 0001
CREATE INDEX posts_by_kind_state ON posts(kind, state, published_at DESC);

-- ======================================================================
-- power_versions
-- ======================================================================

-- migration 0001
CREATE TABLE power_versions (
  exponent INTEGER PRIMARY KEY,
  version INTEGER NOT NULL DEFAULT 1,
  solution_count INTEGER NOT NULL DEFAULT 0
);

-- ======================================================================
-- research_version
-- ======================================================================

-- migration 0001
CREATE TABLE research_version (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  version INTEGER NOT NULL
);

-- ======================================================================
-- resource_submission_counts
-- ======================================================================

-- migration 0001
CREATE TABLE resource_submission_counts (
  resource_id INTEGER PRIMARY KEY REFERENCES resources(id) ON DELETE CASCADE,
  submission_count INTEGER NOT NULL
);

-- ======================================================================
-- resources
-- ======================================================================

-- migration 0001
CREATE TABLE resources (
  id INTEGER PRIMARY KEY AUTOINCREMENT,
  title TEXT NOT NULL,
  url TEXT NOT NULL UNIQUE
);

-- ======================================================================
-- search_claim_resources
-- ======================================================================

-- migration 0001
CREATE TABLE search_claim_resources (
  search_claim_id TEXT NOT NULL REFERENCES search_claims(id) ON DELETE CASCADE,
  resource_id INTEGER NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
  PRIMARY KEY (search_claim_id, resource_id)
);

-- migration 0001
CREATE INDEX search_claim_resources_by_resource ON search_claim_resources(resource_id);

-- ======================================================================
-- search_claims
-- ======================================================================

-- migration 0001
CREATE TABLE search_claims (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL REFERENCES categories(id),
  contributor_id INTEGER NOT NULL REFERENCES contributors(id),
  lower_radius TEXT NOT NULL,
  upper_radius TEXT NOT NULL,
  search_type TEXT NOT NULL CHECK (search_type IN ('exhaustive', 'partial')),
  tool_text TEXT,
  comment TEXT,
  created_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP,
  UNIQUE(category_id, contributor_id, lower_radius, upper_radius, search_type)
);

-- migration 0001
CREATE INDEX search_claims_category_range ON search_claims(
  category_id,
  LENGTH(upper_radius) DESC,
  upper_radius DESC,
  LENGTH(lower_radius) DESC,
  lower_radius DESC
);

-- ======================================================================
-- site_version
-- ======================================================================

-- migration 0001
CREATE TABLE site_version (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  version INTEGER NOT NULL
);

-- ======================================================================
-- submission_resources
-- ======================================================================

-- migration 0001
CREATE TABLE submission_resources (
  submission_id TEXT NOT NULL REFERENCES submissions(id) ON DELETE CASCADE,
  resource_id INTEGER NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('tool', 'source')),
  PRIMARY KEY (submission_id, resource_id, role)
);

-- migration 0001
CREATE INDEX submission_resources_by_resource ON submission_resources(resource_id);

-- ======================================================================
-- submissions
-- ======================================================================

-- migration 0001
CREATE TABLE submissions (
  id TEXT PRIMARY KEY,
  category_id TEXT NOT NULL REFERENCES categories(id),
  contributor_id INTEGER NOT NULL REFERENCES contributors(id),
  left_terms TEXT NOT NULL CHECK (json_valid(left_terms)),
  right_terms TEXT NOT NULL CHECK (json_valid(right_terms)),
  tool_text TEXT,
  discovered_at TEXT NOT NULL DEFAULT CURRENT_TIMESTAMP, max_term INTEGER, identity_key TEXT, family_k TEXT, date_note TEXT CHECK (date_note IS NULL OR length(date_note) <= 300), also_exponents TEXT
  CHECK (also_exponents IS NULL OR (length(also_exponents) <= 120 AND also_exponents LIKE ',%,')),
  UNIQUE(category_id, left_terms, right_terms)
);

-- migration 0001
CREATE INDEX submissions_also_by_category
  ON submissions(category_id, also_exponents)
  WHERE also_exponents IS NOT NULL;

-- migration 0001
CREATE INDEX submissions_by_category_date ON submissions(category_id, discovered_at DESC);

-- migration 0001
CREATE INDEX submissions_by_category_date_id
  ON submissions(category_id, discovered_at DESC, id DESC);

-- migration 0001
CREATE INDEX submissions_by_category_identity ON submissions(category_id, identity_key);

-- migration 0001
CREATE INDEX submissions_by_category_max_term
  ON submissions(category_id, max_term, discovered_at, id);

-- migration 0001
CREATE INDEX submissions_by_category_target
  ON submissions(category_id, CAST(json_extract(right_terms, '$[0]') AS INTEGER), discovered_at, id);

-- migration 0001
CREATE INDEX submissions_by_category_target_size
  ON submissions(category_id, CAST(json_extract(right_terms, '$[0]') AS INTEGER), max_term, discovered_at, id);

-- migration 0001
CREATE INDEX submissions_by_date
  ON submissions(discovered_at DESC, id DESC);

-- migration 0001
CREATE INDEX submissions_family_by_date
  ON submissions(category_id, discovered_at, id) WHERE family_k IS NOT NULL;

-- migration 0001
CREATE INDEX submissions_family_by_max_term
  ON submissions(category_id, max_term, discovered_at, id) WHERE family_k IS NOT NULL;

-- ======================================================================
-- target_coverage
-- ======================================================================

-- migration 0001
CREATE TABLE target_coverage (
  category_id TEXT NOT NULL REFERENCES categories(id),
  n INTEGER NOT NULL,
  solution_count INTEGER NOT NULL,
  PRIMARY KEY (category_id, n)
);

-- ======================================================================
-- views
-- ======================================================================

-- migration ?
CREATE VIEW submission_identity_keys AS
SELECT s.id, CASE c.format
  WHEN 'target' THEN
    (SELECT group_concat(
        CASE
          WHEN (SELECT f.t FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.left_terms)) f
                ORDER BY length(ltrim(f.t, '-')) DESC, ltrim(f.t, '-') DESC, f.t LIKE '-%' ASC
                LIMIT 1) LIKE '-%'
           AND CAST(json_extract(s.right_terms, '$[0]') AS INTEGER) = 0
          THEN CASE WHEN l.t LIKE '-%' THEN substr(l.t, 2) WHEN l.t = '0' THEN l.t ELSE '-' || l.t END
          ELSE l.t
        END,
        ',' ORDER BY length(ltrim(l.t, '-')) DESC, ltrim(l.t, '-') DESC, l.t LIKE '-%' ASC)
     FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.left_terms)) l)
    || '=' ||
    (SELECT group_concat(CAST(r.value AS INTEGER), ',' ORDER BY r.key)
     FROM json_each(s.right_terms) r)
  WHEN 'near_miss' THEN
    (SELECT group_concat(l.t, ',' ORDER BY length(l.t) DESC, l.t DESC)
     FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.left_terms)) l)
    || '=' ||
    COALESCE(
      (SELECT group_concat(r.t, ',' ORDER BY length(r.t) DESC, r.t DESC)
       FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.right_terms)
             WHERE key < json_array_length(s.right_terms) - 1) r) || ',',
      '')
    || CAST(json_extract(s.right_terms, '$[#-1]') AS INTEGER)
  ELSE
    CASE WHEN c.left_count = c.right_count
      AND (SELECT group_concat(printf('%03d', length(l.t)) || l.t, '' ORDER BY length(l.t) DESC, l.t DESC)
           FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.left_terms)) l)
        < (SELECT group_concat(printf('%03d', length(r.t)) || r.t, '' ORDER BY length(r.t) DESC, r.t DESC)
           FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.right_terms)) r)
    THEN
      (SELECT group_concat(r.t, ',' ORDER BY length(r.t) DESC, r.t DESC)
       FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.right_terms)) r)
      || '=' ||
      (SELECT group_concat(l.t, ',' ORDER BY length(l.t) DESC, l.t DESC)
       FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.left_terms)) l)
    ELSE
      (SELECT group_concat(l.t, ',' ORDER BY length(l.t) DESC, l.t DESC)
       FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.left_terms)) l)
      || '=' ||
      (SELECT group_concat(r.t, ',' ORDER BY length(r.t) DESC, r.t DESC)
       FROM (SELECT CAST(value AS TEXT) AS t FROM json_each(s.right_terms)) r)
    END
  END AS identity_key
FROM submissions s
JOIN categories c ON c.id = s.category_id;

-- ======================================================================
-- triggers on categories
-- ======================================================================

-- migration 0001
CREATE TRIGGER page_version_categories_after_count
AFTER UPDATE OF submission_count ON categories
WHEN (OLD.submission_count = 0) <> (NEW.submission_count = 0)
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'categories'; END;

-- migration 0001
CREATE TRIGGER page_version_categories_after_delete
AFTER DELETE ON categories
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'categories'; END;

-- migration 0001
CREATE TRIGGER page_version_categories_after_insert
AFTER INSERT ON categories
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'categories'; END;

-- migration 0001
CREATE TRIGGER page_version_categories_after_update
AFTER UPDATE OF id, exponent, left_count, right_count, format, notation ON categories
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'categories'; END;

-- migration 0001
CREATE TRIGGER power_version_after_categories_delete
AFTER DELETE ON categories
BEGIN
  UPDATE power_versions SET version = version + 1 WHERE exponent = OLD.exponent;
END;

-- migration 0001
CREATE TRIGGER power_version_after_categories_insert
AFTER INSERT ON categories
BEGIN
  INSERT OR IGNORE INTO power_versions (exponent) VALUES (NEW.exponent);
  UPDATE power_versions SET version = version + 1;
END;

-- migration 0001
CREATE TRIGGER power_version_after_categories_update
AFTER UPDATE OF id, exponent, left_count, right_count, format, notation, note ON categories
BEGIN
  UPDATE power_versions SET version = version + 1 WHERE exponent IN (OLD.exponent, NEW.exponent);
END;

-- migration 0001
CREATE TRIGGER site_version_after_categories_delete AFTER DELETE ON categories
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_categories_insert AFTER INSERT ON categories
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_categories_note AFTER UPDATE OF note ON categories
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_categories_update AFTER UPDATE OF id, exponent, left_count, right_count, format, notation ON categories
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on category_resources
-- ======================================================================

-- migration 0001
CREATE TRIGGER power_version_after_category_resources_delete
AFTER DELETE ON category_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = OLD.category_id);
END;

-- migration 0001
CREATE TRIGGER power_version_after_category_resources_insert
AFTER INSERT ON category_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

-- migration 0001
CREATE TRIGGER power_version_after_category_resources_update
AFTER UPDATE ON category_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

-- migration 0001
CREATE TRIGGER site_version_after_category_resources_delete AFTER DELETE ON category_resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_category_resources_insert AFTER INSERT ON category_resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_category_resources_update AFTER UPDATE ON category_resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on contributors
-- ======================================================================

-- migration 0001
CREATE TRIGGER page_version_after_contributor_update
AFTER UPDATE OF name ON contributors
BEGIN UPDATE page_versions SET version = version + 1; END;

-- migration 0001
CREATE TRIGGER power_version_after_contributors_update
AFTER UPDATE OF name ON contributors
BEGIN
  UPDATE power_versions SET version = version + 1;
END;

-- migration 0001
CREATE TRIGGER site_version_after_contributors_delete AFTER DELETE ON contributors
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_contributors_insert AFTER INSERT ON contributors
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_contributors_update AFTER UPDATE ON contributors
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on multigrade_powers
-- ======================================================================

-- migration 0001
CREATE TRIGGER multigrade_groups_after_index_delete
AFTER DELETE ON multigrade_powers
WHEN OLD.power = 0
BEGIN
  UPDATE multigrade_groups SET count = count - 1
  WHERE exponent = OLD.exponent AND left_count = OLD.left_count
    AND right_count = OLD.right_count AND powers = OLD.powers;
  DELETE FROM multigrade_groups
  WHERE exponent = OLD.exponent AND left_count = OLD.left_count
    AND right_count = OLD.right_count AND powers = OLD.powers AND count <= 0;
END;

-- migration 0001
CREATE TRIGGER multigrade_groups_after_index_insert
AFTER INSERT ON multigrade_powers
WHEN NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0
BEGIN
  INSERT INTO multigrade_groups (exponent, left_count, right_count, powers, count)
  VALUES (NEW.exponent, NEW.left_count, NEW.right_count, NEW.powers, 1)
  ON CONFLICT (exponent, left_count, right_count, powers) DO UPDATE SET count = count + 1;
END;

-- migration 0001
CREATE TRIGGER page_version_multigrade_after_index_delete
AFTER DELETE ON multigrade_powers
WHEN OLD.power = 0
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- migration 0001
CREATE TRIGGER page_version_multigrade_after_index_insert
AFTER INSERT ON multigrade_powers
WHEN NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- ======================================================================
-- triggers on multigrade_resources
-- ======================================================================

-- migration 0001
CREATE TRIGGER page_version_multigrade_after_reference_delete
AFTER DELETE ON multigrade_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- migration 0001
CREATE TRIGGER page_version_multigrade_after_reference_insert
AFTER INSERT ON multigrade_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- migration 0001
CREATE TRIGGER page_version_multigrade_after_reference_update
AFTER UPDATE ON multigrade_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- ======================================================================
-- triggers on multigrades
-- ======================================================================

-- migration 0001
CREATE TRIGGER multigrade_powers_after_multigrade_delete
AFTER DELETE ON multigrades
BEGIN
  DELETE FROM multigrade_powers
  WHERE power IN (SELECT p.value
                  FROM json_each('[0,' || replace(trim(OLD.exponents, ','), 's', '') || ']') p)
    AND max_term = OLD.max_term AND discovered_at = OLD.discovered_at AND id = OLD.id;
END;

-- migration 0001
CREATE TRIGGER multigrade_powers_after_multigrade_insert
AFTER INSERT ON multigrades
BEGIN
  INSERT INTO multigrade_powers
    (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
  SELECT p.value, m.max_term, m.discovered_at, m.id, 'm',
         m.exponent, m.left_count, m.right_count, m.exponents
  FROM multigrades m,
       json_each('[0,' || replace(trim(m.exponents, ','), 's', '') || ']') p
  WHERE m.id = NEW.id AND m.max_term IS NOT NULL;
END;

-- migration 0001
CREATE TRIGGER multigrade_powers_after_multigrade_update
AFTER UPDATE OF exponent, left_count, right_count, exponents, discovered_at, max_term ON multigrades
BEGIN
  DELETE FROM multigrade_powers
  WHERE power IN (SELECT p.value
                  FROM json_each('[0,' || replace(trim(OLD.exponents, ','), 's', '') || ']') p)
    AND max_term = OLD.max_term AND discovered_at = OLD.discovered_at AND id = OLD.id;
  INSERT INTO multigrade_powers
    (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
  SELECT p.value, m.max_term, m.discovered_at, m.id, 'm',
         m.exponent, m.left_count, m.right_count, m.exponents
  FROM multigrades m,
       json_each('[0,' || replace(trim(m.exponents, ','), 's', '') || ']') p
  WHERE m.id = NEW.id AND m.max_term IS NOT NULL;
END;

-- migration 0001
CREATE TRIGGER multigrades_normalize_after_insert
AFTER INSERT ON multigrades
WHEN NEW.max_term IS NULL
  OR strftime('%Y-%m-%dT%H:%M:%SZ', NEW.discovered_at) IS NOT NEW.discovered_at
BEGIN
  UPDATE multigrades
  SET max_term = COALESCE(max_term,
        (SELECT CASE
           WHEN length(d) < 16 OR (length(d) = 16 AND d <= '9007199254740991')
           THEN CAST(d AS INTEGER)
           ELSE printf('%03d:%s', length(d), d)
         END
         FROM (SELECT ltrim(CAST(value AS TEXT), '-') AS d FROM json_each(left_terms)
               UNION ALL
               SELECT ltrim(CAST(value AS TEXT), '-') FROM json_each(right_terms))
         ORDER BY length(d) DESC, d DESC LIMIT 1)),
      discovered_at = COALESCE(strftime('%Y-%m-%dT%H:%M:%SZ', discovered_at), discovered_at)
  WHERE id = NEW.id;
END;

-- migration 0001
CREATE TRIGGER page_version_multigrade_after_multigrade_update
AFTER UPDATE ON multigrades
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- migration 0001
CREATE TRIGGER site_version_after_multigrades_delete AFTER DELETE ON multigrades
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_multigrades_insert
AFTER INSERT ON multigrades
WHEN (SELECT active FROM deferred_bookkeeping) = 0
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_multigrades_update AFTER UPDATE ON multigrades
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on parameterization_shapes
-- ======================================================================

-- migration 0001
CREATE TRIGGER research_version_after_parameterization_shapes_delete AFTER DELETE ON parameterization_shapes
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_parameterization_shapes_insert AFTER INSERT ON parameterization_shapes
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_parameterization_shapes_update AFTER UPDATE ON parameterization_shapes
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on post_categories
-- ======================================================================

-- migration 0001
CREATE TRIGGER research_version_after_post_categories_delete AFTER DELETE ON post_categories
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_post_categories_insert AFTER INSERT ON post_categories
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_post_categories_update AFTER UPDATE ON post_categories
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on post_files
-- ======================================================================

-- migration 0001
CREATE TRIGGER research_version_after_post_files_delete AFTER DELETE ON post_files
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_post_files_insert AFTER INSERT ON post_files
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_post_files_update AFTER UPDATE ON post_files
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on post_parameterizations
-- ======================================================================

-- migration 0001
CREATE TRIGGER research_version_after_post_parameterizations_delete AFTER DELETE ON post_parameterizations
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_post_parameterizations_insert AFTER INSERT ON post_parameterizations
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_post_parameterizations_update AFTER UPDATE ON post_parameterizations
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on post_revisions
-- ======================================================================

-- migration 0001
CREATE TRIGGER research_version_after_post_revisions_delete AFTER DELETE ON post_revisions
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_post_revisions_insert AFTER INSERT ON post_revisions
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_post_revisions_update
AFTER UPDATE OF post_id, author_name, title, body, sources, further, comment, created_at ON post_revisions
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on posts
-- ======================================================================

-- migration 0001
CREATE TRIGGER research_version_after_posts_delete AFTER DELETE ON posts
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_posts_insert AFTER INSERT ON posts
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER research_version_after_posts_update AFTER UPDATE ON posts
BEGIN UPDATE research_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on resources
-- ======================================================================

-- migration 0001
CREATE TRIGGER page_version_after_resource_delete
AFTER DELETE ON resources
BEGIN UPDATE page_versions SET version = version + 1; END;

-- migration 0001
CREATE TRIGGER page_version_after_resource_update
AFTER UPDATE ON resources
BEGIN UPDATE page_versions SET version = version + 1; END;

-- migration 0001
CREATE TRIGGER page_version_references_after_insert
AFTER INSERT ON resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'references'; END;

-- migration 0001
CREATE TRIGGER power_version_after_resources_delete
AFTER DELETE ON resources
BEGIN
  UPDATE power_versions SET version = version + 1;
END;

-- migration 0001
CREATE TRIGGER power_version_after_resources_update
AFTER UPDATE ON resources
BEGIN
  UPDATE power_versions SET version = version + 1;
END;

-- migration 0001
CREATE TRIGGER resource_submission_counts_after_resource_delete AFTER DELETE ON resources
BEGIN DELETE FROM resource_submission_counts WHERE resource_id = OLD.id; END;

-- migration 0001
CREATE TRIGGER resource_submission_counts_after_resource_insert AFTER INSERT ON resources
BEGIN INSERT INTO resource_submission_counts (resource_id, submission_count) VALUES (NEW.id, 0); END;

-- migration 0001
CREATE TRIGGER site_version_after_resources_delete AFTER DELETE ON resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_resources_insert AFTER INSERT ON resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_resources_update AFTER UPDATE ON resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on search_claim_resources
-- ======================================================================

-- migration 0001
CREATE TRIGGER page_version_search_claims_after_link_delete
AFTER DELETE ON search_claim_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

-- migration 0001
CREATE TRIGGER page_version_search_claims_after_link_insert
AFTER INSERT ON search_claim_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

-- migration 0001
CREATE TRIGGER page_version_search_claims_after_link_update
AFTER UPDATE ON search_claim_resources
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

-- migration 0001
CREATE TRIGGER power_version_after_search_claim_resources_delete
AFTER DELETE ON search_claim_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM search_claims k JOIN categories c ON c.id = k.category_id
                    WHERE k.id = OLD.search_claim_id);
END;

-- migration 0001
CREATE TRIGGER power_version_after_search_claim_resources_insert
AFTER INSERT ON search_claim_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM search_claims k JOIN categories c ON c.id = k.category_id
                    WHERE k.id = NEW.search_claim_id);
END;

-- migration 0001
CREATE TRIGGER site_version_after_search_claim_resources_delete AFTER DELETE ON search_claim_resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_search_claim_resources_insert AFTER INSERT ON search_claim_resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_search_claim_resources_update AFTER UPDATE ON search_claim_resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on search_claims
-- ======================================================================

-- migration 0001
CREATE TRIGGER page_version_search_claims_after_delete
AFTER DELETE ON search_claims
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

-- migration 0001
CREATE TRIGGER page_version_search_claims_after_insert
AFTER INSERT ON search_claims
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

-- migration 0001
CREATE TRIGGER page_version_search_claims_after_update
AFTER UPDATE ON search_claims
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'search-claims'; END;

-- migration 0001
CREATE TRIGGER power_version_after_search_claims_delete
AFTER DELETE ON search_claims
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = OLD.category_id);
END;

-- migration 0001
CREATE TRIGGER power_version_after_search_claims_insert
AFTER INSERT ON search_claims
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

-- migration 0001
CREATE TRIGGER power_version_after_search_claims_update
AFTER UPDATE ON search_claims
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

-- migration 0001
CREATE TRIGGER search_claims_maximum_rows
BEFORE INSERT ON search_claims
WHEN (SELECT COUNT(*) FROM search_claims) >= 500
BEGIN
  SELECT RAISE(ABORT, 'search coverage limit reached');
END;

-- migration 0001
CREATE TRIGGER site_version_after_search_claims_delete AFTER DELETE ON search_claims
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_search_claims_insert AFTER INSERT ON search_claims
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_search_claims_update AFTER UPDATE ON search_claims
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on submission_resources
-- ======================================================================

-- migration 0001
CREATE TRIGGER power_version_after_submission_resources_delete
AFTER DELETE ON submission_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM submissions s JOIN categories c ON c.id = s.category_id
                    WHERE s.id = OLD.submission_id);
END;

-- migration 0001
CREATE TRIGGER power_version_after_submission_resources_insert
AFTER INSERT ON submission_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM submissions s JOIN categories c ON c.id = s.category_id
                    WHERE s.id = NEW.submission_id);
END;

-- migration 0001
CREATE TRIGGER power_version_after_submission_resources_update
AFTER UPDATE ON submission_resources
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT c.exponent FROM submissions s JOIN categories c ON c.id = s.category_id
                    WHERE s.id = NEW.submission_id);
END;

-- migration 0001
CREATE TRIGGER resource_submission_counts_after_link_delete AFTER DELETE ON submission_resources
WHEN NOT EXISTS (SELECT 1 FROM submission_resources
                 WHERE submission_id = OLD.submission_id AND resource_id = OLD.resource_id)
BEGIN
  UPDATE resource_submission_counts SET submission_count = submission_count - 1
  WHERE resource_id = OLD.resource_id;
END;

-- migration 0001
CREATE TRIGGER resource_submission_counts_after_link_insert AFTER INSERT ON submission_resources
WHEN (SELECT COUNT(*) FROM submission_resources
      WHERE submission_id = NEW.submission_id AND resource_id = NEW.resource_id) = 1
BEGIN
  UPDATE resource_submission_counts SET submission_count = submission_count + 1
  WHERE resource_id = NEW.resource_id;
END;

-- migration 0001
CREATE TRIGGER resource_submission_counts_after_link_update
AFTER UPDATE OF submission_id, resource_id ON submission_resources
WHEN OLD.submission_id IS NOT NEW.submission_id OR OLD.resource_id IS NOT NEW.resource_id
BEGIN
  UPDATE resource_submission_counts SET submission_count = submission_count - 1
  WHERE resource_id = OLD.resource_id
    AND NOT EXISTS (SELECT 1 FROM submission_resources
                    WHERE submission_id = OLD.submission_id AND resource_id = OLD.resource_id);
  UPDATE resource_submission_counts SET submission_count = submission_count + 1
  WHERE resource_id = NEW.resource_id
    AND (SELECT COUNT(*) FROM submission_resources
         WHERE submission_id = NEW.submission_id AND resource_id = NEW.resource_id) = 1;
END;

-- migration 0001
CREATE TRIGGER site_version_after_submission_resources_delete AFTER DELETE ON submission_resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_submission_resources_insert AFTER INSERT ON submission_resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_submission_resources_update AFTER UPDATE ON submission_resources
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- ======================================================================
-- triggers on submissions
-- ======================================================================

-- migration 0001
CREATE TRIGGER categories_count_after_submission_delete
AFTER DELETE ON submissions
BEGIN
  UPDATE categories SET submission_count = submission_count - 1
  WHERE id = OLD.category_id;
END;

-- migration 0001
CREATE TRIGGER categories_count_after_submission_insert
AFTER INSERT ON submissions
WHEN (SELECT active FROM deferred_bookkeeping) = 0
BEGIN
  UPDATE categories SET submission_count = submission_count + 1
  WHERE id = NEW.category_id;
END;

-- migration 0001
CREATE TRIGGER categories_count_after_submission_move
AFTER UPDATE OF category_id ON submissions
WHEN OLD.category_id IS NOT NEW.category_id
BEGIN
  UPDATE categories SET submission_count = submission_count - 1
  WHERE id = OLD.category_id;
  UPDATE categories SET submission_count = submission_count + 1
  WHERE id = NEW.category_id;
END;

-- migration 0001
CREATE TRIGGER multigrade_powers_after_submission_delete
AFTER DELETE ON submissions
WHEN OLD.also_exponents IS NOT NULL
BEGIN
  DELETE FROM multigrade_powers
  WHERE power IN (SELECT p.value
                  FROM json_each('[0,' || replace(trim(OLD.also_exponents, ','), 's', '') || ','
                                 || (SELECT exponent FROM categories WHERE id = OLD.category_id) || ']') p)
    AND max_term = OLD.max_term AND discovered_at = OLD.discovered_at AND id = OLD.id;
END;

-- migration 0001
CREATE TRIGGER multigrade_powers_after_submission_insert
AFTER INSERT ON submissions
WHEN NEW.also_exponents IS NOT NULL
BEGIN
  INSERT INTO multigrade_powers
    (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
  SELECT p.value, s.max_term, s.discovered_at, s.id, 's',
         c.exponent, c.left_count, c.right_count, s.also_exponents || c.exponent || ','
  FROM submissions s
  JOIN categories c ON c.id = s.category_id AND c.format = 'equality',
       json_each('[0,' || replace(trim(s.also_exponents, ','), 's', '') || ',' || c.exponent || ']') p
  WHERE s.id = NEW.id AND s.also_exponents IS NOT NULL AND s.max_term IS NOT NULL;
END;

-- migration 0001
CREATE TRIGGER multigrade_powers_after_submission_update
AFTER UPDATE OF category_id, discovered_at, max_term, also_exponents ON submissions
WHEN NEW.also_exponents IS NOT NULL OR OLD.also_exponents IS NOT NULL
BEGIN
  DELETE FROM multigrade_powers
  WHERE power IN (SELECT p.value
                  FROM json_each('[0,' || replace(trim(OLD.also_exponents, ','), 's', '') || ','
                                 || (SELECT exponent FROM categories WHERE id = OLD.category_id) || ']') p)
    AND max_term = OLD.max_term AND discovered_at = OLD.discovered_at AND id = OLD.id;
  INSERT INTO multigrade_powers
    (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
  SELECT p.value, s.max_term, s.discovered_at, s.id, 's',
         c.exponent, c.left_count, c.right_count, s.also_exponents || c.exponent || ','
  FROM submissions s
  JOIN categories c ON c.id = s.category_id AND c.format = 'equality',
       json_each('[0,' || replace(trim(s.also_exponents, ','), 's', '') || ',' || c.exponent || ']') p
  WHERE s.id = NEW.id AND s.also_exponents IS NOT NULL AND s.max_term IS NOT NULL;
END;

-- migration 0001
CREATE TRIGGER page_version_multigrade_after_submission_credit
AFTER UPDATE OF contributor_id, tool_text, date_note, left_terms, right_terms ON submissions
WHEN NEW.also_exponents IS NOT NULL
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- migration 0001
CREATE TRIGGER power_version_after_submissions_delete
AFTER DELETE ON submissions
BEGIN
  UPDATE power_versions SET version = version + 1, solution_count = solution_count - 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = OLD.category_id);
  UPDATE power_versions SET version = version + 1
  WHERE (SELECT p.solution_count FROM power_versions p JOIN categories c ON c.exponent = p.exponent
         WHERE c.id = OLD.category_id) = 0;
END;

-- migration 0001
CREATE TRIGGER power_version_after_submissions_insert
AFTER INSERT ON submissions
WHEN (SELECT active FROM deferred_bookkeeping) = 0
BEGIN
  UPDATE power_versions SET version = version + 1, solution_count = solution_count + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
  UPDATE power_versions SET version = version + 1
  WHERE (SELECT p.solution_count FROM power_versions p JOIN categories c ON c.exponent = p.exponent
         WHERE c.id = NEW.category_id) = 1;
END;

-- migration 0001
CREATE TRIGGER power_version_after_submissions_move
AFTER UPDATE OF category_id ON submissions
WHEN OLD.category_id IS NOT NEW.category_id
BEGIN
  UPDATE power_versions SET version = version + 1, solution_count = solution_count - 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = OLD.category_id);
  UPDATE power_versions SET solution_count = solution_count + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

-- migration 0001
CREATE TRIGGER power_version_after_submissions_update
AFTER UPDATE OF category_id, contributor_id, left_terms, right_terms, tool_text,
  discovered_at, date_note, family_k, also_exponents ON submissions
BEGIN
  UPDATE power_versions SET version = version + 1
  WHERE exponent = (SELECT exponent FROM categories WHERE id = NEW.category_id);
END;

-- migration 0001
CREATE TRIGGER site_version_after_submissions_delete AFTER DELETE ON submissions
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_submissions_insert
AFTER INSERT ON submissions
WHEN (SELECT active FROM deferred_bookkeeping) = 0
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER site_version_after_submissions_update AFTER UPDATE OF category_id, contributor_id, left_terms, right_terms, tool_text, discovered_at, family_k ON submissions
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

-- migration 0001
CREATE TRIGGER submissions_identity_key_after_insert
AFTER INSERT ON submissions
WHEN NEW.identity_key IS NULL
BEGIN
  UPDATE submissions
  SET identity_key = (SELECT k.identity_key FROM submission_identity_keys k WHERE k.id = NEW.id)
  WHERE id = NEW.id;
END;

-- migration 0001
CREATE TRIGGER submissions_identity_key_after_update
AFTER UPDATE OF category_id, left_terms, right_terms ON submissions
BEGIN
  UPDATE submissions
  SET identity_key = (SELECT k.identity_key FROM submission_identity_keys k WHERE k.id = NEW.id)
  WHERE id = NEW.id;
END;

-- migration 0001
CREATE TRIGGER submissions_max_term_after_update
AFTER UPDATE OF left_terms, right_terms ON submissions
BEGIN
  UPDATE submissions
  SET max_term =
        (SELECT CASE
           WHEN length(d) < 16 OR (length(d) = 16 AND d <= '9007199254740991')
           THEN CAST(d AS INTEGER)
           ELSE printf('%03d:%s', length(d), d)
         END
         FROM (SELECT ltrim(CAST(value AS TEXT), '-') AS d FROM json_each(left_terms)
               UNION ALL
               SELECT ltrim(CAST(value AS TEXT), '-') FROM json_each(right_terms))
         ORDER BY length(d) DESC, d DESC LIMIT 1)
  WHERE id = NEW.id;
END;

-- migration 0001
CREATE TRIGGER submissions_normalize_after_insert
AFTER INSERT ON submissions
WHEN NEW.max_term IS NULL
  OR strftime('%Y-%m-%dT%H:%M:%SZ', NEW.discovered_at) IS NOT NEW.discovered_at
BEGIN
  UPDATE submissions
  SET max_term = COALESCE(max_term,
        (SELECT CASE
           WHEN length(d) < 16 OR (length(d) = 16 AND d <= '9007199254740991')
           THEN CAST(d AS INTEGER)
           ELSE printf('%03d:%s', length(d), d)
         END
         FROM (SELECT ltrim(CAST(value AS TEXT), '-') AS d FROM json_each(left_terms)
               UNION ALL
               SELECT ltrim(CAST(value AS TEXT), '-') FROM json_each(right_terms))
         ORDER BY length(d) DESC, d DESC LIMIT 1)),
      discovered_at = COALESCE(strftime('%Y-%m-%dT%H:%M:%SZ', discovered_at), discovered_at)
  WHERE id = NEW.id;
END;

-- migration 0001
CREATE TRIGGER submissions_target_n_bounds
BEFORE INSERT ON submissions
WHEN EXISTS (
  SELECT 1
  FROM categories
  WHERE id = NEW.category_id AND format = 'target'
) AND (
  CAST(json_extract(NEW.right_terms, '$[0]') AS INTEGER) < 0 OR
  CAST(json_extract(NEW.right_terms, '$[0]') AS INTEGER) > 2500
)
BEGIN
  SELECT RAISE(ABORT, 'N must be between 0 and 2500');
END;

-- migration 0001
CREATE TRIGGER target_coverage_after_delete
AFTER DELETE ON submissions
WHEN (SELECT format FROM categories WHERE id = OLD.category_id) = 'target'
BEGIN
  UPDATE target_coverage SET solution_count = solution_count - 1
  WHERE category_id = OLD.category_id
    AND n = CAST(json_extract(OLD.right_terms, '$[0]') AS INTEGER);
  DELETE FROM target_coverage WHERE solution_count <= 0;
END;

-- migration 0001
CREATE TRIGGER target_coverage_after_insert
AFTER INSERT ON submissions
WHEN (SELECT active FROM deferred_bookkeeping) = 0
  AND (SELECT format FROM categories WHERE id = NEW.category_id) = 'target'
BEGIN
  INSERT INTO target_coverage (category_id, n, solution_count)
  VALUES (NEW.category_id, CAST(json_extract(NEW.right_terms, '$[0]') AS INTEGER), 1)
  ON CONFLICT (category_id, n) DO UPDATE SET solution_count = solution_count + 1;
END;

-- migration 0001
CREATE TRIGGER target_coverage_after_update
AFTER UPDATE OF category_id, right_terms ON submissions
BEGIN
  UPDATE target_coverage SET solution_count = solution_count - 1
  WHERE category_id = OLD.category_id
    AND n = CAST(json_extract(OLD.right_terms, '$[0]') AS INTEGER)
    AND (SELECT format FROM categories WHERE id = OLD.category_id) = 'target';
  DELETE FROM target_coverage WHERE solution_count <= 0;
  INSERT INTO target_coverage (category_id, n, solution_count)
  SELECT NEW.category_id, CAST(json_extract(NEW.right_terms, '$[0]') AS INTEGER), 1
  WHERE (SELECT format FROM categories WHERE id = NEW.category_id) = 'target'
  ON CONFLICT (category_id, n) DO UPDATE SET solution_count = solution_count + 1;
END;
