-- A family "lands in" several shapes: the powers and numbers of terms of its solutions in
-- positive form. Some of these it reaches only at finitely many values of its parameters,
-- where a term vanishes or cancels against one on the other side. Tomita's (8, 7, 7) from
-- Sinha's theorem, second quadratic form, has one parameter and gives exactly two solutions
-- with six against six terms; the site listed ((k = 1, 2, 4, 6, 8), 6, 6) among the shapes
-- it "gives infinitely many solutions of", and the overview showed eighth powers with twelve
-- terms as having a parametric family on that account alone.
--
-- The column marks such shapes. They stay on the page of the family, under their own
-- heading, and count nowhere else: no cell of a grid, no list of a category or of the
-- Multigrade page (src/lib/server/parameterizations.ts).
--
-- Additive: one column with a default, then marks. Which shapes are marked was decided
-- family by family, by solving for the parameter values at which terms vanish or cancel
-- (to-contribute/parameterizations/, kept locally).

ALTER TABLE parameterization_shapes ADD COLUMN finite INTEGER NOT NULL DEFAULT 0 CHECK (finite IN (0, 1));

-- The page of a shape without a category lists the solutions of that shape that the
-- Multigrade page keeps. With this index it reads the rows it shows and no others.
CREATE INDEX multigrades_by_shape ON multigrades(exponent, left_count, right_count, max_term);

-- MARKS: 74 shapes of 24 families (written by merge.py from the verdicts).

UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-aleksandr-4-4-4-k24-quadratic')
  AND ((powers = ',2,4,' AND left_count = 2 AND right_count = 3));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-chen-k123-5-5-equal-products')
  AND ((powers = ',1,2,3,' AND left_count = 4 AND right_count = 4) OR (powers = ',1,3,' AND left_count = 3 AND right_count = 3) OR (powers = ',1,3,' AND left_count = 3 AND right_count = 5) OR (powers = ',1,3,' AND left_count = 4 AND right_count = 4));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-6-6-k123')
  AND ((powers = ',1,2,' AND left_count = 5 AND right_count = 6) OR (powers = ',1,2,3,' AND left_count = 5 AND right_count = 5) OR (powers = ',1,2,3,' AND left_count = 5 AND right_count = 6) OR (powers = ',1,3,' AND left_count = 4 AND right_count = 4) OR (powers = ',1,3,' AND left_count = 4 AND right_count = 5) OR (powers = ',1,3,' AND left_count = 4 AND right_count = 6) OR (powers = ',1,3,' AND left_count = 5 AND right_count = 5) OR (powers = ',1,3,' AND left_count = 5 AND right_count = 6) OR (powers = ',1s,2,' AND left_count = 4 AND right_count = 4) OR (powers = ',1s,2,' AND left_count = 5 AND right_count = 5) OR (powers = ',2,' AND left_count = 5 AND right_count = 6));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-couto-tomita-4-6-6-k24')
  AND ((powers = ',2,4,' AND left_count = 3 AND right_count = 3));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-couto-tomita-5-6-6-k12345')
  AND ((powers = ',1,3,5,' AND left_count = 4 AND right_count = 4));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-goldbach-k23-three-three')
  AND ((powers = ',3,' AND left_count = 1 AND right_count = 4));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-nicholson-k123-three-four')
  AND ((powers = ',1,3,' AND left_count = 2 AND right_count = 3) OR (powers = ',1,3,' AND left_count = 3 AND right_count = 3));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-piezas-5-3-4-k1235-degree-5-2-left')
  AND ((powers = ',1,3,5,' AND left_count = 3 AND right_count = 4));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-piezas-ideal-k1-5-eq-m-conic-24')
  AND ((powers = ',1s,2,4,' AND left_count = 5 AND right_count = 5));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-10-12-12-shifted-symmetric')
  AND ((powers = ',1,3,5,7,9,11,' AND left_count = 10 AND right_count = 12) OR (powers = ',1,3,5,7,9,11,' AND left_count = 11 AND right_count = 11) OR (powers = ',1,3,5,7,9,11,' AND left_count = 11 AND right_count = 12) OR (powers = ',2,4,6,8,10,' AND left_count = 10 AND right_count = 10) OR (powers = ',2,4,6,8,10,' AND left_count = 11 AND right_count = 11) OR (powers = ',2,4,6,8,10,' AND left_count = 11 AND right_count = 12));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-4-9-25-coefficients-24-8')
  AND ((powers = ',4,' AND left_count = 8 AND right_count = 24));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-5-3-5-lander-quadratic')
  AND ((powers = ',1,3,5,' AND left_count = 3 AND right_count = 4));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-5-4-4-degree-29')
  AND ((powers = ',1,5,' AND left_count = 3 AND right_count = 3));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-6-5-5-case-2')
  AND ((powers = ',2,4,6,' AND left_count = 4 AND right_count = 4));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-6-6-6-k246-case-2')
  AND ((powers = ',2,4,6,' AND left_count = 5 AND right_count = 6));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-6-6-6-k246-case-4')
  AND ((powers = ',2,4,6,' AND left_count = 5 AND right_count = 5));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-6-8-8-shifted-symmetric')
  AND ((powers = ',1,2,3,5,7,' AND left_count = 8 AND right_count = 8) OR (powers = ',1,2,4,6,' AND left_count = 6 AND right_count = 6) OR (powers = ',1,2,4,6,' AND left_count = 7 AND right_count = 7) OR (powers = ',1,3,5,7,' AND left_count = 5 AND right_count = 5) OR (powers = ',1,3,5,7,' AND left_count = 6 AND right_count = 6) OR (powers = ',1,3,5,7,' AND left_count = 6 AND right_count = 7) OR (powers = ',1,3,5,7,' AND left_count = 6 AND right_count = 8) OR (powers = ',1,3,5,7,' AND left_count = 7 AND right_count = 7) OR (powers = ',1,3,5,7,' AND left_count = 7 AND right_count = 8) OR (powers = ',1s,2,4,6,' AND left_count = 5 AND right_count = 5) OR (powers = ',2,4,6,' AND left_count = 6 AND right_count = 6) OR (powers = ',2,4,6,' AND left_count = 7 AND right_count = 7) OR (powers = ',2,4,6,' AND left_count = 7 AND right_count = 8));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-8-10-10-shifted-symmetric')
  AND ((powers = ',1,2,3,4,5,6,7,8,' AND left_count = 9 AND right_count = 10) OR (powers = ',1,2,3,5,7,' AND left_count = 9 AND right_count = 9) OR (powers = ',1,2,4,6,8,' AND left_count = 7 AND right_count = 7) OR (powers = ',1,3,5,7,' AND left_count = 6 AND right_count = 6) OR (powers = ',1,3,5,7,' AND left_count = 6 AND right_count = 8) OR (powers = ',1,3,5,7,' AND left_count = 7 AND right_count = 7) OR (powers = ',1,3,5,7,' AND left_count = 7 AND right_count = 9) OR (powers = ',1,3,5,7,' AND left_count = 7 AND right_count = 10) OR (powers = ',1,3,5,7,' AND left_count = 8 AND right_count = 8) OR (powers = ',1,3,5,7,' AND left_count = 8 AND right_count = 9) OR (powers = ',1,3,5,7,' AND left_count = 8 AND right_count = 10) OR (powers = ',1,3,5,7,' AND left_count = 9 AND right_count = 9) OR (powers = ',1,3,5,7,' AND left_count = 9 AND right_count = 10) OR (powers = ',2,4,6,8,' AND left_count = 6 AND right_count = 7) OR (powers = ',2,4,6,8,' AND left_count = 8 AND right_count = 8) OR (powers = ',2,4,6,8,' AND left_count = 8 AND right_count = 9) OR (powers = ',2,4,6,8,' AND left_count = 9 AND right_count = 9) OR (powers = ',2,4,6,8,' AND left_count = 9 AND right_count = 10));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-8-7-7-sinha-second')
  AND ((powers = ',1,2,4,6,8,' AND left_count = 6 AND right_count = 6));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-8-7-7-sinha-third')
  AND ((powers = ',1,2,4,6,8,' AND left_count = 6 AND right_count = 6));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-tomita-9-10-10-shifted-symmetric')
  AND ((powers = ',1,3,5,7,9,' AND left_count = 9 AND right_count = 10) OR (powers = ',2,4,6,8,' AND left_count = 8 AND right_count = 9) OR (powers = ',2,4,6,8,' AND left_count = 9 AND right_count = 9));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-vepir-10-8-8-first')
  AND ((powers = ',2,4,6,8,10,' AND left_count = 7 AND right_count = 7));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-vepir-10-8-8-second')
  AND ((powers = ',2,4,6,8,10,' AND left_count = 7 AND right_count = 7));
UPDATE parameterization_shapes SET finite = 1
WHERE post_id = (SELECT id FROM posts WHERE slug = 'family-vepir-10-9-9')
  AND ((powers = ',2,4,6,8,10,' AND left_count = 8 AND right_count = 8));
