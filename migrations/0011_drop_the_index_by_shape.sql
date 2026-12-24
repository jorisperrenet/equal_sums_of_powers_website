-- The page of a shape without a category no longer lists the solutions of that shape that
-- the Multigrade page keeps: it shows how many there are and links to them. The index that
-- migration 0009 added for that list has no use left and costs a row written for every
-- multigrade added. Only the index goes; no data is touched.

DROP INDEX IF EXISTS multigrades_by_shape;
