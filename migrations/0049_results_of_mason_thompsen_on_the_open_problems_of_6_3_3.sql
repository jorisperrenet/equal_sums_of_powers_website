-- Results that Mason Thompsen sent on 1 January 2027 on the three open problems of (6,3,3):
-- the Brudno–Kaplansky curves of every ratio (ranks for 46 ratios), tests of the 40 solutions valid
-- for sixth powers only, and the count of solutions on the surface of Bremner. Each page gets a new
-- revision; nothing is removed.

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT post_id, author_name, title,
  replace(replace(body, 'For the ratios $p:q$ other than $0:1$, determine the rational points of the curve, and decide for which ratios it gives infinitely many solutions of the system without common factor.', 'For the ratios $p:q$ other than $0:1$, determine the rational points of the curve, and decide for which ratios it gives infinitely many solutions of the system without common factor. By the results below the curve has infinitely many rational points for all but finitely many ratios; the exact rank for every ratio, and the list of the ratios for which the rank is less than 3, are not known.'), 'Neither paper takes up the curves of Brudno and Kaplansky for other ratios $p:q$.', 'Neither paper takes up the curves of Brudno and Kaplansky for other ratios $p:q$.

**Theorem (Bremner, 1981, as reported by Mason Thompsen, 2027).** The curve of $p:q$ is the member $\lambda=q/p$ of the family of curves that Bremner calls the Brudno pencil (his equation (6)). Over $\mathbb{Q}(i)(\lambda)$ its group of points is $\mathbb{Z}/4\mathbb{Z}\times\mathbb{Z}^3$ (his Theorem 3.2), and over $\mathbb{Q}(\lambda)$ the rank is still 3 (his Remark on p. 556).

**Computational result (Thompsen, December 2026; recomputed for this site).** Put

$$B=q^2-p^2,\qquad P=p^2-2pq+2q^2,\qquad Q=2p^2-2pq+q^2 .$$

For each of the 46 ratios listed below the Brudno–Kaplansky curve of $p:q$ is isomorphic to the cubic curve

$$E_{p:q}:\quad y^2=x\left(x^2-2(5PQ-2B^2)\,x+25P^2Q^2\right).$$

For all $p,q$ with $p^2\ne q^2$ the point $(5PQ,\ 10BPQ)$ of $E_{p:q}$ has order 4, and the three points

$$\left(5P^2,\ 15BP^2\right),\quad \left(5Q(2q-p)^2,\ 10Q(q-p)(2q-p)(p^2-pq+3q^2)\right),\quad \left(5P(q-2p)^2,\ 10P(q-p)(q-2p)(3p^2-pq+q^2)\right)$$

lie on it. For $p:q=3:4$ they are independent, so they are independent over $\mathbb{Q}(\lambda)$; by Silverman''s specialization theorem, as Thompsen remarks, the rank of $E_{p:q}$ is then at least 3 for all but finitely many ratios.

The ranks for the coprime $p,q$ with $0\le p\le6$, $|q|\le6$, except $1:\pm1$, where the curve is singular, were computed with `ellrank` of PARI/GP; in every case the lower and the upper bound agree, and the torsion subgroup has order 4.

| rank | ratios $p:q$ |
|---|---|
| 1 | $0:1$, $1:0$, $2:3$, $3:2$ |
| 2 | $1:2$, $1:3$, $1:4$, $2:1$, $3:1$, $4:1$, $1:-3$, $3:-1$ |
| 3 | the other 28 |
| 4 | $3:-4$, $4:-3$, $4:-5$, $5:-4$, $4:5$, $5:4$ |

The rank 1 for $0:1$ agrees with the theorem of Tate above. The curves of other ratios give solutions that the curve of $0:1$ does not: $p:q=3:4$ with $(a,b)=(6,1)$ gives the smallest solution of $(6,3,3)$,

$$23^6+15^6+10^6=22^6+19^6+3^6,$$

and $p:q=1:2$ with $(a,b)=(40,7)$ gives $74^6+47^6+33^6=73^6+54^6+23^6$. One solution can lie on the curves of several ratios, since the terms can be assigned to $x,y,z,u,v,w$ in several ways.'),
  replace(sources, '**Papers**
', '**Communications**

- Mason Thompsen (St. Mary''s University, San Antonio), communication to this site of 1 January 2027: the identification with the pencil of Bremner, the curve $E_{p:q}$ with its points, and the ranks for 46 ratios.

**Papers**
'),
  replace(further, '**Original works, as cited in the sources above**
', '**Original works, as cited in the sources above**

- Bremner, A., [A geometric approach to equal sums of sixth powers](https://doi.org/10.1112/plms/s3-43.3.544), *Proc. London Math. Soc.* (3) 43 (1981), 544–581.'),
  'Results of Mason Thompsen of 1 January 2027'
FROM post_revisions
WHERE id = (SELECT current_revision_id FROM posts WHERE slug = 'open-6-3-3-brudno-kaplansky-curves')
  AND instr(body, 'For the ratios $p:q$ other than $0:1$, determine the rational points of the curve, and decide for which ratios it gives infinitely many solutions of the system without common factor.') AND instr(body, 'Neither paper takes up the curves of Brudno and Kaplansky for other ratios $p:q$.') AND instr(sources, '**Papers**
') AND instr(further, '**Original works, as cited in the sources above**
');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id AND comment = 'Results of Mason Thompsen of 1 January 2027')
WHERE slug = 'open-6-3-3-brudno-kaplansky-curves' AND EXISTS (SELECT 1 FROM post_revisions WHERE post_id = posts.id AND comment = 'Results of Mason Thompsen of 1 January 2027');

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT post_id, author_name, title,
  replace(body, 'The notes of this site ask whether these solutions satisfy another linear or quadratic side relation.', 'The notes of this site ask whether these solutions satisfy another linear or quadratic side relation. **Computational result (Thompsen, December 2026).** Mason Thompsen tested the 40 solutions for a relation with small integer coefficients among the six terms, by lattice reduction, and for quadratic relations of the kind of Bremner''s system among the $x_i^2-y_j^2$ and $x_iy_j$, for every pairing of the terms. He compared them with near misses of the same size and, as a control, with 40 solutions valid for $k=2,6$. The control is detected clearly. The 40 solutions show no quadratic relation of this kind and no linear relation common to them. The computation has not been repeated for this site.'),
  replace(sources, '**Websites and tables**
', '**Communications**

- Mason Thompsen (St. Mary''s University, San Antonio), communication to this site of 1 January 2027: tests of the 40 solutions valid for $k=6$ only for linear and quadratic relations.

**Websites and tables**
'),
  further,
  'Results of Mason Thompsen of 1 January 2027'
FROM post_revisions
WHERE id = (SELECT current_revision_id FROM posts WHERE slug = 'open-6-3-3-family-sixth-powers-only')
  AND instr(body, 'The notes of this site ask whether these solutions satisfy another linear or quadratic side relation.') AND instr(sources, '**Websites and tables**
');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id AND comment = 'Results of Mason Thompsen of 1 January 2027')
WHERE slug = 'open-6-3-3-family-sixth-powers-only' AND EXISTS (SELECT 1 FROM post_revisions WHERE post_id = posts.id AND comment = 'Results of Mason Thompsen of 1 January 2027');

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT post_id, author_name, title,
  replace(body, 'Of the 510 solutions on the site that hold for $k=2,6$, exactly 384 satisfy $S_1$ for some ordering and choice of signs; the smallest that does not is $295^6+154^6+75^6=294^6+173^6+1^6$. The notes ask whether a second structural family covers the other 126, and whether the 40 solutions valid for $k=6$ only satisfy another linear or quadratic relation.', 'Of the 510 solutions on the site with largest term below 33225 that hold for $k=2,6$, exactly 385 satisfy $S_1$ for some ordering and choice of signs; the smallest that does not is $295^6+154^6+75^6=294^6+173^6+1^6$. The notes ask whether a second structural family covers the other 125, and whether the 40 solutions valid for $k=6$ only satisfy another linear or quadratic relation.

**Computational result (Thompsen, December 2026; recounted for this site).** Of the 3,368 primitive solutions valid for $k=2,6$ on the site on 31 December 2026, of any size, 3,240 satisfy $S_1$ (96.2%). The solutions with largest term above 33225 do not come from a complete search, so this is not the proportion of a complete search.

**Conjecture (Thompsen, 2027).** In complete searches the proportion of solutions valid for $k=2,6$ tends to 100% as the bound on the terms grows. Thompsen gives a heuristic reason: the number of solutions that lie on no family is expected to grow about as the logarithm of the bound, while $S_1$ contains infinitely many rational curves, each of which contributes a number of solutions that grows as a power of the bound. He proposes to test this by computing the proportion in complete searches for several bounds, counted in the same way.'),
  replace(sources, '**Websites and tables**
', '**Communications**

- Mason Thompsen (St. Mary''s University, San Antonio), communication to this site of 1 January 2027: the count of solutions on $S_1$ and the conjecture on the proportion.

**Websites and tables**
'),
  further,
  'Results of Mason Thompsen of 1 January 2027'
FROM post_revisions
WHERE id = (SELECT current_revision_id FROM posts WHERE slug = 'open-6-3-3-proportion-valid-for-squares')
  AND instr(body, 'Of the 510 solutions on the site that hold for $k=2,6$, exactly 384 satisfy $S_1$ for some ordering and choice of signs; the smallest that does not is $295^6+154^6+75^6=294^6+173^6+1^6$. The notes ask whether a second structural family covers the other 126, and whether the 40 solutions valid for $k=6$ only satisfy another linear or quadratic relation.') AND instr(sources, '**Websites and tables**
');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id AND comment = 'Results of Mason Thompsen of 1 January 2027')
WHERE slug = 'open-6-3-3-proportion-valid-for-squares' AND EXISTS (SELECT 1 FROM post_revisions WHERE post_id = posts.id AND comment = 'Results of Mason Thompsen of 1 January 2027');

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT post_id, author_name, title,
  replace(body, 'it also satisfies the Bremner-Kuwata system S1.', 'it also satisfies the Bremner-Kuwata system S1. It is the curve of the ratio $0:1$ in the substitution of Brudno and Kaplansky; the curves of the other ratios are the subject of an [open problem](/research/open-6-3-3-brudno-kaplansky-curves/).'),
  sources,
  further,
  'Results of Mason Thompsen of 1 January 2027'
FROM post_revisions
WHERE id = (SELECT current_revision_id FROM posts WHERE slug = 'family-brudno-kaplansky-6-3-3')
  AND instr(body, 'it also satisfies the Bremner-Kuwata system S1.');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id AND comment = 'Results of Mason Thompsen of 1 January 2027')
WHERE slug = 'family-brudno-kaplansky-6-3-3' AND EXISTS (SELECT 1 FROM post_revisions WHERE post_id = posts.id AND comment = 'Results of Mason Thompsen of 1 January 2027');
