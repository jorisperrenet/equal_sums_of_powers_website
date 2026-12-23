-- Parameterizations: infinite families of solutions, shown with a category or
-- with a list of powers on the Multigrade page.
--
-- A parameterization is a research page like any note: editors change it in
-- the same editor, every version is kept, and one sent in by a visitor waits
-- as 'pending' until an editor publishes it. What makes a page a
-- parameterization is its row in post_parameterizations, which holds the grade:
--
--   'family'    an identity in free parameters, or one that holds on a conic
--               or a Pell equation (genus 0);
--   'elliptic'  an identity that holds on an elliptic curve of positive rank
--               (genus 1).
--
-- A family belongs to shapes, not to categories: a shape is a list of powers
-- and two numbers of terms, written like multigrades.exponents (',2,6,' with
-- 3 against 3). One family can land in several shapes, and a shape need not
-- have a category or a single recorded solution. A category (k, m, n) shows
-- the families of every shape with m against n terms whose powers include k.

CREATE TABLE post_parameterizations (
  post_id INTEGER PRIMARY KEY REFERENCES posts(id) ON DELETE CASCADE,
  grade TEXT NOT NULL CHECK (grade IN ('family', 'elliptic'))
);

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

CREATE INDEX parameterization_shapes_by_counts
  ON parameterization_shapes(left_count, right_count, powers, post_id);
