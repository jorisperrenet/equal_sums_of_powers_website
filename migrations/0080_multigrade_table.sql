-- Multigrades without a category.
--
-- A multigrade is one set of terms that gives equal sums for several powers. One
-- whose numbers of terms fit a category of its largest power lives in that
-- category, with its lower powers in submissions.also_exponents. One whose
-- shape has no category is stored here instead. The Multigrade page lists both.
--
-- Which shapes are accepted is decided in src/lib/multigrade-limits.ts and not
-- by a constraint here, because that rule is still being settled.
--
-- exponents holds every power the identity holds for, the largest included, in
-- the form of submissions.also_exponents: ",1,2s,4,6," with "s" for a power that
-- holds only after changing the signs of some terms.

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

CREATE INDEX multigrades_by_size ON multigrades(max_term, discovered_at, id);

CREATE TABLE multigrade_resources (
  multigrade_id TEXT NOT NULL REFERENCES multigrades(id) ON DELETE CASCADE,
  resource_id INTEGER NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
  role TEXT NOT NULL CHECK (role IN ('tool', 'source')),
  PRIMARY KEY (multigrade_id, resource_id, role)
);

-- The largest term and the date, in the stored forms of submissions (migrations
-- 0030 and 0033).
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

-- Cached pages are keyed by site_version (migration 0027).
CREATE TRIGGER site_version_after_multigrades_insert AFTER INSERT ON multigrades
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER site_version_after_multigrades_update AFTER UPDATE ON multigrades
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;
CREATE TRIGGER site_version_after_multigrades_delete AFTER DELETE ON multigrades
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;
