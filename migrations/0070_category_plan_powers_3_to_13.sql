-- The category plan agreed with the site owner on 2026-12-22, for powers 3 to 13.
--
-- 1. 127 new categories (k, a, b), all empty. With the ones already on the
--    site they are every cell the owner approved per power. No term count
--    exceeds the limit of 30 from migration 0045.
-- 2. A note per category that does not take every known solution, saying what
--    may be submitted. The site shows it above the table and in the contribute
--    form, and marks such a category with a star in the selector.
-- 3. A reference for the near misses (5, 3, 2; ±1): Tito Piezas's page on fifth
--    powers with four or six terms, which lists the eight with a unit term.
--
-- (4, 2, 2), (4, 2, 3) and (5, 3, 3) are left out on purpose. Counted
-- exhaustively they have 516 primitive solutions with terms up to 10^6, 17,553
-- up to 40,000 and 5,528 up to 17,716, and the owner decided on 2026-12-22 not
-- to open them.
--
-- Additive only: one new column, inserts guarded by id, and notes.

ALTER TABLE categories ADD COLUMN note TEXT CHECK (note IS NULL OR length(note) <= 600);

CREATE TRIGGER site_version_after_categories_note AFTER UPDATE OF note ON categories
BEGIN UPDATE site_version SET version = version + 1 WHERE id = 1; END;

INSERT OR IGNORE INTO categories (id, exponent, left_count, right_count, format) VALUES
  ('7-1-6', 7, 1, 6, 'equality'),
  ('7-1-8', 7, 1, 8, 'equality'),
  ('7-1-9', 7, 1, 9, 'equality'),
  ('7-2-5', 7, 2, 5, 'equality'),
  ('7-2-7', 7, 2, 7, 'equality'),
  ('7-2-8', 7, 2, 8, 'equality'),
  ('7-3-4', 7, 3, 4, 'equality'),
  ('7-3-6', 7, 3, 6, 'equality'),
  ('7-4-5', 7, 4, 5, 'equality'),
  ('8-1-9', 8, 1, 9, 'equality'),
  ('8-1-10', 8, 1, 10, 'equality'),
  ('8-1-11', 8, 1, 11, 'equality'),
  ('8-1-12', 8, 1, 12, 'equality'),
  ('8-2-8', 8, 2, 8, 'equality'),
  ('8-2-9', 8, 2, 9, 'equality'),
  ('8-2-10', 8, 2, 10, 'equality'),
  ('8-3-7', 8, 3, 7, 'equality'),
  ('8-3-8', 8, 3, 8, 'equality'),
  ('8-4-6', 8, 4, 6, 'equality'),
  ('8-4-7', 8, 4, 7, 'equality'),
  ('8-5-5', 8, 5, 5, 'equality'),
  ('9-1-8', 9, 1, 8, 'equality'),
  ('9-1-11', 9, 1, 11, 'equality'),
  ('9-1-12', 9, 1, 12, 'equality'),
  ('9-2-7', 9, 2, 7, 'equality'),
  ('9-2-9', 9, 2, 9, 'equality'),
  ('9-2-10', 9, 2, 10, 'equality'),
  ('9-2-11', 9, 2, 11, 'equality'),
  ('9-3-6', 9, 3, 6, 'equality'),
  ('9-3-8', 9, 3, 8, 'equality'),
  ('9-3-9', 9, 3, 9, 'equality'),
  ('9-4-5', 9, 4, 5, 'equality'),
  ('9-4-7', 9, 4, 7, 'equality'),
  ('9-4-8', 9, 4, 8, 'equality'),
  ('9-5-6', 9, 5, 6, 'equality'),
  ('9-5-7', 9, 5, 7, 'equality'),
  ('9-6-6', 9, 6, 6, 'equality'),
  ('10-1-9', 10, 1, 9, 'equality'),
  ('10-1-13', 10, 1, 13, 'equality'),
  ('10-1-14', 10, 1, 14, 'equality'),
  ('10-2-8', 10, 2, 8, 'equality'),
  ('10-2-11', 10, 2, 11, 'equality'),
  ('10-2-12', 10, 2, 12, 'equality'),
  ('10-3-7', 10, 3, 7, 'equality'),
  ('10-3-10', 10, 3, 10, 'equality'),
  ('10-3-11', 10, 3, 11, 'equality'),
  ('10-4-6', 10, 4, 6, 'equality'),
  ('10-4-9', 10, 4, 9, 'equality'),
  ('10-4-10', 10, 4, 10, 'equality'),
  ('10-5-5', 10, 5, 5, 'equality'),
  ('10-5-8', 10, 5, 8, 'equality'),
  ('10-5-9', 10, 5, 9, 'equality'),
  ('10-6-7', 10, 6, 7, 'equality'),
  ('11-1-10', 11, 1, 10, 'equality'),
  ('11-1-11', 11, 1, 11, 'equality'),
  ('11-1-16', 11, 1, 16, 'equality'),
  ('11-2-9', 11, 2, 9, 'equality'),
  ('11-2-10', 11, 2, 10, 'equality'),
  ('11-2-13', 11, 2, 13, 'equality'),
  ('11-2-14', 11, 2, 14, 'equality'),
  ('11-3-8', 11, 3, 8, 'equality'),
  ('11-3-9', 11, 3, 9, 'equality'),
  ('11-3-12', 11, 3, 12, 'equality'),
  ('11-3-13', 11, 3, 13, 'equality'),
  ('11-4-7', 11, 4, 7, 'equality'),
  ('11-4-8', 11, 4, 8, 'equality'),
  ('11-4-11', 11, 4, 11, 'equality'),
  ('11-5-6', 11, 5, 6, 'equality'),
  ('11-5-7', 11, 5, 7, 'equality'),
  ('11-5-10', 11, 5, 10, 'equality'),
  ('11-6-6', 11, 6, 6, 'equality'),
  ('11-6-9', 11, 6, 9, 'equality'),
  ('11-7-8', 11, 7, 8, 'equality'),
  ('12-1-11', 12, 1, 11, 'equality'),
  ('12-1-12', 12, 1, 12, 'equality'),
  ('12-1-20', 12, 1, 20, 'equality'),
  ('12-2-10', 12, 2, 10, 'equality'),
  ('12-2-11', 12, 2, 11, 'equality'),
  ('12-2-15', 12, 2, 15, 'equality'),
  ('12-2-16', 12, 2, 16, 'equality'),
  ('12-2-17', 12, 2, 17, 'equality'),
  ('12-3-9', 12, 3, 9, 'equality'),
  ('12-3-10', 12, 3, 10, 'equality'),
  ('12-3-14', 12, 3, 14, 'equality'),
  ('12-3-15', 12, 3, 15, 'equality'),
  ('12-4-8', 12, 4, 8, 'equality'),
  ('12-4-9', 12, 4, 9, 'equality'),
  ('12-4-13', 12, 4, 13, 'equality'),
  ('12-4-14', 12, 4, 14, 'equality'),
  ('12-5-7', 12, 5, 7, 'equality'),
  ('12-5-8', 12, 5, 8, 'equality'),
  ('12-5-12', 12, 5, 12, 'equality'),
  ('12-5-13', 12, 5, 13, 'equality'),
  ('12-6-6', 12, 6, 6, 'equality'),
  ('12-6-7', 12, 6, 7, 'equality'),
  ('12-6-11', 12, 6, 11, 'equality'),
  ('12-6-12', 12, 6, 12, 'equality'),
  ('12-7-10', 12, 7, 10, 'equality'),
  ('13-1-12', 13, 1, 12, 'equality'),
  ('13-1-13', 13, 1, 13, 'equality'),
  ('13-1-14', 13, 1, 14, 'equality'),
  ('13-2-11', 13, 2, 11, 'equality'),
  ('13-2-12', 13, 2, 12, 'equality'),
  ('13-2-13', 13, 2, 13, 'equality'),
  ('13-2-17', 13, 2, 17, 'equality'),
  ('13-2-18', 13, 2, 18, 'equality'),
  ('13-3-10', 13, 3, 10, 'equality'),
  ('13-3-11', 13, 3, 11, 'equality'),
  ('13-3-12', 13, 3, 12, 'equality'),
  ('13-3-16', 13, 3, 16, 'equality'),
  ('13-4-9', 13, 4, 9, 'equality'),
  ('13-4-10', 13, 4, 10, 'equality'),
  ('13-4-11', 13, 4, 11, 'equality'),
  ('13-4-15', 13, 4, 15, 'equality'),
  ('13-5-8', 13, 5, 8, 'equality'),
  ('13-5-9', 13, 5, 9, 'equality'),
  ('13-5-10', 13, 5, 10, 'equality'),
  ('13-5-14', 13, 5, 14, 'equality'),
  ('13-6-7', 13, 6, 7, 'equality'),
  ('13-6-8', 13, 6, 8, 'equality'),
  ('13-6-9', 13, 6, 9, 'equality'),
  ('13-6-13', 13, 6, 13, 'equality'),
  ('13-7-7', 13, 7, 7, 'equality'),
  ('13-7-8', 13, 7, 8, 'equality'),
  ('13-7-12', 13, 7, 12, 'equality'),
  ('13-8-11', 13, 8, 11, 'equality'),
  ('13-9-10', 13, 9, 10, 'equality');

UPDATE categories SET note = 'Only solutions in an elliptic-curve family are accepted: those with e = a + k³(b + c + d) for a rational k, and those with two equal terms. For k = 1, only solutions with e < 10³⁰.'
WHERE id = '4-1-4';
UPDATE categories SET note = 'Only solutions whose lone term is not divisible by 7 are accepted.'
WHERE id = '6-1-7-coprime-7';

INSERT OR IGNORE INTO resources (title, url) VALUES
  ('Piezas: Fifth Powers (4 or 6 terms), A Collection of Algebraic Identities, page 020',
   'https://sites.google.com/view/tpiezas/020-fifth-powers-4-or-6-terms');

INSERT OR IGNORE INTO category_resources (category_id, resource_id)
SELECT '5-3-2-pm1', id FROM resources
WHERE url = 'https://sites.google.com/view/tpiezas/020-fifth-powers-4-or-6-terms';
