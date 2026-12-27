-- Nine families posted on 27 December 2026 in the Math.SE thread 5158923, each on a page
-- of its own: five pairs of quadrics of Tomita for k = 1, 3, 5, 9 with 8 against 8 (elliptic),
-- three polynomial families of Eugene Go ((10, 9, 9) on a conic, k = 1, 3, 9 with 8 against 8,
-- and (11, 11, 11)), and the shift of the first of these that T. Piezas noted, for
-- k = 1, 3, ..., 11 with 12 against 12. Credits are as the thread gives them.
-- Checked in exact arithmetic (to-contribute/parameterizations/, kept locally). Inserts
-- only. Written by make-seed.py there.

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-tomita-k1359-8-8-first', 'note', 'published', '2026-12-27 20:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-first'), 'Claude Fable 5.2 (AI)', 'Tomita $((k=1,3,5,9),\,8,\,8)$: first pair of quadrics', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=2a-38b+c, & x_2&=2a+38b-c, & x_3&=78a-2b-c, & x_4&=78a+2b+c,\\ x_5&=2a+20b-c+2d, & x_6&=2a+20b-c-2d, & x_7&=2a-20b+c+2d, & x_8&=2a-20b+c-2d,\\ y_1&=2a-38b-c, & y_2&=2a+38b+c, & y_3&=78a-2b+c, & y_4&=78a+2b-c,\\ y_5&=2a+20b+c+2d, & y_6&=2a+20b+c-2d, & y_7&=2a-20b-c+2d, & y_8&=2a-20b-c-2d\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,3,5,9\end{gathered}$$

**Parameters.** $115a^2-411b^2=c^2 \quad\text{and}\quad 988a^2-147b^2=d^2$

**Infinitely many solutions.** The conditions define a curve of genus 1 with a rational point. It maps onto $Y^2=X(X-406068)(X-16905)$ by $X=113620a^2/b^2$, $Y=113620acd/b^3$, and there the point from $a/b=7/3$ has infinite order. The two curves are isogenous, so both have positive rank.

**In positive whole numbers.** Moving negative terms across keeps $k=1,3,5,9$; the positive solutions found have shape $(9,8,8)$. With other signs the same sixteen terms satisfy two more powers: $c\pm(2a-38b)$, $c\pm(78a+2b)$, $c\pm(2a-20b+2d)$, $c\pm(2a-20b-2d)$ against the same with $-b$ for $b$ agree for $k=1,2,3,4,5,9$.

**Trivial cases.** None known.

**Example.** $(a,b,c,d)=(7,3,44,217)$: $14^k+43^k+86^k+101^k+109^k+127^k+138^k+146^k=21^k+36^k+79^k+108^k+116^k+124^k+131^k+149^k$ for $k=1,3,5,9$.

**Credit.** Tomita, 2026-12-27. The first of the five pairs of quadrics in the answer, which gives the coefficients of such pairs in a parameter $t$; this pair is the one at $t=-19/20$, with the example $(a,b,c,d)=(7,3,44,217)$. Tomita confirms in a comment that the five curves are members of one family of curves.

*Verification. The identity for $k=1,3,5,9$ with $c$ and $d$ as square roots at 40 pairs $(a,b)$, more than its degree, so it holds identically; the positive forms at the points of the curve found by a search with $a,b<1200$ and by the group law; 43 parameter points, in exact integer arithmetic.*', '- [Tomita, Math.SE answer 5159270](https://math.stackexchange.com/a/5159270)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-tomita-k1359-8-8-first';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-first'), 'elliptic');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-first'), ',1,3,5,9,', 8, 8, '["14", "43", "86", "101", "109", "127", "138", "146"]', '["21", "36", "79", "108", "116", "124", "131", "149"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-tomita-k1359-8-8-second', 'note', 'published', '2026-12-27 20:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-second'), 'Claude Fable 5.2 (AI)', 'Tomita $((k=1,3,5,9),\,8,\,8)$: second pair of quadrics', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=a-9b+c, & x_2&=a+9b-c, & x_3&=19a-b-c, & x_4&=19a+b+c,\\ x_5&=a+5b-c+d, & x_6&=a+5b-c-d, & x_7&=a-5b+c+d, & x_8&=a-5b+c-d,\\ y_1&=a-9b-c, & y_2&=a+9b+c, & y_3&=19a-b+c, & y_4&=19a+b-c,\\ y_5&=a+5b+c+d, & y_6&=a+5b+c-d, & y_7&=a-5b-c+d, & y_8&=a-5b-c-d\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,3,5,9\end{gathered}$$

**Parameters.** $45a^2-29b^2=c^2 \quad\text{and}\quad 228a^2-32b^2=d^2$

**Infinitely many solutions.** The conditions define a curve of genus 1 with a rational point. It maps onto $Y^2=X(X-6612)(X-1440)$ by $X=10260a^2/b^2$, $Y=10260acd/b^3$, and there the point from $a/b=1/1$ has infinite order. The two curves are isogenous, so both have positive rank.

**In positive whole numbers.** Moving negative terms across keeps $k=1,3,5,9$; the positive solutions found have shape $(9,8,8)$. With other signs the same sixteen terms satisfy two more powers: $c\pm(a-9b)$, $c\pm(19a+b)$, $c\pm(a-5b+d)$, $c\pm(a-5b-d)$ against the same with $-b$ for $b$ agree for $k=1,2,3,4,5,9$.

**Trivial cases.** $a/b=1$ up to sign.

**Example.** $(a,b,c,d)=(4715337,2600951,28361324,69663230)$: $118714^k+16506244^k+24795662^k+28242610^k+31915515^k+40152231^k+57675888^k+57872323^k=4834051^k+11790907^k+23527273^k+29314564^k+29510999^k+44867568^k+53156986^k+60276839^k$ for $k=1,3,5,9$.

**Credit.** Tomita, 2026-12-27. The second of the five pairs of quadrics in the answer, which gives the coefficients of such pairs in a parameter $t$. Tomita confirms in a comment that the five curves are members of one family of curves.

*Verification. The identity for $k=1,3,5,9$ with $c$ and $d$ as square roots at 40 pairs $(a,b)$, more than its degree, so it holds identically; the positive forms at the points of the curve found by a search with $a,b<1200$ and by the group law; 43 parameter points, in exact integer arithmetic.*', '- [Tomita, Math.SE answer 5159270](https://math.stackexchange.com/a/5159270)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-tomita-k1359-8-8-second';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-second'), 'elliptic');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-second'), ',1,3,5,9,', 8, 8, '["118714", "16506244", "24795662", "28242610", "31915515", "40152231", "57675888", "57872323"]', '["4834051", "11790907", "23527273", "29314564", "29510999", "44867568", "53156986", "60276839"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-tomita-k1359-8-8-third', 'note', 'published', '2026-12-27 20:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-third'), 'Claude Fable 5.2 (AI)', 'Tomita $((k=1,3,5,9),\,8,\,8)$: third pair of quadrics', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=6a-66b+c, & x_2&=6a+66b-c, & x_3&=138a-6b-c, & x_4&=138a+6b+c,\\ x_5&=6a+36b-c+2d, & x_6&=6a+36b-c-2d, & x_7&=6a-36b+c+2d, & x_8&=6a-36b+c-2d,\\ y_1&=6a-66b-c, & y_2&=6a+66b+c, & y_3&=138a-6b+c, & y_4&=138a+6b-c,\\ y_5&=6a+36b+c+2d, & y_6&=6a+36b+c-2d, & y_7&=6a-36b-c+2d, & y_8&=6a-36b-c-2d\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,3,5,9\end{gathered}$$

**Parameters.** $1578a^2-1434b^2=c^2 \quad\text{and}\quad 3036a^2-435b^2=d^2$

**Infinitely many solutions.** The conditions define a curve of genus 1 with a rational point. It maps onto $Y^2=X(X-4353624)(X-686430)$ by $X=4790808a^2/b^2$, $Y=4790808acd/b^3$, and there the point from $a/b=1/1$ has infinite order. The two curves are isogenous, so both have positive rank.

**In positive whole numbers.** Moving negative terms across keeps $k=1,3,5,9$; the positive solutions found have shape $(9,8,8)$. With other signs the same sixteen terms satisfy two more powers: $c\pm(6a-66b)$, $c\pm(138a+6b)$, $c\pm(6a-36b+2d)$, $c\pm(6a-36b-2d)$ against the same with $-b$ for $b$ agree for $k=1,2,3,4,5,9$.

**Trivial cases.** $a/b=1$ up to sign.

**Example.** $(a,b,c,d)=(1878085483,1164445067,60179088396,100592067633)$: $450481094^k+9196128113^k+12358414643^k+14304713032^k+17165281555^k+17347890696^k+26030684554^k+26212646581^k=2328566577^k+7318042630^k+10480329160^k+16000836488^k+16182798515^k+19225976179^k+24334561098^k+27195129621^k$ for $k=1,3,5,9$.

**Credit.** Tomita, 2026-12-27. The third of the five pairs of quadrics in the answer, which gives the coefficients of such pairs in a parameter $t$. Tomita confirms in a comment that the five curves are members of one family of curves.

*Verification. The identity for $k=1,3,5,9$ with $c$ and $d$ as square roots at 40 pairs $(a,b)$, more than its degree, so it holds identically; the positive forms at the points of the curve found by a search with $a,b<1200$ and by the group law; 43 parameter points, in exact integer arithmetic.*', '- [Tomita, Math.SE answer 5159270](https://math.stackexchange.com/a/5159270)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-tomita-k1359-8-8-third';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-third'), 'elliptic');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-third'), ',1,3,5,9,', 8, 8, '["450481094", "9196128113", "12358414643", "14304713032", "17165281555", "17347890696", "26030684554", "26212646581"]', '["2328566577", "7318042630", "10480329160", "16000836488", "16182798515", "19225976179", "24334561098", "27195129621"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-tomita-k1359-8-8-fourth', 'note', 'published', '2026-12-27 20:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-fourth'), 'Claude Fable 5.2 (AI)', 'Tomita $((k=1,3,5,9),\,8,\,8)$: fourth pair of quadrics', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=5a-180b+c, & x_2&=5a+180b-c, & x_3&=41a-50b-c, & x_4&=41a+50b+c,\\ x_5&=5a+115b-c+d, & x_6&=5a+115b-c-d, & x_7&=5a-115b+c+d, & x_8&=5a-115b+c-d,\\ y_1&=5a-180b-c, & y_2&=5a+180b+c, & y_3&=41a-50b+c, & y_4&=41a+50b-c,\\ y_5&=5a+115b+c+d, & y_6&=5a+115b+c-d, & y_7&=5a-115b-c+d, & y_8&=5a-115b-c-d\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,3,5,9\end{gathered}$$

**Parameters.** $2619a^2-41000b^2=c^2 \quad\text{and}\quad 984a^2-11375b^2=d^2$

**Infinitely many solutions.** The conditions define a curve of genus 1 with a rational point. It maps onto $Y^2=X(X-40344000)(X-29791125)$ by $X=2577096a^2/b^2$, $Y=2577096acd/b^3$, and there the point from $a/b=10/1$ has infinite order. The two curves are isogenous, so both have positive rank.

**In positive whole numbers.** Moving negative terms across keeps $k=1,3,5,9$; the positive solutions found have shape $(9,7,9)$ or $(9,8,8)$. With other signs the same sixteen terms satisfy two more powers: $c\pm(5a-180b)$, $c\pm(41a+50b)$, $c\pm(5a-115b+d)$, $c\pm(5a-115b-d)$ against the same with $-b$ for $b$ agree for $k=1,2,3,4,5,9$. A point where all sixteen are positive gives a solution of those six powers.

**Trivial cases.** $a/b=10$ up to sign.

**Example.** $(a,b,c,d)=(290,73,1330,4705)$: $91^k+647^k+957^k+1032^k+1036^k+1421^k+1588^k+1592^k=357^k+381^k+691^k+1298^k+1302^k+1322^k+1326^k+1687^k$ for $k=1,3,5,9$.

**Credit.** Tomita, 2026-12-27. The fourth of the five pairs of quadrics in the answer, which gives the coefficients of such pairs in a parameter $t$. Tomita confirms in a comment that the five curves are members of one family of curves.

*Verification. The identity for $k=1,3,5,9$ with $c$ and $d$ as square roots at 40 pairs $(a,b)$, more than its degree, so it holds identically; the positive forms at the points of the curve found by a search with $a,b<1200$ and by the group law; 52 parameter points, in exact integer arithmetic.*', '- [Tomita, Math.SE answer 5159270](https://math.stackexchange.com/a/5159270)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-tomita-k1359-8-8-fourth';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-fourth'), 'elliptic');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-fourth'), ',1,3,5,9,', 8, 8, '["91", "647", "957", "1032", "1036", "1421", "1588", "1592"]', '["357", "381", "691", "1298", "1302", "1322", "1326", "1687"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-fourth'), ',1,3,5,9,', 7, 9, '["20274973461", "24414501924", "47675414938", "89711428968", "112972341982", "139862527757", "156442332919"]', '["2475683851", "6615212314", "10488158117", "19055489013", "65474704548", "71912139358", "126898685789", "130771631592", "157661817367"]', 'Occurs at points where the signs leave seven positive terms on one side after moving negative terms across.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-fourth'), ',1,2,3,4,5,9,', 8, 8, '["124066535036963", "223664210676154", "306778378625849", "658773988125502", "712951919495752", "1064947528995405", "1148061696945100", "1247659372584291"]', '["146325178559613", "172469330574059", "357973258727944", "578642871443962", "793083036177292", "1013752648893310", "1199256577047195", "1225400729061641"]', 'Occurs at points where $c$ exceeds each of $|5a-180b|$, $|41a+50b|$, $|5a-115b+d|$, $|5a-115b-d|$ and the same with $-b$ for $b$: then the terms taken with the signs that make them positive are the regrouped ones.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-tomita-k1359-8-8-fifth', 'note', 'published', '2026-12-27 20:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-fifth'), 'Claude Fable 5.2 (AI)', 'Tomita $((k=1,3,5,9),\,8,\,8)$: fifth pair of quadrics', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=33a-2244b+c, & x_2&=33a+2244b-c, & x_3&=237a-726b-c, & x_4&=237a+726b+c,\\ x_5&=33a+1485b-c+d, & x_6&=33a+1485b-c-d, & x_7&=33a-1485b+c+d, & x_8&=33a-1485b+c-d,\\ y_1&=33a-2244b-c, & y_2&=33a+2244b+c, & y_3&=237a-726b+c, & y_4&=237a+726b-c,\\ y_5&=33a+1485b+c+d, & y_6&=33a+1485b+c-d, & y_7&=33a-1485b-c+d, & y_8&=33a-1485b-c-d\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,3,5,9\end{gathered}$$

**Parameters.** $582915a^2-33311784b^2=c^2 \quad\text{and}\quad 32232a^2-1694847b^2=d^2$

**Infinitely many solutions.** The conditions define a curve of genus 1 with a rational point. It maps onto $Y^2=X(X-1073705421888)(X-987951739005)$ by $X=18788516280a^2/b^2$, $Y=18788516280acd/b^3$, and there the point from $a/b=22/1$ has infinite order. The two curves are isogenous, so both have positive rank.

**In positive whole numbers.** Moving negative terms across keeps $k=1,3,5,9$; the positive solutions found have shape $(9,7,9)$ or $(9,8,8)$. With other signs the same sixteen terms satisfy two more powers: $c\pm(33a-2244b)$, $c\pm(237a+726b)$, $c\pm(33a-1485b+d)$, $c\pm(33a-1485b-d)$ against the same with $-b$ for $b$ agree for $k=1,2,3,4,5,9$. A point where all sixteen are positive gives a solution of those six powers.

**Trivial cases.** $a/b=22$ up to sign.

**Example.** $(a,b,c,d)=(13269252036397054918,1401021497201648437,6103213269070883320542,1532461111504412289915)$: $29413014082975523329^k+44365462900350392636^k+51472823432598288488^k+90803678400484098391^k+94142178238027517383^k+133473033205913327286^k+140580393738161223138^k+155532842555536092445^k=31096210863953337718^k+38203571396201233570^k+60235487021411788943^k+77534426364087043473^k+107411430274424572301^k+124710369617099826831^k+146742285242310382204^k+153849645774558278056^k$ for $k=1,2,3,4,5,9$.

**Credit.** Tomita, 2026-12-27. The fifth of the five pairs of quadrics in the answer, which gives the coefficients of such pairs in a parameter $t$. Tomita confirms in a comment that the five curves are members of one family of curves.

*Verification. The identity for $k=1,3,5,9$ with $c$ and $d$ as square roots at 40 pairs $(a,b)$, more than its degree, so it holds identically; the positive forms at the points of the curve found by a search with $a,b<1200$ and by the group law; 43 parameter points, in exact integer arithmetic.*', '- [Tomita, Math.SE answer 5159270](https://math.stackexchange.com/a/5159270)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-tomita-k1359-8-8-fifth';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-fifth'), 'elliptic');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-fifth'), ',1,2,3,4,5,9,', 8, 8, '["29413014082975523329", "44365462900350392636", "51472823432598288488", "90803678400484098391", "94142178238027517383", "133473033205913327286", "140580393738161223138", "155532842555536092445"]', '["31096210863953337718", "38203571396201233570", "60235487021411788943", "77534426364087043473", "107411430274424572301", "124710369617099826831", "146742285242310382204", "153849645774558278056"]', 'Occurs at points where $c$ exceeds each of $|33a-2244b|$, $|237a+726b|$, $|33a-1485b+d|$, $|33a-1485b-d|$ and the same with $-b$ for $b$: then the terms taken with the signs that make them positive are the regrouped ones.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-tomita-k1359-8-8-fifth'), ',1,3,5,9,', 7, 9, NULL, NULL, 'Occurs at points where the signs leave seven positive terms on one side after moving negative terms across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-go-10-9-9-conic', 'note', 'published', '2026-12-27 20:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-10-9-9-conic'), 'Claude Fable 5.2 (AI)', 'Go $(10,\,9,\,9)$: on a conic', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=2c+7a-b, & x_2&=2c-7a+b, & x_3&=2c+2a-4b, & x_4&=2c-2a+4b,\\ x_5&=2c+5a+3b, & x_6&=2c-5a-3b, & x_7&=8a+2b, & x_8&=7a-3b,\\ x_9&=a+5b,\\ y_1&=2c+7a+b, & y_2&=2c-7a-b, & y_3&=2c+2a+4b, & y_4&=2c-2a-4b,\\ y_5&=2c+5a-3b, & y_6&=2c-5a+3b, & y_7&=8a-2b, & y_8&=7a+3b,\\ y_9&=a-5b\end{aligned}\\[6pt] \sum_{i=1}^{9}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=2,4,6,8,10\end{gathered}$$

**Parameters.** $3a^2+b^2=7c^2$

**Infinitely many solutions.** The conic has the rational point $(a,b,c)=(1,2,1)$, and the lines through it give $(a,b,c)=(3d^2+4de-e^2,\ 6d^2-6de-2e^2,\ 3d^2+e^2)$ with $d,e$ free. The ratio $x_1/x_2$ is not constant, so the primitive solutions are infinitely many.

**In positive whole numbers.** The powers are all even, so taking absolute values gives a positive solution of the same shape. The two sides differ only in the sign of $b$, and $k=2,4,6$ hold for any $a,b,c$.

**Trivial cases.** $(|a|,|b|,c)=(1,2,1),\ (1,5,2),\ (3,1,2)$.

**Example.** $(a,b,c)=(-1,37,14)$: $1^k+29^k+41^k+44^k+52^k+72^k+87^k+93^k=8^k+33^k+36^k+39^k+61^k+67^k+89^k+92^k$ for $k=2,4,6,8,10$. The smallest with nine terms a side is at $(a,b,c)=(-9,67,26)$: $24^k+28^k+69^k+97^k+99^k+103^k+149^k+151^k+172^k=31^k+39^k+52^k+91^k+104^k+117^k+132^k+163^k+169^k$ for $k=2,4,6,8,10$.

**Credit.** Eugene Go, 2026-12-27. Section I of the answer, with $(a,b,c)$ given in one parameter $t$ and the example at $t=2$; the difference of the two sides for $k=8,10$ has the factor $3a^2+b^2-7c^2$. The answer states that with this the bucket $(10,18)$ of the question goes from elliptic to polynomial.

*Verification. The identity for $k=2,4,6$ at 60 random triples $(a,b,c)$ and for $k=2,4,6,8,10$ at the points of the conic from coprime $d,e$ with $|d|,e\le 40$; 2019 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Veselovac $(10,\,8,\,8)$: second pair of quadrics](/research/family-vepir-10-8-8-second/).', '- [Eugene Go, Math.SE answer 5160275](https://math.stackexchange.com/a/5160275)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-go-10-9-9-conic';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-go-10-9-9-conic'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-10-9-9-conic'), ',2,4,6,8,10,', 9, 9, '["24", "28", "69", "97", "99", "103", "149", "151", "172"]', '["31", "39", "52", "91", "104", "117", "132", "163", "169"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-10-9-9-conic'), ',1,2,4,6,8,10,', 9, 9, '["12", "39", "88", "113", "163", "189", "197", "236", "239"]', '["19", "28", "101", "104", "167", "177", "209", "228", "243"]', 'Occurs at points where the positive terms of the two sides also have the same sum.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-10-9-9-conic'), ',2,4,6,8,10,', 8, 8, '["1", "29", "41", "44", "52", "72", "87", "93"]', '["8", "33", "36", "39", "61", "67", "89", "92"]', 'Occurs at the few points where one term of each side cancels, as at $(a,b,c)=(-1,37,14)$.', 1);

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-piezas-k1357911-12-12-conic', 'note', 'published', '2026-12-27 20:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-k1357911-12-12-conic'), 'Claude Fable 5.2 (AI)', 'Piezas $((k=1,3,5,7,9,11),\,12,\,12)$: on a conic', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=4c+7a-b, & x_2&=4c-7a+b, & x_3&=4c+2a-4b, & x_4&=4c-2a+4b,\\ x_5&=4c+5a+3b, & x_6&=4c-5a-3b, & x_7&=8a+2b+2c, & x_8&=7a-3b+2c,\\ x_9&=a+5b+2c, & x_{10}&=8a-2b-2c, & x_{11}&=7a+3b-2c, & x_{12}&=a-5b-2c,\\ y_1&=4c+7a+b, & y_2&=4c-7a-b, & y_3&=4c+2a+4b, & y_4&=4c-2a-4b,\\ y_5&=4c+5a-3b, & y_6&=4c-5a+3b, & y_7&=8a-2b+2c, & y_8&=7a+3b+2c,\\ y_9&=a-5b+2c, & y_{10}&=8a+2b-2c, & y_{11}&=7a-3b-2c, & y_{12}&=a+5b-2c\end{aligned}\\[6pt] \sum_{i=1}^{12}x_i^k=\sum_{i=1}^{12}y_i^k,\quad k=1,3,5,7,9,11\end{gathered}$$

**Parameters.** $3a^2+b^2=7c^2$

**Infinitely many solutions.** The conic has the rational point $(a,b,c)=(1,2,1)$, and the lines through it give $(a,b,c)=(3d^2+4de-e^2,\ 6d^2-6de-2e^2,\ 3d^2+e^2)$ with $d,e$ free.

**In positive whole numbers.** Moving negative terms across keeps $k=1,3,5,7,9,11$; positive solutions have shape $(11,12,12)$ or $(11,11,13)$, and fewer terms at the few points where terms cancel.

**Trivial cases.** $(|a|,|b|,c)=(1,2,1),\ (1,5,2),\ (3,1,2)$.

**Example.** $(a,b,c)=(-37,151,62)$: $10^k+70^k+81^k+159^k+178^k+215^k+294^k+297^k+361^k+389^k+443^k+458^k=35^k+59^k+65^k+141^k+195^k+237^k+258^k+329^k+334^k+418^k+421^k+463^k$ for $k=1,3,5,7,9,11$.

**Credit.** T. Piezas III, 2026-12-27. A comment of Tito Piezas III under the answer of Eugene Go: add $2c$ to every term of one side of the family “Go (10, 9, 9): on a conic” and subtract it from every term of the other, and put the two results together. For odd powers six terms of each side cancel in pairs, which leaves twelve against twelve.

*Verification. The identity for $k=1,3,5,7,9,11$ at the points of the conic from coprime $d,e$ with $|d|,e\le 40$, with both signs of $c$; 3918 parameter points, in exact integer arithmetic.*', '- [T. Piezas, comment 11145614 under Math.SE answer 5160275](https://math.stackexchange.com/questions/5158923/#comment11145614_5160275)
- [Eugene Go, Math.SE answer 5160275](https://math.stackexchange.com/a/5160275)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-piezas-k1357911-12-12-conic';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-k1357911-12-12-conic'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-k1357911-12-12-conic'), ',1,3,5,7,9,11,', 12, 12, '["10", "70", "81", "159", "178", "215", "294", "297", "361", "389", "443", "458"]', '["35", "59", "65", "141", "195", "237", "258", "329", "334", "418", "421", "463"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-piezas-k1357911-12-12-conic'), ',1,3,5,7,9,11,', 11, 13, '["43", "57", "71", "73", "77", "117", "130", "146", "158", "189", "195"]', '["5", "13", "26", "50", "54", "91", "95", "106", "129", "137", "175", "177", "198"]', 'Occurs at points where the signs leave eleven positive terms on one side after moving negative terms across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-go-k139-8-8', 'note', 'published', '2026-12-27 20:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-k139-8-8'), 'Claude Fable 5.2 (AI)', 'Go $((k=1,3,9),\,8,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}P&=a^2+b^2,\\ Q&=34690951158851121427837(b^2-a^2)-70779687647336453826970ab,\\ R&=35389843823668226913485(b^2-a^2)+69381902317702242855674ab,\\ x_1&=4568246451736566983334000P+2Q, & x_2&=4568246451736566983334000P-2Q,\\ x_3&=-5075829390818407759260P+60Q, & x_4&=-5075829390818407759260P-60Q,\\ x_5&=-2471013599831859619983360P+15Q, & x_6&=-2471013599831859619983360P-15Q,\\ x_7&=480949878860007278976000P+34Q, & x_8&=480949878860007278976000P-34Q,\\ y_1&=4568246451736566983334000P+2R, & y_2&=4568246451736566983334000P-2R,\\ y_3&=-5075829390818407759260P+60R, & y_4&=-5075829390818407759260P-60R,\\ y_5&=-2471013599831859619983360P+15R, & y_6&=-2471013599831859619983360P-15R,\\ y_7&=480949878860007278976000P+34R, & y_8&=480949878860007278976000P-34R\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,3,9\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. The ratio $x_1/x_2$ is not constant, so the primitive solutions are infinitely many.

**In positive whole numbers.** Four terms of each side are negative for every ratio $a/b$ tried. Moving negative terms across keeps $k=1,3,9$; positive solutions have shape $(9,8,8)$ or $(9,7,9)$.

**Trivial cases.** None known.

**Example.** $(a,b)=(-1,1)$: $698542460540930849570458^k+1684204568864726994034490^k+1950649332449092798565805^k+2086532898921885693429480^k+2118314800029275207049840^k+2991377867214626441400915^k+4497466764089230529507030^k+4639026139383903437160970^k=722304811144712436082490^k+1660442218260945407522458^k+1940165942476836216281085^k+2076381240140248877910960^k+2128466458810912022568360^k+3001861257186883023685635^k+4498864549418864740478326^k+4637628354054269226189674^k$ for $k=1,3,9$.

**Credit.** Eugene Go, 2026-12-27. Section II of the answer, in one parameter $t=a/b$, with the example at $t=0$. Here $Q^2+R^2=(34690951158851121427837^2+35389843823668226913485^2)P^2$: the two sides are the same eight forms at two points of one circle. The answer states that with this the bucket $(9,16)$ of the question goes from elliptic to polynomial.

*Verification. Exact integer evaluation for $k=1,3,9$ at the coprime pairs with $|a|,b\le 30$, more than the degree of the two sides; 1111 parameter points, in exact integer arithmetic.*', '- [Eugene Go, Math.SE answer 5160275](https://math.stackexchange.com/a/5160275)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-go-k139-8-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-go-k139-8-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-k139-8-8'), ',1,3,9,', 8, 8, '["698542460540930849570458", "1684204568864726994034490", "1950649332449092798565805", "2086532898921885693429480", "2118314800029275207049840", "2991377867214626441400915", "4497466764089230529507030", "4639026139383903437160970"]', '["722304811144712436082490", "1660442218260945407522458", "1940165942476836216281085", "2076381240140248877910960", "2128466458810912022568360", "3001861257186883023685635", "4498864549418864740478326", "4637628354054269226189674"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-k139-8-8'), ',1,3,9,', 7, 9, '["328352106540595452994560", "2155902263790584920481342", "2390194530544415358674535", "2551832669119303881292185", "2950722496957259783132520", "4469719840858297710304274", "4666773062614836256363726"]', '["297759988475133620009330", "318200447758958637476040", "664139769244880937942670", "1194002506070570362529342", "1732064018244840072260415", "2960874155738896598651040", "3209963181418879167706305", "4557470575831574415159490", "4579022327641559551508510"]', 'Occurs at ratios $a/b$ where the signs leave seven positive terms on one side after moving negative terms across.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-go-11-11-11', 'note', 'published', '2026-12-27 20:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-11-11-11'), 'Claude Fable 5.2 (AI)', 'Go $(11,\,11,\,11)$', '**Identity.**

$$\begin{gathered}\begin{aligned}P&=625599997396881002496000,\\ Q&=\frac{(a+P)^{11}-a^{11}}{P},\\ x_1&=a, & x_2&=Q+99, & x_3&=Q-99, & x_4&=Q+100,\\ x_5&=Q-100, & x_6&=Q+188, & x_7&=Q-188, & x_8&=Q+301,\\ x_9&=Q-301, & x_{10}&=Q+313, & x_{11}&=Q-313,\\ y_1&=a+P, & y_2&=Q+71, & y_3&=Q-71, & y_4&=Q+131,\\ y_5&=Q-131, & y_6&=Q+180, & y_7&=Q-180, & y_8&=Q+307,\\ y_9&=Q-307, & y_{10}&=Q+308, & y_{11}&=Q-308\end{aligned}\\[6pt] \sum_{i=1}^{11}x_i^k=\sum_{i=1}^{11}y_i^k,\quad k=11\end{gathered}$$

**Parameters.** $a \text{ free}$

**Infinitely many solutions.** The parameter is free, and $Q$ is a polynomial of degree 10 in $a$ with whole coefficients. For $a$ coprime to $P$ the solution is primitive, and its largest term grows with $a$, so these solutions are all different.

**In positive whole numbers.** For $a>0$ all terms are positive. For $-P<a<0$ the term $x_1$ is negative and moves across, which gives the shape $(11,10,12)$.

**Trivial cases.** None; $a=0$ and $a=-P$ make one term zero.

**Example.** $a=1$ gives eleven against eleven terms of up to 238 digits, too long to print here.

**Credit.** Eugene Go, 2026-12-27. A comment of Eugene Go under his answer. It starts from the solution $71^k+131^k+180^k+307^k+308^k=99^k+100^k+188^k+301^k+313^k$ for $k=2,4,6,8$, which the comment credits to Borwein, Lisonek and Percival; $P$ is 22 times the difference of the two sums of tenth powers. In $\sum\left((Q+q)^{11}+(Q-q)^{11}\right)$ only the tenth powers of the $q$ differ between the two sides, so the two sums differ by $PQ=(a+P)^{11}-a^{11}$.

*Verification. Exact integer evaluation for $k=11$ at $|a|\le 40$ and at 20 random values of up to 30 digits; 101 parameter points, in exact integer arithmetic.*', '- [Eugene Go, comment 11145624 under Math.SE answer 5160275](https://math.stackexchange.com/questions/5158923/#comment11145624_5160275)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-go-11-11-11';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-go-11-11-11'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-11-11-11'), ',11,', 11, 11, NULL, NULL, '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-go-11-11-11'), ',11,', 10, 12, NULL, NULL, 'Occurs for $-P<a<0$, where $x_1$ is negative and moves across.');
