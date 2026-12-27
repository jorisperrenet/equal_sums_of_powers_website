-- (6, 3, 3) takes new solutions only with all terms below 10^7
-- (src/lib/category-conditions.ts): its parametric families give infinitely many larger
-- ones, and those of the polynomial families below 10^7 are listed (migration 0018). The note
-- says so; it is set only where none is. Stored solutions stay.
UPDATE categories
SET note = 'Parametric families give infinitely many solutions of this category; those of the polynomial families with all terms below 10^7 are listed here. New solutions are accepted only with all terms below 10^7.'
WHERE id = '6-3-3' AND note IS NULL;
