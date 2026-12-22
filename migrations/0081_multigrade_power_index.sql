-- An index for the Multigrade page: one row per multigrade and per power it
-- holds for, sorted by size.
--
-- The page lists the solutions that hold for the powers a visitor picks, the
-- smallest first, a page at a time. Read straight from the stores, every view
-- would go through all multigrades and sort them. With this table a view reads
-- only the rows of one power, already in order, and stops after a page.
--
-- A multigrade has one row for each power it holds for, the largest included,
-- and one row for power 0, which stands for "any power" (the list with nothing
-- picked). `powers` is the full list in the form of submissions.also_exponents,
-- ",1s,2,6,", so that further picked powers are checked without another lookup.
-- `source` says where the solution lives: 's' for submissions (a category), 'm'
-- for the multigrades table (migration 0080).
--
-- Triggers keep it in step with both stores. Nothing else writes to it.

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

CREATE INDEX multigrade_powers_by_id ON multigrade_powers(id);

-- Solutions in a category that also hold for a lower power.
INSERT INTO multigrade_powers
  (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
SELECT p.value, s.max_term, s.discovered_at, s.id, 's',
       c.exponent, c.left_count, c.right_count, s.also_exponents || c.exponent || ','
FROM submissions s
JOIN categories c ON c.id = s.category_id AND c.format = 'equality',
     json_each('[0,' || replace(trim(s.also_exponents, ','), 's', '') || ',' || c.exponent || ']') p
WHERE s.also_exponents IS NOT NULL AND s.max_term IS NOT NULL;

-- Multigrades without a category.
INSERT INTO multigrade_powers
  (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
SELECT p.value, m.max_term, m.discovered_at, m.id, 'm',
       m.exponent, m.left_count, m.right_count, m.exponents
FROM multigrades m,
     json_each('[0,' || replace(trim(m.exponents, ','), 's', '') || ']') p
WHERE m.max_term IS NOT NULL;

-- A row of submissions gets its largest term and its date in stored form by an
-- update right after it is inserted (migration 0030), so the rows are written
-- again whenever one of the columns they are made of changes.
CREATE TRIGGER multigrade_powers_after_submission_insert
AFTER INSERT ON submissions
WHEN NEW.also_exponents IS NOT NULL
BEGIN
  DELETE FROM multigrade_powers WHERE id = NEW.id;
  INSERT INTO multigrade_powers
    (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
  SELECT p.value, s.max_term, s.discovered_at, s.id, 's',
         c.exponent, c.left_count, c.right_count, s.also_exponents || c.exponent || ','
  FROM submissions s
  JOIN categories c ON c.id = s.category_id AND c.format = 'equality',
       json_each('[0,' || replace(trim(s.also_exponents, ','), 's', '') || ',' || c.exponent || ']') p
  WHERE s.id = NEW.id AND s.also_exponents IS NOT NULL AND s.max_term IS NOT NULL;
END;

CREATE TRIGGER multigrade_powers_after_submission_update
AFTER UPDATE OF category_id, discovered_at, max_term, also_exponents ON submissions
WHEN NEW.also_exponents IS NOT NULL OR OLD.also_exponents IS NOT NULL
BEGIN
  DELETE FROM multigrade_powers WHERE id = OLD.id;
  INSERT INTO multigrade_powers
    (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
  SELECT p.value, s.max_term, s.discovered_at, s.id, 's',
         c.exponent, c.left_count, c.right_count, s.also_exponents || c.exponent || ','
  FROM submissions s
  JOIN categories c ON c.id = s.category_id AND c.format = 'equality',
       json_each('[0,' || replace(trim(s.also_exponents, ','), 's', '') || ',' || c.exponent || ']') p
  WHERE s.id = NEW.id AND s.also_exponents IS NOT NULL AND s.max_term IS NOT NULL;
END;

CREATE TRIGGER multigrade_powers_after_submission_delete
AFTER DELETE ON submissions
WHEN OLD.also_exponents IS NOT NULL
BEGIN
  DELETE FROM multigrade_powers WHERE id = OLD.id;
END;

CREATE TRIGGER multigrade_powers_after_multigrade_insert
AFTER INSERT ON multigrades
BEGIN
  DELETE FROM multigrade_powers WHERE id = NEW.id;
  INSERT INTO multigrade_powers
    (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
  SELECT p.value, m.max_term, m.discovered_at, m.id, 'm',
         m.exponent, m.left_count, m.right_count, m.exponents
  FROM multigrades m,
       json_each('[0,' || replace(trim(m.exponents, ','), 's', '') || ']') p
  WHERE m.id = NEW.id AND m.max_term IS NOT NULL;
END;

CREATE TRIGGER multigrade_powers_after_multigrade_update
AFTER UPDATE OF exponent, left_count, right_count, exponents, discovered_at, max_term ON multigrades
BEGIN
  DELETE FROM multigrade_powers WHERE id = OLD.id;
  INSERT INTO multigrade_powers
    (power, max_term, discovered_at, id, source, exponent, left_count, right_count, powers)
  SELECT p.value, m.max_term, m.discovered_at, m.id, 'm',
         m.exponent, m.left_count, m.right_count, m.exponents
  FROM multigrades m,
       json_each('[0,' || replace(trim(m.exponents, ','), 's', '') || ']') p
  WHERE m.id = NEW.id AND m.max_term IS NOT NULL;
END;

CREATE TRIGGER multigrade_powers_after_multigrade_delete
AFTER DELETE ON multigrades
BEGIN
  DELETE FROM multigrade_powers WHERE id = OLD.id;
END;

-- A category page counts its solutions per list of lower powers ("also holds
-- for"). This index holds only the solutions that have such a list, so the
-- count reads those and not every solution of the category.
CREATE INDEX submissions_also_by_category
  ON submissions(category_id, also_exponents)
  WHERE also_exponents IS NOT NULL;
