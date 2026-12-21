-- The tables of the integer-target categories list the solutions of one N from
-- the smallest largest term up, instead of by date: N, then max_term, then the
-- date and id as tie-breakers. This index matches that order exactly, so a page
-- is still read without sorting the category (see migration 0023).
--
-- Before, rows of one N came by date and then by id, which left 708 of the
-- 1,244 values of N with several solutions in (5, 5; N) out of size order.
--
-- It is created before the sums of three cubes are imported, so that it is
-- built over the smaller table. The older index submissions_by_category_target
-- stays; nothing is dropped.

CREATE INDEX IF NOT EXISTS submissions_by_category_target_size
  ON submissions(category_id, CAST(json_extract(right_terms, '$[0]') AS INTEGER), max_term, discovered_at, id);
