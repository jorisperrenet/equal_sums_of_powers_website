-- The notes of the three categories capped because of a parametric family no longer say
-- which solutions are listed: they say that there are infinitely many, and what is accepted.

UPDATE categories
SET note = 'Parametric families give infinitely many solutions of this category. New solutions are accepted only with all terms below 10^7.'
WHERE id = '6-3-3'
  AND note = 'Parametric families give infinitely many solutions of this category; those of the polynomial families with all terms below 10^7 are listed here. New solutions are accepted only with all terms below 10^7.';

UPDATE categories
SET note = 'A parametric family gives infinitely many solutions of this category. New solutions are accepted only with all terms below 10^12.'
WHERE id IN ('9-5-7', '9-6-6')
  AND note = 'A parametric family gives infinitely many solutions of this category; those with all terms below 10^12 are listed here. New solutions are accepted only with all terms below 10^12.';
