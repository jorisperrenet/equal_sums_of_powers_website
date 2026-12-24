-- A family with polynomial terms for the system k = 1, 2, 3, 9 with six terms a side,
-- hence for (9, 6, 6) and (9, 5, 7): twelve forms of degree 7 in two free parameters,
-- found in December 2026 on the surface of Couto and Tomita's condition and credited to
-- Joris Perrenet. Until now only families on elliptic curves were known for ninth
-- powers with 12 terms. Checked in exact arithmetic (to-contribute/parameterizations/,
-- kept locally). Inserts only. Written by make-seed.py there.

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-9-6-6-k1239-degree-7', 'note', 'published', '2026-12-24 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-9-6-6-k1239-degree-7'), 'Joris Perrenet', 'Perrenet $((k=1,2,3,9),\,6,\,6)$: terms of degree 7', '**Identity.**

$$\begin{gathered}\begin{aligned}s&=-16u^2v(u^2-9v^2)(u^2-5v^2),\\ a_1&=-26u^6v + 198u^4v^3 - 478u^2v^5 + 2738v^7,\\ a_2&=7u^7 + 5u^6v - 81u^5v^2 + 13u^4v^3 + 605u^3v^4 - 121u^2v^5 - 851uv^6 - 1369v^7,\\ a_3&=-7u^7 + 5u^6v + 81u^5v^2 + 13u^4v^3 - 605u^3v^4 - 121u^2v^5 + 851uv^6 - 1369v^7,\\ b_1&=-22u^6v + 26u^4v^3 + 558u^2v^5 - 2738v^7,\\ b_2&=-7u^7 + 3u^6v + 73u^5v^2 + 99u^4v^3 - 333u^3v^4 - 639u^2v^5 + 1739uv^6 + 1369v^7,\\ b_3&=7u^7 + 3u^6v - 73u^5v^2 + 99u^4v^3 + 333u^3v^4 - 639u^2v^5 - 1739uv^6 + 1369v^7,\\ x_1&=a_1+s, & x_2&=a_2+s, & x_3&=a_3+s,\\ x_4&=b_1-s, & x_5&=b_2-s, & x_6&=b_3-s,\\ y_1&=a_1-s, & y_2&=a_2-s, & y_3&=a_3-s,\\ y_4&=b_1+s, & y_5&=b_2+s, & y_6&=b_3+s\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,2,3,9\end{gathered}$$

**Parameters.** $u,\ v \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. The ratio $x_1/y_1$ is not constant in $u/v$, so infinitely many of the solutions are different; $u/v$ and $-u/v$ give the same one.

**In positive whole numbers.** For every ratio $u/v$ some terms are negative. Moving them across keeps $k=1,3,9$ and gives six against six terms, or five against seven; replacing them by their absolute values keeps $k=2$.

**Trivial cases.** $uv=0$ and $u=\pm 3v$, where $s=0$ or the two sides coincide.

**Example.** $(u,v)=(1,1)$: $5^k+9^k+10^k+15^k+21^k+22^k=1^k+13^k+13^k+14^k+18^k+23^k$ for $k=1,3,9$. The next smallest is $1213^k+1279^k+2492^k+3012^k+3471^k+4483^k=1012^k+1471^k+2483^k+3213^k+3279^k+4492^k$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search on the surface of the condition of [Couto and Tomita $((k=1,2,3,9),\,6,\,6)$](/research/family-couto-tomita-9-6-6-k1239/), whose terms these are: the condition $Ac^2+Be^2=0$ there, with $A$ and $B$ cubic in $(a,b,d)$, is a double cover of the plane, and the lines $d=m(a-b)$ through the point $(a:b:d)=(1:1:0)$ cut it in curves of genus 1. With $m=-(k^2+19)/(7k^2+21)$ these curves have a rational point, and one further point exists for every $k$; it gives $a/b=1+(70k-14k^3)/(7k^3-k^2-35k+37)$ and the terms above with $k=u/v$. The terms also satisfy the conditions of the identity of Bremner and Delorme stated on the page [do the solutions valid for exponents 1, 2, 3 and 9 include a family with polynomial terms?](/research/open-9-6-6-polynomial-family/): $a_1+a_2+a_3=b_1+b_2+b_3=s$, the second symmetric functions of the $a_i$ and of the $b_i$ agree, and the third condition holds. The nine differences $a_i-b_j$ are the products $p_kq_l$ of $(p_1,p_2,p_3)=(2c_0,\,c_1,\,-c_2)$ and $(q_1,q_2,q_3)=(-2f_0,\,f_1,\,f_2)$, each of sum zero, where for $v=1$: $c_0=u^2-37$, $c_1=7u^3-u^2-35u+37$, $c_2=7u^3+u^2-35u-37$, $f_0=u^4-6u^2+37$, $f_1=u^4-4u^3-6u^2-12u+37$, $f_2=u^4+4u^3-6u^2+12u+37$. The parameter $t=p_1/p_2$ of that page is therefore $2(u^2-37)/(7u^3-u^2-35u+37)$, of degree 3 in $u$: the family meets each curve $E_t$ in three points and is not a point of $E_t$ with coordinates in $\mathbb{Q}(t)$.

*Verification. The identity for $k=1,2,3,9$ at $u=-150,\dots,150$ with $v=1$, more values than the degree 63 of the two sides, so it holds identically; the three conditions and the nine products at the same values; the positive forms at 1660 coprime pairs $(u,v)$ with $1\le u\le 90$, $1\le v\le 30$; 1961 parameter points, in exact integer arithmetic.*

**Related families.** The smallest solution is also given by: [Couto and Tomita $((k=1,2,3,9),\,6,\,6)$](/research/family-couto-tomita-9-6-6-k1239/), [Bremner and Delorme $(9,\,6,\,6)$](/research/family-bremner-delorme-9-6-6/).', '- [O. Couto and S. Tomita, Parametric Solution to six n degree powers for degree two, three, four, five, six, seven, eight, and nine, arXiv:2201.08847 [math.GM], 22 January 2022, 20 pages](https://arxiv.org/abs/2201.08847)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-9-6-6-k1239-degree-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-9-6-6-k1239-degree-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-9-6-6-k1239-degree-7'), ',1,3,9,', 6, 6, '["5", "9", "10", "15", "21", "22"]', '["1", "13", "13", "14", "18", "23"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-9-6-6-k1239-degree-7'), ',1,3,9,', 5, 7, '["1818", "1985", "2010", "2447", "3163"]', '["203", "437", "1178", "1345", "2523", "2650", "3087"]', 'Occurs for the parameters at which one more term is negative than on the other side, for example $(u,v)=(2,1)$; the terms that are negative move across.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-9-6-6-k1239-degree-7'), ',1,2,', 6, 6, '["1", "13", "13", "15", "18", "22"]', '["5", "9", "10", "14", "21", "23"]', 'The absolute values of the twelve terms, for the parameters at which the sum of the terms is kept as well, for example $(u,v)=(1,1)$.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-9-6-6-k1239-degree-7'), ',2,', 6, 6, '["437", "1818", "1985", "2447", "2523", "2650"]', '["203", "1178", "1345", "2010", "3087", "3163"]', 'The absolute values of the twelve terms; this keeps $k=2$ only.');
