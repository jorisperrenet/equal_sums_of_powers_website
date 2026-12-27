-- One family on a page of its own: k = 1, 3, 7 with 6 against 6 terms, the same six forms at
-- two points of a circle. Found on 27 December 2026 with the construction that Eugene Go gave
-- for k = 1, 3, 9 (Math.SE answer 5160275). Checked in exact arithmetic
-- (to-contribute/parameterizations/, kept locally). Inserts only. Written by make-seed.py there.

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k137-6-6-circle', 'note', 'published', '2026-12-27 23:30:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k137-6-6-circle'), 'Joris Perrenet', 'Perrenet $((k=1,3,7),\,6,\,6)$: on a circle', '**Identity.**

$$\begin{gathered}\begin{aligned}P&=a^2+b^2,\\ Q&=12825834982(b^2-a^2)-5557566960ab,\\ R&=2778783480(b^2-a^2)+25651669964ab,\\ x_1&=31718933575P+4Q, & x_2&=31718933575P-4Q,\\ x_3&=-24517878385P+5Q, & x_4&=-24517878385P-5Q,\\ x_5&=2151918825P+7Q, & x_6&=2151918825P-7Q,\\ y_1&=31718933575P+4R, & y_2&=31718933575P-4R,\\ y_3&=-24517878385P+5R, & y_4&=-24517878385P-5R,\\ y_5&=2151918825P+7R, & y_6&=2151918825P-7R\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,7\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free, and only their ratio matters. Among the coprime pairs with $|a|,b\le 30$ there are 373 different primitive solutions.

**In positive whole numbers.** Two or three terms of each side are negative for every ratio $a/b$ tried. Moving negative terms across keeps $k=1,3,7$; positive solutions have 6 against 6 terms or 5 against 7.

**Trivial cases.** None among the coprime pairs with $|a|,b\le 30$.

**Example.** $(a,b)=(-16,1)$: $2747129225^k+28327129999^k+37382254865^k+46288627545^k+81239040175^k+88812105375^k=14302334247^k+17801173025^k+32630967649^k+49135532903^k+84508267725^k+86418011635^k$ for $k=1,3,7$.

**Credit.** Joris Perrenet, 2026-12-27. Found on 27 December 2026 with the construction that Eugene Go gave for $k=1,3,9$: the two sides are the same six forms $A_iP\pm b_iQ$ and $A_iP\pm b_iR$ at two points of the circle $Q^2+R^2=NP^2$. Here $(b_1,b_2,b_3)=(4,5,7)$ and $A_i=3499055\,(9065,-7007,615)$. The third powers need $\sum A_ib_i^2=0$ and the seventh powers need $\sum A_ib_i^6=0$, which fix the $A_i$ up to a factor, and $N=-3\sum A_i^5b_i^2\big/5\sum A_i^3b_i^4$ times that factor squared, which here is $12825834982^2+2778783480^2$. Other $b_i$ give a family whenever this $N$ is a sum of two squares; the next is $(7,8,11)$.

*Verification. Exact integer evaluation for $k=1,3,7$ at the coprime pairs with $|a|,b\le 30$, more than the degree of the two sides; 1111 parameter points, in exact integer arithmetic.*', '- [Eugene Go, Math.SE answer 5160275](https://math.stackexchange.com/a/5160275)', 'Found by a computer search and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k137-6-6-circle';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k137-6-6-circle'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k137-6-6-circle'), ',1,3,7,', 6, 6, '["2747129225", "28327129999", "37382254865", "46288627545", "81239040175", "88812105375"]', '["14302334247", "17801173025", "32630967649", "49135532903", "84508267725", "86418011635"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k137-6-6-circle'), ',1,3,7,', 5, 7, '["31638719265", "45366245799", "58459424545", "76644211695", "80771155535"]', '["4565696647", "9423667775", "13206344545", "49670083449", "58872170503", "76467317885", "80674476035"]', 'Occurs at ratios $a/b$ where the signs leave five positive terms on one side after moving negative terms across.');
