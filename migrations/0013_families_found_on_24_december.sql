-- Families added on 24 December 2026, each on a page of its own:
--   * nine for k = 1, 3, 5, 7 with 12 and 14 terms, found in the search of that afternoon and
--     credited to Joris Perrenet, with how each was found and the family it starts from;
--   * eighteen sub-families: a family with several free parameters reaches a shape with fewer
--     terms on a rational subset of its parameters, which is an infinite family in its own
--     right. Each is credited as the family it is cut from, and says which subset it is.
-- Checked in exact arithmetic (to-contribute/parameterizations/, kept locally). Inserts
-- only. Written by make-seed.py there.

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1357-6-6-degree-2', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-degree-2'), 'Joris Perrenet', 'Perrenet $((k=1,3,5,7),\,6,\,6)$: quadratic forms', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=-18m^2 - 5mn - 2n^2, & x_2&=-10m^2 + 7mn + 5n^2,\\ x_3&=-6m^2 - 9mn, & x_4&=22m^2 + 17mn + 4n^2,\\ x_5&=18m^2 + 17mn - n^2, & x_6&=10m^2 + 21mn + 2n^2,\\ y_1&=10m^2 + 9mn + 5n^2, & y_2&=-14m^2 + 5mn + 4n^2,\\ y_3&=-10m^2 - 11mn - n^2, & y_4&=-6m^2 + 3mn - 3n^2,\\ y_5&=22m^2 + 19mn, & y_6&=14m^2 + 23mn + 3n^2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,5,7\end{gathered}$$

**Parameters.** $m,\ n \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|m|,n\le 40$ there are 966 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** Some terms are negative for every ratio $m/n$; moving them across keeps all the powers, which are odd, and decides how the terms divide over the two sides.

**Trivial cases.** $(m,n)=(-5,8),\ (-3,2),\ (-1,1),\ (-1,2),\ (-1,3),\ (-1,4)$ among the pairs tried, and the ratios at which a term vanishes or two terms coincide.

**Example.** $(m,n)=(-5,2)$: $4^k+12^k+16^k+23^k+32^k+33^k=5^k+11^k+15^k+25^k+30^k+34^k$ for $k=1,3,5,7$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 from [Tomita $((k=2,4,6),\,4,\,4)$](/research/family-tomita-6-4-4-k246/). A solution $x_i,y_i$ of $k=2,4,6$ with four terms a side gives $\{h\pm x_i\}$ against $\{h\pm y_i\}$ for $k=1,\dots,7$ and every $h$. In that family $x_3-x_2=y_3-y_2$, so $h=(x_2-x_3)/2$ makes two terms opposite on each side at once; for odd powers they cancel, which leaves six terms a side. The shift is the classical one of Prouhet and Tarry; the family it gives here was not on the site.

*Verification. The identity for $k=1,3,5,7$ at 47 values of $m$ with $n=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|m|,n\le 40$; 2005 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Perrenet $((k=1,3,5,7),\,6,\,6)$: from Piezas''s conic, second relation](/research/family-perrenet-k1357-6-6-from-piezas-conic-second/).', '- [Seiji Tomita, Computational Number Theory, The generalization of the Chernick solution of 6.4.4](http://www.maroon.dti.ne.jp/fermat/dioph42e.html)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1357-6-6-degree-2';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-degree-2'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-degree-2'), ',1,3,5,7,', 6, 6, '["4", "12", "16", "23", "32", "33"]', '["5", "11", "15", "25", "30", "34"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-degree-2'), ',1,3,5,7,', 5, 7, '["15", "24", "25", "40", "41"]', '["2", "5", "6", "22", "33", "34", "43"]', 'Occurs for the parameters at which the signs of the terms divide them 5 against 7, for example $(m,n)=(1,1)$; the negative terms move across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1357-6-8-degree-2', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-8-degree-2'), 'Joris Perrenet', 'Perrenet $((k=1,3,5,7),\,6,\,8)$: quadratic forms', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=-6m^2 - mn + 5n^2, & x_2&=-10m^2 - 13mn + 3n^2,\\ x_3&=-2m^2 - 17mn, & x_4&=26m^2 + 9mn + 4n^2,\\ x_5&=18m^2 - 3mn - 3n^2, & x_6&=22m^2 + 9mn - n^2,\\ y_1&=14m^2 + mn + 5n^2, & y_2&=-10m^2 - 3mn + 4n^2,\\ y_3&=-14m^2 - 15mn + 2n^2, & y_4&=-6m^2 - 19mn - n^2,\\ y_5&=-2m^2 - 5mn - 3n^2, & y_6&=22m^2 - mn - 2n^2,\\ y_7&=26m^2 + 11mn, & y_8&=18m^2 + 15mn + 3n^2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,3,5,7\end{gathered}$$

**Parameters.** $m,\ n \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|m|,n\le 40$ there are 1247 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** Some terms are negative for every ratio $m/n$; moving them across keeps all the powers, which are odd, and decides how the terms divide over the two sides.

**Trivial cases.** $(m,n)=(-5,8),\ (-3,2),\ (-1,1),\ (-1,2),\ (-1,3),\ (-1,4)$ among the pairs tried, and the ratios at which a term vanishes or two terms coincide.

**Example.** $(m,n)=(3,2)$: $10^k+30^k+38^k+39^k+46^k+66^k+75^k=15^k+23^k+33^k+43^k+52^k+62^k+76^k$ for $k=1,3,5,7$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 from [Tomita $((k=2,4,6),\,4,\,4)$](/research/family-tomita-6-4-4-k246/). A solution $x_i,y_i$ of $k=2,4,6$ with four terms a side gives $\{h\pm x_i\}$ against $\{h\pm y_i\}$ for $k=1,\dots,7$ and every $h$; $h=(x_4-x_1)/2$ makes two terms of one side opposite, and for odd powers they cancel. The same step turns every family with polynomial terms for $k=2,4,6$ with four terms a side into one for $k=1,3,5,7$ with fourteen terms.

*Verification. The identity for $k=1,3,5,7$ at 47 values of $m$ with $n=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|m|,n\le 40$; 2005 parameter points, in exact integer arithmetic.*', '- [Seiji Tomita, Computational Number Theory, The generalization of the Chernick solution of 6.4.4](http://www.maroon.dti.ne.jp/fermat/dioph42e.html)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1357-6-8-degree-2';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-8-degree-2'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-8-degree-2'), ',1,3,5,7,', 7, 7, '["10", "30", "38", "39", "46", "66", "75"]', '["15", "23", "33", "43", "52", "62", "76"]', 'Occurs for the parameters at which the signs of the terms divide them 7 against 7, for example $(m,n)=(3,2)$; the negative terms move across.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-8-degree-2'), ',1,3,5,7,', 6, 8, '["23", "26", "27", "29", "50", "54"]', '["5", "8", "10", "14", "35", "39", "42", "56"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1357-6-6-degree-5', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-degree-5'), 'Joris Perrenet', 'Perrenet $((k=1,3,5,7),\,6,\,6)$: forms of degree 5', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=-8m^5 - 156m^4n + 1110m^3n^2 - 457m^2n^3 + 248mn^4 + 4n^5,\\ x_2&=-104m^5 - 472m^4n - 920m^3n^2 + 107m^2n^3 + 304mn^4 - 76n^5,\\ x_3&=-120m^5 - 564m^4n + 6m^3n^2 + 323m^2n^3 - 24mn^4 + 52n^5,\\ x_4&=152m^5 - 172m^4n - 774m^3n^2 - 1215m^2n^3 + 664mn^4 - 68n^5,\\ x_5&=24m^5 - 212m^4n - 1494m^3n^2 + 11m^2n^3 + 72mn^4 - 12n^5,\\ x_6&=120m^5 + 104m^4n + 536m^3n^2 - 553m^2n^3 + 16mn^4 + 68n^5,\\ y_1&=24m^5 - 348m^4n + 614m^3n^2 + 555m^2n^3 - 200mn^4 - 12n^5,\\ y_2&=-136m^5 - 280m^4n - 424m^3n^2 - 905m^2n^3 + 752mn^4 - 60n^5,\\ y_3&=-104m^5 - 676m^4n + 134m^3n^2 - 1151m^2n^3 + 168mn^4 + 60n^5,\\ y_4&=136m^5 - 60m^4n - 902m^3n^2 + 259m^2n^3 + 472mn^4 - 76n^5,\\ y_5&=-8m^5 - 20m^4n - 998m^3n^2 - 1001m^2n^3 + 520mn^4 + 4n^5,\\ y_6&=152m^5 - 88m^4n + 40m^3n^2 + 459m^2n^3 - 432mn^4 + 52n^5\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,5,7\end{gathered}$$

**Parameters.** $m,\ n \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|m|,n\le 40$ there are 1466 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** Some terms are negative for every ratio $m/n$; moving them across keeps all the powers, which are odd, and decides how the terms divide over the two sides.

**Trivial cases.** $(m,n)=(-7,4),\ (-6,1),\ (-2,1),\ (-2,3),\ (-1,2),\ (-1,3)$ among the pairs tried, and the ratios at which a term vanishes or two terms coincide.

**Example.** $(m,n)=(5,2)$: $1^k+19^k+48^k+51^k+80^k+95^k=3^k+23^k+32^k+67^k+73^k+96^k$ for $k=1,3,5,7$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 on the surface of [Tomita $((k=1,3,5,7),\,6,\,6)$](/research/family-tomita-7-6-6-piezas-quadrics/). With $u=c/e$ and $v=d/f$ the two conditions of that family are $15A^2=4u^2v^2-u^2-v^2+4$ and $15B^2=-u^2v^2+4u^2+4v^2-1$, a surface of which the curves of that page are the fibres $u=$ constant. Writing the first as $15K^2-GH$ with $K=-uv/2$, $G=(u-2)(v-2)$, $H=-(u+2)(v+2)/4$, the curves $30tK+15t^2G+H=0$ are those on which $A=K+tG$ is rational; on each, $B$ is a point of a curve of genus 1 with sixteen known points (where $u$ or $v$ is $\pm2$ or $\pm\tfrac12$). The fourth point in which a conic through three of them meets that curve has coordinates rational in $t$, and $t=-(m+2n)/(6(m-2n))$ gives the terms above.

*Verification. The identity for $k=1,3,5,7$ at 89 values of $m$ with $n=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|m|,n\le 40$; 2047 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Perrenet $((k=1,3,5,7),\,6,\,6)$: from Piezas''s conic, first relation](/research/family-perrenet-k1357-6-6-from-piezas-conic-first/), [Perrenet $((k=1,3,5,7),\,6,\,6)$: from Piezas''s weighted sum](/research/family-perrenet-k1357-6-6-from-piezas-weighted-sum/).', '- [Seiji Tomita, Computational Number Theory, x1^k+...+x6^k=y1^k+...+y6^k for k=1,3,5,7](http://www.maroon.dti.ne.jp/fermat/dioph81e.html)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1357-6-6-degree-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-degree-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-degree-5'), ',1,3,5,7,', 6, 6, '["1", "19", "48", "51", "80", "95"]', '["3", "23", "32", "67", "73", "96"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-degree-5'), ',1,3,5,7,', 5, 7, '["75", "371", "373", "669", "707"]', '["23", "25", "31", "327", "417", "659", "713"]', 'Occurs for the parameters at which the signs of the terms divide them 5 against 7, for example $(m,n)=(4,5)$; the negative terms move across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1357-6-8-degree-5', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-8-degree-5'), 'Joris Perrenet', 'Perrenet $((k=1,3,5,7),\,6,\,8)$: forms of degree 5', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=-108m^5 - 38nm^4 - 140n^2m^3 - 656n^3m^2 + 308n^4m - 8n^5,\\ x_2&=36m^5 + 58nm^4 + 92n^2m^3 + 26n^3m^2 - 284n^4m + 48n^5,\\ x_3&=-44m^5 + 92nm^4 - 427n^2m^3 - 704n^3m^2 + 192n^4m + 24n^5,\\ x_4&=20m^5 + 256nm^4 - 187n^2m^3 + 149n^3m^2 + 8n^4m - 12n^5,\\ x_5&=-100m^5 - 52nm^4 + 331n^2m^3 - 556n^3m^2 - 144n^4m + 56n^5,\\ x_6&=-92m^5 - 236nm^4 + 139n^2m^3 - 779n^3m^2 + 16n^4m + 52n^5,\\ y_1&=-44m^5 + 24nm^4 + 627n^2m^3 - 432n^3m^2 + 56n^4m + 24n^5,\\ y_2&=-92m^5 - 134nm^4 - 388n^2m^3 - 150n^3m^2 + 84n^4m - 16n^5,\\ y_3&=20m^5 + 154nm^4 + 340n^2m^3 - 480n^3m^2 - 60n^4m + 56n^5,\\ y_4&=-28m^5 - 4nm^4 - 675n^2m^3 - 198n^3m^2 - 32n^4m + 16n^5,\\ y_5&=28m^5 + 200nm^4 - 123n^2m^3 - 588n^3m^2 + 104n^4m - 8n^5,\\ y_6&=-108m^5 + 4nm^4 + 267n^2m^3 + 181n^3m^2 - 240n^4m + 52n^5,\\ y_7&=36m^5 + 16nm^4 - 315n^2m^3 - 811n^3m^2 + 264n^4m - 12n^5,\\ y_8&=-100m^5 - 180nm^4 + 75n^2m^3 - 42n^3m^2 - 80n^4m + 48n^5\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,3,5,7\end{gathered}$$

**Parameters.** $m,\ n \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|m|,n\le 40$ there are 1600 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** Some terms are negative for every ratio $m/n$; moving them across keeps all the powers, which are odd, and decides how the terms divide over the two sides.

**Trivial cases.** $(m,n)=(-7,4),\ (-6,1),\ (-2,1),\ (-2,3),\ (-1,2),\ (-1,3)$ among the pairs tried, and the ratios at which a term vanishes or two terms coincide.

**Example.** $(m,n)=(2,11)$: $5^k+15^k+17^k+37^k+55^k+73^k+75^k=1^k+19^k+21^k+31^k+59^k+69^k+77^k$ for $k=1,3,5,7$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 from the same curve on the surface of [Tomita $((k=1,3,5,7),\,6,\,6)$](/research/family-tomita-7-6-6-piezas-quadrics/) as [Perrenet $((k=1,3,5,7),\,6,\,6)$: forms of degree 5](/research/family-perrenet-k1357-6-6-degree-5/): its points give sixteen terms $h\pm\cdot$ that agree for $k=1,\dots,7$ for every $h$, and $h$ is chosen so that two terms of one side are opposite and cancel for odd powers.

*Verification. The identity for $k=1,3,5,7$ at 89 values of $m$ with $n=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|m|,n\le 40$; 2047 parameter points, in exact integer arithmetic.*', '- [Seiji Tomita, Computational Number Theory, x1^k+...+x6^k=y1^k+...+y6^k for k=1,3,5,7](http://www.maroon.dti.ne.jp/fermat/dioph81e.html)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1357-6-8-degree-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-8-degree-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-8-degree-5'), ',1,3,5,7,', 7, 7, '["5", "15", "17", "37", "55", "73", "75"]', '["1", "19", "21", "31", "59", "69", "77"]', 'Occurs for the parameters at which the signs of the terms divide them 7 against 7, for example $(m,n)=(2,11)$; the negative terms move across.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-8-degree-5'), ',1,3,5,7,', 6, 8, '["78", "93", "129", "232", "274", "307"]', '["8", "10", "52", "85", "155", "214", "289", "300"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1357-6-6-from-piezas-xy', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-xy'), 'Joris Perrenet', 'Perrenet $((k=1,3,5,7),\,6,\,6)$: from Piezas''s polynomial in x and y', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=115m^5 - 135nm^4 - 2646n^2m^3 - 2754n^3m^2 - 1053n^4m - 10935n^5,\\ x_2&=-15m^5 + 135nm^4 + 846n^2m^3 + 2754n^3m^2 - 11583n^4m + 10935n^5,\\ x_3&=5m^5 - 429nm^4 - 1818n^2m^3 + 2538n^3m^2 - 9963n^4m - 3645n^5,\\ x_4&=95m^5 - 39nm^4 + 18n^2m^3 - 7938n^3m^2 - 2673n^4m + 27945n^5,\\ x_5&=-65m^5 - 99nm^4 + 1746n^2m^3 + 54n^3m^2 - 5265n^4m + 23085n^5,\\ x_6&=65m^5 - 369nm^4 - 1746n^2m^3 - 5454n^3m^2 + 5265n^4m + 1215n^5,\\ y_1&=95m^5 - 195nm^4 + 18n^2m^3 + 5238n^3m^2 - 2673n^4m - 15795n^5,\\ y_2&=5m^5 + 195nm^4 - 1818n^2m^3 - 5238n^3m^2 - 9963n^4m + 15795n^5,\\ y_3&=-15m^5 - 369nm^4 + 846n^2m^3 - 5454n^3m^2 - 11583n^4m + 1215n^5,\\ y_4&=115m^5 - 99nm^4 - 2646n^2m^3 + 54n^3m^2 - 1053n^4m + 23085n^5,\\ y_5&=-45m^5 - 39nm^4 - 918n^2m^3 - 7938n^3m^2 - 3645n^4m + 27945n^5,\\ y_6&=45m^5 - 429nm^4 + 918n^2m^3 + 2538n^3m^2 + 3645n^4m - 3645n^5\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,5,7\end{gathered}$$

**Parameters.** $m,\ n \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|m|,n\le 40$ there are 1212 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** Some terms are negative for every ratio $m/n$; moving them across keeps all the powers, which are odd, and decides how the terms divide over the two sides.

**Trivial cases.** $(m,n)=(-9,1),\ (-3,1),\ (-1,1),\ (1,1),\ (3,1),\ (9,1)$ among the pairs tried, and the ratios at which a term vanishes or two terms coincide.

**Example.** $(m,n)=(5,1)$: $11^k+71^k+129^k+199^k+285^k+366^k=38^k+51^k+110^k+218^k+277^k+367^k$ for $k=1,3,5,7$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 from [Piezas, k = 1, 2, 4, 6 with 4 against 4: two-parameter family](/research/family-piezas-6-4-4-xy-polynomial/) by the shift of Prouhet and Tarry. A solution $x_i,y_i$ of $k=2,4,6$ with four terms a side gives $\{h\pm x_i\}$ against $\{h\pm y_i\}$ for $k=1,\dots,7$ and every $h$. In that family a relation $x_i\pm x_j=\pm(y_k\pm y_l)$ holds for all values of the parameter, so one $h$ makes two terms opposite on each side at once; for odd powers they cancel, which leaves six terms a side. The same step was run over every family for $k=2,4,6$ with four terms a side on the site; this is one of the six different families it gives.

*Verification. The identity for $k=1,3,5,7$ at 89 values of $m$ with $n=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|m|,n\le 40$; 2047 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Tomita $((k=1,3,5,7),\,6,\,6)$](/research/family-tomita-7-6-6-piezas-quadrics/).', '- [T. Piezas, A Collection of Algebraic Identities, 025: Sixth Powers (8 terms) (archived)](https://web.archive.org/web/2016/https://sites.google.com/site/tpiezas/025)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-xy';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-xy'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-xy'), ',1,3,5,7,', 6, 6, '["11", "71", "129", "199", "285", "366"]', '["38", "51", "110", "218", "277", "367"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-xy'), ',1,3,5,7,', 5, 7, '["195", "247", "269", "513", "589"]', '["45", "73", "109", "129", "387", "471", "599"]', 'Occurs for the parameters at which the signs of the terms divide them 5 against 7, for example $(m,n)=(-21,5)$; the negative terms move across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1357-6-6-from-piezas-conic-first', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-first'), 'Joris Perrenet', 'Perrenet $((k=1,3,5,7),\,6,\,6)$: from Piezas''s conic, first relation', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=3m^4 - 8nm^3 - 54n^2m^2 - 40n^3m + 99n^4,\\ x_2&=-m^4 + 66n^2m^2 + 32n^3m - 897n^4,\\ x_3&=m^4 + 4nm^3 - 14n^2m^2 - 68n^3m - 723n^4,\\ x_4&=-m^4 + 10n^2m^2 + 144n^3m - 153n^4,\\ x_5&=3m^4 - 8nm^3 - 110n^2m^2 + 72n^3m + 843n^4,\\ x_6&=3m^4 - 20nm^3 - 74n^2m^2 + 276n^3m + 615n^4,\\ y_1&=3m^4 - 16nm^3 - 30n^2m^2 + 256n^3m - 213n^4,\\ y_2&=-m^4 + 8nm^3 + 42n^2m^2 - 264n^3m - 585n^4,\\ y_3&=-m^4 + 8nm^3 - 14n^2m^2 - 152n^3m + 159n^4,\\ y_4&=m^4 - 12nm^3 + 34n^2m^2 + 44n^3m - 867n^4,\\ y_5&=3m^4 - 4nm^3 - 122n^2m^2 + 164n^3m + 759n^4,\\ y_6&=3m^4 - 16nm^3 - 86n^2m^2 + 368n^3m + 531n^4\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,5,7\end{gathered}$$

**Parameters.** $m,\ n \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|m|,n\le 40$ there are 1249 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** Some terms are negative for every ratio $m/n$; moving them across keeps all the powers, which are odd, and decides how the terms divide over the two sides.

**Trivial cases.** $(m,n)=(-9,1),\ (-4,1),\ (-3,1),\ (-1,1),\ (1,1),\ (3,1)$ among the pairs tried, and the ratios at which a term vanishes or two terms coincide.

**Example.** $(m,n)=(-7,1)$: $1^k+19^k+48^k+51^k+80^k+95^k=3^k+23^k+32^k+67^k+73^k+96^k$ for $k=1,3,5,7$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 from [Piezas, k = 1, 2, 4, 6 with 4 against 4: on a conic](/research/family-piezas-f2-conic-6-4-4/) by the shift of Prouhet and Tarry. A solution $x_i,y_i$ of $k=2,4,6$ with four terms a side gives $\{h\pm x_i\}$ against $\{h\pm y_i\}$ for $k=1,\dots,7$ and every $h$. In that family a relation $x_i\pm x_j=\pm(y_k\pm y_l)$ holds for all values of the parameter, so one $h$ makes two terms opposite on each side at once; for odd powers they cancel, which leaves six terms a side. The same step was run over every family for $k=2,4,6$ with four terms a side on the site; this is one of the six different families it gives.

*Verification. The identity for $k=1,3,5,7$ at 75 values of $m$ with $n=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|m|,n\le 40$; 2033 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Perrenet $((k=1,3,5,7),\,6,\,6)$: forms of degree 5](/research/family-perrenet-k1357-6-6-degree-5/), [Perrenet $((k=1,3,5,7),\,6,\,6)$: from Piezas''s weighted sum](/research/family-perrenet-k1357-6-6-from-piezas-weighted-sum/).', '- [T. Piezas, A Collection of Algebraic Identities, 025: Sixth Powers (8 terms) (archived)](https://web.archive.org/web/2016/https://sites.google.com/site/tpiezas/025)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-first';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-first'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-first'), ',1,3,5,7,', 6, 6, '["1", "19", "48", "51", "80", "95"]', '["3", "23", "32", "67", "73", "96"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-first'), ',1,3,5,7,', 5, 7, '["57", "69", "75", "141", "171"]', '["17", "25", "27", "31", "113", "127", "173"]', 'Occurs for the parameters at which the signs of the terms divide them 5 against 7, for example $(m,n)=(-3,2)$; the negative terms move across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1357-6-6-from-piezas-conic-second', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-second'), 'Joris Perrenet', 'Perrenet $((k=1,3,5,7),\,6,\,6)$: from Piezas''s conic, second relation', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=-nm^3 - 13n^2m^2 + 9n^3m + 405n^4,\\ x_2&=m^4 + nm^3 - 25n^2m^2 - 97n^3m + 120n^4,\\ x_3&=-m^4 + 11nm^3 + 17n^2m^2 - 163n^3m - 264n^4,\\ x_4&=7nm^3 - 5n^2m^2 - 111n^3m - 291n^4,\\ x_5&=-m^4 + 5nm^3 + 7n^2m^2 - 5n^3m - 6n^4,\\ x_6&=m^4 + nm^3 - 53n^2m^2 - 41n^3m + 492n^4,\\ y_1&=m^4 - 3nm^3 - 13n^2m^2 + 51n^3m - 36n^4,\\ y_2&=7nm^3 - 37n^2m^2 - 47n^3m + 477n^4,\\ y_3&=-m^4 + 9nm^3 + 23n^2m^2 - 209n^3m - 222n^4,\\ y_4&=-m^4 + 9nm^3 - 5n^2m^2 - 153n^3m + 150n^4,\\ y_5&=-nm^3 + 19n^2m^2 - 55n^3m - 363n^4,\\ y_6&=m^4 + 3nm^3 - 59n^2m^2 + 5n^3m + 450n^4\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,5,7\end{gathered}$$

**Parameters.** $m,\ n \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|m|,n\le 40$ there are 1127 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** Some terms are negative for every ratio $m/n$; moving them across keeps all the powers, which are odd, and decides how the terms divide over the two sides.

**Trivial cases.** $(m,n)=(-9,1),\ (-4,1),\ (-3,1),\ (-1,1),\ (1,1),\ (3,1)$ among the pairs tried, and the ratios at which a term vanishes or two terms coincide.

**Example.** $(m,n)=(-5,1)$: $4^k+12^k+16^k+23^k+32^k+33^k=5^k+11^k+15^k+25^k+30^k+34^k$ for $k=1,3,5,7$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 from [Piezas, k = 1, 2, 4, 6 with 4 against 4: on a conic](/research/family-piezas-f2-conic-6-4-4/) by the shift of Prouhet and Tarry. A solution $x_i,y_i$ of $k=2,4,6$ with four terms a side gives $\{h\pm x_i\}$ against $\{h\pm y_i\}$ for $k=1,\dots,7$ and every $h$. In that family a relation $x_i\pm x_j=\pm(y_k\pm y_l)$ holds for all values of the parameter, so one $h$ makes two terms opposite on each side at once; for odd powers they cancel, which leaves six terms a side. The same step was run over every family for $k=2,4,6$ with four terms a side on the site; this is one of the six different families it gives.

*Verification. The identity for $k=1,3,5,7$ at 75 values of $m$ with $n=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|m|,n\le 40$; 2033 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Perrenet $((k=1,3,5,7),\,6,\,6)$: quadratic forms](/research/family-perrenet-k1357-6-6-degree-2/).', '- [T. Piezas, A Collection of Algebraic Identities, 025: Sixth Powers (8 terms) (archived)](https://web.archive.org/web/2016/https://sites.google.com/site/tpiezas/025)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-second';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-second'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-second'), ',1,3,5,7,', 6, 6, '["4", "12", "16", "23", "32", "33"]', '["5", "11", "15", "25", "30", "34"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-conic-second'), ',1,3,5,7,', 5, 7, '["27", "45", "50", "78", "93"]', '["1", "5", "23", "34", "65", "71", "94"]', 'Occurs for the parameters at which the signs of the terms divide them 5 against 7, for example $(m,n)=(-7,1)$; the negative terms move across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1357-6-6-from-piezas-weighted-sum', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-weighted-sum'), 'Joris Perrenet', 'Perrenet $((k=1,3,5,7),\,6,\,6)$: from Piezas''s weighted sum', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=5m^4 - 54nm^3 - 680n^2m^2 - 1578n^3m - 573n^4,\\ x_2&=3m^4 + 62nm^3 + 208n^2m^2 + 66n^3m - 2259n^4,\\ x_3&=-5m^4 - 106nm^3 - 344n^2m^2 + 1130n^3m + 1245n^4,\\ x_4&=-3m^4 + 2nm^3 + 288n^2m^2 + 1054n^3m - 381n^4,\\ x_5&=-m^4 - 114nm^3 - 600n^2m^2 - 590n^3m + 1305n^4,\\ x_6&=9m^4 + 2nm^3 - 440n^2m^2 - 2178n^3m - 3153n^4,\\ y_1&=3m^4 - 50nm^3 - 48n^2m^2 + 1778n^3m + 2157n^4,\\ y_2&=7m^4 + 6nm^3 - 368n^2m^2 - 326n^3m + 681n^4,\\ y_3&=-3m^4 - 110nm^3 - 416n^2m^2 - 722n^3m - 2589n^4,\\ y_4&=-7m^4 - 62nm^3 - 264n^2m^2 - 1314n^3m - 1233n^4,\\ y_5&=-m^4 - 2nm^3 - 344n^2m^2 - 2302n^3m - 3111n^4,\\ y_6&=9m^4 + 10nm^3 - 128n^2m^2 + 790n^3m + 279n^4\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,5,7\end{gathered}$$

**Parameters.** $m,\ n \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|m|,n\le 40$ there are 1270 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** Some terms are negative for every ratio $m/n$; moving them across keeps all the powers, which are odd, and decides how the terms divide over the two sides.

**Trivial cases.** $(m,n)=(-23,7),\ (-13,1),\ (-9,1),\ (-5,1),\ (-5,3),\ (-3,1)$ among the pairs tried, and the ratios at which a term vanishes or two terms coincide.

**Example.** $(m,n)=(7,1)$: $1^k+19^k+48^k+51^k+80^k+95^k=3^k+23^k+32^k+67^k+73^k+96^k$ for $k=1,3,5,7$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 from [Piezas, k = 2, 4, 6 with 4 against 4: weighted sum, conic 3](/research/family-piezas-f2-n-conic-3/) by the shift of Prouhet and Tarry. A solution $x_i,y_i$ of $k=2,4,6$ with four terms a side gives $\{h\pm x_i\}$ against $\{h\pm y_i\}$ for $k=1,\dots,7$ and every $h$. In that family a relation $x_i\pm x_j=\pm(y_k\pm y_l)$ holds for all values of the parameter, so one $h$ makes two terms opposite on each side at once; for odd powers they cancel, which leaves six terms a side. The same step was run over every family for $k=2,4,6$ with four terms a side on the site; this is one of the six different families it gives.

*Verification. The identity for $k=1,3,5,7$ at 75 values of $m$ with $n=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|m|,n\le 40$; 2033 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Perrenet $((k=1,3,5,7),\,6,\,6)$: forms of degree 5](/research/family-perrenet-k1357-6-6-degree-5/), [Perrenet $((k=1,3,5,7),\,6,\,6)$: from Piezas''s conic, first relation](/research/family-perrenet-k1357-6-6-from-piezas-conic-first/).', '- [T. Piezas, A Collection of Algebraic Identities, 025: Sixth Powers (8 terms) (archived)](https://web.archive.org/web/2016/https://sites.google.com/site/tpiezas/025)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-weighted-sum';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-weighted-sum'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-weighted-sum'), ',1,3,5,7,', 6, 6, '["1", "19", "48", "51", "80", "95"]', '["3", "23", "32", "67", "73", "96"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-piezas-weighted-sum'), ',1,3,5,7,', 5, 7, '["57", "69", "75", "141", "171"]', '["17", "25", "27", "31", "113", "127", "173"]', 'Occurs for the parameters at which the signs of the terms divide them 5 against 7, for example $(m,n)=(-31,5)$; the negative terms move across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1357-6-6-from-chernick', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-chernick'), 'Joris Perrenet', 'Perrenet $((k=1,3,5,7),\,6,\,6)$: from Chernick''s family', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=11m^2 + 3nm + n^2, & x_2&=9m^2 + 3nm - 9n^2,\\ x_3&=-3m^2 - 23nm - 7n^2, & x_4&=7m^2 - 9nm - 13n^2,\\ x_5&=-9m^2 - 19nm - 11n^2, & x_6&=-7m^2 - 19nm - n^2,\\ y_1&=9m^2 - 7nm - 11n^2, & y_2&=5m^2 - 5nm + 3n^2,\\ y_3&=-9m^2 - 21nm - 3n^2, & y_4&=-3m^2 - 11nm - 13n^2,\\ y_5&=11m^2 + 5nm - 7n^2, & y_6&=-5m^2 - 25nm - 9n^2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,5,7\end{gathered}$$

**Parameters.** $m,\ n \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|m|,n\le 40$ there are 992 different primitive solutions of the shape the identity is written for.

**In positive whole numbers.** Some terms are negative for every ratio $m/n$; moving them across keeps all the powers, which are odd, and decides how the terms divide over the two sides.

**Trivial cases.** $(m,n)=(-5,4),\ (-3,1),\ (-2,1),\ (-2,3),\ (-1,1),\ (-1,2)$ among the pairs tried, and the ratios at which a term vanishes or two terms coincide.

**Example.** $(m,n)=(-3,2)$: $13^k+27^k+47^k+65^k+83^k+85^k=11^k+33^k+41^k+69^k+79^k+87^k$ for $k=1,3,5,7$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 from [Chernick and Escott (6, 4, 4)](/research/family-chernick-6-4-4/) by the shift of Prouhet and Tarry. A solution $x_i,y_i$ of $k=2,4,6$ with four terms a side gives $\{h\pm x_i\}$ against $\{h\pm y_i\}$ for $k=1,\dots,7$ and every $h$. In that family a relation $x_i\pm x_j=\pm(y_k\pm y_l)$ holds for all values of the parameter, so one $h$ makes two terms opposite on each side at once; for odd powers they cancel, which leaves six terms a side. The same step was run over every family for $k=2,4,6$ with four terms a side on the site; this is one of the six different families it gives.

*Verification. The identity for $k=1,3,5,7$ at 47 values of $m$ with $n=1$, more than the degree of the two sides, so it holds identically; the positive forms at 1958 coprime pairs with $|m|,n\le 40$; 2005 parameter points, in exact integer arithmetic.*', '- [T. Piezas, Math.SE answer 5158941, section I](https://math.stackexchange.com/a/5158941)
- [T. Piezas, A Collection of Algebraic Identities, 024: Sixth Powers (archived)](https://web.archive.org/web/20230326022423/https://sites.google.com/site/tpiezas/024)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1357-6-6-from-chernick';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-chernick'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-chernick'), ',1,3,5,7,', 6, 6, '["13", "27", "47", "65", "83", "85"]', '["11", "33", "41", "69", "79", "87"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1357-6-6-from-chernick'), ',1,3,5,7,', 5, 7, '["79", "89", "187", "197", "251"]', '["11", "17", "27", "127", "159", "213", "249"]', 'Occurs for the parameters at which the signs of the terms divide them 5 against 7, for example $(m,n)=(-5,2)$; the negative terms move across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-rizzo-3-3-4-k13-zero-term', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-rizzo-3-3-4-k13-zero-term'), 'Claude Fable 5.2 (AI)', 'Rizzo $((k=1,3),\,3,\,4)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=(a+b)(c(a-b)+d(a+b)), & x_2&=2ab(c+d),\\ x_3&=c(a^2+b^2)+d(a^2-2ab-b^2),\\ y_1&=(a-b)(c(a+b)+d(a-b)), & y_2&=2ab(c-d),\\ y_3&=c(a^2+b^2)+d(a^2+2ab-b^2), & y_4&=4abd\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k,\quad k=1,3\end{gathered}$$

**Parameters.** $a,\ b,\ c,\ d \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved, so negative terms move across and $k=1,3$ survive; most non-trivial points give 3 against 4 terms. Where $x_3$, $y_1$, $y_2$ are negative and the other terms positive, the sides $x_1,x_2,-y_1,-y_2$ and $-x_3,y_3,y_4$ agree for $k=2$ as well, which gives 3 against 4 terms for $k=1,2,3$.

**Trivial cases.** $abd(a^2-b^2)(c^2-d^2)=0$.

**Example.** $(a,b,c,d)=(2,1,5,1)$: $3^k+3^k+3^k=1^k+2^k+2^k+4^k$ for $k=1,3$.

**Credit.** Tony Rizzo. A sub-family of Rizzo, k = 1, 3 with 4 against 4 obtained by $d=1$, which makes $x_4=0$; the reduction was computed in December 2026. The remaining condition $a^2+b^2=c^2+1$ is solved by $a=\frac{p^2(t+r)+q^2(t-r)}{2pqt}$, $b=\frac{r}{t}$, $c=\frac{q^2(t-r)-p^2(t+r)}{2pqt}$; the terms are multiplied by $2pqt$, the signs of $x_3$ and $y_3$ are changed, and $(p,q,r,t)$ are called $(a,b,c,d)$ here. The parent is in Piezas 011, section 18a (update of 8/6/09).

*Verification. Exact rational evaluation of the identity at 300 random integer points, a comparison with the parent''s terms on the locus at 40 random points, and the positive primitive reduction at every point of the grids $|a|,|b|,|c|,|d|\le 7$; 67967 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Nicholson $((k=1,2,3),\,3,\,4)$](/research/family-nicholson-k123-three-four/), [Rizzo $((k=1,3),\,4,\,4)$](/research/family-rizzo-k13-four-four/), [Choudhry $((k=1,2,3),\,4,\,4)$: with equal sums of reciprocals](/research/family-choudhry-k123-4-4-reciprocals/), [Piezas $((k=1,2,3),\,2,\,4)$: two equal terms](/research/family-piezas-k123-two-four/), [Piezas $((k=1,3),\,3,\,3)$: equal products](/research/family-piezas-k13-three-three-equal-products/), [Piezas $((k=1,2,3),\,2,\,4)$: on a Pythagorean conic](/research/family-piezas-k123-two-four-conic-pythagorean/).', '- [T. Piezas III, A Collection of Algebraic Identities, 011: Sum / Sums of Three Cubes, Part 2](https://web.archive.org/web/2016/https://sites.google.com/site/tpiezas/011)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-rizzo-3-3-4-k13-zero-term';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-rizzo-3-3-4-k13-zero-term'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-rizzo-3-3-4-k13-zero-term'), ',1,3,', 3, 4, '["3", "3", "3"]', '["1", "2", "2", "4"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-rizzo-3-3-4-k13-zero-term'), ',1,2,3,', 3, 4, '["3", "4", "7"]', '["1", "1", "6", "6"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
VALUES ((SELECT id FROM posts WHERE slug = 'family-rizzo-3-3-4-k13-zero-term'), ',1,3,', 2, 3, '["7", "8"]', '["1", "5", "9"]', 'Only where two more terms vanish or cancel, e.g. $(a,b,c,d)=(-6,-3,-3,-7)$: $7^k+8^k=1^k+5^k+9^k$ for $k=1,3$.', 1);
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
VALUES ((SELECT id FROM posts WHERE slug = 'family-rizzo-3-3-4-k13-zero-term'), ',1,3,', 3, 3, '["1", "5", "5"]', '["2", "3", "6"]', 'Only where one more term vanishes or cancels, e.g. $(a,b,c,d)=(-4,-2,-1,-5)$: $1^k+5^k+5^k=2^k+3^k+6^k$ for $k=1,3$.', 1);

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-aleksandr-4-3-4-binary-quartics', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-binary-quartics'), 'Claude Fable 5.2 (AI)', 'Aleksandr $(4,\,3,\,4)$: quartic forms in two parameters', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=16a^4-81a^3b+27a^2b^2+9ab^3-3b^4, & x_2&=2(8a^4-27a^2b^2+3b^4),\\ x_3&=16a^4+81a^3b+27a^2b^2-9ab^3-3b^4,\\ y_1&=16a^4+81a^3b-27a^2b^2-9ab^3+3b^4, & y_2&=2(8a^4+27a^2b^2-3b^4),\\ y_3&=16a^4-81a^3b-27a^2b^2+9ab^3+3b^4, & y_4&=12ab(9a^2-b^2)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k,\quad k=4\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only the even power $k=4$ is involved, so signs do not matter; every non-trivial point gives 3 against 4 terms.

**Trivial cases.** $ab(9a^2-b^2)=0$.

**Example.** $(a,b)=(1,1)$: $2^4+2^4+7^4=4^4+4^4+5^4+6^4$.

**Credit.** Aleksandr, 2026. A sub-family of Aleksandr (4, 4, 4): cubic forms in three parameters obtained by $b=a+c$, which makes $x_4=0$; the reduction was computed in December 2026. The parent''s $(a,c)$ are $(a+b,\,a-b)$ here and its terms are divided by $-2$. The parent is Family 2 in the answer.

*Verification. Exact rational evaluation of the identity at 300 random integer points, a comparison with the parent''s terms on the locus at 40 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 40$; 9104 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Aleksandr $(4,\,4,\,4)$: cubic forms in three parameters](/research/family-aleksandr-4-4-4-cubic-three-parameter/).', '- [Aleksandr, Math.SE, answer to New solutions for the equation (8,4,4)](https://math.stackexchange.com/a/5145925)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-aleksandr-4-3-4-binary-quartics';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-binary-quartics'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-binary-quartics'), ',4,', 3, 4, '["2", "2", "7"]', '["4", "4", "5", "6"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-aleksandr-4-3-4-from-six-parameters', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-from-six-parameters'), 'Claude Fable 5.2 (AI)', 'Aleksandr $(4,\,3,\,4)$: from the six-parameter family', '**Identity.**

$$\begin{gathered}\begin{aligned}P&=b^4(a^8-1), & Q&=d^4(c^8-1),\\ x_1&=ac(P+Q), & x_2&=(a^4+1)bcd^3(c^8-1),\\ x_3&=a(P-c^4Q),\\ y_1&=ac(P-Q), & y_2&=(a^4-1)bcd^3(c^8-1),\\ y_3&=a(P+c^4Q), & y_4&=2abcd^3(c^8-1)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k,\quad k=4\end{gathered}$$

**Parameters.** $a,\ b,\ c,\ d \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only the even power $k=4$ is involved, so signs do not matter; non-trivial points give 3 against 4 terms, and the curve $a=c$, $b=\pm ad$ gives 2 against 4.

**Trivial cases.** $a\in\{0,\pm1\}$, $c\in\{0,\pm1\}$, $b=0$, $d=0$, and $a=\pm c$ together with $b=\pm d$.

**Example.** $(a,b,c,d)=(2,3,2,1)$: $51^4+65^4+164^4=12^4+45^4+97^4+160^4$.

**Credit.** Aleksandr, 2026. A sub-family of Aleksandr (4, 4, 4): six parameters obtained by $f=ab/c$, which makes $x_4=0$; the reduction was computed in December 2026. After clearing denominators the parent''s $b$ divides out, and its $(c,d,e)$ are $(b,c,d)$ here. The parent is Family 1 in the answer.

*Verification. Exact rational evaluation of the identity at 300 random integer points, a comparison with the parent''s terms on the locus at 40 random points, and the positive primitive reduction at every point of the grids $|a|,|b|,|c|,|d|\le 4$; 9887 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Aleksandr $(4,\,4,\,4)$: six parameters](/research/family-aleksandr-4-4-4-six-parameter/).', '- [Aleksandr, Math.SE, answer to New solutions for the equation (8,4,4)](https://math.stackexchange.com/a/5145925)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-aleksandr-4-3-4-from-six-parameters';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-from-six-parameters'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-from-six-parameters'), ',4,', 3, 4, '["51", "65", "164"]', '["12", "45", "97", "160"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-from-six-parameters'), ',4,', 2, 4, '["17", "17"]', '["4", "15", "15", "16"]', 'On the curve $a=c$, $b=\pm ad$, where $x_3=0$, $x_1=\pm x_2$ and $y_1=\pm y_2$; the identity becomes $2(a^4+1)^4=2(a^4-1)^4+(2a^3)^4+(2a)^4$, e.g. $17^4+17^4=4^4+15^4+15^4+16^4$.', 1);

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-aleksandr-4-3-4-k124-quartic', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-k124-quartic'), 'Claude Fable 5.2 (AI)', 'Aleksandr $((k=\pm 1,2,4),\,3,\,4)$: quartic forms', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=a^4+2a^2b^2-4ab^3+2b^4, & x_2&=-(2a^4-2a^3b+a^2b^2-2ab^3+2b^4),\\ x_3&=a(a-2b)(a^2-ab+b^2),\\ y_1&=-ab(a-2b)(2a-b), & y_2&=-(a^2-ab+b^2)(a^2+2ab-2b^2),\\ y_3&=2(a^2-b^2)(a^2-ab+b^2), & y_4&=-a^2(a-2b)^2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** The signed identity holds for $k=1,2,4$. In positive integers only $k=2,4$ survive: no sign pattern of the terms keeps $k=1$, and every non-trivial point gives 3 against 4 terms.

**Trivial cases.** $ab(a^2-b^2)(a-2b)(2a-b)=0$.

**Example.** $(a,b)=(2,-1)$: $17^k+28^k+29^k=7^k+20^k+21^k+32^k$ for $k=2,4$.

**Credit.** Aleksandr, 2026. A sub-family of Aleksandr, k = 1, 2, 4 with 4 against 4: linear forms obtained by $x_1=0$, solved as $c=b(a-2b)$, $d=a(2a-b)$; the reduction was computed in December 2026. The terms are divided by 2. The parent is Family 4 in the answer.

*Verification. Exact rational evaluation of the identity at 300 random integer points, a comparison with the parent''s terms on the locus at 40 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 40$; 9104 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Aleksandr $((k=1,2,4),\,4,\,4)$: linear forms](/research/family-aleksandr-4-4-4-k124-linear/).', '- [Aleksandr, Math.SE, answer to New solutions for the equation (8,4,4)](https://math.stackexchange.com/a/5145925)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-aleksandr-4-3-4-k124-quartic';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-k124-quartic'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-k124-quartic'), ',1s,2,4,', 3, 4, '["17", "28", "29"]', '["7", "20", "21", "32"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-aleksandr-4-3-4-k124-quadratic', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-k124-quadratic'), 'Claude Fable 5.2 (AI)', 'Aleksandr $((k=1,2,4),\,3,\,4)$: quadratic forms', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=b^2-2a^2, & x_2&=a^2+2ab-b^2,\\ x_3&=a^2-ab+b^2,\\ y_1&=b(2a-b), & y_2&=b^2-a^2,\\ y_3&=2a^2, & y_4&=b^2-ab-a^2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** The signed identity holds for $k=1,2,4$. Where every term is positive, that is for $1/2<a/b<(\sqrt5-1)/2$, and in the regions related to it by the sign changes of the terms, the solution keeps $k=1,2,4$; elsewhere taking absolute values keeps $k=2,4$.

**Trivial cases.** $ab(a^2-b^2)(2a-b)=0$.

**Example.** $(a,b)=(3,5)$: $7^k+14^k+19^k=1^k+5^k+16^k+18^k$ for $k=1,2,4$.

**Credit.** Aleksandr, 2026. A sub-family of Aleksandr, k = 2, 4 with 4 against 4: quadratic forms obtained by $a=b-c$, which makes $x_3=0$; the reduction was computed in December 2026. The parent''s $(b,c)$ are $(a,b)$ here, and the signs of $x_1$, $y_2$ and $y_4$ are changed, after which $k=1$ holds as well. The parent is Family 3 in the answer.

*Verification. Exact rational evaluation of the identity at 300 random integer points, a comparison with the parent''s terms on the locus at 40 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 40$; 9104 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Aleksandr $((k=2,4),\,4,\,4)$: quadratic forms](/research/family-aleksandr-4-4-4-k24-quadratic/), [Ferrari $((k=2,4),\,2,\,3)$: twice a fourth power](/research/family-ferrari-4-2-3/), [Ramanujan $((k=2,4),\,3,\,3)$](/research/family-ramanujan-4-3-3/), [Piezas $((k=2,4),\,3,\,3)$: second linear forms](/research/family-piezas-4-3-3-linear-forms-2/), [Piezas $((k=2,4),\,3,\,3)$: one term a constant multiple](/research/family-piezas-4-3-3-constant-2n/), [Piezas $((k=2,4),\,3,\,3)$: a weighted linear relation](/research/family-piezas-4-3-3-constraint-10-4/), [Tomita $(4,\,3,\,3)$: linear in one parameter](/research/family-tomita-4-3-3-linear-in-x/), [Tomita $((k=2,4),\,3,\,3)$: symmetric linear forms](/research/family-tomita-4-3-3-k24-linear-forms/).', '- [Aleksandr, Math.SE, answer to New solutions for the equation (8,4,4)](https://math.stackexchange.com/a/5145925)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-aleksandr-4-3-4-k124-quadratic';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-k124-quadratic'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-k124-quadratic'), ',1s,2,4,', 3, 4, '["7", "13", "14"]', '["2", "8", "11", "15"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-k124-quadratic'), ',1,2,4,', 3, 4, '["7", "14", "19"]', '["1", "5", "16", "18"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-4-3-4-k124-quadratic'), ',1s,2,4,', 2, 3, '["7", "7"]', '["3", "5", "8"]', 'Only at $a=2b$: $7^k+7^k=3^k+5^k+8^k$ for $k=2,4$.', 1);

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-piezas-5-3-5-k135-quadratic', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-3-5-k135-quadratic'), 'Claude Fable 5.2 (AI)', 'Piezas $((k=1,3,5),\,3,\,5)$: quadratic forms', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=7(a^2+3b^2), & x_2&=a^2+20ab-9b^2,\\ x_3&=5a^2+4ab-21b^2,\\ y_1&=(a^2+3b^2), & y_2&=15b^2+16ab-3a^2,\\ y_3&=7a^2+4ab-15b^2, & y_4&=3a^2+20ab-3b^2,\\ y_5&=5a^2-16ab-9b^2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved. Where every term is positive the solution has 3 against 5 terms; elsewhere negative terms move across and give 3 against 5 or 4 against 4 terms, always for $k=1,3,5$.

**Trivial cases.** $b=0$, and among ratios with numerator and denominator up to 40 only $a/b\in\{-5,-3,-3/2,-1,-1/3,0,1,2,3,3/5,9\}$.

**Example.** $(a,b)=(5,1)$: $29^k+31^k+49^k=5^k+7^k+9^k+43^k+45^k$ for $k=1,3,5$.

**Credit.** T. Piezas. A sub-family of Piezas, k = 1, 2, 3, 4, 5 with 6 against 6: quadratic forms obtained by $y_1=-y_5$ and $y_4=-y_6$, that is $(a,b,d)=(-4,1,-2)$ up to a common factor; the reduction was computed in December 2026. The parent''s $(c,e)$ are $(a,-b)$ here. The parent is in the section headed "Piezas".

*Verification. Exact rational evaluation of the identity at 300 random integer points, a comparison with the parent''s terms on the locus at 40 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 80$; 34904 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Piezas $((k=1,3,5),\,2,\,6)$: on the conic with factor 28](/research/family-piezas-k135-six-terms-equal-minus-c-7c/).', '- [T. Piezas, A Collection of Algebraic Identities, 022: Fifth Powers (8, 10, 12 terms) (archived)](https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/022)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-piezas-5-3-5-k135-quadratic';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-3-5-k135-quadratic'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-3-5-k135-quadratic'), ',1,3,5,', 3, 5, '["29", "31", "49"]', '["5", "7", "9", "43", "45"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-3-5-k135-quadratic'), ',1,3,5,', 4, 4, '["5", "45", "63", "91"]', '["13", "31", "71", "89"]', 'Where some written terms are negative, e.g. $(a,b)=(-1,-2)$: $5^k+45^k+63^k+91^k=13^k+31^k+71^k+89^k$ for $k=1,3,5$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-piezas-5-4-5-k135-quadratic', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-5-k135-quadratic'), 'Claude Fable 5.2 (AI)', 'Piezas $((k=1,3,5),\,4,\,5)$: quadratic forms', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=(3a+b)(a+3b), & x_2&=4a(a-2b),\\ x_3&=(5a-3b)(a+b), & x_4&=4b(2a+3b),\\ y_1&=3(a^2+3b^2), & y_2&=4(a^2+3b^2),\\ y_3&=5(a^2+3b^2), & y_4&=(a+5b)(a-3b),\\ y_5&=(a-b)(9b-a)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved. Every non-trivial point gives 4 against 5 terms for $k=1,3,5$ once negative terms move across.

**Trivial cases.** $b=0$, and among ratios with numerator and denominator up to 40 only $a/b\in\{-5,-3,-3/2,-1,-1/3,0,1,2,3,3/5,9\}$.

**Example.** $(a,b)=(5,1)$: $13^k+15^k+32^k+33^k=4^k+5^k+21^k+28^k+35^k$ for $k=1,3,5$.

**Credit.** T. Piezas. A sub-family of Piezas, k = 1, 2, 3, 4, 5 with 6 against 6: quadratic forms obtained by $y_5=0$ and $y_3=-y_6$, that is $b=d=2a$; the reduction was computed in December 2026. The parent''s $(c,e)$ are $(a,b)$ here; the six terms $x_i$ then have the same odd power sums as $3$, $4$ and $5$ times $a^2+3b^2$. The parent is in the section headed "Piezas".

*Verification. Exact rational evaluation of the identity at 300 random integer points, a comparison with the parent''s terms on the locus at 40 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 80$; 34904 parameter points, in exact integer arithmetic.*', '- [T. Piezas, A Collection of Algebraic Identities, 022: Fifth Powers (8, 10, 12 terms) (archived)](https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/022)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-piezas-5-4-5-k135-quadratic';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-5-k135-quadratic'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-5-k135-quadratic'), ',1,3,5,', 4, 5, '["13", "15", "32", "33"]', '["4", "5", "21", "28", "35"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-piezas-5-4-5-k135-from-linear-forms', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-5-k135-from-linear-forms'), 'Claude Fable 5.2 (AI)', 'Piezas $((k=1,3,5),\,4,\,5)$: from the linear forms', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=(a+b)(3b-a), & x_2&=2(a+b)(3b-a),\\ x_3&=a^2-2ab+9b^2, & x_4&=12b^2,\\ y_1&=2(a^2-2ab+3b^2), & y_2&=3(a-b)^2,\\ y_3&=2a(5b-a), & y_4&=2(2b-a)(a+3b),\\ y_5&=3(a+b)(3b-a)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved. Every non-trivial point gives 4 against 5 terms for $k=1,3,5$ once negative terms move across.

**Trivial cases.** $b=0$, and among ratios with numerator and denominator up to 40 only $a/b\in\{-3,-1,0,1,2,3,5\}$.

**Example.** $(a,b)=(1,2)$: $5^k+10^k+11^k+16^k=1^k+6^k+6^k+14^k+15^k$ for $k=1,3,5$.

**Credit.** T. Piezas. A sub-family of Piezas, k = 1, 2, 3, 4, 5 with 6 against 6: linear forms obtained by $y_6=0$ and $x_4=-x_6$, solved as $(a,b,d)=(c^2-5ce,\ c^2-2ce-3e^2,\ -2c^2+4ce)$; the reduction was computed in December 2026. The terms are divided by $c$ and the parent''s $(c,e)$ are $(a,b)$ here. The parent is in the section headed "Piezas".

*Verification. Exact rational evaluation of the identity at 300 random integer points, a comparison with the parent''s terms on the locus at 40 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 80$; 34904 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Piezas $((k=1,2,3,4,5),\,6,\,6)$: linear forms](/research/family-piezas-ideal-k1-5-twelve-linear-forms/), [Tomita $((k=1,2,3,4,5),\,6,\,6)$: symmetric, three-parameter seed](/research/family-tomita-5-6-6-symmetric-three-parameter/).', '- [T. Piezas, A Collection of Algebraic Identities, 022: Fifth Powers (8, 10, 12 terms) (archived)](https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/022)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-piezas-5-4-5-k135-from-linear-forms';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-5-k135-from-linear-forms'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-5-k135-from-linear-forms'), ',1,3,5,', 4, 5, '["5", "10", "11", "16"]', '["1", "6", "6", "14", "15"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-piezas-5-4-6-k135-quadratic', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-6-k135-quadratic'), 'Claude Fable 5.2 (AI)', 'Piezas $((k=1,3,5),\,4,\,6)$: quadratic forms', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=a(c^2+4cd-9d^2)+4bcd, & x_2&=-a(c^2-8cd+3d^2)-b(c-3d)(c+d),\\ x_3&=(3a+b)(c^2+3d^2), & x_4&=3a(c^2+3d^2),\\ y_1&=a(c^2+3d^2), & y_2&=(b-a)(c^2+3d^2),\\ y_3&=a(c^2+8cd+3d^2)-b(c-3d)(c+d), & y_4&=a(3c^2-4cd-3d^2)+b(c+3d)(c-d),\\ y_5&=-a(c^2-4cd-9d^2)-b(c+3d)(c-d), & y_6&=a(3c^2+4cd-3d^2)+4bcd\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=1,3,5\end{gathered}$$

**Parameters.** $a,\ b,\ c,\ d \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved. Where every term is positive the solution has 4 against 6 terms; elsewhere negative terms move across and give 4 against 6, 5 against 5, 4 against 5, 4 against 4 or 3 against 5 terms, always for $k=1,3,5$.

**Trivial cases.** $a=0$, $c=0$, $d=0$, $c=\pm d$ or $c=\pm 3d$.

**Example.** $(a,b,c,d)=(3,5,5,3)$: $6^k+7^k+9^k+14^k=2^k+2^k+3^k+4^k+12^k+13^k$ for $k=1,3,5$.

**Credit.** T. Piezas. A sub-family of Piezas, k = 1, 2, 3, 4, 5 with 6 against 6: quadratic forms obtained by $a=-2b$, which makes $y_4=-y_5$; the reduction was computed in December 2026. The parent''s $(b,d,c,e)$ are $(-a,b,c,d)$ here. The parent is in the section headed "Piezas".

*Verification. Exact rational evaluation of the identity at 300 random integer points, a comparison with the parent''s terms on the locus at 40 random points, and the positive primitive reduction at every point of the grids $|a|,|b|,|c|,|d|\le 7$; 67967 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Tomita $((k=1,2,3,4,5),\,6,\,6)$: symmetric, three-parameter seed](/research/family-tomita-5-6-6-symmetric-three-parameter/), [Piezas $((k=1,2,3,4,5),\,6,\,6)$: linear forms](/research/family-piezas-ideal-k1-5-twelve-linear-forms/), [Piezas $((k=1,2,3,4,5),\,6,\,6)$: quadratic forms](/research/family-piezas-ideal-k1-5-twelve-quadratic-forms/), [Piezas $((k=1,2,3,4,5),\,6,\,6)$: from a k = 2, 4 system](/research/family-piezas-ideal-k1-5-from-k24-five-parameters/).', '- [T. Piezas, A Collection of Algebraic Identities, 022: Fifth Powers (8, 10, 12 terms) (archived)](https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/022)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-piezas-5-4-6-k135-quadratic';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-6-k135-quadratic'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-6-k135-quadratic'), ',1,3,5,', 4, 6, '["6", "7", "9", "14"]', '["2", "2", "3", "4", "12", "13"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-4-6-k135-quadratic'), ',1,3,5,', 5, 5, '["3", "3", "7", "9", "12"]', '["4", "4", "4", "11", "11"]', 'Where some written terms are negative, e.g. $(a,b,c,d)=(-4,3,-4,2)$: $3^k+3^k+7^k+9^k+12^k=4^k+4^k+4^k+11^k+11^k$ for $k=1,3,5$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-couto-tomita-3-3-5-k13-line', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-3-5-k13-line'), 'Claude Fable 5.2 (AI)', 'Couto and Tomita $((k=1,3),\,3,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=5a+4b, & x_2&=3a+4b,\\ x_3&=4a+5b,\\ y_1&=5a+6b, & y_2&=b,\\ y_3&=3a+2b, & y_4&=4a+3b,\\ y_5&=b\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,3\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved, so negative terms move across. In the grid $|a|,|b|\le 80$, 5339 distinct solutions have 3 against 5 terms for $k=1,3$, and other sign patterns give 391 with 4 against 4 terms for $k=1,2,3$, 161 with 4 against 4 terms for $k=1,3$.

**Trivial cases.** In the grid $|a|,|b|\le 80$, 321 of 25921 points give no solution, because terms vanish or the two sides cancel.

**Example.** $(a,b)=(0,-1)$: $4^k+4^k+5^k=1^k+1^k+2^k+3^k+6^k$ for $k=1,3$.

**Credit.** Oliver Couto and Seiji Tomita, 2022. A sub-family of Couto and Tomita, k = 1, 3 with 6 against 6: on a quadric obtained by the line $(a,b,c,d,e,f-g)=(5,\ 1+t,\ 3+t,\ 0,\ 3,\ t-1)$; the reduction was computed in December 2026. Here $t=a/b$ and the terms are multiplied by $b$. Up to a common factor, the terms are the parent''s $y_1, y_4, y_6$ against $x_1, x_3, x_4, x_6, -y_3$ on the locus (a minus sign marks a term moved across); the parent''s other terms vanish or cancel in pairs there.

*Verification. Exact rational evaluation of the identity at 300 random rational points, a comparison with the parent''s terms on the locus at 60 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 10, 20, 40, 80$; 34964 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Couto and Tomita $((k=1,3),\,6,\,6)$: on a quadric](/research/family-couto-tomita-3-6-6-k13-quadric/), [Rizzo $((k=1,3),\,4,\,4)$](/research/family-rizzo-k13-four-four/), [Rizzo $((k=1,2,3),\,4,\,4)$](/research/family-rizzo-k123-four-four/).', '- [O. Couto and S. Tomita, Parametric Solution to six n degree powers for degree two, three, four, five, six, seven, eight, and nine, arXiv:2201.08847 [math.GM], 22 January 2022, 20 pages](https://arxiv.org/abs/2201.08847)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-couto-tomita-3-3-5-k13-line';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-3-5-k13-line'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-3-5-k13-line'), ',1,3,', 3, 5, '["4", "4", "5"]', '["1", "1", "2", "3", "6"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-3-5-k13-line'), ',1,2,3,', 4, 4, '["1", "6", "6", "11"]', '["2", "3", "9", "10"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-5,6)$: $1^k+6^k+6^k+11^k=2^k+3^k+9^k+10^k$ for $k=1,2,3$.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-3-5-k13-line'), ',1,3,', 4, 4, '["1", "5", "19", "22"]', '["2", "10", "10", "25"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-7,10)$: $1^k+5^k+19^k+22^k=2^k+10^k+10^k+25^k$ for $k=1,3$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-couto-tomita-3-4-6-k13-line', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-4-6-k13-line'), 'Claude Fable 5.2 (AI)', 'Couto and Tomita $((k=1,3),\,4,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=5b, & x_2&=a+5b,\\ x_3&=a+11b, & x_4&=a+11b,\\ y_1&=3b, & y_2&=a+7b,\\ y_3&=a+7b, & y_4&=b,\\ y_5&=a+13b, & y_6&=b\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=1,3\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved, so negative terms move across. In the grid $|a|,|b|\le 80$, 7469 distinct solutions have 4 against 6 terms for $k=1,3$, and other sign patterns give 111 with 3 against 7 terms for $k=1,3$, 62 with 5 against 5 terms for $k=1,3$.

**Trivial cases.** In the grid $|a|,|b|\le 80$, 197 of 25921 points give no solution, because terms vanish or the two sides cancel.

**Example.** $(a,b)=(-3,1)$: $2^k+5^k+8^k+8^k=1^k+1^k+3^k+4^k+4^k+10^k$ for $k=1,3$.

**Credit.** Oliver Couto and Seiji Tomita, 2022. A sub-family of Couto and Tomita, k = 1, 3 with 6 against 6: on a quadric obtained by the line $(a,b,c,d,e,f-g)=(4,\ 1,\ 6+t,\ 8+t,\ 0,\ -2)$; the reduction was computed in December 2026. Here $t=a/b$ and the terms are multiplied by $b$. Up to a common factor, the terms are the parent''s $x_1, x_2, x_5, x_6$ against $y_1, y_2, y_3, y_4, y_6, -x_4$ on the locus (a minus sign marks a term moved across); the parent''s other terms vanish or cancel in pairs there.

*Verification. Exact rational evaluation of the identity at 300 random rational points, a comparison with the parent''s terms on the locus at 60 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 10, 20, 40, 80$; 34964 parameter points, in exact integer arithmetic.*', '- [O. Couto and S. Tomita, Parametric Solution to six n degree powers for degree two, three, four, five, six, seven, eight, and nine, arXiv:2201.08847 [math.GM], 22 January 2022, 20 pages](https://arxiv.org/abs/2201.08847)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-couto-tomita-3-4-6-k13-line';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-4-6-k13-line'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-4-6-k13-line'), ',1,3,', 4, 6, '["2", "5", "8", "8"]', '["1", "1", "3", "4", "4", "10"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-4-6-k13-line'), ',1,3,', 3, 7, '["5", "5", "5"]', '["1", "1", "1", "1", "1", "3", "7"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-6,1)$: $5^k+5^k+5^k=1^k+1^k+1^k+1^k+1^k+3^k+7^k$ for $k=1,3$.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-4-6-k13-line'), ',1,3,', 5, 5, '["1", "1", "3", "4", "4"]', '["2", "2", "2", "2", "5"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-9,1)$: $1^k+1^k+3^k+4^k+4^k=2^k+2^k+2^k+2^k+5^k$ for $k=1,3$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-piezas-5-5-5-k1235-linear-forms-sub', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-5-k1235-linear-forms-sub'), 'Claude Fable 5.2 (AI)', 'Piezas $((k=1,2,3,5),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=4a^2+7ba+16b^2, & x_2&=-(4a^2-5ba-8b^2),\\ x_3&=8a^2+5ba+14b^2, & x_4&=-(8a^2+5ba-4b^2),\\ x_5&=-(4a^2-11ba-2b^2),\\ y_1&=-(4a^2-17ba-14b^2), & y_2&=-(4a^2+13ba-8b^2),\\ y_3&=-(8a^2-ba-16b^2), & y_4&=4a^2+19ba+4b^2,\\ y_5&=8a^2-ba+2b^2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,2,3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** The identity mixes odd and even powers; the even powers survive only where the signs of the written terms allow it, and negative terms move across with $k=1,3,5$ kept. In the grid $|a|,|b|\le 80$, 1066 distinct solutions have 5 against 5 terms for $k=1,2,3,5$, and other sign patterns give 4136 with 5 against 5 terms for $k=1,3,5$, 1545 with 4 against 6 terms for $k=1,3,5$.

**Trivial cases.** In the grid $|a|,|b|\le 80$, 873 of 25921 points give no solution, because terms vanish or the two sides cancel.

**Example.** $(a,b)=(-2,-5)$: $1^k+8^k+13^k+24^k+27^k=3^k+4^k+17^k+21^k+28^k$ for $k=1,2,3,5$.

**Credit.** T. Piezas. A sub-family of Piezas, k = 1, 2, 3, 4, 5 with 6 against 6: linear forms obtained by $x_3=-x_5$ together with $2b(d-a)=d(a+2d)$; the reduction was computed in December 2026. The parent''s $(a,b,c,d,e)$ are $(2a(b-a),\ b(a+2b),\ 6a(b-a),\ 2b(b-a),\ -2a(a+2b))$, and the terms are divided by $2a(b-a)$. Up to a common factor, the terms are the parent''s $x_2, x_4, x_6, -y_3, -y_6$ against $y_1, y_2, y_4, y_5, -x_1$ on the locus (a minus sign marks a term moved across); the parent''s other terms vanish or cancel in pairs there.

*Verification. Exact rational evaluation of the identity at 300 random rational points, a comparison with the parent''s terms on the locus at 60 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 10, 20, 40, 80$; 34964 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Piezas $((k=1,2,3,4,5),\,6,\,6)$: linear forms](/research/family-piezas-ideal-k1-5-twelve-linear-forms/), [Tomita $((k=1,2,3,4,5),\,6,\,6)$: symmetric, three-parameter seed](/research/family-tomita-5-6-6-symmetric-three-parameter/), [Piezas $((k=1,2,3,4,5),\,6,\,6)$: quadratic forms](/research/family-piezas-ideal-k1-5-twelve-quadratic-forms/), [Piezas $((k=1,2,3,4,5),\,6,\,6)$: from a k = 2, 4 system](/research/family-piezas-ideal-k1-5-from-k24-five-parameters/).', '- [T. Piezas, A Collection of Algebraic Identities, 022: Fifth Powers (8, 10, 12 terms) (archived)](https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/022)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-piezas-5-5-5-k1235-linear-forms-sub';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-5-k1235-linear-forms-sub'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-5-k1235-linear-forms-sub'), ',1,2,3,5,', 5, 5, '["1", "8", "13", "24", "27"]', '["3", "4", "17", "21", "28"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-5-k1235-linear-forms-sub'), ',1,3,5,', 5, 5, '["6", "16", "19", "26", "29"]', '["8", "12", "21", "27", "28"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-8,1)$: $6^k+16^k+19^k+26^k+29^k=8^k+12^k+21^k+27^k+28^k$ for $k=1,3,5$.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-5-k1235-linear-forms-sub'), ',1,3,5,', 4, 6, '["6", "6", "6", "9"]', '["1", "1", "2", "7", "8", "8"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-4,-1)$: $6^k+6^k+6^k+9^k=1^k+1^k+2^k+7^k+8^k+8^k$ for $k=1,3,5$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-choudhry-5-5-5-k135-reciprocals-sub', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-choudhry-5-5-5-k135-reciprocals-sub'), 'Claude Fable 5.2 (AI)', 'Choudhry $((k=1,3,5),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=b(a+2b), & x_2&=(a+b)(2a+b),\\ x_3&=-b(a-b), & x_4&=a(2a+b),\\ x_5&=(a+b)(a+2b),\\ y_1&=a^2+ba+b^2, & y_2&=2(a^2+ba+b^2),\\ y_3&=2(a^2+ba+b^2), & y_4&=a^2+ba+b^2,\\ y_5&=-a(a-b)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved, so negative terms move across. In the grid $|a|,|b|\le 80$, 1469 distinct solutions have 5 against 5 terms for $k=1,3,5$.

**Trivial cases.** In the grid $|a|,|b|\le 80$, 801 of 25921 points give no solution, because terms vanish or the two sides cancel.

**Example.** $(a,b)=(-2,-1)$: $1^k+7^k+7^k+14^k+14^k=2^k+4^k+10^k+12^k+15^k$ for $k=1,3,5$.

**Credit.** Ajai Choudhry, 2011. A sub-family of Choudhry, k = 1, 2, 3, 4, 5 with 6 against 6: with equal sums of reciprocals obtained by $d=-2c$, which makes $y_3=y_5=0$; the reduction was computed in December 2026. The parent''s $(a,b,c,d)$ are $(a,b,1,-2)$, and the terms are divided by $3$. The same terms arise from Piezas''s family with two square conditions on $b=0$, $(a,c,d,e)=(t^2+t+1,\ t^2-1,\ 2t+1,\ t^3(t+2)^3)$ with $t=a/b$. The locus $a=b$ of the parent gives the same terms with the two sides exchanged. Up to a common factor, the terms are the parent''s $x_2, x_3, x_4, x_5, x_6$ against $y_1, y_2, y_4, y_6, -x_1$ on the locus (a minus sign marks a term moved across); the parent''s other terms vanish or cancel in pairs there.

*Verification. Exact rational evaluation of the identity at 300 random rational points, a comparison with the parent''s terms on the locus at 60 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 10, 20, 40, 80$; 34964 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Choudhry $((k=1,2,3,4,5),\,6,\,6)$: with equal sums of reciprocals](/research/family-choudhry-k12345-6-6-reciprocals/).', '- [S. Chen, A survey of the Prouhet-Tarry-Escott problem and its generalizations, arXiv:2506.11429 (2025), 368 pp.](https://arxiv.org/abs/2506.11429)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-choudhry-5-5-5-k135-reciprocals-sub';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-choudhry-5-5-5-k135-reciprocals-sub'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-choudhry-5-5-5-k135-reciprocals-sub'), ',1,3,5,', 5, 5, '["1", "7", "7", "14", "14"]', '["2", "4", "10", "12", "15"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-couto-tomita-3-5-6-k123-line', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-5-6-k123-line'), 'Claude Fable 5.2 (AI)', 'Couto and Tomita $((k=1,2,3),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=-(a-8b)(a-4b), & x_2&=4b(a-4b),\\ x_3&=4b(a-4b), & x_4&=-(a^2-10ba+20b^2),\\ x_5&=4b(a-3b),\\ y_1&=2b(a-4b), & y_2&=-(a-6b)(a-4b),\\ y_3&=6b(a-4b), & y_4&=2b(a-4b),\\ y_5&=-(a^2-12ba+28b^2), & y_6&=2b(a-2b)\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** The identity mixes odd and even powers; the even powers survive only where the signs of the written terms allow it, and negative terms move across with $k=1,3$ kept. In the grid $|a|,|b|\le 80$, 6880 distinct solutions have 5 against 6 terms for $k=1,2,3$, and other sign patterns give 604 with 5 against 6 terms for $k=1,3$, 43 with 4 against 7 terms for $k=1,3$.

**Trivial cases.** In the grid $|a|,|b|\le 80$, 307 of 25921 points give no solution, because terms vanish or the two sides cancel.

**Example.** $(a,b)=(0,-1)$: $3^k+4^k+4^k+5^k+8^k=1^k+2^k+2^k+6^k+6^k+7^k$ for $k=1,2,3$.

**Credit.** Oliver Couto and Seiji Tomita, 2022. A sub-family of Couto and Tomita, k = 1, 3 with 6 against 6: on a quadric obtained by the line $(a,b,c,d,e,f-g)=(1,\ 1,\ 7-t,\ 5,\ 3,\ 4-t)$; the reduction was computed in December 2026. Here $t=a/b$ and the terms are multiplied by $b(a-4b)$. Up to a common factor, the terms are the parent''s $y_2, y_3, y_4, y_5, y_6$ against $x_1, x_2, x_3, x_4, x_5, x_6$ on the locus (a minus sign marks a term moved across); the parent''s other terms vanish or cancel in pairs there.

*Verification. Exact rational evaluation of the identity at 300 random rational points, a comparison with the parent''s terms on the locus at 60 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 10, 20, 40, 80$; 34964 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Couto and Tomita $((k=1,3),\,6,\,6)$: on a quadric](/research/family-couto-tomita-3-6-6-k13-quadric/).', '- [O. Couto and S. Tomita, Parametric Solution to six n degree powers for degree two, three, four, five, six, seven, eight, and nine, arXiv:2201.08847 [math.GM], 22 January 2022, 20 pages](https://arxiv.org/abs/2201.08847)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-couto-tomita-3-5-6-k123-line';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-5-6-k123-line'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-5-6-k123-line'), ',1,2,3,', 5, 6, '["3", "4", "4", "5", "8"]', '["1", "2", "2", "6", "6", "7"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-5-6-k123-line'), ',1,3,', 5, 6, '["2", "6", "6", "6", "7"]', '["3", "3", "3", "4", "5", "9"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-10,-3)$: $2^k+6^k+6^k+6^k+7^k=3^k+3^k+3^k+4^k+5^k+9^k$ for $k=1,3$.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-3-5-6-k123-line'), ',1,3,', 4, 7, '["28", "42", "42", "51"]', '["2", "7", "19", "21", "21", "30", "63"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-22,-7)$: $28^k+42^k+42^k+51^k=2^k+7^k+19^k+21^k+21^k+30^k+63^k$ for $k=1,3$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-wroblewski-piezas-5-5-6-k135', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-wroblewski-piezas-5-5-6-k135'), 'Claude Fable 5.2 (AI)', 'Wroblewski and Piezas $((k=1,3,5),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=7(a+b), & x_2&=5(3b-a),\\ x_3&=6(a+3b), & x_4&=22b,\\ x_5&=4(b-a),\\ y_1&=2(a+11b), & y_2&=2(3a+2b),\\ y_3&=2(9b-2a), & y_4&=7a+15b,\\ y_5&=7b-5a, & y_6&=-2a\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved, so negative terms move across. In the grid $|a|,|b|\le 80$, 5868 distinct solutions have 5 against 6 terms for $k=1,3,5$, and other sign patterns give 1965 with 5 against 6 terms for $k=1,2,3,4,5$.

**Trivial cases.** In the grid $|a|,|b|\le 80$, 759 of 25921 points give no solution, because terms vanish or the two sides cancel.

**Example.** $(a,b)=(-5,1)$: $10^k+11^k+12^k+13^k+20^k=5^k+6^k+6^k+14^k+16^k+19^k$ for $k=1,3,5$.

**Credit.** J. Wroblewski, T. Piezas, 2010. A sub-family of Wroblewski and Piezas, k = 1, 2, 3, 4, 5 with 8 against 8 obtained by $d=-3e$, which makes $x_1=y_8$ and $x_4=y_5$, and $y_4=0$; the reduction was computed in December 2026. The parent''s $(a,b,c,d,e)$ are $(-(a+11b),\ a,\ b,\ -3,\ 1)$, up to the common factor $e$ of all terms. Up to a common factor, the terms are the parent''s $-x_2, -x_3, -x_5, -x_7, -x_8$ against $-y_1, -y_2, -y_3, -y_6, -y_7, x_6$ on the locus (a minus sign marks a term moved across); the parent''s other terms vanish or cancel in pairs there.

*Verification. Exact rational evaluation of the identity at 300 random rational points, a comparison with the parent''s terms on the locus at 60 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 10, 20, 40, 80$; 34964 parameter points, in exact integer arithmetic.*', '- [T. Piezas, A Collection of Algebraic Identities, 029: Ninth Powers (archived)](https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/029)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-wroblewski-piezas-5-5-6-k135';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-wroblewski-piezas-5-5-6-k135'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-wroblewski-piezas-5-5-6-k135'), ',1,3,5,', 5, 6, '["10", "11", "12", "13", "20"]', '["5", "6", "6", "14", "16", "19"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-wroblewski-piezas-5-5-6-k135'), ',1,2,3,4,5,', 5, 6, '["8", "9", "25", "26", "34"]', '["1", "4", "14", "20", "30", "33"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-1,-3)$: $8^k+9^k+25^k+26^k+34^k=1^k+4^k+14^k+20^k+30^k+33^k$ for $k=1,2,3,4,5$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-piezas-5-5-6-k12345-from-k24-sub', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-6-k12345-from-k24-sub'), 'Claude Fable 5.2 (AI)', 'Piezas $((k=1,2,3,4,5),\,5,\,6)$: from a k = 2, 4 system', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=2((c-d)a+(c+3d)b), & x_2&=2(ca+3db),\\ x_3&=-2(da-cb), & x_4&=(c+d)a+(-c+3d)b,\\ x_5&=(c-3d)a+(3c+3d)b,\\ y_1&=-2d(a-3b), & y_2&=2c(a+b),\\ y_3&=2(c-d)a, & y_4&=2(c+3d)b,\\ y_5&=(c-3d)(a-b), & y_6&=(c+d)(a+3b)\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,2,3,4,5\end{gathered}$$

**Parameters.** $a,\ b,\ c,\ d \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** The identity mixes odd and even powers; the even powers survive only where the signs of the written terms allow it, and negative terms move across with $k=1,3,5$ kept. In the grid $|a|,|b|,|c|,|d|\le 7$, 211 distinct solutions have 5 against 6 terms for $k=1,2,3,4,5$, and other sign patterns give 867 with 5 against 6 terms for $k=1,3,5$, 7 with 5 against 6 terms for $k=1,2,3,5$.

**Trivial cases.** In the grid $|a|,|b|,|c|,|d|\le 7$, 25249 of 50625 points give no solution, because terms vanish or the two sides cancel.

**Example.** $(a,b,c,d)=(-2,1,-1,3)$: $3^k+5^k+11^k+13^k+16^k=1^k+1^k+8^k+8^k+15^k+15^k$ for $k=1,2,3,4,5$.

**Credit.** T. Piezas, 2009. A sub-family of Piezas, k = 1, 2, 3, 4, 5 with 6 against 6: from a k = 2, 4 system obtained by $x_1=0$, that is $a=-(b+c)d-(3c-b)e$; the reduction was computed in December 2026. The parent''s $(a,b,c,d,e)$ are $(-(a+b)c-(3b-a)d,\ a,\ b,\ c,\ d)$. Up to a common factor, the terms are the parent''s $-x_2, -x_3, -x_4, -x_5, -x_6$ against $-y_1, -y_2, -y_3, -y_4, -y_5, -y_6$ on the locus (a minus sign marks a term moved across); the parent''s other terms vanish or cancel in pairs there.

*Verification. Exact rational evaluation of the identity at 300 random rational points, a comparison with the parent''s terms on the locus at 60 random points, and the positive primitive reduction at every point of the grids $|a|,|b|,|c|,|d|\le 3, 5, 7$; 68027 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Piezas $((k=1,2,3,4,5),\,4,\,6)$: two square conditions](/research/family-piezas-ideal-k1-5-two-zero-terms/), [Piezas $((k=1,2,3,4,5),\,4,\,6)$: on the conic with factor 1](/research/family-piezas-ideal-k1-5-conic-x2-xy-y2/), [Piezas $((k=1,2,3,4,5),\,6,\,6)$: linear forms](/research/family-piezas-ideal-k1-5-twelve-linear-forms/), [Piezas $((k=1,2,3,4,5),\,6,\,6)$: quadratic forms](/research/family-piezas-ideal-k1-5-twelve-quadratic-forms/), [Piezas $((k=1,2,3,4,5),\,6,\,6)$: from a k = 2, 4 system](/research/family-piezas-ideal-k1-5-from-k24-five-parameters/), [Tomita $((k=1,2,3,4,5),\,6,\,6)$: symmetric, three-parameter seed](/research/family-tomita-5-6-6-symmetric-three-parameter/).', '- [T. Piezas, A Collection of Algebraic Identities, 001c: Assorted Identities, Part 3 (Equal Sums of Like Powers) (archived)](https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/001c)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-piezas-5-5-6-k12345-from-k24-sub';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-6-k12345-from-k24-sub'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-6-k12345-from-k24-sub'), ',1,2,3,4,5,', 5, 6, '["3", "5", "11", "13", "16"]', '["1", "1", "8", "8", "15", "15"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-6-k12345-from-k24-sub'), ',1,3,5,', 5, 6, '["4", "4", "6", "8", "11"]', '["2", "3", "3", "5", "10", "10"]', 'Where the signs of the terms differ, e.g. $(a,b,c,d)=(-2,1,-2,-1)$: $4^k+4^k+6^k+8^k+11^k=2^k+3^k+3^k+5^k+10^k+10^k$ for $k=1,3,5$.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-5-5-6-k12345-from-k24-sub'), ',1,2,3,5,', 5, 6, '["5", "5", "7", "15", "16"]', '["1", "3", "4", "11", "12", "17"]', 'Where the signs of the terms differ, e.g. $(a,b,c,d)=(-1,-3,-1,2)$: $5^k+5^k+7^k+15^k+16^k=1^k+3^k+4^k+11^k+12^k+17^k$ for $k=1,2,3,5$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-couto-tomita-5-6-6-k135-line', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-5-6-6-k135-line'), 'Claude Fable 5.2 (AI)', 'Couto and Tomita $((k=1,3,5),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=9a+b, & x_2&=5a-b,\\ x_3&=a+b, & x_4&=6a-b,\\ x_5&=10a+b, & x_6&=11a-b,\\ y_1&=9a-b, & y_2&=5a+b,\\ y_3&=a-b, & y_4&=6a+b,\\ y_5&=10a-b, & y_6&=11a+b\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved, so negative terms move across. In the grid $|a|,|b|\le 80$, 2047 distinct solutions have 6 against 6 terms for $k=1,3,5$, and other sign patterns give 1693 with 5 against 7 terms for $k=1,3,5$, 176 with 6 against 6 terms for $k=1,2,3,4,5$.

**Trivial cases.** In the grid $|a|,|b|\le 80$, 321 of 25921 points give no solution, because terms vanish or the two sides cancel.

**Example.** $(a,b)=(-3,-1)$: $2^k+16^k+19^k+26^k+29^k+34^k=4^k+14^k+17^k+28^k+31^k+32^k$ for $k=1,3,5$.

**Credit.** Oliver Couto and Seiji Tomita, 2022. A sub-family of Couto and Tomita, k = 1, 3 with 6 against 6: on a quadric obtained by $(a,c,d,e,f,g)=(9,5,1,6,10,11)$ with $b$ free; the reduction was computed in December 2026. Here the parent''s $b$ is $a/b$ and the terms are multiplied by $b$. Up to a common factor, the terms are the parent''s $x_1, x_2, x_3, x_4, x_5, x_6$ against $y_1, y_2, y_3, y_4, y_5, y_6$ on the locus (a minus sign marks a term moved across); the parent''s other terms vanish or cancel in pairs there.

*Verification. Exact rational evaluation of the identity at 300 random rational points, a comparison with the parent''s terms on the locus at 60 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 10, 20, 40, 80$; 34964 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Tomita $((k=1,2,3,4,5),\,6,\,6)$: symmetric, three-parameter seed](/research/family-tomita-5-6-6-symmetric-three-parameter/).', '- [O. Couto and S. Tomita, Parametric Solution to six n degree powers for degree two, three, four, five, six, seven, eight, and nine, arXiv:2201.08847 [math.GM], 22 January 2022, 20 pages](https://arxiv.org/abs/2201.08847)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-couto-tomita-5-6-6-k135-line';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-5-6-6-k135-line'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-5-6-6-k135-line'), ',1,3,5,', 6, 6, '["2", "16", "19", "26", "29", "34"]', '["4", "14", "17", "28", "31", "32"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-5-6-6-k135-line'), ',1,3,5,', 5, 7, '["7", "7", "8", "8", "13"]', '["1", "3", "3", "4", "9", "11", "12"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-1,-2)$: $7^k+7^k+8^k+8^k+13^k=1^k+3^k+3^k+4^k+9^k+11^k+12^k$ for $k=1,3,5$.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-couto-tomita-5-6-6-k135-line'), ',1,2,3,4,5,', 6, 6, '["1", "6", "7", "17", "18", "23"]', '["2", "3", "11", "13", "21", "22"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-1,-12)$: $1^k+6^k+7^k+17^k+18^k+23^k=2^k+3^k+11^k+13^k+21^k+22^k$ for $k=1,2,3,4,5$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-wroblewski-piezas-5-6-7-k135', 'note', 'published', '2026-12-24 15:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-wroblewski-piezas-5-6-7-k135'), 'Claude Fable 5.2 (AI)', 'Wroblewski and Piezas $((k=1,3,5),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=5a^2-22ab-22b^2, & x_2&=3a^2-30ab-2b^2,\\ x_3&=2(a-4b)(3a-b), & x_4&=2(2a^2-13ab-6b^2),\\ x_5&=4b(3b-2a), & x_6&=a^2+6ab+22b^2,\\ y_1&=2(a-5b)(3a+2b), & y_2&=2(2b-a)(2b+a),\\ y_3&=2a(2a-17b), & y_4&=5(a^2-4ab+2b^2),\\ y_5&=a^2-6ab-2b^2, & y_6&=3a^2-20ab-10b^2,\\ y_7&=2(a^2+10b^2)\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only odd powers are involved, so negative terms move across. In the grid $|a|,|b|\le 80$, 6484 distinct solutions have 6 against 7 terms for $k=1,3,5$, and other sign patterns give 348 with 5 against 8 terms for $k=1,3,5$, 236 with 6 against 7 terms for $k=1,2,3,5$.

**Trivial cases.** In the grid $|a|,|b|\le 80$, 433 of 25921 points give no solution, because terms vanish or the two sides cancel.

**Example.** $(a,b)=(-1,4)$: $12^k+18^k+20^k+35^k+37^k+46^k=1^k+11^k+13^k+30^k+32^k+34^k+47^k$ for $k=1,3,5$.

**Credit.** J. Wroblewski, T. Piezas, 2010. A sub-family of Wroblewski and Piezas, k = 1, 2, 3, 4, 5 with 8 against 8 obtained by $x_5=0$ and $x_1=-x_3$; the reduction was computed in December 2026. The parent''s $(a,b,c,d,e)$ are $(2a^2-13ab-6b^2,\ a+2b,\ 5b-a,\ a,\ b)$. Up to a common factor, the terms are the parent''s $x_2, x_4, x_6, x_8, -y_1, -y_8$ against $y_2, y_3, y_4, y_5, y_6, y_7, -x_7$ on the locus (a minus sign marks a term moved across); the parent''s other terms vanish or cancel in pairs there.

*Verification. Exact rational evaluation of the identity at 300 random rational points, a comparison with the parent''s terms on the locus at 60 random points, and the positive primitive reduction at every point of the grids $|a|,|b|\le 10, 20, 40, 80$; 34964 parameter points, in exact integer arithmetic.*', '- [T. Piezas, A Collection of Algebraic Identities, 029: Ninth Powers (archived)](https://web.archive.org/web/2023/https://sites.google.com/site/tpiezas/029)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-wroblewski-piezas-5-6-7-k135';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-wroblewski-piezas-5-6-7-k135'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-wroblewski-piezas-5-6-7-k135'), ',1,3,5,', 6, 7, '["12", "18", "20", "35", "37", "46"]', '["1", "11", "13", "30", "32", "34", "47"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-wroblewski-piezas-5-6-7-k135'), ',1,3,5,', 5, 8, '["64", "91", "96", "129", "174"]', '["1", "19", "30", "34", "45", "110", "155", "160"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-5,6)$: $64^k+91^k+96^k+129^k+174^k=1^k+19^k+30^k+34^k+45^k+110^k+155^k+160^k$ for $k=1,3,5$.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-wroblewski-piezas-5-6-7-k135'), ',1,2,3,5,', 6, 7, '["27", "75", "96", "132", "156", "181"]', '["1", "26", "70", "106", "127", "155", "182"]', 'Where the signs of the terms differ, e.g. $(a,b)=(-1,3)$: $27^k+75^k+96^k+132^k+156^k+181^k=1^k+26^k+70^k+106^k+127^k+155^k+182^k$ for $k=1,2,3,5$.');
