-- One family added on 27 December 2026, on a page of its own: k = 1, 2, 3, 4, 6 with 5
-- against 5 in quadratic forms, found by a computer search for families whose two sides a
-- change of sign of one parameter swaps, credited to Joris Perrenet. In positive whole
-- numbers it is the shape ((k = +-1, 2, +-3, 4, 6), 5, 5), which had no family.
-- Checked in exact arithmetic (to-contribute/parameterizations/, kept locally). Inserts
-- only. Written by make-seed.py there.

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k12346-5-5-quadratic-forms', 'note', 'published', '2026-12-27 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k12346-5-5-quadratic-forms'), 'Joris Perrenet', 'Perrenet $((k=\pm 1,2,\pm 3,4,6),\,5,\,5)$: quadratic forms', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=4a^2-60ab-120b^2, & x_2&=19a^2+100ab-95b^2,\\ x_3&=24a^2-60ab-20b^2, & x_4&=-21a^2+60ab+105b^2,\\ x_5&=-26a^2-40ab+130b^2,\\ y_1&=4a^2+60ab-120b^2, & y_2&=19a^2-100ab-95b^2,\\ y_3&=24a^2+60ab-20b^2, & y_4&=-21a^2-60ab+105b^2,\\ y_5&=-26a^2+40ab+130b^2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,2,3,4,6\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|a|,b\le 40$ there are 806 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** The five terms of each side sum to zero, so some are negative for every ratio $a/b$. With the terms made positive the powers $k=2,4,6$ hold as written, and $k=1,3$ hold with the signs of the identity.

**Trivial cases.** $a=0$ and $(a,b)=(\pm1,1),\ (\pm3,1),\ (\pm5,1),\ (\pm5,3)$; no other coprime pair with $|a|,b\le 40$.

**Example.** $(a,b)=(15,1)$: $3^k+93^k+112^k+142^k+158^k=42^k+67^k+128^k+138^k+157^k$ for $k=2,4,6$.

**Credit.** Joris Perrenet, 2026. Found on 27 December 2026 by a computer search for families of quadratic forms whose two sides the substitution $a\to-a$ swaps: $y_i(a,b)=x_i(-a,b)$. The two sides agree for $k=1,2,3,4$ and each sums to zero. For five numbers of sum zero Newton''s identities give $p_6=-e_2p_4+e_3p_3-e_4p_2$, where $p_k$ is the sum of the $k$-th powers and $e_j$ the $j$-th elementary symmetric function, and $e_2,e_3,e_4$ are fixed by $p_1,\dots,p_4$; so the sixth powers agree as well. The same step turns any solution of $k=1,2,3,4$ with five terms a side into one of $k=1,2,3,4,6$, by subtracting the mean of a side from every term.

*Verification. The identity for $k=1,2,3,4,6$ at 41 values of $a$ with $b=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|a|,b\le 40$; 1999 parameter points, in exact integer arithmetic.*', '', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k12346-5-5-quadratic-forms';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k12346-5-5-quadratic-forms'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k12346-5-5-quadratic-forms'), ',1s,2,3s,4,6,', 5, 5, '["3", "93", "112", "142", "158"]', '["42", "67", "128", "138", "157"]', '');
