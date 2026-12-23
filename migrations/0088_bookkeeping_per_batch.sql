-- Fewer rows written per new solution, and a cheaper grid on the Multigrade page.
--
-- Cloudflare counts every row written, in tables and in indexes, against a
-- daily limit. A new solution wrote, besides its own row and index entries:
--
--   * one row each for the counter of its category, the version of its power,
--     the coverage of its N, the version of the site and the version of the
--     Multigrade page, although a paste of 100 solutions needs each of them
--     only once;
--   * for a multigrade, one row per power in multigrade_powers (migration 0081)
--     and a second one for each of those in the index multigrade_powers_by_id.
--
-- Three changes, none of which touches a stored solution.
--
-- 1. Bookkeeping once per batch. SQLite has only triggers that run per row. The
--    Contribute form now does this bookkeeping itself, once for the whole
--    batch (src/lib/server/bookkeeping.ts): it sets deferred_bookkeeping.active
--    as the first statement of its batch and clears it as the last, and the
--    triggers below skip while it is set. A batch is one transaction, so the
--    flag is never seen set by anything else. Inserts from anywhere else, a
--    migration for instance, find it clear and are counted by the triggers
--    exactly as before.
--
-- 2. multigrade_powers_by_id is dropped. Only the triggers used it, to remove
--    the rows of a changed or deleted solution; they now name those rows by
--    their primary key, which the old values of the solution give. That halves
--    what the index of the Multigrade page costs per multigrade.
--
-- 3. multigrade_groups holds how many multigrades there are per largest power,
--    numbers of terms and list of powers. The grid of the Multigrade page read
--    every multigrade to count them (two index rows each); it now reads this
--    table of a few hundred rows.

CREATE TABLE deferred_bookkeeping (
  id INTEGER PRIMARY KEY CHECK (id = 1),
  active INTEGER NOT NULL DEFAULT 0 CHECK (active IN (0, 1))
);

INSERT INTO deferred_bookkeeping (id) VALUES (1);

-- 1. The triggers that count an inserted solution skip while the form counts.

DROP TRIGGER categories_count_after_submission_insert;

CREATE TRIGGER categories_count_after_submission_insert
AFTER INSERT ON submissions
WHEN (SELECT active FROM deferred_bookkeeping) = 0
BEGIN
  UPDATE categories SET submission_count = submission_count + 1
  WHERE id = NEW.category_id;
END;

DROP TRIGGER target_coverage_after_insert;

CREATE TRIGGER target_coverage_after_insert
AFTER INSERT ON submissions
WHEN (SELECT active FROM deferred_bookkeeping) = 0
  AND (SELECT format FROM categories WHERE id = NEW.category_id) = 'target'
BEGIN
  INSERT INTO target_coverage (category_id, n, solution_count)
  VALUES (NEW.category_id, CAST(json_extract(NEW.right_terms, '$[0]') AS INTEGER), 1)
  ON CONFLICT (category_id, n) DO UPDATE SET solution_count = solution_count + 1;
END;

DROP TRIGGER site_version_after_submissions_insert;

CREATE TRIGGER site_version_after_submissions_insert
AFTER INSERT ON submissions
WHEN (SELECT active FROM deferred_bookkeeping) = 0
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

DROP TRIGGER site_version_after_multigrades_insert;

CREATE TRIGGER site_version_after_multigrades_insert
AFTER INSERT ON multigrades
WHEN (SELECT active FROM deferred_bookkeeping) = 0
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

DROP TRIGGER power_version_after_submissions_insert;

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

DROP TRIGGER page_version_multigrade_after_index_insert;

CREATE TRIGGER page_version_multigrade_after_index_insert
AFTER INSERT ON multigrade_powers
WHEN NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0
BEGIN UPDATE page_versions SET version = version + 1 WHERE name = 'multigrade'; END;

-- 2. The index of the Multigrade page without its second index.

DROP INDEX multigrade_powers_by_id;

-- A new solution has no rows yet, so nothing is removed first.
DROP TRIGGER multigrade_powers_after_submission_insert;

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

-- The rows of a solution are (power, max_term, discovered_at, id) for power 0
-- and each power it holds for: the primary key, built from the old values.
DROP TRIGGER multigrade_powers_after_submission_update;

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

DROP TRIGGER multigrade_powers_after_submission_delete;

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

DROP TRIGGER multigrade_powers_after_multigrade_insert;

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

DROP TRIGGER multigrade_powers_after_multigrade_update;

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

DROP TRIGGER multigrade_powers_after_multigrade_delete;

CREATE TRIGGER multigrade_powers_after_multigrade_delete
AFTER DELETE ON multigrades
BEGIN
  DELETE FROM multigrade_powers
  WHERE power IN (SELECT p.value
                  FROM json_each('[0,' || replace(trim(OLD.exponents, ','), 's', '') || ']') p)
    AND max_term = OLD.max_term AND discovered_at = OLD.discovered_at AND id = OLD.id;
END;

-- 3. The counts behind the grid of the Multigrade page.

CREATE TABLE multigrade_groups (
  exponent INTEGER NOT NULL,
  left_count INTEGER NOT NULL,
  right_count INTEGER NOT NULL,
  powers TEXT NOT NULL,
  count INTEGER NOT NULL,
  PRIMARY KEY (exponent, left_count, right_count, powers)
) WITHOUT ROWID;

INSERT INTO multigrade_groups (exponent, left_count, right_count, powers, count)
SELECT exponent, left_count, right_count, powers, COUNT(*)
FROM multigrade_powers WHERE power = 0
GROUP BY exponent, left_count, right_count, powers;

-- Every multigrade has exactly one row for power 0 in the index, written when
-- it is added and removed when it is deleted or changed, so these two triggers
-- see every change. The first skips while the form counts.
CREATE TRIGGER multigrade_groups_after_index_insert
AFTER INSERT ON multigrade_powers
WHEN NEW.power = 0 AND (SELECT active FROM deferred_bookkeeping) = 0
BEGIN
  INSERT INTO multigrade_groups (exponent, left_count, right_count, powers, count)
  VALUES (NEW.exponent, NEW.left_count, NEW.right_count, NEW.powers, 1)
  ON CONFLICT (exponent, left_count, right_count, powers) DO UPDATE SET count = count + 1;
END;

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
