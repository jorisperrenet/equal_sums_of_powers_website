-- More parameterizations, added after the first 404 (which are part of the
-- baseline):
--   * the family of Aleksandr for (6, 4, 5), from his Math.SE answer of 23 December 2026;
--   * the families of John Pearson for (5, 1, 6) and (5, 1, 7) and the (6, 1, 65)
--     identity, from his site sumsofpowers.com (December 2026);
--   * families for multigrade systems found by a computer search of December 2026
--     with a line through a trivial solution, credited to Joris Perrenet, with the
--     two research notes that state and prove the constructions.
-- Every identity was checked in exact arithmetic (to-contribute/parameterizations/,
-- kept locally). Inserts only. Written by make-seed.py there.

INSERT INTO posts (slug, kind, state, published_at) VALUES ('line-through-a-trivial-solution', 'note', 'published', '2026-12-23 22:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'line-through-a-trivial-solution'), 'Joris Perrenet', 'A line through a trivial solution gives families for small systems of powers', '## Statement

Throughout, $S$ is a set of powers with largest element $K$. A solution of the system $S$ with $m$ against $n$ terms is a pair of lists with

$$x_1^k+\dots+x_m^k=y_1^k+\dots+y_n^k \qquad\text{for every } k\in S .$$

Let $a_i, d_i, g_i$ $(1\le i\le m)$, $v_j$ $(1\le j\le f)$ and $w_j$ $(1\le j\le e)$ be rational numbers, and write

$$C_{k,1}=\sum_i a_i^{k-1}d_i,\qquad C_{k,2}=\sum_i a_i^{k-2}d_i(2g_i-d_i),\qquad C_{k,3}=\sum_i a_i^{k-3}d_i(3g_i^2-3g_id_i+d_i^2),$$

$$S_0=-K\sum_i a_i\bigl(g_i^{K-1}-(g_i-d_i)^{K-1}\bigr),\qquad T_0=\sum_i\bigl(g_i^K-(g_i-d_i)^K\bigr)+\sum_j v_j^K-\sum_j w_j^K .$$

**Theorem.** Suppose that

1. $C_{k,1}=0$ for every $k\in S$, except that $C_{1,1}=\sum_j w_j-\sum_j v_j$ when $1\in S$;
2. $C_{k,2}=0$ for every $k\in S$ with $2<k<K$, and for $k=K$ when $K\ge 4$; and $C_{2,2}=\sum_j w_j^2-\sum_j v_j^2$ when $2\in S$;
3. $C_{3,3}=\sum_j w_j^3-\sum_j v_j^3$ when $3\in S$ and $K=4$; and $C_{5,3}=0$ when $K=5$;
4. $S$ is one of $\{2,3\}$, $\{1,2,3\}$, $\{1,4\}$, $\{2,4\}$, $\{1,2,4\}$ (where condition 3 is empty), or $\{3,4\}$, $\{1,3,4\}$, $\{2,3,4\}$, $\{1,2,3,4\}$, $\{1,5\}$, $\{2,5\}$, $\{1,2,5\}$.

Then

$$x_i=a_iT_0+S_0g_i,\quad y_i=a_iT_0+S_0(g_i-d_i)\quad(1\le i\le m),\qquad x_{m+j}=S_0v_j,\qquad y_{m+j}=S_0w_j$$

is a solution of the system $S$ with $m+f$ against $m+e$ terms.

*Proof.* For a rational $t$ consider the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, $x_{m+j}=tv_j$, $y_{m+j}=tw_j$. At $t=0$ it is the trivial solution in which both sides are $a_1,\dots,a_m$ and zeros. For $k\in S$ let $F_k(t)=\sum_i x_i^k-\sum_i y_i^k$. The coefficient of $t^j$ in $F_k$ is

$$\binom{k}{j}\sum_i a_i^{k-j}\bigl(g_i^j-(g_i-d_i)^j\bigr),\qquad\text{plus } \sum_j v_j^k-\sum_j w_j^k \text{ when } j=k .$$

Since $g^2-(g-d)^2=d(2g-d)$ and $g^3-(g-d)^3=d(3g^2-3gd+d^2)$, this coefficient is $k\,C_{k,1}$ for $j=1$, $\binom{k}{2}C_{k,2}$ for $j=2$ and $\binom{k}{3}C_{k,3}$ for $j=3$, apart from the extra terms. The conditions say exactly that every coefficient of $F_k$ vanishes for each $k\in S$ below $K$, and that the coefficients of $t,\dots,t^{K-2}$ of $F_K$ vanish. What is left is

$$F_K(t)=t^{K-1}\bigl(T_0\,t-S_0\bigr),$$

so the point of the line at $t=S_0/T_0$ solves every equation of the system. Multiplying its terms by $T_0$ gives the terms stated. $\blacksquare$

## Remarks

**Linear conditions.** Condition 1 is linear in the $d_i$ once the $a_i$ and the extra terms are chosen, and condition 2 is then linear in the $g_i$. For the first five systems of condition 4 there is nothing else: the parameters are free apart from linear relations solved one after the other.

**One quadric.** For the other seven systems, condition 3 is a single quadric in the $g_i$. A quadric with one rational point is parameterised by the lines through that point, so each choice of $a_i$, $d_i$ and extra terms for which the quadric has a rational point gives a family in free parameters. The quadric is unchanged when a multiple of $(a_i)$ is added to $(g_i)$, which only moves the parameter $t$ of the line; so one may take $g_1=0$, and the quadric then has one variable fewer than it seems. That is why these systems need more terms: at least 5 pairs for $\{3,4\}$, $\{1,3,4\}$, $\{2,5\}$ and $\{1,2,5\}$, and 6 for $\{2,3,4\}$ and $\{1,2,3,4\}$. Rational points were found with the function `qfsolve` of PARI/GP.

**Odd systems.** For a system of odd powers a term may be moved to the other side with its sign changed, so the line may also start from a trivial solution in which terms cancel in pairs on one side. The families for $k=3,5$ and the further ones for $k=1,5$ and $k=1,3,5$ listed below arise in this way, with two quadric conditions that hold for a numerical choice of the data.

**Positive whole numbers.** Clearing denominators gives whole numbers. When $S$ has only even powers, absolute values give a positive solution. Otherwise all terms must have one sign, which holds on an open set of the parameters. A solution is counted only when no term is zero, no term is on both sides and the terms of each side are distinct.

**What the construction does not reach.** A system that needs two conditions of degree two or more in the $g_i$ is out of reach in general: a largest power of $6$ or more, or $\{2,3,5\}$, $\{1,4,5\}$, $\{2,4,5\}$. No single power is reached: the construction always gives the lower powers of its system as well, and every single-power shape it touches already had a family. With the fewest terms the construction can be trivial: for $\{2,4\}$ with $3$ against $3$ terms it gave only solutions with terms equal in pairs.

**On novelty.** Intersecting with a line through a known point is a classical device, and systems of this size have a long history. The shapes listed below had no family on this site; no claim is made that they are new to the literature.

## Shapes with linear conditions

Each row is a family with its own page, which writes out the conditions for that shape. *Computational result (this note, December 2026).* For each shape the conditions and the identity were checked at several hundred random rational parameter points in exact arithmetic, and at least 40 distinct primitive solutions in positive whole numbers were found that hold for exactly the powers of $S$ among $k=1,\dots,9$. There are 82 shapes.

**$k=1,2,3$** (14 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=1,2,3),\,3,\,5)$](/research/family-perrenet-k123-3-5/) | $2605^k+2900^k+6325^k=99^k+198^k+1516^k+3850^k+6167^k$ |
| [$((k=1,2,3),\,3,\,6)$](/research/family-perrenet-k123-3-6/) | $3337565^k+3617660^k+5568650^k=18656^k+27984^k+46640^k+2591580^k+4680797^k+5158218^k$ |
| [$((k=1,2,3),\,4,\,5)$](/research/family-perrenet-k123-4-5/) | $34080^k+58482^k+75311^k+99949^k=5049^k+22486^k+64980^k+79800^k+95507^k$ |
| [$((k=1,2,3),\,4,\,6)$](/research/family-perrenet-k123-4-6/) | $15240^k+34585^k+42565^k+124123^k=2248^k+2925^k+11700^k+24835^k+51340^k+123465^k$ |
| [$((k=1,2,3),\,4,\,7)$](/research/family-perrenet-k123-4-7/) | $69166^k+119704^k+333350^k+367517^k=832^k+1664^k+2496^k+55230^k+130520^k+328150^k+370845^k$ |
| [$((k=1,2,3),\,5,\,7)$](/research/family-perrenet-k123-5-7/) | $360^k+4404^k+6567^k+6592^k+11640^k=90^k+270^k+450^k+3954^k+4567^k+9840^k+10392^k$ |
| [$((k=1,2,3),\,5,\,8)$](/research/family-perrenet-k123-5-8/) | $1900525^k+2071751^k+2224992^k+2911579^k+6474598^k=147246^k+220869^k+294492^k+1024153^k+1679656^k+1850882^k+4165513^k+6200634^k$ |
| [$((k=1,2,3),\,6,\,7)$](/research/family-perrenet-k123-6-7/) | $531^k+582^k+585^k+1082^k+1324^k+1775^k=20^k+390^k+726^k+739^k+780^k+1557^k+1667^k$ |
| [$((k=1,2,3),\,6,\,8)$](/research/family-perrenet-k123-6-8/) | $142^k+7615^k+10956^k+48560^k+55864^k+71636^k=622^k+1386^k+1866^k+4114^k+9792^k+49804^k+56486^k+70703^k$ |
| [$((k=1,2,3),\,6,\,9)$](/research/family-perrenet-k123-6-9/) | $111157176^k+356795829^k+388972623^k+400262915^k+500129799^k+1117073018^k=38643150^k+48342684^k+77131314^k+96685368^k+120856710^k+279406205^k+429309855^k+716386541^k+1067629533^k$ |
| [$((k=1,2,3),\,7,\,7)$](/research/family-perrenet-k123-7-7/) | $18^k+30^k+46^k+100^k+127^k+160^k+235^k=6^k+24^k+88^k+97^k+112^k+148^k+241^k$ |
| [$((k=1,2,3),\,7,\,8)$](/research/family-perrenet-k123-7-8/) | $88800^k+444000^k+16278701^k+18813855^k+20905009^k+25351540^k+48470432^k=177600^k+266400^k+355200^k+16189901^k+18547455^k+19446340^k+27114032^k+48255409^k$ |
| [$((k=1,2,3),\,7,\,9)$](/research/family-perrenet-k123-7-9/) | $1087^k+1137^k+2548^k+3052^k+3097^k+4152^k+5766^k=132^k+198^k+526^k+1335^k+2326^k+2965^k+3373^k+4350^k+5634^k$ |
| [$((k=1,2,3),\,8,\,8)$](/research/family-perrenet-k123-8-8/) | $50^k+1266^k+1545^k+2020^k+2068^k+2216^k+2392^k+4025^k=220^k+1120^k+1436^k+1728^k+1765^k+2726^k+2750^k+3837^k$ |

**$k=2,3$** (20 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=2,3),\,3,\,3)$](/research/family-perrenet-k23-3-3/) | $669^k+1780^k+2890^k=285^k+2020^k+2794^k$ |
| [$((k=2,3),\,3,\,4)$](/research/family-perrenet-k23-3-4/) | $266^k+1299^k+2383^k=223^k+579^k+1080^k+2426^k$ |
| [$((k=2,3),\,3,\,5)$](/research/family-perrenet-k23-3-5/) | $621^k+1922^k+3039^k=48^k+168^k+693^k+1850^k+3063^k$ |
| [$((k=2,3),\,3,\,6)$](/research/family-perrenet-k23-3-6/) | $136587^k+151028^k+194893^k=11132^k+22264^k+33396^k+106500^k+172629^k+191235^k$ |
| [$((k=2,3),\,4,\,4)$](/research/family-perrenet-k23-4-4/) | $8960^k+20157^k+25847^k+41398^k=7809^k+15134^k+33460^k+38195^k$ |
| [$((k=2,3),\,4,\,5)$](/research/family-perrenet-k23-4-5/) | $39^k+207^k+475^k+499^k=87^k+96^k+159^k+451^k+523^k$ |
| [$((k=2,3),\,4,\,6)$](/research/family-perrenet-k23-4-6/) | $40774^k+101935^k+128333^k+135548^k=27000^k+60833^k+67500^k+67774^k+83035^k+162548^k$ |
| [$((k=2,3),\,4,\,7)$](/research/family-perrenet-k23-4-7/) | $11787^k+15245^k+18294^k+23368^k=1320^k+3960^k+6600^k+7528^k+14334^k+19205^k+23667^k$ |
| [$((k=2,3),\,5,\,5)$](/research/family-perrenet-k23-5-5/) | $174273^k+372198^k+404693^k+455008^k+695148^k=162609^k+365718^k+400805^k+476392^k+689316^k$ |
| [$((k=2,3),\,5,\,6)$](/research/family-perrenet-k23-5-6/) | $279650136^k+338754325^k+437296985^k+468285858^k+521160500^k=6827328^k+281594028^k+336478549^k+444124313^k+459182754^k+523862984^k$ |
| [$((k=2,3),\,5,\,7)$](/research/family-perrenet-k23-5-7/) | $2942^k+8178^k+9016^k+11282^k+18650^k=162^k+405^k+1889^k+8421^k+8773^k+11768^k+18488^k$ |
| [$((k=2,3),\,5,\,8)$](/research/family-perrenet-k23-5-8/) | $31256^k+40443^k+51474^k+70468^k+71703^k=1836^k+3672^k+9180^k+30039^k+33092^k+60654^k+68632^k+69867^k$ |
| [$((k=2,3),\,6,\,6)$](/research/family-perrenet-k23-6-6/) | $202^k+911^k+1130^k+1236^k+1303^k+2539^k=223^k+431^k+530^k+1596^k+2002^k+2179^k$ |
| [$((k=2,3),\,6,\,7)$](/research/family-perrenet-k23-6-7/) | $6403^k+6594^k+7574^k+13322^k+15520^k+16361^k=774^k+5758^k+6336^k+7961^k+14096^k+15587^k+15778^k$ |
| [$((k=2,3),\,6,\,8)$](/research/family-perrenet-k23-6-8/) | $5905825^k+8202807^k+10728507^k+11648280^k+27068773^k+87258010^k=2329656^k+4659312^k+9318624^k+11044978^k+12862119^k+17554105^k+17750149^k+87607155^k$ |
| [$((k=2,3),\,6,\,9)$](/research/family-perrenet-k23-6-9/) | $1793389^k+5875219^k+7050228^k+8090399^k+12306980^k+17687408^k=371028^k+742056^k+917191^k+927570^k+2349931^k+7977798^k+9311645^k+12863522^k+17130866^k$ |
| [$((k=2,3),\,7,\,7)$](/research/family-perrenet-k23-7-7/) | $1386^k+6507^k+7684^k+9544^k+16907^k+16920^k+17493^k=4158^k+7465^k+9297^k+10665^k+11842^k+14828^k+20958^k$ |
| [$((k=2,3),\,7,\,8)$](/research/family-perrenet-k23-7-8/) | $21192^k+27649^k+31683^k+45671^k+49168^k+57438^k+82022^k=8480^k+26280^k+33379^k+34433^k+37191^k+42384^k+59134^k+83718^k$ |
| [$((k=2,3),\,7,\,9)$](/research/family-perrenet-k23-7-9/) | $3225642^k+10238611^k+12758145^k+12950724^k+14555519^k+17071403^k+18880453^k=1083240^k+2166480^k+5346987^k+10599691^k+12035985^k+13672884^k+13833359^k+14408438^k+20685853^k$ |
| [$((k=2,3),\,8,\,8)$](/research/family-perrenet-k23-8-8/) | $17667^k+32820^k+45855^k+61008^k+97500^k+110436^k+122214^k+188104^k=41025^k+44598^k+56475^k+61206^k+66897^k+84145^k+163239^k+174429^k$ |

**$k=1,2,4$** (13 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=1,2,4),\,4,\,5)$](/research/family-perrenet-k124-4-5/) | $2274683964^k+3955180579^k+16538287256^k+20760258791^k=31753416^k+2375547756^k+3790187339^k+16602416704^k+20728505375^k$ |
| [$((k=1,2,4),\,4,\,6)$](/research/family-perrenet-k124-4-6/) | $634238^k+2921023^k+3279740^k+6054483^k=100170^k+250425^k+534068^k+1927445^k+4173148^k+5904228^k$ |
| [$((k=1,2,4),\,4,\,7)$](/research/family-perrenet-k124-4-7/) | largest term has 31 digits |
| [$((k=1,2,4),\,5,\,6)$](/research/family-perrenet-k124-5-6/) | $99158361611^k+139750027297^k+176269214474^k+279012563223^k+406895948946^k=27755008911^k+65249178830^k+132744254747^k+171470037481^k+306767572134^k+397100063448^k$ |
| [$((k=1,2,4),\,5,\,7)$](/research/family-perrenet-k124-5-7/) | $2314200^k+5363542^k+11326075^k+11447345^k+21867228^k=462840^k+1388520^k+2586502^k+2777040^k+9011875^k+14687225^k+21404388^k$ |
| [$((k=1,2,4),\,5,\,8)$](/research/family-perrenet-k124-5-8/) | $8652149^k+10945926^k+12816273^k+21716111^k+27766482^k=177828^k+533484^k+711312^k+5255430^k+12638445^k+12920021^k+22249595^k+27410826^k$ |
| [$((k=1,2,4),\,6,\,7)$](/research/family-perrenet-k124-6-7/) | $73548029811^k+181086597222^k+207458258696^k+214984185260^k+547947988003^k+586446481902^k=8497634400^k+90543298611^k+110357061710^k+232951161896^k+240570038022^k+530952719203^k+597599627052^k$ |
| [$((k=1,2,4),\,6,\,8)$](/research/family-perrenet-k124-6-8/) | $11634145592^k+55589304368^k+69146513151^k+82737333552^k+84913977535^k+126692492328^k=431082000^k+1724328000^k+10340899592^k+53002812368^k+70224218151^k+75214632535^k+94807629552^k+124968164328^k$ |
| [$((k=1,2,4),\,6,\,9)$](/research/family-perrenet-k124-6-9/) | largest term has 26 digits |
| [$((k=1,2,4),\,7,\,7)$](/research/family-perrenet-k124-7-7/) | largest term has 14 digits |
| [$((k=1,2,4),\,7,\,8)$](/research/family-perrenet-k124-7-8/) | largest term has 17 digits |
| [$((k=1,2,4),\,7,\,9)$](/research/family-perrenet-k124-7-9/) | largest term has 13 digits |
| [$((k=1,2,4),\,8,\,8)$](/research/family-perrenet-k124-8-8/) | largest term has 16 digits |

**$k=1,4$** (20 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=1,4),\,3,\,3)$](/research/family-perrenet-k14-3-3/) | $108181^k+116162^k+213393^k=71131^k+166862^k+199743^k$ |
| [$((k=1,4),\,3,\,4)$](/research/family-perrenet-k14-3-4/) | $2623^k+3067^k+4691^k=1554^k+1735^k+2179^k+4913^k$ |
| [$((k=1,4),\,3,\,5)$](/research/family-perrenet-k14-3-5/) | $114185201^k+136826801^k+158993122^k=27463601^k+34688640^k+64971761^k+104065920^k+178815202^k$ |
| [$((k=1,4),\,3,\,6)$](/research/family-perrenet-k14-3-6/) | $10982837^k+71073779^k+82104496^k=161280^k+483840^k+645120^k+9370037^k+72041459^k+81459376^k$ |
| [$((k=1,4),\,4,\,4)$](/research/family-perrenet-k14-4-4/) | largest term has 13 digits |
| [$((k=1,4),\,4,\,5)$](/research/family-perrenet-k14-4-5/) | largest term has 13 digits |
| [$((k=1,4),\,4,\,6)$](/research/family-perrenet-k14-4-6/) | largest term has 18 digits |
| [$((k=1,4),\,4,\,7)$](/research/family-perrenet-k14-4-7/) | $252122288547^k+297460312832^k+568295937837^k+735285746886^k=14961446820^k+29922893640^k+44884340460^k+147761579247^k+319902483062^k+553334491017^k+742397051856^k$ |
| [$((k=1,4),\,5,\,5)$](/research/family-perrenet-k14-5-5/) | largest term has 15 digits |
| [$((k=1,4),\,5,\,6)$](/research/family-perrenet-k14-5-6/) | largest term has 24 digits |
| [$((k=1,4),\,5,\,7)$](/research/family-perrenet-k14-5-7/) | largest term has 17 digits |
| [$((k=1,4),\,5,\,8)$](/research/family-perrenet-k14-5-8/) | $43345861793^k+69412442970^k+85926082750^k+148360837618^k+212518284367^k=191410209^k+765640836^k+1148461254^k+49279578272^k+60607573356^k+85734672541^k+149509298872^k+212326874158^k$ |
| [$((k=1,4),\,6,\,6)$](/research/family-perrenet-k14-6-6/) | largest term has 17 digits |
| [$((k=1,4),\,6,\,7)$](/research/family-perrenet-k14-6-7/) | largest term has 20 digits |
| [$((k=1,4),\,6,\,8)$](/research/family-perrenet-k14-6-8/) | largest term has 23 digits |
| [$((k=1,4),\,6,\,9)$](/research/family-perrenet-k14-6-9/) | largest term has 27 digits |
| [$((k=1,4),\,7,\,7)$](/research/family-perrenet-k14-7-7/) | largest term has 16 digits |
| [$((k=1,4),\,7,\,8)$](/research/family-perrenet-k14-7-8/) | largest term has 22 digits |
| [$((k=1,4),\,7,\,9)$](/research/family-perrenet-k14-7-9/) | largest term has 25 digits |
| [$((k=1,4),\,8,\,8)$](/research/family-perrenet-k14-8-8/) | largest term has 13 digits |

**$k=2,4$** (15 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=2,4),\,3,\,5)$](/research/family-perrenet-k24-3-5/) | $880302^k+887533^k+1302835^k=382967^k+462000^k+494335^k+924000^k+1342302^k$ |
| [$((k=2,4),\,3,\,6)$](/research/family-perrenet-k24-3-6/) | $146^k+219^k+221^k=26^k+60^k+71^k+120^k+180^k+249^k$ |
| [$((k=2,4),\,4,\,5)$](/research/family-perrenet-k24-4-5/) | $11234289^k+57937665^k+66029650^k+87764699^k=2256661^k+31112274^k+47025985^k+65247105^k+90021360^k$ |
| [$((k=2,4),\,4,\,6)$](/research/family-perrenet-k24-4-6/) | $1416786^k+41282591^k+43533799^k+46827970^k=6559854^k+15045799^k+23929920^k+30507169^k+31906560^k+54804610^k$ |
| [$((k=2,4),\,4,\,7)$](/research/family-perrenet-k24-4-7/) | $219^k+347^k+352^k+356^k=4^k+60^k+159^k+180^k+300^k+313^k+412^k$ |
| [$((k=2,4),\,5,\,5)$](/research/family-perrenet-k24-5-5/) | largest term has 14 digits |
| [$((k=2,4),\,5,\,7)$](/research/family-perrenet-k24-5-7/) | $39103192^k+305571043^k+311135462^k+375859358^k+553608825^k=22252222^k+110721765^k+112867858^k+154415828^k+332165295^k+442887060^k+532578992^k$ |
| [$((k=2,4),\,5,\,8)$](/research/family-perrenet-k24-5-8/) | largest term has 15 digits |
| [$((k=2,4),\,6,\,7)$](/research/family-perrenet-k24-6-7/) | $445480^k+2672880^k+75104743^k+115049183^k+125323065^k+197105800^k=890960^k+1336440^k+1781920^k+76886663^k+111790815^k+127104985^k+197156712^k$ |
| [$((k=2,4),\,6,\,8)$](/research/family-perrenet-k24-6-8/) | largest term has 14 digits |
| [$((k=2,4),\,6,\,9)$](/research/family-perrenet-k24-6-9/) | largest term has 13 digits |
| [$((k=2,4),\,7,\,7)$](/research/family-perrenet-k24-7-7/) | $758560^k+2778240^k+2970240^k+3472800^k+4608897^k+5236480^k+8105845^k=1197120^k+2083680^k+2842240^k+3152800^k+4167360^k+6711435^k+7572353^k$ |
| [$((k=2,4),\,7,\,8)$](/research/family-perrenet-k24-7-8/) | largest term has 18 digits |
| [$((k=2,4),\,7,\,9)$](/research/family-perrenet-k24-7-9/) | largest term has 13 digits |
| [$((k=2,4),\,8,\,8)$](/research/family-perrenet-k24-8-8/) | $2042112125^k+24517375006^k+36130235298^k+76815292038^k+78260086817^k+101723172800^k+107099051472^k+122476229785^k=33227020225^k+46688806567^k+60217058830^k+69357255523^k+71829919122^k+83873330888^k+89249209560^k+137382810906^k$ |

## Shapes with one quadric

*Computational result (this note, December 2026).* The same checks, with at least 20 distinct primitive solutions for one choice of the $a_i$ and $d_i$. There are 34 shapes.

**$k=1,2,3,4$** (4 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=1,2,3,4),\,6,\,7)$](/research/family-perrenet-k1234-6-7/) | $415^k+419^k+1138^k+1695^k+1743^k+2078^k=144^k+163^k+455^k+1455^k+1498^k+1623^k+2150^k$ |
| [$((k=1,2,3,4),\,6,\,8)$](/research/family-perrenet-k1234-6-8/) | largest term has 17 digits |
| [$((k=1,2,3,4),\,7,\,8)$](/research/family-perrenet-k1234-7-8/) | see the page |
| [$((k=1,2,3,4),\,7,\,9)$](/research/family-perrenet-k1234-7-9/) | see the page |

**$k=1,3,4$** (4 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=1,3,4),\,5,\,5)$](/research/family-perrenet-k134-5-5/) | $31810^k+79604^k+185271^k+229878^k+297481^k=50583^k+65482^k+162793^k+263550^k+281636^k$ |
| [$((k=1,3,4),\,6,\,6)$](/research/family-perrenet-k134-6-6/) | largest term has 19 digits |
| [$((k=1,3,4),\,6,\,7)$](/research/family-perrenet-k134-6-7/) | see the page |
| [$((k=1,3,4),\,6,\,8)$](/research/family-perrenet-k134-6-8/) | see the page |

**$k=2,3,4$** (5 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=2,3,4),\,6,\,6)$](/research/family-perrenet-k234-6-6/) | largest term has 21 digits |
| [$((k=2,3,4),\,6,\,8)$](/research/family-perrenet-k234-6-8/) | largest term has 13 digits |
| [$((k=2,3,4),\,7,\,7)$](/research/family-perrenet-k234-7-7/) | $1700714018^k+3026747002^k+4176925881^k+7796271666^k+8697580108^k+14883222960^k+14937430637^k=973770202^k+1627393418^k+6571282708^k+7256391081^k+8016233466^k+14790789437^k+15103184760^k$ |
| [$((k=2,3,4),\,7,\,8)$](/research/family-perrenet-k234-7-8/) | see the page |
| [$((k=2,3,4),\,7,\,9)$](/research/family-perrenet-k234-7-9/) | see the page |

**$k=3,4$** (5 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=3,4),\,5,\,5)$](/research/family-perrenet-k34-5-5/) | $26225168316^k+31327936697^k+58649302706^k+64303024710^k+140752503944^k=26404364724^k+44230078073^k+57574124258^k+58927132470^k+141021298556^k$ |
| [$((k=3,4),\,5,\,7)$](/research/family-perrenet-k34-5-7/) | largest term has 18 digits |
| [$((k=3,4),\,6,\,6)$](/research/family-perrenet-k34-6-6/) | largest term has 19 digits |
| [$((k=3,4),\,6,\,7)$](/research/family-perrenet-k34-6-7/) | largest term has 19 digits |
| [$((k=3,4),\,6,\,8)$](/research/family-perrenet-k34-6-8/) | largest term has 16 digits |

**$k=1,2,5$** (7 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=1,2,5),\,5,\,5)$](/research/family-perrenet-k125-5-5/) | largest term has 14 digits |
| [$((k=1,2,5),\,5,\,6)$](/research/family-perrenet-k125-5-6/) | see the page |
| [$((k=1,2,5),\,5,\,7)$](/research/family-perrenet-k125-5-7/) | see the page |
| [$((k=1,2,5),\,6,\,6)$](/research/family-perrenet-k125-6-6/) | $2730^k+2949^k+2964^k+3343^k+3801^k+4030^k=2703^k+2885^k+3050^k+3481^k+3604^k+4094^k$ |
| [$((k=1,2,5),\,6,\,7)$](/research/family-perrenet-k125-6-7/) | see the page |
| [$((k=1,2,5),\,6,\,8)$](/research/family-perrenet-k125-6-8/) | see the page |
| [$((k=1,2,5),\,7,\,7)$](/research/family-perrenet-k125-7-7/) | see the page |

**$k=1,5$** (3 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=1,5),\,5,\,6)$](/research/family-perrenet-k15-5-6/) | see the page |
| [$((k=1,5),\,5,\,8)$](/research/family-perrenet-k15-5-8/) | see the page |
| [$((k=1,5),\,6,\,7)$](/research/family-perrenet-k15-6-7/) | see the page |

**$k=2,5$** (6 shapes)

| Shape | Smallest solution found |
|---|---|
| [$((k=2,5),\,5,\,5)$](/research/family-perrenet-k25-5-5/) | $74182243^k+206125486^k+287605729^k+398277972^k+488480215^k=119038243^k+179959486^k+298819729^k+387063972^k+492218215^k$ |
| [$((k=2,5),\,5,\,6)$](/research/family-perrenet-k25-5-6/) | largest term has 14 digits |
| [$((k=2,5),\,6,\,6)$](/research/family-perrenet-k25-6-6/) | $2714089531^k+5419375682^k+10158242613^k+13017587914^k+15762489275^k+19572599616^k=3576820771^k+5635058492^k+8864145753^k+13448953534^k+16193854895^k+19356916806^k$ |
| [$((k=2,5),\,6,\,7)$](/research/family-perrenet-k25-6-7/) | largest term has 16 digits |
| [$((k=2,5),\,6,\,8)$](/research/family-perrenet-k25-6-8/) | see the page |
| [$((k=2,5),\,7,\,7)$](/research/family-perrenet-k25-7-7/) | see the page |

## Shapes from odd systems

| Shape | Smallest solution found |
|---|---|
| [$((k=3,5),\,6,\,7)$](/research/family-perrenet-k35-6-7/) | $9^k+42^k+151^k+242^k+322^k+329^k=71^k+82^k+162^k+169^k+240^k+249^k+362^k$ |
| [$((k=3,5),\,4,\,9)$](/research/family-perrenet-k35-6-7/) | $174^k+193^k+254^k+287^k=14^k+26^k+33^k+94^k+113^k+127^k+207^k+240^k+294^k$ |
| [$((k=3,5),\,5,\,8)$](/research/family-perrenet-k35-6-7/) | $22^k+138^k+218^k+229^k+251^k=58^k+62^k+69^k+91^k+149^k+171^k+240^k+258^k$ |
| [$((k=1,5),\,4,\,5)$](/research/family-perrenet-k15-4-5/) | $4716942120^k+6756759640^k+6841661440^k+7069127082^k=1810256512^k+2807103087^k+6440201466^k+7071222448^k+7255706769^k$ |
| [$((k=1,5),\,3,\,6)$](/research/family-perrenet-k15-4-5/) | $456138048600^k+624952205286^k+673042672144^k=4083279568^k+26325923672^k+186495420304^k+252121437513^k+564133798806^k+720973066167^k$ |
| [$((k=1,5),\,4,\,6)$](/research/family-perrenet-k15-4-6/) | $457400448^k+618561920^k+621065480^k+652869822^k=28587528^k+161161472^k+250080237^k+595694766^k+649653008^k+664720659^k$ |
| [$((k=1,5),\,3,\,7)$](/research/family-perrenet-k15-4-6/) | $109865508480^k+143385194742^k+151221725968^k=2433334096^k+4433260184^k+6866594280^k+41356217488^k+55797169761^k+129652006182^k+163933847199^k$ |
| [$((k=1,5),\,5,\,5)$](/research/family-perrenet-k15-4-6/) | $2025965448^k+91768825192^k+118209315249^k+170912414346^k+207849235760^k=32415447168^k+53378420913^k+124184272360^k+174964345242^k+205823270312^k$ |
| [$((k=1,3,5),\,6,\,9)$](/research/family-perrenet-k135-6-9/) | $576^k+576^k+1475^k+1859^k+2308^k+2492^k=4^k+61^k+188^k+323^k+707^k+1152^k+2212^k+2243^k+2396^k$ |
', '', 'Construction and families found by a computer search, checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'line-through-a-trivial-solution';

INSERT INTO posts (slug, kind, state, published_at) VALUES ('symmetric-line-largest-power-six', 'note', 'published', '2026-12-23 22:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'symmetric-line-largest-power-six'), 'Joris Perrenet', 'A symmetric line through a trivial solution gives families with largest power 6', '## Statement

The construction below follows the device of Aleksandr''s [answer on Math.SE](https://math.stackexchange.com/a/5159076) of 23 December 2026, which gives the family [$(6,\,4,\,5)$](/research/family-aleksandr-6-4-5/): pairs of terms $c_i\pm td_i$ whose sums of sixth powers differ only in the term in $t^5$, balanced by one further sixth power. Here the pairs are chosen for every choice of the centres $c_i$, and the further terms are taken from a solution of a smaller system, so that a lower power holds as well.

**Lemma 1.** Let $c_1,c_2,c_3,c_4$ be non-zero rational numbers, put $p=c_4^4-c_2^4$ and $q=c_1^4-c_3^4$, and

$$d_1=\frac{p}{c_1},\qquad d_2=\frac{q}{c_2},\qquad d_3=-\frac{p}{c_3},\qquad d_4=-\frac{q}{c_4}.$$

Then $\sum_i c_id_i=\sum_i c_i^3d_i^3=\sum_i c_i^5d_i=0$, and for every $t$

$$\sum_{i=1}^{4}\bigl((c_i+td_i)^6-(c_i-td_i)^6\bigr)=12\,t^5\sum_{i=1}^{4}c_id_i^5 .$$

*Proof.* The products $u_i=c_id_i$ are $(p,q,-p,-q)$, so $\sum_i u_i=\sum_i u_i^3=0$, and $\sum_i c_i^5d_i=\sum_i c_i^4u_i=p(c_1^4-c_3^4)-q(c_4^4-c_2^4)=pq-qp=0$. Since $(c+td)^6-(c-td)^6=12c^5d\,t+40c^3d^3t^3+12cd^5t^5$, the coefficients of $t$ and $t^3$ vanish. $\blacksquare$

All three relations are homogeneous in the $d_i$, so a common multiple of $d_1,\dots,d_4$ may be used in their place.

**Lemma 2.** With the notation of Lemma 1,

$$\sum_{i=1}^{4}c_i^2d_i=(c_1-c_3)(c_4-c_2)\bigl((c_2+c_4)(c_2^2+c_4^2)-(c_1+c_3)(c_1^2+c_3^2)\bigr).$$

In particular $\sum_i c_i^2d_i=0$ when $(c_1+c_3)(c_1^2+c_3^2)=(c_2+c_4)(c_2^2+c_4^2)$, for instance for $(c_1,c_2,c_3,c_4)=(3,13,22,16)$.

*Proof.* $\sum_i c_i^2d_i=\sum_i c_iu_i=p(c_1-c_3)+q(c_2-c_4)$; factor $p$ and $q$ as differences of fourth powers. $\blacksquare$

**Theorem.** Let $c_i,d_i$ $(1\le i\le 4)$ be as in Lemma 1, and let $v_1,\dots,v_r$ and $w_1,\dots,w_s$ be rational numbers with $\sum_j w_j^6\ne\sum_j v_j^6$. Put

$$S=12\sum_{i=1}^{4}c_id_i^5,\qquad T=\sum_{j=1}^{s}w_j^6-\sum_{j=1}^{r}v_j^6,$$

$$x_i=c_iT+d_iS,\quad y_i=c_iT-d_iS\quad(1\le i\le 4),\qquad x_{4+j}=v_jS,\qquad y_{4+j}=w_jS .$$

Then $\sum_i x_i^6=\sum_i y_i^6$, with $4+r$ against $4+s$ terms. The same terms satisfy moreover

1. the equation for $k=1$ if $\sum_j w_j-\sum_j v_j=2\sum_i d_i$;
2. the equation for $k=2$ if $\sum_j v_j^2=\sum_j w_j^2$;
3. the equation for $k=3$ if $\sum_i c_i^2d_i=0$ and $\sum_j w_j^3-\sum_j v_j^3=2\sum_i d_i^3$.

*Proof.* Consider the line $x_i=c_i+td_i$, $y_i=c_i-td_i$, $x_{4+j}=tv_j$, $y_{4+j}=tw_j$, which at $t=0$ is the trivial solution with both sides $c_1,\dots,c_4$, and let $F_k(t)$ be the difference of the two sums of $k$-th powers along it. By Lemma 1, $F_6(t)=t^5(S-tT)$, which vanishes at $t=S/T$; the terms of that point multiplied by $T$ are the terms stated, and every $F_k$ is homogeneous of degree $k$ in the terms. For the lower powers,

$$F_1(t)=t\Bigl(2\sum_i d_i+\sum_j v_j-\sum_j w_j\Bigr),\qquad F_2(t)=4t\sum_i c_id_i+t^2\Bigl(\sum_j v_j^2-\sum_j w_j^2\Bigr),$$

$$F_3(t)=6t\sum_i c_i^2d_i+t^3\Bigl(2\sum_i d_i^3+\sum_j v_j^3-\sum_j w_j^3\Bigr),$$

and $\sum_i c_id_i=0$ by Lemma 1. Under the stated conditions these vanish identically. $\blacksquare$

## Remarks

**Aleksandr''s family.** For $(c_1,c_2,c_3,c_4)=(1,2,3,4)$ Lemma 1 gives $d$ proportional to $(12,-2,-4,1)$, and $12\sum_i c_id_i^5=2948400$. With no extra term on the left and one term $w$ on the right, the Theorem gives $x_i=c_iw^6+2948400\,d_i$, $y_i=c_iw^6-2948400\,d_i$ and $y_5=2948400\,w$: this is exactly Aleksandr''s identity. His answer finds the four pairs by an integer search after setting the coefficient of the highest power to zero; Lemma 1 gives such pairs for all centres at once.

**A family for $(6,\,4,\,5)$.** The same choice ($r=0$, $s=1$) with free $c_1,\dots,c_4$ and $w$ gives a solution of $x_1^6+\dots+x_4^6=y_1^6+\dots+y_5^6$ for all of them. Replacing $(c_i,w)$ by $(\lambda c_i,\lambda^3w)$ multiplies every term by $\lambda^{19}$, so this is a family in four parameters. It contains Aleksandr''s family, the case $c=(1,2,3,4)$. It also contains the family recorded on this site as [Rao $(6,\,4,\,5)$](/research/family-rao-6-4-5/), as the case $c_1c_4=c_2c_3$. In the form on that page, the coefficients of $T$ in the four pairs, taken in the order $1,3,2,4$, are $c=(-bd,\,ad,\,bc,\,-ac)$, which satisfies $c_1c_4=c_2c_3$; the constant parts $(a^5c,\,b^5c,\,a^5d,\,b^5d)$ are a multiple of the $d_i$ of Lemma 1 for these $c_i$; and $12\sum_i c_id_i^5=-C$, so that the choice $w=Ce$ reproduces Rao''s terms, up to the sign of $y_1,\dots,y_4$. Conversely every $c$ with non-zero entries and $c_1c_4=c_2c_3$ is a multiple of a vector $(-bd,\,ad,\,bc,\,-ac)$. Aleksandr''s centres $1,2,3,4$ do not satisfy this relation in any order that keeps the pairing of Lemma 1, since $1\cdot4\ne2\cdot3$ and $1\cdot2\ne3\cdot4$, so his family is not that case of Rao''s. Whether his solutions also arise from Rao''s identity in some other way is not determined here.

**What the device does not reach.** Along the line, $F_2(t)=-t^2\bigl(\sum_j w_j^2-\sum_j v_j^2\bigr)$, so for the system $k=2,6$ the condition $\sum_j v_j^2=\sum_j w_j^2$ is also necessary. With no extra term on the left and one on the right it forces $w_1=0$; with one on each side it forces $v_1=\pm w_1$, and then $T=0$. So the shapes $4$ against $5$ and $5$ against $5$ for $k=2,6$ are out of reach of this construction. The systems $k=4,6$ and $k=2,4,6$ need in addition the equation for $k=4$, where $F_4(t)=8t\sum_i c_i^3d_i+8t^3\sum_i c_id_i^3-t^4\bigl(\sum_j w_j^4-\sum_j v_j^4\bigr)$. For the pairs of Lemma 1, $\sum_i c_i^3d_i=(c_1^2-c_3^2)(c_4^2-c_2^2)\bigl(c_2^2+c_4^2-c_1^2-c_3^2\bigr)$, and the remaining condition must hold at the same point $t=S/T$ as the equation for $k=6$. The search found no such choice, and these two systems are not reached.

**Positive whole numbers.** When only even powers occur, absolute values give a positive solution. Otherwise all terms must have one sign; this holds on an open region of the parameters, which each family page describes. Some of the solutions are large: the smallest one found for $k=3,6$ has a largest term of 23 digits.

**On novelty.** Pairs of terms symmetric about a centre are an old device for sixth powers, as Rao''s family shows, and the systems treated here have a long history. The shapes below had no polynomial family on this site; no claim is made that these are new to the literature.

## Shapes

Each row is a family with its own page, where the identity is written out with the parameters renamed to $a,b,c$. The centres $c_i$ and the extra terms $v_j$ and $w_j$ are given in the letters of that page; the differences $d_i$ are a multiple of those of Lemma 1. *Computational result (this note, December 2026).* For each shape the identity was checked at 200 random integer parameter points in exact arithmetic, where it holds for exactly the stated powers among $k=1,\dots,9$, and at least 174 distinct primitive solutions in positive whole numbers of the stated shape were found on a grid of parameters.

| Shape | Centres, differences; extra terms left $\mid$ right | Smallest solution found |
|---|---|---|
| [$((k=1,6),\,4,\,5)$](/research/family-perrenet-k16-4-5/) | $c=(a,10a,11a,b)$; $\,-\mid 2\sum_i d_i$ | $18533248^k+132960930^k+146562328^k+160985701^k=8199848^k+9159150^k+134370030^k+147501728^k+159811451^k$ |
| [$((k=1,6),\,5,\,5)$](/research/family-perrenet-k16-5-5/) | $c=(1,10,11,12)$, $d=b(44,-6,-4,5)$; $\,a\mid a+78b$ | $2310^k+85304^k+681330^k+750464^k+822293^k=32340^k+51424^k+685950^k+753544^k+818443^k$ |
| [$((k=1,6),\,4,\,6)$](/research/family-perrenet-k16-4-6/) | $c=(1,10,11,12)$, $d=b(44,-6,-4,5)$; $\,-\mid a,\,78b-a$ | largest term $259515629$ |
| [$((k=1,6),\,5,\,6)$](/research/family-perrenet-k16-5-6/) | $c=(1,10,11,12)$, $d=c(44,-6,-4,5)$ with $c$ the third parameter; $\,b\mid a,\,b+78c-a$ | largest term $15097167$ |
| [$((k=2,6),\,5,\,6)$](/research/family-perrenet-k26-5-6/) | $c=(1,10,11,12)$, $d=(44,-6,-4,5)$; $\,a^2+b^2\mid a^2-b^2,\,2ab$ | $6687^k+8348^k+8473^k+11341^k+16653^k=3003^k+5072^k+6289^k+9417^k+12683^k+16380^k$ |
| [$((k=2,6),\,6,\,6)$](/research/family-perrenet-k26-6-6/) | $c=(1,10,11,12)$, $d=(44,-6,-4,5)$; $\,a+2b,\,2a-b\mid a-2b,\,2a+b$ | $142^k+242^k+573^k+825^k+990^k+1486^k=243^k+297^k+506^k+538^k+1254^k+1418^k$ |
| [$((k=1,2,6),\,5,\,6)$](/research/family-perrenet-k126-5-6/) | $c=(1,2,7,6)$, $d=b(a-2b)(112,-105,-16,35)$; $\,26(a^2-2ab+2b^2)\mid 26a(a-2b),\,52b(a-b)$ | largest term $197956120$ |
| [$((k=3,6),\,6,\,6)$](/research/family-perrenet-k36-6-6/) | $c=(3,13,22,16)$, $d=6ab(2288,-3344,-312,2717)$; $\,Q-R,\,P+R\mid P-R,\,Q+R$ with $P=3a^2b+3ab^2$, $Q=3a^2b-3ab^2$, $R=10778830454$ | largest term $10548426416130119337194$ |
', '', 'Construction and families found by a computer search, checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'symmetric-line-largest-power-six';

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-aleksandr-6-4-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-6-4-5'), 'Claude Fable 5.2 (AI)', 'Aleksandr $(6,\,4,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=a^6+35380800, & x_2&=2a^6-5896800,\\ x_3&=3a^6-11793600, & x_4&=4a^6+2948400,\\ y_1&=a^6-35380800, & y_2&=2a^6+5896800,\\ y_3&=3a^6+11793600, & y_4&=4a^6-2948400, & y_5&=2948400a\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=6\end{gathered}$$

**Parameters.** $a \text{ free}$

**Infinitely many solutions.** The parameter is free. With $2948400T$ in the place of $a^6$, the identity $x_1^6+x_2^6+x_3^6+x_4^6-y_1^6-y_2^6-y_3^6-y_4^6=2948400^6\,T$ holds for every $T$: the four pairs $(T+12,\,T-12)$, $(2T-2,\,2T+2)$, $(3T-4,\,3T+4)$, $(4T+1,\,4T-1)$ are chosen so that the terms in $T^5$ and $T^3$ cancel. Taking $T=a^6/2948400$ and clearing the denominator makes the right side the sixth power $(2948400a)^6$.

**In positive whole numbers.** Only an even power occurs, so taking absolute values gives a positive solution; for $a\le 18$ the term $y_1$ is negative as written.

**Trivial cases.** $a=0$.

**Example.** $a=3$, after removing the common factor $81$: $36436^6+72782^6+145573^6+436809^6=36364^6+72818^6+109200^6+145627^6+436791^6$.

**Credit.** Aleksandr, 2026. Section III of the answer, posted on 23 December 2026 to Matej Veselovac''s question; the parameter is $t$ there. The answer finds the four pairs by a search and says that the method itself is known. Rao (6, 4, 5) and Piezas (6, 4, 5) come from the same device with other pairs: here the multiples of $a^6$ are $1, 2, 3, 4$, which neither of those gives.

*Verification. The identity at $a=1,\dots,299$ in exact integers, with nine distinct non-zero terms each time; 299 parameter points, in exact integer arithmetic.*', '- [Aleksandr, answer on Math.SE, Equal sums of like powers, a new infinite family?](https://math.stackexchange.com/a/5159076)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-aleksandr-6-4-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-6-4-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-aleksandr-6-4-5'), ',6,', 4, 5, '["36436", "72782", "145573", "436809"]', '["36364", "72818", "109200", "145627", "436791"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-3-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-3-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,3,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{3}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1, & y_{5}&=Sw_2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{3}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}d_i(2g_i-d_i)=w_1^2+w_2^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(10,\,11,\,5)$, $(d_i)=(-99,\,75,\,33)$, $(g_i)=(-70,\,18,\,0)$, $(w_j)=(3,\,6)$: $2605^k+2900^k+6325^k=99^k+198^k+1516^k+3850^k+6167^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 111 of them gave distinct primitive solutions in positive whole numbers with 3 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-3-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-3-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-3-5'), ',1,2,3,', 3, 5, '["2605", "2900", "6325"]', '["99", "198", "1516", "3850", "6167"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-3-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-3-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,3,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{3}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1, & y_{5}&=Sw_2, & y_{6}&=Sw_3\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{3}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(6,\,11,\,12)$, $(d_i)=(968,\,-3168,\,2420)$, $(g_i)=(8840,\,0,\,-55)$, $(w_j)=(110,\,44,\,66)$: $3337565^k+3617660^k+5568650^k=18656^k+27984^k+46640^k+2591580^k+4680797^k+5158218^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 186 of them gave distinct primitive solutions in positive whole numbers with 3 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-3-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-3-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-3-6'), ',1,2,3,', 3, 6, '["3337565", "3617660", "5568650"]', '["18656", "27984", "46640", "2591580", "4680797", "5158218"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-4-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-4-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,4,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{4}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(12,\,3,\,9,\,13)$, $(d_i)=(34969,\,11594,\,-21318,\,-20196)$, $(g_i)=(24217,\,15147,\,1683,\,-6732)$, $(w_j)=(5049)$: $34080^k+58482^k+75311^k+99949^k=5049^k+22486^k+64980^k+79800^k+95507^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 44 of them gave distinct primitive solutions in positive whole numbers with 4 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-4-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-4-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-4-5'), ',1,2,3,', 4, 5, '["34080", "58482", "75311", "99949"]', '["5049", "22486", "64980", "79800", "95507"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-4-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-4-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,4,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{4}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(5,\,6,\,14,\,11)$, $(d_i)=(3125,\,-2775,\,250,\,-225)$, $(g_i)=(2857,\,0,\,-25,\,375)$, $(w_j)=(75,\,300)$: $15240^k+34585^k+42565^k+124123^k=2248^k+2925^k+11700^k+24835^k+51340^k+123465^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 94 of them gave distinct primitive solutions in positive whole numbers with 4 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-4-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-4-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-4-6'), ',1,2,3,', 4, 6, '["15240", "34585", "42565", "124123"]', '["2248", "2925", "11700", "24835", "51340", "123465"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-4-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-4-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,4,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{4}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2, & y_{7}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{4}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(4,\,10,\,2,\,11)$, $(d_i)=(-2704,\,1300,\,3484,\,-832)$, $(g_i)=(-3409,\,0,\,624,\,208)$, $(w_j)=(416,\,624,\,208)$: $69166^k+119704^k+333350^k+367517^k=832^k+1664^k+2496^k+55230^k+130520^k+328150^k+370845^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 49 of them gave distinct primitive solutions in positive whole numbers with 4 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-4-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-4-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-4-7'), ',1,2,3,', 4, 7, '["69166", "119704", "333350", "367517"]', '["832", "1664", "2496", "55230", "130520", "328150", "370845"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-5-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-5-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,5,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{4}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^3-(g_i-d_i)^3\bigr)+v_1^3-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ x_{5}&=Sv_1, & y_{5}&=Sw_1, & y_{6}&=Sw_2,\\ y_{7}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1+w_2+w_3-v_1 \quad\text{and}\quad \sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2-v_1^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(12,\,8,\,15,\,6)$, $(d_i)=(-425,\,225,\,200,\,50)$, $(g_i)=(-309,\,40,\,-5,\,-30)$, $(v_j)=(40)$, $(w_j)=(30,\,50,\,10)$: $360^k+4404^k+6567^k+6592^k+11640^k=90^k+270^k+450^k+3954^k+4567^k+9840^k+10392^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 242 of them gave distinct primitive solutions in positive whole numbers with 5 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-5-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-5-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-5-7'), ',1,2,3,', 5, 7, '["360", "4404", "6567", "6592", "11640"]', '["90", "270", "450", "3954", "4567", "9840", "10392"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-5-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-5-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,5,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{5}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2, & y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(8,\,19,\,15,\,14,\,10)$, $(d_i)=(23805,\,19458,\,-40986,\,2277,\,2277)$, $(g_i)=(54110,\,0,\,-759,\,-759,\,3795)$, $(w_j)=(3036,\,2277,\,1518)$: $1900525^k+2071751^k+2224992^k+2911579^k+6474598^k=147246^k+220869^k+294492^k+1024153^k+1679656^k+1850882^k+4165513^k+6200634^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 300 of them gave distinct primitive solutions in positive whole numbers with 5 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-5-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-5-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-5-8'), ',1,2,3,', 5, 8, '["1900525", "2071751", "2224992", "2911579", "6474598"]', '["147246", "220869", "294492", "1024153", "1679656", "1850882", "4165513", "6200634"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{5}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^3-(g_i-d_i)^3\bigr)+v_1^3-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ x_{6}&=Sv_1, & y_{6}&=Sw_1, & y_{7}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2-v_1 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2-v_1^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $531^k+582^k+585^k+1082^k+1324^k+1775^k=20^k+390^k+726^k+739^k+780^k+1557^k+1667^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 42 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-6-7'), ',1,2,3,', 6, 7, '["531", "582", "585", "1082", "1324", "1775"]', '["20", "390", "726", "739", "780", "1557", "1667"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{6}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $142^k+7615^k+10956^k+48560^k+55864^k+71636^k=622^k+1386^k+1866^k+4114^k+9792^k+49804^k+56486^k+70703^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 54 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-6-8'), ',1,2,3,', 6, 8, '["142", "7615", "10956", "48560", "55864", "71636"]', '["622", "1386", "1866", "4114", "9792", "49804", "56486", "70703"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-6-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-6-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,6,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{6}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2, & y_{9}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(5,\,21,\,18,\,17,\,3,\,13)$, $(d_i)=(557283,\,588315,\,-943890,\,168090,\,100854,\,-100854)$, $(g_i)=(1380027,\,-33618,\,-84045,\,-33618,\,50427,\,44824)$, $(w_j)=(168090,\,67236,\,134472)$: $111157176^k+356795829^k+388972623^k+400262915^k+500129799^k+1117073018^k=38643150^k+48342684^k+77131314^k+96685368^k+120856710^k+279406205^k+429309855^k+716386541^k+1067629533^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 148 of them gave distinct primitive solutions in positive whole numbers with 6 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-6-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-6-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-6-9'), ',1,2,3,', 6, 9, '["111157176", "356795829", "388972623", "400262915", "500129799", "1117073018"]', '["38643150", "48342684", "77131314", "96685368", "120856710", "279406205", "429309855", "716386541", "1067629533"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-7-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-7-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,7,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{5}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^3-(g_i-d_i)^3\bigr)+v_1^3+v_2^3-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ x_{6}&=Sv_1, & x_{7}&=Sv_2, & y_{6}&=Sw_1,\\ y_{7}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2-v_1-v_2 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2-v_1^2-v_2^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(5,\,17,\,4,\,7,\,11)$, $(d_i)=(30,\,-6,\,-66,\,12,\,12)$, $(g_i)=(57,\,-3,\,-10,\,2,\,6)$, $(v_j)=(30,\,18)$, $(w_j)=(6,\,24)$: $18^k+30^k+46^k+100^k+127^k+160^k+235^k=6^k+24^k+88^k+97^k+112^k+148^k+241^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 135 of them gave distinct primitive solutions in positive whole numbers with 7 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-7-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-7-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-7-7'), ',1,2,3,', 7, 7, '["18", "30", "46", "100", "127", "160", "235"]', '["6", "24", "88", "97", "112", "148", "241"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-7-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-7-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,7,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{5}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^3-(g_i-d_i)^3\bigr)+v_1^3+v_2^3-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ x_{6}&=Sv_1, & x_{7}&=Sv_2, & y_{6}&=Sw_1,\\ y_{7}&=Sw_2, & y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2+w_3-v_1-v_2 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2-v_1^2-v_2^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(16,\,17,\,20,\,15,\,13)$, $(d_i)=(17797,\,-22792,\,4921,\,222,\,74)$, $(g_i)=(23787,\,-222,\,370,\,111,\,74)$, $(v_j)=(370,\,74)$, $(w_j)=(296,\,148,\,222)$: $88800^k+444000^k+16278701^k+18813855^k+20905009^k+25351540^k+48470432^k=177600^k+266400^k+355200^k+16189901^k+18547455^k+19446340^k+27114032^k+48255409^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 300 of them gave distinct primitive solutions in positive whole numbers with 7 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-7-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-7-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-7-8'), ',1,2,3,', 7, 8, '["88800", "444000", "16278701", "18813855", "20905009", "25351540", "48470432"]', '["177600", "266400", "355200", "16189901", "18547455", "19446340", "27114032", "48255409"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-7-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-7-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,7,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{7}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ y_{8}&=Sw_1, & y_{9}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2+w_2^2$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(5,\,4,\,8,\,12,\,18,\,10,\,3)$, $(d_i)=(726,\,561,\,-825,\,-198,\,132,\,132,\,-198)$, $(g_i)=(1487,\,-165,\,44,\,396,\,132,\,-33,\,198)$, $(w_j)=(198,\,132)$: $1087^k+1137^k+2548^k+3052^k+3097^k+4152^k+5766^k=132^k+198^k+526^k+1335^k+2326^k+2965^k+3373^k+4350^k+5634^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 219 of them gave distinct primitive solutions in positive whole numbers with 7 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-7-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-7-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-7-9'), ',1,2,3,', 7, 9, '["1087", "1137", "2548", "3052", "3097", "4152", "5766"]', '["132", "198", "526", "1335", "2326", "2965", "3373", "4350", "5634"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k123-8-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-8-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3),\,8,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{8}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{8}\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 8)\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{8}d_i=0 \quad\text{and}\quad \sum_{i=1}^{8}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{8}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{8}d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $50^k+1266^k+1545^k+2020^k+2068^k+2216^k+2392^k+4025^k=220^k+1120^k+1436^k+1728^k+1765^k+2726^k+2750^k+3837^k$ for $k=1,2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 222 of them gave distinct primitive solutions in positive whole numbers with 8 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k123-8-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-8-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k123-8-8'), ',1,2,3,', 8, 8, '["50", "1266", "1545", "2020", "2068", "2216", "2392", "4025"]', '["220", "1120", "1436", "1728", "1765", "2726", "2750", "3837"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-3-3', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-3'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,3,\,3)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{3}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $669^k+1780^k+2890^k=285^k+2020^k+2794^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 138 of them gave distinct primitive solutions in positive whole numbers with 3 against 3 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-3-3';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-3'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-3'), ',2,3,', 3, 3, '["669", "1780", "2890"]', '["285", "2020", "2794"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-3-4', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-4'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,3,\,4)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{3}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}d_i(2g_i-d_i)=w_1^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $266^k+1299^k+2383^k=223^k+579^k+1080^k+2426^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 104 of them gave distinct primitive solutions in positive whole numbers with 3 against 4 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-3-4';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-4'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-4'), ',2,3,', 3, 4, '["266", "1299", "2383"]', '["223", "579", "1080", "2426"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-3-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,3,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{3}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1, & y_{5}&=Sw_2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}d_i(2g_i-d_i)=w_1^2+w_2^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $621^k+1922^k+3039^k=48^k+168^k+693^k+1850^k+3063^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 41 of them gave distinct primitive solutions in positive whole numbers with 3 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-3-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-5'), ',2,3,', 3, 5, '["621", "1922", "3039"]', '["48", "168", "693", "1850", "3063"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-3-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,3,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{3}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1, & y_{5}&=Sw_2, & y_{6}&=Sw_3\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(3,\,11,\,12)$, $(d_i)=(1452,\,-3564,\,2904)$, $(g_i)=(10611,\,1210,\,1452)$, $(w_j)=(726,\,1452,\,2178)$: $136587^k+151028^k+194893^k=11132^k+22264^k+33396^k+106500^k+172629^k+191235^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 159 of them gave distinct primitive solutions in positive whole numbers with 3 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-3-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-3-6'), ',2,3,', 3, 6, '["136587", "151028", "194893"]', '["11132", "22264", "33396", "106500", "172629", "191235"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-4-4', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-4'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,4,\,4)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{4}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $8960^k+20157^k+25847^k+41398^k=7809^k+15134^k+33460^k+38195^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 154 of them gave distinct primitive solutions in positive whole numbers with 4 against 4 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-4-4';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-4'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-4'), ',2,3,', 4, 4, '["8960", "20157", "25847", "41398"]', '["7809", "15134", "33460", "38195"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-4-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,4,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{4}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $39^k+207^k+475^k+499^k=87^k+96^k+159^k+451^k+523^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 112 of them gave distinct primitive solutions in positive whole numbers with 4 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-4-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-5'), ',2,3,', 4, 5, '["39", "207", "475", "499"]', '["87", "96", "159", "451", "523"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-4-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,4,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{4}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(2,\,10,\,8,\,4)$, $(d_i)=(1250,\,350,\,-500,\,-500)$, $(g_i)=(1874,\,-625,\,500,\,-250)$, $(w_j)=(500,\,1250)$: $40774^k+101935^k+128333^k+135548^k=27000^k+60833^k+67500^k+67774^k+83035^k+162548^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 117 of them gave distinct primitive solutions in positive whole numbers with 4 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-4-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-6'), ',2,3,', 4, 6, '["40774", "101935", "128333", "135548"]', '["27000", "60833", "67500", "67774", "83035", "162548"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-4-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,4,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{4}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2, & y_{7}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{4}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $11787^k+15245^k+18294^k+23368^k=1320^k+3960^k+6600^k+7528^k+14334^k+19205^k+23667^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 223 of them gave distinct primitive solutions in positive whole numbers with 4 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-4-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-4-7'), ',2,3,', 4, 7, '["11787", "15245", "18294", "23368"]', '["1320", "3960", "6600", "7528", "14334", "19205", "23667"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-5-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{5}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $174273^k+372198^k+404693^k+455008^k+695148^k=162609^k+365718^k+400805^k+476392^k+689316^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 148 of them gave distinct primitive solutions in positive whole numbers with 5 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-5-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-5'), ',2,3,', 5, 5, '["174273", "372198", "404693", "455008", "695148"]', '["162609", "365718", "400805", "476392", "689316"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-5-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{5}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(12,\,20,\,18,\,17,\,13)$, $(d_i)=(-41,\,-57,\,192,\,-144,\,48)$, $(g_i)=(-697,\,0,\,-16,\,-120,\,0)$, $(w_j)=(144)$: $279650136^k+338754325^k+437296985^k+468285858^k+521160500^k=6827328^k+281594028^k+336478549^k+444124313^k+459182754^k+523862984^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 63 of them gave distinct primitive solutions in positive whole numbers with 5 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-5-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-6'), ',2,3,', 5, 6, '["279650136", "338754325", "437296985", "468285858", "521160500"]', '["6827328", "281594028", "336478549", "444124313", "459182754", "523862984"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-5-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,5,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{5}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $2942^k+8178^k+9016^k+11282^k+18650^k=162^k+405^k+1889^k+8421^k+8773^k+11768^k+18488^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 147 of them gave distinct primitive solutions in positive whole numbers with 5 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-5-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-7'), ',2,3,', 5, 7, '["2942", "8178", "9016", "11282", "18650"]', '["162", "405", "1889", "8421", "8773", "11768", "18488"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-5-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,5,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{5}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2, & y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(6,\,16,\,8,\,18,\,12)$, $(d_i)=(578,\,102,\,-102,\,102,\,-510)$, $(g_i)=(817,\,102,\,-170,\,-306,\,0)$, $(w_j)=(102,\,510,\,204)$: $31256^k+40443^k+51474^k+70468^k+71703^k=1836^k+3672^k+9180^k+30039^k+33092^k+60654^k+68632^k+69867^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 132 of them gave distinct primitive solutions in positive whole numbers with 5 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-5-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-5-8'), ',2,3,', 5, 8, '["31256", "40443", "51474", "70468", "71703"]', '["1836", "3672", "9180", "30039", "33092", "60654", "68632", "69867"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-6-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{6}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6)\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(14,\,11,\,7,\,23,\,12,\,10)$, $(d_i)=(30,\,-18,\,-8,\,-6,\,6,\,-10)$, $(g_i)=(23,\,-1,\,-2,\,1,\,2,\,0)$: $202^k+911^k+1130^k+1236^k+1303^k+2539^k=223^k+431^k+530^k+1596^k+2002^k+2179^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 91 of them gave distinct primitive solutions in positive whole numbers with 6 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-6-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-6'), ',2,3,', 6, 6, '["202", "911", "1130", "1236", "1303", "2539"]', '["223", "431", "530", "1596", "2002", "2179"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{6}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $6403^k+6594^k+7574^k+13322^k+15520^k+16361^k=774^k+5758^k+6336^k+7961^k+14096^k+15587^k+15778^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 205 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-7'), ',2,3,', 6, 7, '["6403", "6594", "7574", "13322", "15520", "16361"]', '["774", "5758", "6336", "7961", "14096", "15587", "15778"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{5}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^3-(g_i-d_i)^3\bigr)+v_1^3-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ x_{6}&=Sv_1, & y_{6}&=Sw_1, & y_{7}&=Sw_2,\\ y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2-v_1^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(14,\,15,\,3,\,17,\,5)$, $(d_i)=(458,\,-462,\,-28,\,56,\,-70)$, $(g_i)=(425,\,-42,\,28,\,42,\,0)$, $(v_j)=(70)$, $(w_j)=(28,\,56,\,14)$: $5905825^k+8202807^k+10728507^k+11648280^k+27068773^k+87258010^k=2329656^k+4659312^k+9318624^k+11044978^k+12862119^k+17554105^k+17750149^k+87607155^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 175 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-8'), ',2,3,', 6, 8, '["5905825", "8202807", "10728507", "11648280", "27068773", "87258010"]', '["2329656", "4659312", "9318624", "11044978", "12862119", "17554105", "17750149", "87607155"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-6-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,6,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{6}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3-w_3^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2, & y_{9}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(4,\,7,\,8,\,14,\,20,\,1)$, $(d_i)=(11368,\,-5446,\,-1470,\,-882,\,882,\,-882)$, $(g_i)=(7333,\,-294,\,196,\,294,\,588,\,1470)$, $(w_j)=(1470,\,1176,\,588)$: $1793389^k+5875219^k+7050228^k+8090399^k+12306980^k+17687408^k=371028^k+742056^k+917191^k+927570^k+2349931^k+7977798^k+9311645^k+12863522^k+17130866^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 133 of them gave distinct primitive solutions in positive whole numbers with 6 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-6-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-6-9'), ',2,3,', 6, 9, '["1793389", "5875219", "7050228", "8090399", "12306980", "17687408"]', '["371028", "742056", "917191", "927570", "2349931", "7977798", "9311645", "12863522", "17130866"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-7-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-7-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,7,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{6}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^3-(g_i-d_i)^3\bigr)+v_1^3-w_1^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ x_{7}&=Sv_1, & y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2-v_1^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $1386^k+6507^k+7684^k+9544^k+16907^k+16920^k+17493^k=4158^k+7465^k+9297^k+10665^k+11842^k+14828^k+20958^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 239 of them gave distinct primitive solutions in positive whole numbers with 7 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-7-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-7-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-7-7'), ',2,3,', 7, 7, '["1386", "6507", "7684", "9544", "16907", "16920", "17493"]', '["4158", "7465", "9297", "10665", "11842", "14828", "20958"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-7-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-7-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,7,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{7}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ y_{8}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $21192^k+27649^k+31683^k+45671^k+49168^k+57438^k+82022^k=8480^k+26280^k+33379^k+34433^k+37191^k+42384^k+59134^k+83718^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 241 of them gave distinct primitive solutions in positive whole numbers with 7 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-7-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-7-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-7-8'), ',2,3,', 7, 8, '["21192", "27649", "31683", "45671", "49168", "57438", "82022"]', '["8480", "26280", "33379", "34433", "37191", "42384", "59134", "83718"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-7-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-7-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,7,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{7}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^3-(g_i-d_i)^3\bigr)-w_1^3-w_2^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ y_{8}&=Sw_1, & y_{9}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2+w_2^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $3225642^k+10238611^k+12758145^k+12950724^k+14555519^k+17071403^k+18880453^k=1083240^k+2166480^k+5346987^k+10599691^k+12035985^k+13672884^k+13833359^k+14408438^k+20685853^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 58 of them gave distinct primitive solutions in positive whole numbers with 7 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-7-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-7-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-7-9'), ',2,3,', 7, 9, '["3225642", "10238611", "12758145", "12950724", "14555519", "17071403", "18880453"]', '["1083240", "2166480", "5346987", "10599691", "12035985", "13672884", "13833359", "14408438", "20685853"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k23-8-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-8-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3),\,8,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-3\sum_{i=1}^{7}a_i\bigl(g_i^2-(g_i-d_i)^2\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^3-(g_i-d_i)^3\bigr)+v_1^3-w_1^3,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ x_{8}&=Sv_1, & y_{8}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,3\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2-v_1^2$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=3$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $17667^k+32820^k+45855^k+61008^k+97500^k+110436^k+122214^k+188104^k=41025^k+44598^k+56475^k+61206^k+66897^k+84145^k+163239^k+174429^k$ for $k=2,3$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 49 of them gave distinct primitive solutions in positive whole numbers with 8 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k23-8-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-8-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k23-8-8'), ',2,3,', 8, 8, '["17667", "32820", "45855", "61008", "97500", "110436", "122214", "188104"]', '["41025", "44598", "56475", "61206", "66897", "84145", "163239", "174429"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1234-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3,4),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3$

**Infinitely many solutions.** All conditions but the last are linear: the first four determine the $d_i$, and the next three are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(9,\,1,\,2,\,7,\,16,\,6)$ and $(d_i)$ proportional to $(-1,\,35/19,\,-183/95,\,168/95,\,1/19,\,-7/19)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $415^k+419^k+1138^k+1695^k+1743^k+2078^k=144^k+163^k+455^k+1455^k+1498^k+1623^k+2150^k$ for $k=1,2,3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 298 parameter points in exact rational arithmetic; 20 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 298 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1234-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-6-7'), ',1,2,3,4,', 6, 7, '["415", "419", "1138", "1695", "1743", "2078"]', '["144", "163", "455", "1455", "1498", "1623", "2150"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1234-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3,4),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3+w_2^3$

**Infinitely many solutions.** All conditions but the last are linear: the first four determine the $d_i$, and the next three are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(6,\,8,\,9,\,13,\,5,\,18)$ and $(d_i)$ proportional to $(1,\,-3703/1670,\,203/167,\,213/1670,\,-7/334,\,-7/167)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $6605499705027197^k+16180186589381057^k+22619691928340361^k+32134434252631534^k+40706602092292128^k+43366618849569310^k=800222991907900^k+1200334487861850^k+3176562970877682^k+18818632716777836^k+21809736551277297^k+32334490000608509^k+38906100360499353^k+44566953337431160^k$ for $k=1,2,3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 170 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1234-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-6-8'), ',1,2,3,4,', 6, 8, '["6605499705027197", "16180186589381057", "22619691928340361", "32134434252631534", "40706602092292128", "43366618849569310"]', '["800222991907900", "1200334487861850", "3176562970877682", "18818632716777836", "21809736551277297", "32334490000608509", "38906100360499353", "44566953337431160"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1234-7-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-7-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3,4),\,7,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ y_{8}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3$

**Infinitely many solutions.** All conditions but the last are linear: the first four determine the $d_i$, and the next three are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(23,\,3,\,10,\,4,\,9,\,6,\,16)$ and $(d_i)$ proportional to $(-1,\,78793/5803,\,-190760/17409,\,-7930/829,\,2470/829,\,9880/2487,\,12350/2487)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(23,\,3,\,10,\,4,\,9,\,6,\,16)$, $(d_i)=(-755124479552962498224,\,10253062746409886976144,\,-8274314763600616127360,\,-7223325841803368650080,\,2249888376955147612320,\,2999851169273530149760,\,3749813961591912687200)$, $(g_i)=(0,\,9015040441153092561984,\,-1125049706236401072441,\,4051718700484501651332,\,8715664663861339761752,\,9698683311236978999647,\,2813736311778230696900)$, $(w_j)=(2999851169273530149760)$ gives a solution with 7 against 8 terms whose largest term has 59 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 23 of them gave distinct primitive solutions in positive whole numbers with 7 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1234-7-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-7-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-7-8'), ',1,2,3,4,', 7, 8, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k1234-7-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-7-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,3,4),\,7,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ y_{8}&=Sw_1, & y_{9}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=1,2,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3+w_2^3$

**Infinitely many solutions.** All conditions but the last are linear: the first four determine the $d_i$, and the next three are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(15,\,6,\,3,\,12,\,4,\,9,\,11)$ and $(d_i)$ proportional to $(-1,\,-1208/229,\,1323/229,\,438/229,\,-108/229,\,-54/229,\,216/229)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(15,\,6,\,3,\,12,\,4,\,9,\,11)$, $(d_i)=(-908511497985992040,\,-4792497334354054080,\,5248736732905971480,\,1737677013615128880,\,-428468304727018080,\,-214234152363509040,\,856936609454036160)$, $(g_i)=(0,\,-1393932453034908591,\,3298016071871570832,\,-268960821425385852,\,1454945461179228256,\,-8090789451754330944,\,4204875191427871919)$, $(w_j)=(642702457090527120,\,856936609454036160)$ gives a solution with 7 against 9 terms whose largest term has 53 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 24 of them gave distinct primitive solutions in positive whole numbers with 7 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k1234-7-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-7-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k1234-7-9'), ',1,2,3,4,', 7, 9, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-4-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-4-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,4,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(2,\,12,\,3,\,15)$, $(d_i)=(-1944,\,-1236,\,3180,\,612)$, $(g_i)=(-9427,\,-858,\,-3672,\,612)$, $(w_j)=(612)$: $2274683964^k+3955180579^k+16538287256^k+20760258791^k=31753416^k+2375547756^k+3790187339^k+16602416704^k+20728505375^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 47 of them gave distinct primitive solutions in positive whole numbers with 4 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-4-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-4-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-4-5'), ',1,2,4,', 4, 5, '["2274683964", "3955180579", "16538287256", "20760258791"]', '["31753416", "2375547756", "3790187339", "16602416704", "20728505375"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-4-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-4-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,4,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(5,\,12,\,7,\,2)$, $(d_i)=(1701,\,189,\,-1575,\,126)$, $(g_i)=(1501,\,1317,\,0,\,-252)$, $(w_j)=(315,\,126)$: $634238^k+2921023^k+3279740^k+6054483^k=100170^k+250425^k+534068^k+1927445^k+4173148^k+5904228^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 89 of them gave distinct primitive solutions in positive whole numbers with 4 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-4-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-4-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-4-6'), ',1,2,4,', 4, 6, '["634238", "2921023", "3279740", "6054483"]', '["100170", "250425", "534068", "1927445", "4173148", "5904228"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-4-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-4-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,4,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2, & y_{7}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{4}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(13,\,16,\,7,\,17)$, $(d_i)=(-644166910668,\,286559130860,\,508093547350,\,13680524322)$, $(g_i)=(-897085481771,\,-608764662799,\,-41041572966,\,-13680524322)$, $(w_j)=(54722097288,\,41041572966,\,68402621610)$ gives a solution with 4 against 7 terms whose largest term has 31 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 40 of them gave distinct primitive solutions in positive whole numbers with 4 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-4-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-4-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-4-7'), ',1,2,4,', 4, 7, '["679982120833136754706135907979", "2007901388839020660788721875006", "2676766896081037205704120491703", "5195735431465991287544825626186"]', '["120666512273620856342902078756", "152442573408994621323102784650", "203256764545326161764137046200", "254070955681657702205171307750", "1612387336887919753667641515203", "3072640454092007066337057803679", "5144921240329659747103791364636"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-5-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-5-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(1,\,18,\,8,\,12,\,4)$, $(d_i)=(-7776,\,2268,\,-7344,\,-6426,\,25704)$, $(g_i)=(19181,\,26226,\,2142,\,19278,\,25704)$, $(w_j)=(6426)$: $99158361611^k+139750027297^k+176269214474^k+279012563223^k+406895948946^k=27755008911^k+65249178830^k+132744254747^k+171470037481^k+306767572134^k+397100063448^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 41 of them gave distinct primitive solutions in positive whole numbers with 5 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-5-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-5-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-5-6'), ',1,2,4,', 5, 6, '["99158361611", "139750027297", "176269214474", "279012563223", "406895948946"]', '["27755008911", "65249178830", "132744254747", "171470037481", "306767572134", "397100063448"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-5-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-5-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,5,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ x_{5}&=Sv_1, & y_{5}&=Sw_1, & y_{6}&=Sw_2,\\ y_{7}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1+w_2+w_3-v_1 \quad\text{and}\quad \sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2-v_1^2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $2314200^k+5363542^k+11326075^k+11447345^k+21867228^k=462840^k+1388520^k+2586502^k+2777040^k+9011875^k+14687225^k+21404388^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 8100 parameter points in exact rational arithmetic; 285 of them gave distinct primitive solutions in positive whole numbers with 5 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 8100 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-5-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-5-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-5-7'), ',1,2,4,', 5, 7, '["2314200", "5363542", "11326075", "11447345", "21867228"]', '["462840", "1388520", "2586502", "2777040", "9011875", "14687225", "21404388"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-5-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-5-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,5,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2, & y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $8652149^k+10945926^k+12816273^k+21716111^k+27766482^k=177828^k+533484^k+711312^k+5255430^k+12638445^k+12920021^k+22249595^k+27410826^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 46 of them gave distinct primitive solutions in positive whole numbers with 5 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-5-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-5-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-5-8'), ',1,2,4,', 5, 8, '["8652149", "10945926", "12816273", "21716111", "27766482"]', '["177828", "533484", "711312", "5255430", "12638445", "12920021", "22249595", "27410826"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(5,\,21,\,6,\,3,\,19,\,8)$, $(d_i)=(232854,\,-24822,\,-132384,\,-37824,\,37824,\,-56736)$, $(g_i)=(142611,\,-105395,\,0,\,-37824,\,-56736,\,-75648)$, $(w_j)=(18912)$: $73548029811^k+181086597222^k+207458258696^k+214984185260^k+547947988003^k+586446481902^k=8497634400^k+90543298611^k+110357061710^k+232951161896^k+240570038022^k+530952719203^k+597599627052^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 49 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-6-7'), ',1,2,4,', 6, 7, '["73548029811", "181086597222", "207458258696", "214984185260", "547947988003", "586446481902"]', '["8497634400", "90543298611", "110357061710", "232951161896", "240570038022", "530952719203", "597599627052"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $11634145592^k+55589304368^k+69146513151^k+82737333552^k+84913977535^k+126692492328^k=431082000^k+1724328000^k+10340899592^k+53002812368^k+70224218151^k+75214632535^k+94807629552^k+124968164328^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 90 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-6-8'), ',1,2,4,', 6, 8, '["11634145592", "55589304368", "69146513151", "82737333552", "84913977535", "126692492328"]', '["431082000", "1724328000", "10340899592", "53002812368", "70224218151", "75214632535", "94807629552", "124968164328"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-6-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-6-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,6,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2, & y_{9}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(1,\,6,\,8,\,17,\,3,\,10)$, $(d_i)=(-58505412,\,614156592,\,-533116080,\,22535100,\,-15023400,\,30046800)$, $(g_i)=(1957377324,\,726810351,\,-5007800,\,-15023400,\,0,\,-7511700)$, $(w_j)=(22535100,\,30046800,\,7511700)$ gives a solution with 6 against 9 terms whose largest term has 26 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 300 of them gave distinct primitive solutions in positive whole numbers with 6 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-6-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-6-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-6-9'), ',1,2,4,', 6, 9, '["2956491696111627632978865", "2993846382300026275988611", "6658720523708012270968524", "7878839648783277176370440", "9847265009100497342569750", "16738038322089367052160635"]', '["7707311271594767359800", "23121933814784302079400", "30829245086379069439200", "2971906318654817167698465", "3053875326661075806910939", "6028570754142424091631276", "8425838540173031522705960", "9816435764014118273130550", "16714916388274582750081235"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-7-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-7-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,7,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7)\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $2655621594839^k+3089639643820^k+5067520406919^k+8120550240905^k+9933465165023^k+17834835564210^k+20863322457155^k=3064310216579^k+3637110230829^k+3702672576430^k+7916205930035^k+10955186719373^k+17119630476165^k+21169838923460^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 137 of them gave distinct primitive solutions in positive whole numbers with 7 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-7-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-7-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-7-7'), ',1,2,4,', 7, 7, '["2655621594839", "3089639643820", "5067520406919", "8120550240905", "9933465165023", "17834835564210", "20863322457155"]', '["3064310216579", "3637110230829", "3702672576430", "7916205930035", "10955186719373", "17119630476165", "21169838923460"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-7-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-7-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,7,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ x_{7}&=Sv_1, & y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2-v_1 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2-v_1^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $106086207181500^k+2686848223619109^k+11277823930383936^k+12680996101409516^k+15048885930198748^k+18018630706301857^k+19475145862977963^k=35362069060500^k+141448276242000^k+2545399947377109^k+11313185999444436^k+12933582308984516^k+15084247999259248^k+17417475532273357^k+19823714829431463^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 55 of them gave distinct primitive solutions in positive whole numbers with 7 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-7-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-7-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-7-8'), ',1,2,4,', 7, 8, '["106086207181500", "2686848223619109", "11277823930383936", "12680996101409516", "15048885930198748", "18018630706301857", "19475145862977963"]', '["35362069060500", "141448276242000", "2545399947377109", "11313185999444436", "12933582308984516", "15084247999259248", "17417475532273357", "19823714829431463"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-7-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-7-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,7,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ y_{8}&=Sw_1, & y_{9}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $284774334809^k+311797569820^k+651152460150^k+756659173115^k+925086420346^k+926531141765^k+1137350044210^k=28491254066^k+41335980765^k+68893301275^k+559813454410^k+671559071654^k+733824421680^k+742880512860^k+981645782785^k+1164907364720^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 3600 parameter points in exact rational arithmetic; 65 of them gave distinct primitive solutions in positive whole numbers with 7 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 3600 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-7-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-7-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-7-9'), ',1,2,4,', 7, 9, '["284774334809", "311797569820", "651152460150", "756659173115", "925086420346", "926531141765", "1137350044210"]', '["28491254066", "41335980765", "68893301275", "559813454410", "671559071654", "733824421680", "742880512860", "981645782785", "1164907364720"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k124-8-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-8-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,4),\,8,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{8}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{8}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 8)\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{8}d_i=0 \quad\text{and}\quad \sum_{i=1}^{8}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{8}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{8}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{8}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first three determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $299939043019891^k+772529007791228^k+1059371705151896^k+1474896027196852^k+1908257445146980^k+2007461640147489^k+2073491781012612^k+3166472763368768^k=551279209918496^k+797439366885652^k+892072454680180^k+1167712059639428^k+1584283961526541^k+2360303650726239^k+2412220111168212^k+2997108598290968^k$ for $k=1,2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 78 of them gave distinct primitive solutions in positive whole numbers with 8 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k124-8-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-8-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k124-8-8'), ',1,2,4,', 8, 8, '["299939043019891", "772529007791228", "1059371705151896", "1474896027196852", "1908257445146980", "2007461640147489", "2073491781012612", "3166472763368768"]', '["551279209918496", "797439366885652", "892072454680180", "1167712059639428", "1584283961526541", "2360303650726239", "2412220111168212", "2997108598290968"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k134-5-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-5-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,3,4),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(15,\,20,\,12,\,11,\,13)$ and $(d_i)$ proportional to $(1,\,-891/7936,\,-7045/7936,\,135/124,\,-135/124)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $31810^k+79604^k+185271^k+229878^k+297481^k=50583^k+65482^k+162793^k+263550^k+281636^k$ for $k=1,3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 69 of them gave distinct primitive solutions in positive whole numbers with 5 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k134-5-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-5-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-5-5'), ',1,3,4,', 5, 5, '["31810", "79604", "185271", "229878", "297481"]', '["50583", "65482", "162793", "263550", "281636"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k134-6-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-6-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,3,4),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6)\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(6,\,10,\,12,\,5,\,22,\,23)$ and $(d_i)$ proportional to $(-1,\,383265/121733,\,-267580/121733,\,-3024/121733,\,3024/121733,\,6048/121733)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $150253625966659996^k+294153544060710191^k+451549479942781979^k+889703826728012329^k+1036693995644711409^k+1184611865468507811^k=146316332232767004^k+298829080369708119^k+451487959728189901^k+889027104367499471^k+1036017273284198551^k+1185288587829020669^k$ for $k=1,3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 81 of them gave distinct primitive solutions in positive whole numbers with 6 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k134-6-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-6-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-6-6'), ',1,3,4,', 6, 6, '["150253625966659996", "294153544060710191", "451549479942781979", "889703826728012329", "1036693995644711409", "1184611865468507811"]', '["146316332232767004", "298829080369708119", "451487959728189901", "889027104367499471", "1036017273284198551", "1185288587829020669"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k134-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,3,4),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(6,\,14,\,11,\,7,\,10,\,12)$ and $(d_i)$ proportional to $(1,\,515/2037,\,-2552/2037,\,-152/679,\,304/679,\,152/679)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(6,\,14,\,11,\,7,\,10,\,12)$, $(d_i)=(142684196897298,\,36073815121310,\,-178758012018608,\,-31941086787024,\,63882173574048,\,31941086787024)$, $(g_i)=(0,\,-424309249504638,\,-207385573022843,\,892601447385639,\,582443049626168,\,-234730760709167)$, $(w_j)=(63882173574048)$ gives a solution with 6 against 7 terms whose largest term has 46 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 151 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k134-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-6-7'), ',1,3,4,', 6, 7, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k134-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,3,4),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3+w_2^3$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(21,\,11,\,15,\,5,\,3,\,10)$ and $(d_i)$ proportional to $(1,\,123093/17002,\,-88903/17002,\,-21330/8501,\,21330/8501,\,-8532/8501)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(21,\,11,\,15,\,5,\,3,\,10)$, $(d_i)=(927727018246475412391641768,\,6716662854782578398866272212,\,-4851059587293636253843908252,\,-2327775238112847964511671440,\,2327775238112847964511671440,\,-931110095245139185804668576)$, $(g_i)=(0,\,4241414952409325277853567942,\,-2364293134969486929785595906,\,1385230139867917262212029994,\,3043906805582029141274847582,\,3316165804980809201264054921)$, $(w_j)=(465555047622569592902334288,\,1396665142867708778707002864)$ gives a solution with 6 against 8 terms whose largest term has 81 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 22 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k134-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k134-6-8'), ',1,3,4,', 6, 8, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-3-3', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-3'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,3,\,3)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{3}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $108181^k+116162^k+213393^k=71131^k+166862^k+199743^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 207 of them gave distinct primitive solutions in positive whole numbers with 3 against 3 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-3-3';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-3'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-3'), ',1,4,', 3, 3, '["108181", "116162", "213393"]', '["71131", "166862", "199743"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-3-4', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-4'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,3,\,4)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{3}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{3}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $2623^k+3067^k+4691^k=1554^k+1735^k+2179^k+4913^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 78 of them gave distinct primitive solutions in positive whole numbers with 3 against 4 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-3-4';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-4'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-4'), ',1,4,', 3, 4, '["2623", "3067", "4691"]', '["1554", "1735", "2179", "4913"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-3-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,3,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{3}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1, & y_{5}&=Sw_2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{3}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $114185201^k+136826801^k+158993122^k=27463601^k+34688640^k+64971761^k+104065920^k+178815202^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 50 of them gave distinct primitive solutions in positive whole numbers with 3 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-3-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-5'), ',1,4,', 3, 5, '["114185201", "136826801", "158993122"]', '["27463601", "34688640", "64971761", "104065920", "178815202"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-3-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,3,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{3}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1, & y_{5}&=Sw_2, & y_{6}&=Sw_3\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{3}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $10982837^k+71073779^k+82104496^k=161280^k+483840^k+645120^k+9370037^k+72041459^k+81459376^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 67 of them gave distinct primitive solutions in positive whole numbers with 3 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-3-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-3-6'), ',1,4,', 3, 6, '["10982837", "71073779", "82104496"]', '["161280", "483840", "645120", "9370037", "72041459", "81459376"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-4-4', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-4'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,4,\,4)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $722467345272^k+1843374161397^k+4175664813187^k+5118867473525^k=283071873351^k+2285215042361^k+4237631120640^k+5054455757029^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 93 of them gave distinct primitive solutions in positive whole numbers with 4 against 4 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-4-4';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-4'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-4'), ',1,4,', 4, 4, '["722467345272", "1843374161397", "4175664813187", "5118867473525"]', '["283071873351", "2285215042361", "4237631120640", "5054455757029"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-4-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,4,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(10,\,3,\,6,\,9)$, $(d_i)=(-4374,\,6876,\,2502,\,5004)$, $(g_i)=(-581,\,7506,\,6255,\,2502)$, $(w_j)=(10008)$: $1495209682280^k+2090289174597^k+2339122895799^k+2522648504748^k=646547019999^k+858519296397^k+1906763565648^k+2463539756400^k+2571900618980^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 84 of them gave distinct primitive solutions in positive whole numbers with 4 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-4-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-5'), ',1,4,', 4, 5, '["1495209682280", "2090289174597", "2339122895799", "2522648504748"]', '["646547019999", "858519296397", "1906763565648", "2463539756400", "2571900618980"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-4-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,4,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(9,\,6,\,17,\,11)$, $(d_i)=(253737,\,-169092,\,-22572,\,-28215)$, $(g_i)=(164891,\,16929,\,-11286,\,33858)$, $(w_j)=(22572,\,11286)$: $206557320220980726^k+382454945885383789^k+496056390815794059^k+506148705540810439^k=15066101921009832^k+30132203842019664^k+157333415170634415^k+420120200687908369^k+432284531458566630^k+536280909382830103^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 69 of them gave distinct primitive solutions in positive whole numbers with 4 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-4-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-6'), ',1,4,', 4, 6, '["206557320220980726", "382454945885383789", "496056390815794059", "506148705540810439"]', '["15066101921009832", "30132203842019664", "157333415170634415", "420120200687908369", "432284531458566630", "536280909382830103"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-4-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,4,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2, & y_{7}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{4}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $252122288547^k+297460312832^k+568295937837^k+735285746886^k=14961446820^k+29922893640^k+44884340460^k+147761579247^k+319902483062^k+553334491017^k+742397051856^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 7200 parameter points in exact rational arithmetic; 42 of them gave distinct primitive solutions in positive whole numbers with 4 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 7200 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-4-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-4-7'), ',1,4,', 4, 7, '["252122288547", "297460312832", "568295937837", "735285746886"]', '["14961446820", "29922893640", "44884340460", "147761579247", "319902483062", "553334491017", "742397051856"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-5-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(8,\,6,\,2,\,10,\,12)$, $(d_i)=(-17532,\,13536,\,-444,\,2220,\,2220)$, $(g_i)=(-11167,\,1110,\,888,\,444,\,1776)$: $9944125552105^k+36572426065443^k+67052183383997^k+75070580533494^k+103616133645328^k=8018397149497^k+27575885099104^k+76680825397037^k+84699222546534^k+95281118988195^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 204 of them gave distinct primitive solutions in positive whole numbers with 5 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-5-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-5'), ',1,4,', 5, 5, '["9944125552105", "36572426065443", "67052183383997", "75070580533494", "103616133645328"]', '["8018397149497", "27575885099104", "76680825397037", "84699222546534", "95281118988195"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-5-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(8,\,5,\,3,\,20,\,6)$, $(d_i)=(130863842,\,-108950741,\,3130443,\,-6260886,\,-15652215)$, $(g_i)=(77536031,\,-18782658,\,-1043481,\,-2086962,\,-5217405)$, $(w_j)=(3130443)$ gives a solution with 5 against 6 terms whose largest term has 24 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 44 of them gave distinct primitive solutions in positive whole numbers with 5 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-5-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-6'), ',1,4,', 5, 6, '["30856346594311424572975", "34593605412963347907711", "64264823849484912193812", "218544666591156648646586", "238281082494220649462800"]', '["4922386976441783621610", "12771083891220794821246", "29671218436521564286101", "88876758731693830301862", "202173220459154793047045", "248125856447104216706020"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-5-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,5,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $1261896619802699^k+3215187141246676^k+6884912708387191^k+10838436203862616^k+12316118927180451^k=47952467447808^k+95904934895616^k+2042836803952715^k+2338342022201044^k+6765031539767671^k+10982293606206040^k+12244190226008739^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 61 of them gave distinct primitive solutions in positive whole numbers with 5 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-5-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-7'), ',1,4,', 5, 7, '["1261896619802699", "3215187141246676", "6884912708387191", "10838436203862616", "12316118927180451"]', '["47952467447808", "95904934895616", "2042836803952715", "2338342022201044", "6765031539767671", "10982293606206040", "12244190226008739"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-5-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,5,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2, & y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $43345861793^k+69412442970^k+85926082750^k+148360837618^k+212518284367^k=191410209^k+765640836^k+1148461254^k+49279578272^k+60607573356^k+85734672541^k+149509298872^k+212326874158^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 300 of them gave distinct primitive solutions in positive whole numbers with 5 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-5-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-5-8'), ',1,4,', 5, 8, '["43345861793", "69412442970", "85926082750", "148360837618", "212518284367"]', '["191410209", "765640836", "1148461254", "49279578272", "60607573356", "85734672541", "149509298872", "212326874158"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-6-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{3}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4+v_2^4+v_3^4-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ x_{4}&=Sv_1, & x_{5}&=Sv_2, & x_{6}&=Sv_3,\\ y_{4}&=Sw_1, & y_{5}&=Sw_2, & y_{6}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}d_i=w_1+w_2+w_3-v_1-v_2-v_3 \quad\text{and}\quad \sum_{i=1}^{3}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(13,\,1,\,7)$, $(d_i)=(-741,\,-4017,\,4758)$, $(g_i)=(17383,\,-3172,\,11895)$, $(v_j)=(23790,\,28548,\,14274)$, $(w_j)=(52338,\,9516,\,4758)$: $2869345206000^k+4782242010000^k+5738690412000^k+3463745309365813^k+24253071712441691^k+45040472554516569^k=956448402000^k+1912896804000^k+10520932422000^k+3464552802688813^k+24252115264039691^k+45040621509595569^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 3600 parameter points in exact rational arithmetic; 59 of them gave distinct primitive solutions in positive whole numbers with 6 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 3600 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-6-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-6'), ',1,4,', 6, 6, '["2869345206000", "4782242010000", "5738690412000", "3463745309365813", "24253071712441691", "45040472554516569"]', '["956448402000", "1912896804000", "10520932422000", "3464552802688813", "24252115264039691", "45040621509595569"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $860858305989490223^k+3252876519149930062^k+5311156017097482228^k+7039994881816001254^k+8825811768450828920^k+13219131457642512285^k=17805631848846450^k+346360334280917563^k+3756691111749194852^k+5325400522576559388^k+7032872629076462674^k+8818689515711290340^k+13212009204902973705^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 63 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-7'), ',1,4,', 6, 7, '["860858305989490223", "3252876519149930062", "5311156017097482228", "7039994881816001254", "8825811768450828920", "13219131457642512285"]', '["17805631848846450", "346360334280917563", "3756691111749194852", "5325400522576559388", "7032872629076462674", "8818689515711290340", "13212009204902973705"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ x_{6}&=Sv_1, & y_{6}&=Sw_1, & y_{7}&=Sw_2,\\ y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2+w_3-v_1 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(4,\,1,\,11,\,5,\,6)$, $(d_i)=(48078818,\,-47152151,\,-3397779,\,-2471112,\,8340003)$, $(g_i)=(28248104,\,1853334,\,-926667,\,1853334,\,-926667)$, $(v_j)=(2162223)$, $(w_j)=(2780001,\,926667,\,1853334)$ gives a solution with 6 against 8 terms whose largest term has 23 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 6900 parameter points in exact rational arithmetic; 294 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 6900 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-8'), ',1,4,', 6, 8, '["14798652149620438533", "1159474942039901781349", "4780496754802540405124", "5746636474257953117489", "6874400018834382530553", "12608351934106946700728"]', '["6342279492694473657", "12684558985388947314", "19026838478083420971", "1482192941411556559970", "4451436475938191152846", "5763549219571805047241", "6817319503400132267640", "12631606958913493104137"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-6-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,6,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2, & y_{9}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(8,\,3,\,6,\,15,\,10,\,20)$, $(d_i)=(1727316721,\,-1263703766,\,-40314170,\,-40314170,\,-60471255,\,-80628340)$, $(g_i)=(963140041,\,20157085,\,40314170,\,0,\,-20157085,\,60471255)$, $(w_j)=(60471255,\,100785425,\,80628340)$ gives a solution with 6 against 9 terms whose largest term has 27 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 219 of them gave distinct primitive solutions in positive whole numbers with 6 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-6-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-6-9'), ',1,4,', 6, 9, '["50234482336089383230101714", "100468964672178766460203428", "156543669797338040969164435", "238590175538570104845307095", "247488251694606862804250291", "325669575736552893243530345"]', '["7549341685126086783120885", "10065788913501449044161180", "12582236141876811305201475", "31846884151290510369001424", "105501859128929490982284018", "164093011482464127752285320", "207997563626772403661423796", "243623069995320829367387685", "335735364650054342287691525"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-7-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-7-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,7,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ x_{7}&=Sv_1, & y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1-v_1 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(8,\,10,\,3,\,7,\,2,\,4)$, $(d_i)=(-16428,\,-1628,\,9028,\,27084,\,-9028,\,9028)$, $(g_i)=(-27095,\,-18056,\,4514,\,-4514,\,-22570,\,9028)$, $(v_j)=(27084)$, $(w_j)=(45140)$: $176722248917570^k+206299609319232^k+557341153245267^k+766043716473604^k+1185851796839383^k+1188170963431160^k+1605659877205162^k=245488785357314^k+343832682198720^k+488574616805523^k+697277180033860^k+979552187520151^k+1313303513346104^k+1618060400169706^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 102 of them gave distinct primitive solutions in positive whole numbers with 7 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-7-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-7-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-7-7'), ',1,4,', 7, 7, '["176722248917570", "206299609319232", "557341153245267", "766043716473604", "1185851796839383", "1188170963431160", "1605659877205162"]', '["245488785357314", "343832682198720", "488574616805523", "697277180033860", "979552187520151", "1313303513346104", "1618060400169706"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-7-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-7-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,7,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ x_{7}&=Sv_1, & y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2-v_1 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $2500140257603791200^k+144007413818840147647^k+866038585908990284105^k+878420289394262685282^k+1458200155056028962670^k+2477502682947127056599^k+3065408004446105655387^k=3125175322004739000^k+3750210386405686800^k+397927908731725191397^k+603367600094491971155^k+880920429651866476482^k+1454449944669623275870^k+2481252893333532743399^k+3067283109639308498787^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 209 of them gave distinct primitive solutions in positive whole numbers with 7 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-7-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-7-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-7-8'), ',1,4,', 7, 8, '["2500140257603791200", "144007413818840147647", "866038585908990284105", "878420289394262685282", "1458200155056028962670", "2477502682947127056599", "3065408004446105655387"]', '["3125175322004739000", "3750210386405686800", "397927908731725191397", "603367600094491971155", "880920429651866476482", "1454449944669623275870", "2481252893333532743399", "3067283109639308498787"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-7-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-7-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,7,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ y_{8}&=Sw_1, & y_{9}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(10,\,2,\,6,\,22,\,7,\,21,\,13)$, $(d_i)=(-129026881,\,151563137,\,-5634064,\,22536256,\,16902192,\,-11268128,\,-5634064)$, $(g_i)=(-64681077,\,11268128,\,16902192,\,11268128,\,33804384,\,-11268128,\,5634064)$, $(w_j)=(16902192,\,22536256)$ gives a solution with 7 against 9 terms whose largest term has 25 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 106 of them gave distinct primitive solutions in positive whole numbers with 7 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-7-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-7-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-7-9'), ',1,4,', 7, 9, '["382321538175586519925738", "1134880885356097258227390", "1334097473890998719223475", "1825086744245889976948066", "2436755081458663173318001", "3921734227201914147338265", "4124978725460369708850958"]', '["12083729170662301549824", "16111638894216402066432", "273965894140541432842874", "1138908795079651358743998", "1322013744720336417673651", "1917330749386718661964498", "2440782991182217273834609", "3929790046649022348371481", "4108867086566153306784526"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k14-8-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-8-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,4),\,8,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ x_{8}&=Sv_1, & y_{8}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}d_i=w_1-v_1 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ and the extra terms up to the choices they leave free, and the last is then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $412908996096^k+765727183798^k+1283270077158^k+1777134777843^k+3293844587912^k+4011721640652^k+4891510102570^k+5483888361851^k=619363494144^k+870361081062^k+935084389228^k+1983589275891^k+2880935591816^k+4255273431318^k+5070979365755^k+5304419098666^k$ for $k=1,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 69 of them gave distinct primitive solutions in positive whole numbers with 8 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k14-8-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-8-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k14-8-8'), ',1,4,', 8, 8, '["412908996096", "765727183798", "1283270077158", "1777134777843", "3293844587912", "4011721640652", "4891510102570", "5483888361851"]', '["619363494144", "870361081062", "935084389228", "1983589275891", "2880935591816", "4255273431318", "5070979365755", "5304419098666"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k234-6-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-6-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3,4),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6)\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=2,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next three are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(1,\,9,\,8,\,6,\,11,\,2)$ and $(d_i)$ proportional to $(-1,\,-77/3,\,37/2,\,14/3,\,56/9,\,-56/9)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(1,\,9,\,8,\,6,\,11,\,2)$, $(d_i)=(-879696,\,-22578864,\,16274376,\,4105248,\,5473664,\,-5473664)$, $(g_i)=(0,\,146609376,\,152316324,\,95505348,\,192386434,\,34274507)$: $87064686249029158528^k+161224224654822515613^k+243745504882981869168^k+311452377545621804406^k+444162792061832976453^k+452232505774082826467^k=49473726004161948032^k+155182820329754571069^k+289100081051755733157^k+339645597729272212278^k+355511484896738843232^k+489823466018950036963^k$ for $k=2,3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 142 of them gave distinct primitive solutions in positive whole numbers with 6 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k234-6-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-6-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-6-6'), ',2,3,4,', 6, 6, '["87064686249029158528", "161224224654822515613", "243745504882981869168", "311452377545621804406", "444162792061832976453", "452232505774082826467"]', '["49473726004161948032", "155182820329754571069", "289100081051755733157", "339645597729272212278", "355511484896738843232", "489823466018950036963"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k234-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3,4),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3+w_2^3$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next three are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(20,\,13,\,19,\,11,\,6,\,17)$ and $(d_i)$ proportional to $(-1,\,-90/533,\,1120/779,\,-280/1353,\,350/1353,\,-350/1353)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $1132783064094^k+2321096282372^k+2496332835313^k+2559245693157^k+3817256907543^k+4436975284888^k=150125495040^k+187656868800^k+1508096801694^k+1558048491313^k+2521714319397^k+3109255131332^k+3592068664983^k+4474506658648^k$ for $k=2,3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 298 parameter points in exact rational arithmetic; 24 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 298 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k234-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-6-8'), ',2,3,4,', 6, 8, '["1132783064094", "2321096282372", "2496332835313", "2559245693157", "3817256907543", "4436975284888"]', '["150125495040", "187656868800", "1508096801694", "1558048491313", "2521714319397", "3109255131332", "3592068664983", "4474506658648"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k234-7-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-7-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3,4),\,7,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7)\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next three are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(10,\,15,\,19,\,12,\,18,\,3,\,9)$ and $(d_i)$ proportional to $(1,\,-26/19,\,1175/1444,\,125/76,\,-25/38,\,-25/76,\,-25/19)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $1700714018^k+3026747002^k+4176925881^k+7796271666^k+8697580108^k+14883222960^k+14937430637^k=973770202^k+1627393418^k+6571282708^k+7256391081^k+8016233466^k+14790789437^k+15103184760^k$ for $k=2,3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 299 parameter points in exact rational arithmetic; 32 of them gave distinct primitive solutions in positive whole numbers with 7 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 299 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k234-7-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-7-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-7-7'), ',2,3,4,', 7, 7, '["1700714018", "3026747002", "4176925881", "7796271666", "8697580108", "14883222960", "14937430637"]', '["973770202", "1627393418", "6571282708", "7256391081", "8016233466", "14790789437", "15103184760"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k234-7-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-7-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3,4),\,7,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ y_{8}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next three are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(11,\,22,\,10,\,3,\,21,\,12,\,8)$ and $(d_i)$ proportional to $(1,\,-426/335,\,-6534/1675,\,121/67,\,484/335,\,484/335,\,121/335)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(11,\,22,\,10,\,3,\,21,\,12,\,8)$, $(d_i)=(1025429857130250,\,-1303979460111900,\,-4000094738202420,\,1851895712130750,\,1481516569704600,\,1481516569704600,\,370379142426150)$, $(g_i)=(0,\,-5467349111731089,\,-2349400660673505,\,1894894020761882,\,-3823727134978737,\,-265118691143839,\,2944883339044074)$, $(w_j)=(1851895712130750)$ gives a solution with 7 against 8 terms whose largest term has 46 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 299 parameter points in exact rational arithmetic; 78 of them gave distinct primitive solutions in positive whole numbers with 7 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 299 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k234-7-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-7-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-7-8'), ',2,3,4,', 7, 8, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k234-7-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-7-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,3,4),\,7,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ y_{8}&=Sw_1, & y_{9}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=2,3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{7}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3+w_2^3$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next three are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(19,\,7,\,16,\,25,\,14,\,10,\,5)$ and $(d_i)$ proportional to $(1,\,589/609,\,-1121/696,\,-19/145,\,19/29,\,-38/145,\,-19/29)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(19,\,7,\,16,\,25,\,14,\,10,\,5)$, $(d_i)=(102488464987453440,\,99122669749770240,\,-165071220188125440,\,-13429522998355968,\,67147614991779840,\,-26859045996711936,\,-67147614991779840)$, $(g_i)=(0,\,57543199254542232,\,-219622139870266992,\,4555376998485957,\,-235676991684294880,\,167568350739705771,\,-145851143861370697)$, $(w_j)=(67147614991779840,\,26859045996711936)$ gives a solution with 7 against 9 terms whose largest term has 52 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 50 of them gave distinct primitive solutions in positive whole numbers with 7 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k234-7-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-7-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k234-7-9'), ',2,3,4,', 7, 9, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-3-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-3-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,3,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{3}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1, & y_{5}&=Sw_2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(10,\,2,\,12)$, $(d_i)=(1078,\,-1694,\,-616)$, $(g_i)=(759,\,-1379,\,0)$, $(w_j)=(616,\,1232)$: $880302^k+887533^k+1302835^k=382967^k+462000^k+494335^k+924000^k+1342302^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 14100 parameter points in exact rational arithmetic; 40 of them gave distinct primitive solutions in positive whole numbers with 3 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 14100 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-3-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-3-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-3-5'), ',2,4,', 3, 5, '["880302", "887533", "1302835"]', '["382967", "462000", "494335", "924000", "1342302"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-3-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-3-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,3,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{3}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{3}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 3),\\ y_{4}&=Sw_1, & y_{5}&=Sw_2, & y_{6}&=Sw_3\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{3}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{3}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{3}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2 \quad\text{and}\quad \sum_{i=1}^{3}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $146^k+219^k+221^k=26^k+60^k+71^k+120^k+180^k+249^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 19800 parameter points in exact rational arithmetic; 40 of them gave distinct primitive solutions in positive whole numbers with 3 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 19800 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-3-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-3-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-3-6'), ',2,4,', 3, 6, '["146", "219", "221"]', '["26", "60", "71", "120", "180", "249"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-4-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-4-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,4,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(1,\,10,\,6,\,2)$, $(d_i)=(-2048,\,-640,\,3168,\,-5280)$, $(g_i)=(-3411,\,1220,\,2112,\,-4224)$, $(w_j)=(5280)$: $11234289^k+57937665^k+66029650^k+87764699^k=2256661^k+31112274^k+47025985^k+65247105^k+90021360^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 111 of them gave distinct primitive solutions in positive whole numbers with 4 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-4-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-4-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-4-5'), ',2,4,', 4, 5, '["11234289", "57937665", "66029650", "87764699"]', '["2256661", "31112274", "47025985", "65247105", "90021360"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-4-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-4-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,4,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(7,\,1,\,10,\,6)$, $(d_i)=(2000,\,-5040,\,-560,\,-560)$, $(g_i)=(1539,\,-3115,\,1120,\,-1400)$, $(w_j)=(2240,\,1680)$: $1416786^k+41282591^k+43533799^k+46827970^k=6559854^k+15045799^k+23929920^k+30507169^k+31906560^k+54804610^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 156 of them gave distinct primitive solutions in positive whole numbers with 4 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-4-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-4-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-4-6'), ',2,4,', 4, 6, '["1416786", "41282591", "43533799", "46827970"]', '["6559854", "15045799", "23929920", "30507169", "31906560", "54804610"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-4-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-4-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,4,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ y_{5}&=Sw_1, & y_{6}&=Sw_2, & y_{7}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{4}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(2,\,4,\,6,\,8)$, $(d_i)=(-66,\,36,\,6,\,-6)$, $(g_i)=(-46,\,13,\,-12,\,-10)$, $(w_j)=(18,\,6,\,30)$: $219^k+347^k+352^k+356^k=4^k+60^k+159^k+180^k+300^k+313^k+412^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 126 of them gave distinct primitive solutions in positive whole numbers with 4 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-4-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-4-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-4-7'), ',2,4,', 4, 7, '["219", "347", "352", "356"]', '["4", "60", "159", "180", "300", "313", "412"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-5-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-5-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(13,\,12,\,19,\,3,\,10)$, $(d_i)=(918348,\,-827502,\,-66950,\,200850,\,-133900)$, $(g_i)=(459174,\,-478751,\,66950,\,133900,\,334750)$: $3340777046750^k+13535528763250^k+17080087673276^k+35176778173901^k+37955491548000^k=7660066540100^k+10656002434350^k+17381305461299^k+36515728383550^k+36829208249024^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 295 of them gave distinct primitive solutions in positive whole numbers with 5 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-5-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-5-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-5-5'), ',2,4,', 5, 5, '["3340777046750", "13535528763250", "17080087673276", "35176778173901", "37955491548000"]', '["7660066540100", "10656002434350", "17381305461299", "36515728383550", "36829208249024"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-5-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-5-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,5,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ x_{5}&=Sv_1, & y_{5}&=Sw_1, & y_{6}&=Sw_2,\\ y_{7}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2-v_1^2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(4,\,13,\,14,\,11)$, $(d_i)=(-1510,\,700,\,-1020,\,1020)$, $(g_i)=(-1350,\,367,\,-1530,\,-1275)$, $(v_j)=(2550)$, $(w_j)=(510,\,1530,\,2040)$: $39103192^k+305571043^k+311135462^k+375859358^k+553608825^k=22252222^k+110721765^k+112867858^k+154415828^k+332165295^k+442887060^k+532578992^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 206 of them gave distinct primitive solutions in positive whole numbers with 5 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-5-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-5-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-5-7'), ',2,4,', 5, 7, '["39103192", "305571043", "311135462", "375859358", "553608825"]', '["22252222", "110721765", "112867858", "154415828", "332165295", "442887060", "532578992"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-5-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-5-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,5,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2, & y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(10,\,9,\,13,\,7,\,18)$, $(d_i)=(237842,\,-252890,\,2090,\,8360,\,-10450)$, $(g_i)=(122496,\,-123765,\,1045,\,8360,\,4180)$, $(w_j)=(6270,\,10450,\,8360)$: $6006710133035^k+10331823000320^k+10804745953020^k+109156193211195^k+115389913074416^k=2722195942760^k+4104303368645^k+5707220293170^k+7609627057560^k+9512033821950^k+20316779774970^k+101103976713166^k+121035025279995^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 298 of them gave distinct primitive solutions in positive whole numbers with 5 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-5-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-5-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-5-8'), ',2,4,', 5, 8, '["6006710133035", "10331823000320", "10804745953020", "109156193211195", "115389913074416"]', '["2722195942760", "4104303368645", "5707220293170", "7609627057560", "9512033821950", "20316779774970", "101103976713166", "121035025279995"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{4}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{4}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4+v_2^4-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 4),\\ x_{5}&=Sv_1, & x_{6}&=Sv_2, & y_{5}&=Sw_1,\\ y_{6}&=Sw_2, & y_{7}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{4}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{4}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{4}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2-v_1^2-v_2^2 \quad\text{and}\quad \sum_{i=1}^{4}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $445480^k+2672880^k+75104743^k+115049183^k+125323065^k+197105800^k=890960^k+1336440^k+1781920^k+76886663^k+111790815^k+127104985^k+197156712^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 148 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-6-7'), ',2,4,', 6, 7, '["445480", "2672880", "75104743", "115049183", "125323065", "197105800"]', '["890960", "1336440", "1781920", "76886663", "111790815", "127104985", "197156712"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ x_{6}&=Sv_1, & y_{6}&=Sw_1, & y_{7}&=Sw_2,\\ y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2-v_1^2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(6,\,8,\,4,\,14,\,20)$, $(d_i)=(-426320,\,273750,\,51100,\,40880,\,-20440)$, $(g_i)=(-221560,\,140963,\,-25550,\,-30660,\,-40880)$, $(v_j)=(30660)$, $(w_j)=(20440,\,10220,\,40880)$: $189295943858^k+454025360180^k+1001630298242^k+1927827124020^k+10073199316127^k+13023821933658^k=642609041340^k+1285218082680^k+1739243442860^k+2381140221502^k+2570436165360^k+4214675504942^k+7139542862623^k+13782155219382^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 291 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-6-8'), ',2,4,', 6, 8, '["189295943858", "454025360180", "1001630298242", "1927827124020", "10073199316127", "13023821933658"]', '["642609041340", "1285218082680", "1739243442860", "2381140221502", "2570436165360", "4214675504942", "7139542862623", "13782155219382"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-6-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-6-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,6,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2, & y_{9}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $315124834442^k+325627080432^k+352069572160^k+1064343200119^k+2170847202880^k+2499246676544^k=190642228560^k+267464277302^k+381284457120^k+420925678729^k+733354029280^k+953211142800^k+1088195994672^k+1355393305184^k+2742773888560^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 300 of them gave distinct primitive solutions in positive whole numbers with 6 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-6-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-6-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-6-9'), ',2,4,', 6, 9, '["315124834442", "325627080432", "352069572160", "1064343200119", "2170847202880", "2499246676544"]', '["190642228560", "267464277302", "381284457120", "420925678729", "733354029280", "953211142800", "1088195994672", "1355393305184", "2742773888560"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-7-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-7-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,7,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4+v_2^4-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ x_{6}&=Sv_1, & x_{7}&=Sv_2, & y_{6}&=Sw_1,\\ y_{7}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2-v_1^2-v_2^2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $758560^k+2778240^k+2970240^k+3472800^k+4608897^k+5236480^k+8105845^k=1197120^k+2083680^k+2842240^k+3152800^k+4167360^k+6711435^k+7572353^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 290 of them gave distinct primitive solutions in positive whole numbers with 7 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-7-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-7-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-7-7'), ',2,4,', 7, 7, '["758560", "2778240", "2970240", "3472800", "4608897", "5236480", "8105845"]', '["1197120", "2083680", "2842240", "3152800", "4167360", "6711435", "7572353"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-7-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-7-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,7,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4+v_2^4-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ x_{6}&=Sv_1, & x_{7}&=Sv_2, & y_{6}&=Sw_1,\\ y_{7}&=Sw_2, & y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2-v_1^2-v_2^2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(10,\,5,\,1,\,4,\,12)$, $(d_i)=(3806352,\,-2566404,\,400500,\,-400500,\,-2002500)$, $(g_i)=(3627551,\,-1006952,\,-2002500,\,200250,\,1201500)$, $(v_j)=(1201500,\,1602000)$, $(w_j)=(400500,\,801000,\,2002500)$: $20300374522333500^k+26153469391733000^k+116320067305731000^k+154410597672755083^k+155093423074308000^k+205251815661890375^k+237341455759152904^k=12619886376844000^k+38773355768577000^k+77546711537154000^k+94049066092286333^k+131160517465402904^k+173566404320551500^k+193866778842885000^k+244025171430467375^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 295 of them gave distinct primitive solutions in positive whole numbers with 7 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-7-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-7-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-7-8'), ',2,4,', 7, 8, '["20300374522333500", "26153469391733000", "116320067305731000", "154410597672755083", "155093423074308000", "205251815661890375", "237341455759152904"]', '["12619886376844000", "38773355768577000", "77546711537154000", "94049066092286333", "131160517465402904", "173566404320551500", "193866778842885000", "244025171430467375"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-7-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-7-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,7,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4-w_2^4-w_3^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ x_{7}&=Sv_1, & y_{7}&=Sw_1, & y_{8}&=Sw_2,\\ y_{9}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2+w_3^2-v_1^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(17,\,9,\,19,\,10,\,11,\,21)$, $(d_i)=(-43350,\,41990,\,12240,\,-4080,\,-8160,\,12240)$, $(g_i)=(-17159,\,36295,\,8160,\,1360,\,10200,\,8160)$, $(v_j)=(4080)$, $(w_j)=(20400,\,8160,\,16320)$: $13964873040^k+964424898747^k+1204960688800^k+1295665028528^k+2115077789333^k+2270339982232^k+2512263111528^k=27929746080^k+55859492160^k+69824365200^k+1108146717117^k+1190995815760^k+1267735282448^k+1966701013283^k+2312234601352^k+2554157730648^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 300 of them gave distinct primitive solutions in positive whole numbers with 7 against 9 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-7-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-7-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-7-9'), ',2,4,', 7, 9, '["13964873040", "964424898747", "1204960688800", "1295665028528", "2115077789333", "2270339982232", "2512263111528"]', '["27929746080", "55859492160", "69824365200", "1108146717117", "1190995815760", "1267735282448", "1966701013283", "2312234601352", "2554157730648"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k24-8-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-8-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,4),\,8,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{7}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^4-(g_i-d_i)^4\bigr)+v_1^4-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7),\\ x_{8}&=Sv_1, & y_{8}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{8}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=w_1^2-v_1^2 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(2g_i-d_i)=0$

**Infinitely many solutions.** The conditions are linear: the first two determine the $d_i$ from the $a_i$ up to the choices they leave free, and the last two are then linear in the $g_i$. So the parameters are free apart from linear relations that are solved one after the other. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $2042112125^k+24517375006^k+36130235298^k+76815292038^k+78260086817^k+101723172800^k+107099051472^k+122476229785^k=33227020225^k+46688806567^k+60217058830^k+69357255523^k+71829919122^k+83873330888^k+89249209560^k+137382810906^k$ for $k=2,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 300 of them gave distinct primitive solutions in positive whole numbers with 8 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k24-8-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-8-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k24-8-8'), ',2,4,', 8, 8, '["2042112125", "24517375006", "36130235298", "76815292038", "78260086817", "101723172800", "107099051472", "122476229785"]', '["33227020225", "46688806567", "60217058830", "69357255523", "71829919122", "83873330888", "89249209560", "137382810906"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k34-5-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-5-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=3,4),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(19,\,2,\,14,\,5,\,6)$ and $(d_i)$ proportional to $(1,\,1805/966,\,-6137/1932,\,-6137/483,\,30685/1932)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $26225168316^k+31327936697^k+58649302706^k+64303024710^k+140752503944^k=26404364724^k+44230078073^k+57574124258^k+58927132470^k+141021298556^k$ for $k=3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 182 of them gave distinct primitive solutions in positive whole numbers with 5 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k34-5-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-5-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-5-5'), ',3,4,', 5, 5, '["26225168316", "31327936697", "58649302706", "64303024710", "140752503944"]', '["26404364724", "44230078073", "57574124258", "58927132470", "141021298556"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k34-5-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-5-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=3,4),\,5,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{5}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3+w_2^3$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(11,\,6,\,14,\,5,\,18)$ and $(d_i)$ proportional to $(-1,\,85789/47034,\,3025/23517,\,-3025/23517,\,2420/23517)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $7703131899689718^k+133123226249133359^k+242263271616572847^k+405294841467099081^k+491845459668310329^k=3783815293309956^k+11351445879929868^k+73883491064279805^k+113649960112368486^k+235286239168502171^k+416646287347028949^k+486169736728345395^k$ for $k=3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 299 parameter points in exact rational arithmetic; 70 of them gave distinct primitive solutions in positive whole numbers with 5 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 299 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k34-5-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-5-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-5-7'), ',3,4,', 5, 7, '["7703131899689718", "133123226249133359", "242263271616572847", "405294841467099081", "491845459668310329"]', '["3783815293309956", "11351445879929868", "73883491064279805", "113649960112368486", "235286239168502171", "416646287347028949", "486169736728345395"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k34-6-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-6-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=3,4),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6)\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(19,\,16,\,22,\,4,\,21,\,12)$ and $(d_i)$ proportional to $(-1,\,21299/37984,\,361/2374,\,-361/4748,\,361/1187,\,361/4748)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $22132437596950369^k+39710543791817813^k+374173533263479595^k+1542472939188367052^k+1788985895028301558^k+1977555887647319739^k=11008438711526569^k+43156030172258813^k+374075090795466995^k+1542374496720354452^k+1789182779964326758^k+1977457445179307139^k$ for $k=3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 135 of them gave distinct primitive solutions in positive whole numbers with 6 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k34-6-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-6-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-6-6'), ',3,4,', 6, 6, '["22132437596950369", "39710543791817813", "374173533263479595", "1542472939188367052", "1788985895028301558", "1977555887647319739"]', '["11008438711526569", "43156030172258813", "374075090795466995", "1542374496720354452", "1789182779964326758", "1977457445179307139"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k34-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=3,4),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(22,\,10,\,18,\,6,\,15,\,7)$ and $(d_i)$ proportional to $(-1,\,-5621/575,\,22/23,\,66/23,\,88/23,\,88/23)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $148377481102502716^k+588060815837601301^k+4227278224832278476^k+5048077517164000603^k+6376585988187739088^k+8451640430568097455^k=53642421676062472^k+63156706284293496^k+2743095627151381320^k+3335377539204368377^k+5095445046877220725^k+6518688577327399454^k+8435851253997024081^k$ for $k=3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 67 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k34-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-6-7'), ',3,4,', 6, 7, '["148377481102502716", "588060815837601301", "4227278224832278476", "5048077517164000603", "6376585988187739088", "8451640430568097455"]', '["53642421676062472", "63156706284293496", "2743095627151381320", "3335377539204368377", "5095445046877220725", "6518688577327399454", "8435851253997024081"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k34-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=3,4),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-4\sum_{i=1}^{6}a_i\bigl(g_i^3-(g_i-d_i)^3\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^4-(g_i-d_i)^4\bigr)-w_1^4-w_2^4,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=3,4\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_i^2d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(3g_i^2-3g_id_i+d_i^2)=w_1^3+w_2^3$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(1,\,9,\,11,\,5,\,14,\,16)$ and $(d_i)$ proportional to $(-1,\,-103/2565,\,8/95,\,4/95,\,-6/95,\,2/95)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=4$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $258689247649727^k+313913936535421^k+544601003151187^k+859844358639673^k+902423702025785^k+1145663892515238^k=13591105008840^k+20386657513260^k+110047361402821^k+248495918893097^k+571783213168867^k+861650386999265^k+924402107431663^k+1132072787506398^k$ for $k=3,4$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 40 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k34-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k34-6-8'), ',3,4,', 6, 8, '["258689247649727", "313913936535421", "544601003151187", "859844358639673", "902423702025785", "1145663892515238"]', '["13591105008840", "20386657513260", "110047361402821", "248495918893097", "571783213168867", "861650386999265", "924402107431663", "1132072787506398"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k125-5-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-5-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,5),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{5}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^5-(g_i-d_i)^5\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(1,\,2,\,6,\,8,\,9)$ and $(d_i)$ proportional to $(1,\,-8/5,\,28/15,\,-12/5,\,17/15)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $46569634771916^k+47591050296126^k+55189969074614^k+57426582906075^k+58577713608299^k=44875953551894^k+51901217447475^k+52315632755219^k+56431635029886^k+59830511872556^k$ for $k=1,2,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 299 parameter points in exact rational arithmetic; 47 of them gave distinct primitive solutions in positive whole numbers with 5 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 299 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k125-5-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-5-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-5-5'), ',1,2,5,', 5, 5, '["46569634771916", "47591050296126", "55189969074614", "57426582906075", "58577713608299"]', '["44875953551894", "51901217447475", "52315632755219", "56431635029886", "59830511872556"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k125-5-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-5-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,5),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{5}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(7,\,12,\,2,\,8,\,10)$ and $(d_i)$ proportional to $(1,\,529/2132,\,2637/17056,\,-23925/34112,\,-7975/17056)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(7,\,12,\,2,\,8,\,10)$, $(d_i)=(162427412990149507200,\,40302111384516458400,\,25112634149567556900,\,-113921079262116761250,\,-75947386174744507500)$, $(g_i)=(0,\,-357199624399369123515,\,-281524035442137512860,\,-158452860700084756314,\,-366403424187009095256)$, $(w_j)=(37973693087372253750)$ gives a solution with 5 against 6 terms whose largest term has 76 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 29 of them gave distinct primitive solutions in positive whole numbers with 5 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k125-5-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-5-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-5-6'), ',1,2,5,', 5, 6, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k125-5-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-5-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,5),\,5,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{5}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5-w_2^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(1,\,2,\,4,\,6,\,7)$ and $(d_i)$ proportional to $(1,\,-108/67,\,116/67,\,-105/67,\,45/67)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(1,\,2,\,4,\,6,\,7)$, $(d_i)=(55682511420,\,-89756884080,\,96405542160,\,-87263637300,\,37398701700)$, $(g_i)=(0,\,-76629110140,\,57607141425,\,16160558884,\,100377735296)$, $(w_j)=(4155411300,\,8310822600)$ gives a solution with 5 against 7 terms whose largest term has 44 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 299 parameter points in exact rational arithmetic; 26 of them gave distinct primitive solutions in positive whole numbers with 5 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 299 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k125-5-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-5-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-5-7'), ',1,2,5,', 5, 7, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k125-6-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-6-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,5),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{6}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^5-(g_i-d_i)^5\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6)\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(3,\,20,\,2,\,7,\,6,\,4)$ and $(d_i)$ proportional to $(1,\,940/327177,\,-222241/327177,\,-14705/36353,\,14705/36353,\,-11764/36353)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $2730^k+2949^k+2964^k+3343^k+3801^k+4030^k=2703^k+2885^k+3050^k+3481^k+3604^k+4094^k$ for $k=1,2,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 299 parameter points in exact rational arithmetic; 63 of them gave distinct primitive solutions in positive whole numbers with 6 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 299 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k125-6-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-6-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-6-6'), ',1,2,5,', 6, 6, '["2730", "2949", "2964", "3343", "3801", "4030"]', '["2703", "2885", "3050", "3481", "3604", "4094"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k125-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,5),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{6}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(3,\,4,\,8,\,20,\,22,\,14)$ and $(d_i)$ proportional to $(-1,\,412085/321504,\,-7483/26792,\,785/80376,\,-785/321504,\,-785/321504)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(3,\,4,\,8,\,20,\,22,\,14)$, $(d_i)=(-30569463999209870343259398430470144,\,39182148813434356712209021356562560,\,-8538044905422792616400794209286656,\,298559635206775010195314867223040,\,-74639908801693752548828716805760,\,-74639908801693752548828716805760)$, $(g_i)=(0,\,112006595094906315032957195605255996,\,383657687407969503216649453082854559,\,1019367313027550218855585574614711916,\,944555964737953925648361181184880400,\,1010479568783976003003472189725597776)$, $(w_j)=(223919726405081257646486150417280)$ gives a solution with 6 against 7 terms whose largest term has 141 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 20 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k125-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-6-7'), ',1,2,5,', 6, 7, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k125-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,5),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{6}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5-w_2^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1+w_2 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(14,\,12,\,4,\,16,\,13,\,6)$ and $(d_i)$ proportional to $(1,\,-26869/22500,\,6893/12500,\,-5024/28125,\,-2512/28125,\,10048/28125)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(14,\,12,\,4,\,16,\,13,\,6)$, $(d_i)=(674984475591735381526952662500000,\,-806051461096637242944341826165000,\,372213439220306558789222776209000,\,-120573226857702348685916806272000,\,-60286613428851174342958403136000,\,241146453715404697371833612544000)$, $(g_i)=(0,\,594621497782905346717199029236456,\,5951293768481587796509357736388752,\,-3946077754639009300734553678589117,\,-2486857576160667314095224147291056,\,-6927672194670652483190263120507872)$, $(w_j)=(241146453715404697371833612544000,\,60286613428851174342958403136000)$ gives a solution with 6 against 8 terms whose largest term has 130 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 45 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k125-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-6-8'), ',1,2,5,', 6, 8, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k125-7-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-7-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,5),\,7,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{6}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^5-(g_i-d_i)^5\bigr)+v_1^5-w_1^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ x_{7}&=Sv_1, & y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1-v_1 \quad\text{and}\quad \sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2-v_1^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first three determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(8,\,13,\,2,\,10,\,20,\,16)$ and $(d_i)$ proportional to $(1,\,-3264/4069,\,-56425/52897,\,28725/52897,\,11490/52897,\,-17235/52897)$, $1$ extra term on the left it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tv_j$ and $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(8,\,13,\,2,\,10,\,20,\,16)$, $(d_i)=(2323783755614083621558971180,\,-1864052636599746606234574080,\,-2478770032525940381240239500,\,1261899320944752103697401500,\,504759728377900841478960600,\,-757139592566851262218440900)$, $(g_i)=(0,\,-3114049069045266725759156605,\,-633119933814879261307238310,\,-437698407308621765206752682,\,-4386061664379632650515354510,\,-4421218688127929687946943400)$, $(v_j)=(1261899320944752103697401500)$, $(w_j)=(252379864188950420739480300)$ gives a solution with 7 against 7 terms whose largest term has 108 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 299 parameter points in exact rational arithmetic; 36 of them gave distinct primitive solutions in positive whole numbers with 7 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 299 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k125-7-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-7-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k125-7-7'), ',1,2,5,', 7, 7, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k15-5-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-5-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,5),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{5}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{5}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next one are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(7,\,12,\,4,\,1,\,2)$ and $(d_i)$ proportional to $(1,\,-436/4103,\,-3667/4103,\,11001/4103,\,7334/4103)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(7,\,12,\,4,\,1,\,2)$, $(d_i)=(19626127322724846,\,-2085545092056552,\,-17540582230668294,\,52621746692004882,\,35081164461336588)$, $(g_i)=(0,\,-12625347472832270,\,-28728435696270987,\,37130832730294776,\,22327142266638924)$, $(w_j)=(87702911153341470)$ gives a solution with 5 against 6 terms whose largest term has 66 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 36 of them gave distinct primitive solutions in positive whole numbers with 5 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k15-5-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-5-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-5-6'), ',1,5,', 5, 6, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k15-5-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-5-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,5),\,5,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{5}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5-w_2^5-w_3^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1, & y_{7}&=Sw_2, & y_{8}&=Sw_3\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=1,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}d_i=w_1+w_2+w_3 \quad\text{and}\quad \sum_{i=1}^{5}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next one are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(5,\,13,\,9,\,10,\,12)$ and $(d_i)$ proportional to $(1,\,5113/22823,\,-55872/296699,\,-55872/296699,\,-55872/296699)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(5,\,13,\,9,\,10,\,12)$, $(d_i)=(59719417796754992950677900,\,13378845164737689127494900,\,-11245886609460412627411200,\,-11245886609460412627411200,\,-11245886609460412627411200)$, $(g_i)=(0,\,-68558493413798938306383228,\,-74318451464006461862156929,\,-50575635420957280030625280,\,-75914638255432140721440897)$, $(w_j)=(5622943304730206313705600,\,22491773218920825254822400,\,11245886609460412627411200)$ gives a solution with 5 against 8 terms whose largest term has 99 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 22 of them gave distinct primitive solutions in positive whole numbers with 5 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k15-5-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-5-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-5-8'), ',1,5,', 5, 8, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k15-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,5),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{6}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=1,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}d_i=w_1 \quad\text{and}\quad \sum_{i=1}^{6}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next one are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(9,\,7,\,3,\,2,\,4,\,6)$ and $(d_i)$ proportional to $(1,\,-1891/1059,\,1664/1059,\,3328/1059,\,832/353,\,-832/353)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(9,\,7,\,3,\,2,\,4,\,6)$, $(d_i)=(309042591453846432,\,-551840925816075168,\,485596668724457472,\,971193337448914944,\,728395003086686208,\,-728395003086686208)$, $(g_i)=(0,\,-493685155393494272,\,742271378003691816,\,850660384666216481,\,322807111985423275,\,-276092115629494836)$, $(w_j)=(1213991671811143680)$ gives a solution with 6 against 7 terms whose largest term has 69 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 28 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k15-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-6-7'), ',1,5,', 6, 7, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k25-5-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-5-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,5),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{5}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^5-(g_i-d_i)^5\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5)\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(1,\,2,\,3,\,4,\,5)$ and $(d_i)$ proportional to $(1,\,-7/12,\,1/4,\,-1/4,\,1/12)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $74182243^k+206125486^k+287605729^k+398277972^k+488480215^k=119038243^k+179959486^k+298819729^k+387063972^k+492218215^k$ for $k=2,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 298 parameter points in exact rational arithmetic; 43 of them gave distinct primitive solutions in positive whole numbers with 5 against 5 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 298 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k25-5-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-5-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-5-5'), ',2,5,', 5, 5, '["74182243", "206125486", "287605729", "398277972", "488480215"]', '["119038243", "179959486", "298819729", "387063972", "492218215"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k25-5-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-5-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,5),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{5}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{5}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 5),\\ y_{6}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{5}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{5}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{5}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{5}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(4,\,2,\,3,\,8,\,5)$ and $(d_i)$ proportional to $(-1,\,826/309,\,-64/309,\,32/309,\,-32/103)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $7649210698677^k+12117506121559^k+21558080920118^k+22101661322236^k+26624701487795^k=2547212184000^k+8822020000118^k+15733630862236^k+18485536581559^k+20385271618677^k+27898307579795^k$ for $k=2,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 298 parameter points in exact rational arithmetic; 33 of them gave distinct primitive solutions in positive whole numbers with 5 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 298 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k25-5-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-5-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-5-6'), ',2,5,', 5, 6, '["7649210698677", "12117506121559", "21558080920118", "22101661322236", "26624701487795"]', '["2547212184000", "8822020000118", "15733630862236", "18485536581559", "20385271618677", "27898307579795"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k25-6-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-6-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,5),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{6}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^5-(g_i-d_i)^5\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6)\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(19,\,16,\,22,\,4,\,21,\,12)$ and $(d_i)$ proportional to $(-1,\,528979/946480,\,17499/118310,\,-17499/236620,\,17499/59155,\,17499/236620)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $2714089531^k+5419375682^k+10158242613^k+13017587914^k+15762489275^k+19572599616^k=3576820771^k+5635058492^k+8864145753^k+13448953534^k+16193854895^k+19356916806^k$ for $k=2,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 24 of them gave distinct primitive solutions in positive whole numbers with 6 against 6 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k25-6-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-6-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-6-6'), ',2,5,', 6, 6, '["2714089531", "5419375682", "10158242613", "13017587914", "15762489275", "19572599616"]', '["3576820771", "5635058492", "8864145753", "13448953534", "16193854895", "19356916806"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k25-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,5),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{6}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(14,\,5,\,15,\,2,\,6,\,21)$ and $(d_i)$ proportional to $(-1,\,661829/277835,\,-6111/55567,\,12222/55567,\,-12222/55567,\,12222/55567)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** The smallest solution found is $856783145501089^k+3144377170705348^k+3565158177895682^k+4376335611896931^k+4609996564729301^k+6734111759798166^k=317719790115552^k+387960276740162^k+539063355385537^k+3423176241550275^k+5368415701514212^k+5780952389451510^k+5880875725191509^k$ for $k=2,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 43 of them gave distinct primitive solutions in positive whole numbers with 6 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k25-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-6-7'), ',2,5,', 6, 7, '["856783145501089", "3144377170705348", "3565158177895682", "4376335611896931", "4609996564729301", "6734111759798166"]', '["317719790115552", "387960276740162", "539063355385537", "3423176241550275", "5368415701514212", "5780952389451510", "5880875725191509"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k25-6-8', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-6-8'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,5),\,6,\,8)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{6}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{6}\bigl(g_i^5-(g_i-d_i)^5\bigr)-w_1^5-w_2^5,\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 6),\\ y_{7}&=Sw_1, & y_{8}&=Sw_2\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{8}y_i^k,\quad k=2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{6}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{6}d_i(2g_i-d_i)=w_1^2+w_2^2 \quad\text{and}\quad \sum_{i=1}^{6}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{6}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(11,\,15,\,9,\,5,\,22,\,6)$ and $(d_i)$ proportional to $(-1,\,324841/370695,\,3212/24713,\,1606/24713,\,-3212/24713,\,-3212/24713)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$ with the extra terms $tw_j$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(11,\,15,\,9,\,5,\,22,\,6)$, $(d_i)=(-111747495523900707430035991200,\,97924623190168277700752158560,\,14524054369067659623084028800,\,7262027184533829811542014400,\,-14524054369067659623084028800,\,-14524054369067659623084028800)$, $(g_i)=(0,\,98936040741782854473719511240,\,103180722395253700480341388340,\,78147052068941854957129125996,\,53963805371239358983272144285,\,-64576922078871688916165065745)$, $(w_j)=(29048108738135319246168057600,\,14524054369067659623084028800)$ gives a solution with 6 against 8 terms whose largest term has 117 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 65 of them gave distinct primitive solutions in positive whole numbers with 6 against 8 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k25-6-8';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-6-8'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-6-8'), ',2,5,', 6, 8, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k25-7-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-7-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,5),\,7,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=-5\sum_{i=1}^{7}a_i\bigl(g_i^4-(g_i-d_i)^4\bigr),\\ T&=\sum_{i=1}^{7}\bigl(g_i^5-(g_i-d_i)^5\bigr),\\ x_i&=a_iT+Sg_i, \quad y_i=a_iT+S(g_i-d_i) \quad (1\le i\le 7)\end{aligned}\\[6pt] \sum_{i=1}^{7}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=2,5\end{gathered}$$

**Parameters.** $\sum_{i=1}^{7}a_id_i=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^4d_i=0 \quad\text{and}\quad \sum_{i=1}^{7}d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^3d_i(2g_i-d_i)=0 \quad\text{and}\quad \sum_{i=1}^{7}a_i^2d_i(3g_i^2-3g_id_i+d_i^2)=0$

**Infinitely many solutions.** All conditions but the last are linear: the first two determine the $d_i$, and the next two are linear in the $g_i$. The last is a quadric in the $g_i$. For $(a_i)=(26,\,22,\,21,\,4,\,7,\,19,\,11)$ and $(d_i)$ proportional to $(-1,\,-9373/5059,\,33774/5059,\,45032/5059,\,22516/5059,\,-11258/5059,\,-45032/5059)$ it has a rational point, found with the function qfsolve of PARI/GP, and a line through a rational point of a quadric meets it in a second rational point. So the solutions with these $a_i$ and $d_i$ are parameterised by the direction of that line in the space of the linear conditions (with $g_1=0$, since adding a multiple of the $a_i$ to the $g_i$ only moves the parameter of the line): the family has free parameters. The terms come from the line $x_i=a_i+tg_i$, $y_i=a_i+t(g_i-d_i)$, which at $t=0$ passes through a trivial solution. The conditions remove the lowest coefficients in $t$ of every equation; what is left of the equation for $k=5$ is linear in $t$, with root $t=S/T$, and the terms above are those of that point multiplied by $T$.

**In positive whole numbers.** A solution in positive whole numbers with the terms on these sides needs all terms of one sign; that holds on an open set of the parameters, and the solutions found there are primitive after removing the common factor.

**Trivial cases.** $S=0$, and parameters for which a term on one side equals a term on the other, such as $d_i=0$ for every $i$.

**Example.** $(a_i)=(26,\,22,\,21,\,4,\,7,\,19,\,11)$, $(d_i)=(-9754253824292756078300,\,-18072073748783554600100,\,65119622190484985923800,\,86826162920646647898400,\,43413081460323323949200,\,-21706540730161661974600,\,-86826162920646647898400)$, $(g_i)=(0,\,42872604001429010094804,\,82007133929328304781816,\,160322126464888754992017,\,-80026589453708880974592,\,51849941922792328784056,\,32686869616899156833888)$ gives a solution with 7 against 7 terms whose largest term has 90 digits.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with the line construction of the note cited, which states and proves it once for all its shapes.

*Verification. The conditions and the identity at 300 parameter points in exact rational arithmetic; 278 of them gave distinct primitive solutions in positive whole numbers with 7 against 7 distinct terms that hold for exactly these powers among $k=1,\dots,9$; 300 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k25-7-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-7-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k25-7-7'), ',2,5,', 7, 7, NULL, NULL, '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k35-6-7', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k35-6-7'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=3,5),\,6,\,7)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=-15a^2-80ab+38b^2, & x_2&=-15a^2+240ab+38b^2, & x_3&=-15a^2-160ab+38b^2,\\ x_4&=30a^2+40ab+76b^2, & x_5&=30a^2+120ab+76b^2, & x_6&=30a^2-160ab+76b^2,\\ y_1&=-15a^2-240ab+38b^2, & y_2&=-15a^2+80ab+38b^2, & y_3&=-15a^2+160ab+38b^2,\\ y_4&=30a^2-120ab+76b^2, & y_5&=30a^2-40ab+76b^2, & y_6&=30a^2+160ab+76b^2,\\ y_7&=240ab\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{7}y_i^k,\quad k=3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters $a,b$ are free, and each interval of $|a/b|$ named for a shape contains infinitely many rationals. The ratios $a/b$, $-a/b$ and $38b/(15a)$ give the same solution; apart from this, different ratios give solutions that are not proportional. The identity comes from a line through the trivial solution with $1,1,1,2,2,2$ on both sides. For odd powers a term may be moved across with a minus sign, so the trivial solution is written as pairs $C$ and $-C$ and the line as pairs $(C+tU_i,\,-C+tV_i)$, three with $C=1$ and three with $C=2$, together with one extra term $tW$. Linear conditions on the directions and two quadric conditions, met by explicit rational values with one direction left free, make the sum of cubes vanish identically and the sum of fifth powers equal to $t^4(M+Nt)$; the root $t=-M/N$, with denominators cleared, gives terms that are quadratic forms in $a,b$, where $a/b$ is a fixed multiple of the free value.

**In positive whole numbers.** Only odd powers occur, so a negative term moves to the other side with its sign changed and the identity still holds; which terms are negative depends on $a/b$, and this is why one identity gives several shapes. As written all terms are positive for $0<a/b<(\sqrt{14970}-120)/15$, about $0.157$. With $t=|a/b|$ the shape is 6 against 7 for $t<(\sqrt{2170}-40)/15$ (about $0.439$) and for $t>(\sqrt{2170}+40)/15$ (about $5.772$); 5 against 8 for $t$ between about $0.439$ and $0.527$, between about $0.789$ and $3.211$ and between about $4.806$ and $5.772$; 4 against 9 for $t$ between about $0.527$ and $0.789$ and between about $3.211$ and $4.806$. The ends are the positive roots of $15t^2+80t-38$, $15t^2-80t-38$, $15t^2-80t+38$ and $15t^2-60t+38$, namely $(\sqrt{2170}\pm40)/15$, $(40\pm\sqrt{1030})/15$ and $(30\pm\sqrt{330})/15$. The intervals are symmetric under $t\mapsto 38/(15t)$, which gives the same solution.

**Trivial cases.** $ab=0$.

**Example.** $(a,b)=(19,3)$: $9^k+42^k+151^k+242^k+322^k+329^k=71^k+82^k+162^k+169^k+240^k+249^k+362^k$ for $k=3,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with a line through a trivial solution; the note cited states the construction.

*Verification. Exact integer arithmetic: the identity at 500 random integer points holds for exactly $k=3,5$ among $k=1,\dots,9$, and all coprime $1\le a,b\le160$ give primitive positive solutions of the shape the stated intervals predict; 500 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k35-6-7';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k35-6-7'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k35-6-7'), ',3,5,', 6, 7, '["9", "42", "151", "242", "322", "329"]', '["71", "82", "162", "169", "240", "249", "362"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k35-6-7'), ',3,5,', 4, 9, '["174", "193", "254", "287"]', '["14", "26", "33", "94", "113", "127", "207", "240", "294"]', 'For $(40-\sqrt{1030})/15<|a/b|<(30-\sqrt{330})/15$ and $(30+\sqrt{330})/15<|a/b|<(40+\sqrt{1030})/15$, that is about $0.527$ to $0.789$ and $3.211$ to $4.806$: the negative terms, moved to the other side, leave 4 terms against 9.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k35-6-7'), ',3,5,', 5, 8, '["22", "138", "218", "229", "251"]', '["58", "62", "69", "91", "149", "171", "240", "258"]', 'For $(\sqrt{2170}-40)/15<|a/b|<(40-\sqrt{1030})/15$, $(30-\sqrt{330})/15<|a/b|<(30+\sqrt{330})/15$ and $(40+\sqrt{1030})/15<|a/b|<(\sqrt{2170}+40)/15$, that is about $0.439$ to $0.527$, $0.789$ to $3.211$ and $4.806$ to $5.772$: the negative terms, moved to the other side, leave 5 terms against 8.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k15-4-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-4-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,5),\,4,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}P&=455173323a^6+954979461a^4b^2+954555021a^2b^4-955404097b^6,\\ Q&=786137a^4-129150a^2b^2+931209b^4,\\ x_1&=-2P+(10959a^2+6336ab+1711b^2)Q, & x_2&=4P+(17286a^2-396ab-3422b^2)Q,\\ x_3&=6P+(-570a^2+792ab+12258b^2)Q, & x_4&=11880abQ,\\ y_1&=-2P+(10959a^2-6336ab+1711b^2)Q, & y_2&=-3P+(3189a^2+12672ab-6129b^2)Q,\\ y_3&=3P+(-3189a^2+12672ab+6129b^2)Q, & y_4&=4P+(17286a^2+396ab-3422b^2)Q,\\ y_5&=6P+(-570a^2-792ab+12258b^2)Q\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters $a,b$ are free, and each interval of $|a/b|$ named for a shape contains infinitely many rationals. The ratios $a/b$ and $-a/b$ give the same solution; apart from this, different ratios give solutions that are not proportional. The identity comes from a line through the trivial solution with $2,3,4,6$ on both sides. For odd powers a term may be moved across with a minus sign, so the trivial solution is written as pairs $C$ and $-C$ and the line as pairs $(C+tU_i,\,-C+tV_i)$ with $C=2,3,4,6$, together with one extra term $tW$. The sums $U_i+V_i=16,-32,-1,2$ satisfy $\sum C^4(U_i+V_i)=0$, and $W=15$ makes the sum of first powers vanish; what remains for the differences $U_i-V_i$ is one linear condition and one quadric; with the direction along which the quadric is degenerate removed, this is a conic with a rational point, so the differences are quadratic in $a,b$. The sum of fifth powers is then $t^4(M+Nt)$, and the root $t=-M/N$, with denominators cleared, gives the terms.

**In positive whole numbers.** Only odd powers occur, so a negative term moves to the other side with its sign changed and the identity still holds; which terms are negative depends on $a/b$, and this is why one identity gives several shapes. As written all terms are positive for $a/b$ between about $0.577$ and $9.461$. With $t=|a/b|$ the shape is 4 against 5 for $t$ below about $0.562$ and above about $0.577$, and 3 against 6 in between; the two ends are real roots of $y_4$ and $x_2$, sextics in $a/b$.

**Trivial cases.** $ab=0$.

**Example.** $(a,b)=(1,1)$: $4716942120^k+6756759640^k+6841661440^k+7069127082^k=1810256512^k+2807103087^k+6440201466^k+7071222448^k+7255706769^k$ for $k=1,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with a line through a trivial solution; the note cited states the construction.

*Verification. Exact integer arithmetic: the identity at 500 random integer points holds for exactly $k=1,5$ among $k=1,\dots,9$, and all coprime $1\le a,b\le160$ give primitive positive solutions of the shape the stated intervals predict; 500 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k15-4-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-4-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-4-5'), ',1,5,', 4, 5, '["4716942120", "6756759640", "6841661440", "7069127082"]', '["1810256512", "2807103087", "6440201466", "7071222448", "7255706769"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-4-5'), ',1,5,', 3, 6, '["456138048600", "624952205286", "673042672144"]', '["4083279568", "26325923672", "186495420304", "252121437513", "564133798806", "720973066167"]', 'For $|a/b|$ between about $0.562$ and $0.577$, where $y_4$ and $x_2$ have opposite signs: the negative terms, moved to the other side, leave 3 terms against 6.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k15-4-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-4-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,5),\,4,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}P&=36162302a^6+87459000a^4b^2+87447714a^2b^4-87108884b^6,\\ Q&=786137a^4-129150a^2b^2+931209b^4,\\ x_1&=-2P+(983a^2+576ab+155b^2)Q, & x_2&=4P+(1598a^2-36ab-310b^2)Q,\\ x_3&=6P+(-12a^2+72ab+1116b^2)Q, & x_4&=1152abQ,\\ y_1&=-2P+(983a^2-576ab+155b^2)Q, & y_2&=-3P+(270a^2+1152ab-558b^2)Q,\\ y_3&=3P+(-270a^2+1152ab+558b^2)Q, & y_4&=4P+(1598a^2+36ab-310b^2)Q,\\ y_5&=6P+(-12a^2-72ab+1116b^2)Q, & y_6&=72abQ\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=1,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters $a,b$ are free, and each interval of $|a/b|$ named for a shape contains infinitely many rationals. The ratios $a/b$ and $-a/b$ give the same solution; apart from this, different ratios give solutions that are not proportional. The identity comes from a line through the trivial solution with $2,3,4,6$ on both sides. For odd powers a term may be moved across with a minus sign, so the trivial solution is written as pairs $C$ and $-C$ and the line as pairs $(C+tU_i,\,-C+tV_i)$ with $C=2,3,4,6$, together with two extra terms $tW_1$, $tW_2$. The sums $U_i+V_i=16,-32,-1,2$ satisfy $\sum C^4(U_i+V_i)=0$, and $(W_1,W_2)=(16,-1)$ makes the sum of first powers vanish; what remains for the differences $U_i-V_i$ is one linear condition and one quadric; with the direction along which the quadric is degenerate removed, this is a conic with a rational point, so the differences are quadratic in $a,b$. The sum of fifth powers is then $t^4(M+Nt)$, and the root $t=-M/N$, with denominators cleared, gives the terms.

**In positive whole numbers.** Only odd powers occur, so a negative term moves to the other side with its sign changed and the identity still holds; which terms are negative depends on $a/b$, and this is why one identity gives several shapes. As written all terms are positive for $a/b$ between about $0.574$ and $9.461$. With $t=|a/b|$ the shape is 4 against 6 for $t$ between about $0.241$ and $0.558$ and between about $0.574$ and $9.461$; 3 against 7 for $t$ between about $0.558$ and $0.574$; 5 against 5 for $t$ below about $0.241$ and above about $9.461$. The ends are real roots of $y_2$, $y_4$, $x_2$ and $y_3$, sextics in $a/b$.

**Trivial cases.** $ab=0$.

**Example.** $(a,b)=(1,1)$: $457400448^k+618561920^k+621065480^k+652869822^k=28587528^k+161161472^k+250080237^k+595694766^k+649653008^k+664720659^k$ for $k=1,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with a line through a trivial solution; the note cited states the construction.

*Verification. Exact integer arithmetic: the identity at 500 random integer points holds for exactly $k=1,5$ among $k=1,\dots,9$, and all coprime $1\le a,b\le160$ give primitive positive solutions of the shape the stated intervals predict; 500 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k15-4-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-4-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-4-6'), ',1,5,', 4, 6, '["457400448", "618561920", "621065480", "652869822"]', '["28587528", "161161472", "250080237", "595694766", "649653008", "664720659"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-4-6'), ',1,5,', 3, 7, '["109865508480", "143385194742", "151221725968"]', '["2433334096", "4433260184", "6866594280", "41356217488", "55797169761", "129652006182", "163933847199"]', 'For $|a/b|$ between about $0.558$ and $0.574$, where $y_4$ and $x_2$ have opposite signs: the negative terms, moved to the other side, leave 3 terms against 7.');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k15-4-6'), ',1,5,', 5, 5, '["2025965448", "91768825192", "118209315249", "170912414346", "207849235760"]', '["32415447168", "53378420913", "124184272360", "174964345242", "205823270312"]', 'For $|a/b|$ below about $0.241$ and above about $9.461$: the negative terms, moved to the other side, leave 5 terms against 5.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k135-6-9', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k135-6-9'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,3,5),\,6,\,9)$', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=160a^2+3840ab+20435b^2, & x_2&=160a^2-2560ab+20435b^2, & x_3&=160a^2-1280ab+20435b^2,\\ x_4&=-128a^2+320ab+16348b^2, & x_5&=-128a^2+7680ab+16348b^2, & x_6&=3840ab,\\ y_1&=160a^2+2560ab+20435b^2, & y_2&=160a^2-3840ab+20435b^2, & y_3&=160a^2+1280ab+20435b^2,\\ y_4&=-128a^2+8000ab+16348b^2, & y_5&=-128a^2-320ab+16348b^2, & y_6&=-128a^2-7680ab+16348b^2,\\ y_7&=128a^2+8000ab-16348b^2, & y_8&=1920ab, & y_9&=1920ab\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{9}y_i^k,\quad k=1,3,5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters $a,b$ are free, and each interval of $|a/b|$ named for a shape contains infinitely many rationals. The ratios $a/b$, $-a/b$ and $4087b/(32a)$ give the same solution; apart from this, different ratios give solutions that are not proportional. The identity comes from a line through the trivial solution with $1,1,1,\tfrac45,\tfrac45,\tfrac45$ on both sides. For odd powers a term may be moved across with a minus sign, so the trivial solution is written as pairs $C$ and $-C$ and the line as pairs $(C+tU_i,\,-C+tV_i)$, three with $C=1$ and three with $C=4/5$, together with three extra terms $tW_j$, $(W_1,W_2,W_3)=(-\tfrac32,-\tfrac32,3)$, whose sum is $0$, so that the sum of first powers vanishes. Linear conditions on the directions and two quadric conditions, met by explicit rational values with one direction left free, make the sum of cubes vanish identically and the sum of fifth powers equal to $t^4(M+Nt)$; the root $t=-M/N$, with denominators cleared, gives terms that are quadratic forms in $a,b$, where $a/b$ is a fixed multiple of the free value.

**In positive whole numbers.** Only odd powers occur, so a negative term moves to the other side with its sign changed and the identity still holds; which terms are negative depends on $a/b$, and this is why one identity gives several shapes. As written all terms are positive for $(\sqrt{70674}-250)/8<a/b<(\sqrt{65774}-240)/8$, about $1.981$ to $2.058$. With $t=|a/b|$ the shape is 6 against 9 there, for $(\sqrt{8274}-10)/8<t<(\sqrt{8274}+10)/8$ (about $10.120$ to $12.620$) and for $(\sqrt{65774}+240)/8<t<(\sqrt{70674}+250)/8$ (about $62.058$ to $64.481$); for all other $t$ it is 7 against 8, a shape already known for $k=1,3,5$. The ends are the positive roots of $32t^2\pm2000t-4087$, $32t^2\pm1920t-4087$ and $32t^2\pm80t-4087$, and the intervals are symmetric under $t\mapsto 4087/(32t)$, which gives the same solution. Since $y_8=y_9$, every solution has a repeated term.

**Trivial cases.** $ab=0$.

**Example.** $(a,b)=(61,6)$: $576^k+576^k+1475^k+1859^k+2308^k+2492^k=4^k+61^k+188^k+323^k+707^k+1152^k+2212^k+2243^k+2396^k$ for $k=1,3,5$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search with a line through a trivial solution; the note cited states the construction.

*Verification. Exact integer arithmetic: the identity at 500 random integer points holds for exactly $k=1,3,5$ among $k=1,\dots,9$, and all coprime $1\le a,b\le160$ give primitive positive solutions of the shape the stated intervals predict; 500 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A line through a trivial solution gives families for small systems of powers, note on this site](https://powersums.jorisperrenet.com/research/line-through-a-trivial-solution/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k135-6-9';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k135-6-9'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k135-6-9'), ',1,3,5,', 6, 9, '["576", "576", "1475", "1859", "2308", "2492"]', '["4", "61", "188", "323", "707", "1152", "2212", "2243", "2396"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k16-4-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-4-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,6),\,4,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}P&=b^4-10000a^4,\\ Q&=10bP-16104a^4b+161040a^5,\\ S&=483120ab(b^4P^5-16104^4a^{20}b^4+161040^4a^{24}),\\ T&=16Q^6,\\ x_1&=aT+11bPS, & x_2&=10aT-16104a^4bS,\\ x_3&=11aT-bPS, & x_4&=bT+161040a^5S,\\ y_1&=aT-11bPS, & y_2&=10aT+16104a^4bS,\\ y_3&=11aT+bPS, & y_4&=bT-161040a^5S,\\ y_5&=2QS\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,6\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free. All terms are positive on open intervals of the ratio $b/a$, and different ratios give different primitive solutions, so there are infinitely many.

**In positive whole numbers.** Powers of both parities occur, so a solution in positive whole numbers needs all terms of one sign. For $a>0$ all terms are positive when $b/a$ lies in about $(0,\,0.338)$, $(5.035,\,9.549)$ or $(10.368,\,\infty)$. The terms are homogeneous of odd degree in $a,b$, so $a<0$ gives the same solutions with all signs changed.

**Trivial cases.** $ab=0$ and $b=\pm10a$, where all terms vanish or the pairs cancel.

**Example.** $(a,b)=(1,12)$: $18533248^k+132960930^k+146562328^k+160985701^k=8199848^k+9159150^k+134370030^k+147501728^k+159811451^k$ for $k=1,6$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search; the device of pairs whose difference is a multiple of the parameter is that of Aleksandr''s (6, 4, 5) family. The four pairs have centres $a,10a,11a,b$ and differences proportional to $11bP,\,-16104a^4b,\,-bP,\,161040a^5$, and the one extra term is twice the sum of these differences, which gives the equation for $k=1$. The note states the construction once for all eight shapes.

*Verification. The identity in exact integers at 200 random parameter points, holding for exactly $k=1,6$ among $k=1,\dots,9$ and agreeing with the general construction of the note; 302 distinct primitive solutions in positive whole numbers with 4 against 5 terms on a grid of parameters; 200 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A symmetric line through a trivial solution gives families with largest power 6, note on this site](https://powersums.jorisperrenet.com/research/symmetric-line-largest-power-six/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k16-4-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-4-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-4-5'), ',1,6,', 4, 5, '["18533248", "132960930", "146562328", "160985701"]', '["8199848", "9159150", "134370030", "147501728", "159811451"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k16-5-5', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-5-5'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,6),\,5,\,5)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=1978376400b^5,\\ T&=(a+78b)^6-a^6,\\ x_1&=T+44bS, & x_2&=10T-6bS, & x_3&=11T-4bS,\\ x_4&=12T+5bS, & x_5&=aS,\\ y_1&=T-44bS, & y_2&=10T+6bS, & y_3&=11T+4bS,\\ y_4&=12T-5bS, & y_5&=(a+78b)S\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k+x_5^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k,\quad k=1,6\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free. All terms are positive for $a,b>0$, and different ratios $a:b$ give different primitive solutions, so there are infinitely many.

**In positive whole numbers.** Powers of both parities occur, so a solution in positive whole numbers needs all terms of one sign. For $a,b>0$ all terms are positive, since then $T\ge 78^6b^6>44bS$. The substitution $a\mapsto -78b-a$ gives the same solutions with the sides exchanged and all signs changed.

**Trivial cases.** $b=0$ and $a=-39b$, where all terms vanish or the pairs cancel; $a=0$ and $a=-78b$ make an extra term zero.

**Example.** $(a,b)=(6,1)$: $2310^k+85304^k+681330^k+750464^k+822293^k=32340^k+51424^k+685950^k+753544^k+818443^k$ for $k=1,6$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search; the device of pairs whose difference is a multiple of the parameter is that of Aleksandr''s (6, 4, 5) family. The four pairs have centres $1,10,11,12$ and differences $44b,-6b,-4b,5b$, and the two extra terms differ by $78b$, twice the sum of the differences, which gives the equation for $k=1$. The note states the construction once for all eight shapes.

*Verification. The identity in exact integers at 200 random parameter points, holding for exactly $k=1,6$ among $k=1,\dots,9$ and agreeing with the general construction of the note; 555 distinct primitive solutions in positive whole numbers with 5 against 5 terms on a grid of parameters; 200 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A symmetric line through a trivial solution gives families with largest power 6, note on this site](https://powersums.jorisperrenet.com/research/symmetric-line-largest-power-six/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k16-5-5';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-5-5'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-5-5'), ',1,6,', 5, 5, '["2310", "85304", "681330", "750464", "822293"]', '["32340", "51424", "685950", "753544", "818443"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k16-4-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-4-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,6),\,4,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=1978376400b^5,\\ T&=a^6+(78b-a)^6,\\ x_1&=T+44bS, & x_2&=10T-6bS, & x_3&=11T-4bS,\\ x_4&=12T+5bS,\\ y_1&=T-44bS, & y_2&=10T+6bS, & y_3&=11T+4bS,\\ y_4&=12T-5bS, & y_5&=aS, & y_6&=(78b-a)S\end{aligned}\\[6pt] x_1^k+x_2^k+x_3^k+x_4^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=1,6\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free. All terms are positive on two open intervals of the ratio $a/b$, and different ratios give different primitive solutions, so there are infinitely many.

**In positive whole numbers.** Powers of both parities occur, so a solution in positive whole numbers needs all terms of one sign. For $b>0$ all terms are positive exactly when $0<a<78b$ and $T>87048561600\,b^6$, that is for $a/b$ in about $(0,\,11.428)$ or $(66.572,\,78)$. The substitution $a\mapsto 78b-a$ exchanges $y_5$ and $y_6$, so both intervals give the same solutions.

**Trivial cases.** $b=0$; $a=0$ and $a=78b$ make an extra term zero, and $a=39b$ makes $y_5=y_6$.

**Example.** $(a,b)=(6,1)$: $34932512^k+213159090^k+235268792^k+259515629^k=1831830^k+8065672^k+21981960^k+216822750^k+237711232^k+256462579^k$ for $k=1,6$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search; the device of pairs whose difference is a multiple of the parameter is that of Aleksandr''s (6, 4, 5) family. The four pairs have centres $1,10,11,12$ and differences $44b,-6b,-4b,5b$, and the two extra terms add up to $78b$, twice the sum of the differences, which gives the equation for $k=1$. The note states the construction once for all eight shapes.

*Verification. The identity in exact integers at 200 random parameter points, holding for exactly $k=1,6$ among $k=1,\dots,9$ and agreeing with the general construction of the note; 657 distinct primitive solutions in positive whole numbers with 4 against 6 terms on a grid of parameters; 200 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A symmetric line through a trivial solution gives families with largest power 6, note on this site](https://powersums.jorisperrenet.com/research/symmetric-line-largest-power-six/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k16-4-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-4-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-4-6'), ',1,6,', 4, 6, '["34932512", "213159090", "235268792", "259515629"]', '["1831830", "8065672", "21981960", "216822750", "237711232", "256462579"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k16-5-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-5-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,6),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=1978376400c^5,\\ T&=a^6+(b+78c-a)^6-b^6,\\ x_1&=T+44cS, & x_2&=10T-6cS, & x_3&=11T-4cS,\\ x_4&=12T+5cS, & x_5&=bS,\\ y_1&=T-44cS, & y_2&=10T+6cS, & y_3&=11T+4cS,\\ y_4&=12T-5cS, & y_5&=aS, & y_6&=(b+78c-a)S\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,6\end{gathered}$$

**Parameters.** $a,\ b,\ c \text{ free}$

**Infinitely many solutions.** The parameters are free. All terms are positive on an open region of the parameters, and parameters that are not proportional give different primitive solutions, so there are infinitely many.

**In positive whole numbers.** Powers of both parities occur, so a solution in positive whole numbers needs all terms of one sign. For $c>0$ all terms are positive exactly when $a>0$, $b>0$, $a<b+78c$ and $T>87048561600\,c^6$, an open region that contains $(a,b,c)=(6,5,1)$. On a further region, for instance at $(a,b,c)=(-1,-200,1)$, all terms are negative.

**Trivial cases.** $c=0$ and $T=0$; $a=0$, $b=0$ and $a=b+78c$ make an extra term zero.

**Example.** $(a,b,c)=(6,5,1)$: $59475^k+1776521^k+12460040^k+13736971^k+15097167^k=71370^k+729761^k+915915^k+12602780^k+13832131^k+14978217^k$ for $k=1,6$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search; the device of pairs whose difference is a multiple of the parameter is that of Aleksandr''s (6, 4, 5) family. The four pairs have centres $1,10,11,12$ and differences $44c,-6c,-4c,5c$, and the extra terms on the right add up to $78c$ more than the one on the left, twice the sum of the differences, which gives the equation for $k=1$. The note states the construction once for all eight shapes.

*Verification. The identity in exact integers at 200 random parameter points, holding for exactly $k=1,6$ among $k=1,\dots,9$ and agreeing with the general construction of the note; 456 distinct primitive solutions in positive whole numbers with 5 against 6 terms on a grid of parameters; 200 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A symmetric line through a trivial solution gives families with largest power 6, note on this site](https://powersums.jorisperrenet.com/research/symmetric-line-largest-power-six/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k16-5-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-5-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k16-5-6'), ',1,6,', 5, 6, '["59475", "1776521", "12460040", "13736971", "15097167"]', '["71370", "729761", "915915", "12602780", "13832131", "14978217"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k26-5-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k26-5-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,6),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=164864700,\\ T&=a^2b^2(a^4-b^4)^2,\\ x_1&=T-44S, & x_2&=10T+6S, & x_3&=11T+4S,\\ x_4&=12T-5S, & x_5&=(a^2+b^2)S,\\ y_1&=T+44S, & y_2&=10T-6S, & y_3&=11T-4S,\\ y_4&=12T+5S, & y_5&=(a^2-b^2)S, & y_6&=2abS\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=2,6\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free, and different values give different primitive solutions, so there are infinitely many.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $ab=0$ and $a=\pm b$.

**Example.** $(a,b)=(5,6)$: $6687^k+8348^k+8473^k+11341^k+16653^k=3003^k+5072^k+6289^k+9417^k+12683^k+16380^k$ for $k=2,6$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search; the device of pairs whose difference is a multiple of the parameter is that of Aleksandr''s (6, 4, 5) family. The four pairs have centres $1,10,11,12$ and differences $44,-6,-4,5$, and the extra terms are the Pythagorean triple $(a^2-b^2)^2+(2ab)^2=(a^2+b^2)^2$, which gives the equation for $k=2$. The note states the construction once for all eight shapes.

*Verification. The identity in exact integers at 200 random parameter points, holding for exactly $k=2,6$ among $k=1,\dots,9$ and agreeing with the general construction of the note; 435 distinct primitive solutions in positive whole numbers with 5 against 6 terms on a grid of parameters; 200 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A symmetric line through a trivial solution gives families with largest power 6, note on this site](https://powersums.jorisperrenet.com/research/symmetric-line-largest-power-six/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k26-5-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k26-5-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k26-5-6'), ',2,6,', 5, 6, '["6687", "8348", "8473", "11341", "16653"]', '["3003", "5072", "6289", "9417", "12683", "16380"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k26-6-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k26-6-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=2,6),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}S&=5495490,\\ T&=ab(a^4-b^4),\\ x_1&=T+44S, & x_2&=10T-6S, & x_3&=11T-4S,\\ x_4&=12T+5S, & x_5&=(a+2b)S, & x_6&=(2a-b)S,\\ y_1&=T-44S, & y_2&=10T+6S, & y_3&=11T+4S,\\ y_4&=12T-5S, & y_5&=(a-2b)S, & y_6&=(2a+b)S\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=2,6\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free, and different values give different primitive solutions, so there are infinitely many.

**In positive whole numbers.** Only even powers occur, so taking absolute values gives a positive solution.

**Trivial cases.** $ab=0$ and $a=\pm b$; $a=\pm2b$ and $b=\pm2a$ make an extra term zero, and $a=\pm3b$ and $b=\pm3a$ repeat a term.

**Example.** $(a,b)=(17,4)$: $142^k+242^k+573^k+825^k+990^k+1486^k=243^k+297^k+506^k+538^k+1254^k+1418^k$ for $k=2,6$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search; the device of pairs whose difference is a multiple of the parameter is that of Aleksandr''s (6, 4, 5) family. The four pairs have centres $1,10,11,12$ and differences $44,-6,-4,5$, and the extra terms satisfy $(a+2b)^2+(2a-b)^2=(a-2b)^2+(2a+b)^2$, which gives the equation for $k=2$. The note states the construction once for all eight shapes.

*Verification. The identity in exact integers at 200 random parameter points, holding for exactly $k=2,6$ among $k=1,\dots,9$ and agreeing with the general construction of the note; 820 distinct primitive solutions in positive whole numbers with 6 against 6 terms on a grid of parameters; 200 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A symmetric line through a trivial solution gives families with largest power 6, note on this site](https://powersums.jorisperrenet.com/research/symmetric-line-largest-power-six/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k26-6-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k26-6-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k26-6-6'), ',2,6,', 6, 6, '["142", "242", "573", "825", "990", "1486"]', '["243", "297", "506", "538", "1254", "1418"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k126-5-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k126-5-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=1,2,6),\,5,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}Q&=a^2-2ab+2b^2,\\ R&=b(a-2b),\\ S&=18255825R^3,\\ T&=742586a^2(a-b)^2Q^2,\\ x_1&=T+112RS, & x_2&=2T-105RS, & x_3&=7T-16RS,\\ x_4&=6T+35RS, & x_5&=26QS,\\ y_1&=T-112RS, & y_2&=2T+105RS, & y_3&=7T+16RS,\\ y_4&=6T-35RS, & y_5&=26a(a-2b)S, & y_6&=52b(a-b)S\end{aligned}\\[6pt] \sum_{i=1}^{5}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=1,2,6\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free. All terms are positive on two open intervals of the ratio $a/b$, and different ratios give different primitive solutions, so there are infinitely many.

**In positive whole numbers.** Powers of both parities occur, so a solution in positive whole numbers needs all terms of one sign. For $b>0$ all terms are positive when $a/b$ lies in about $(2,\,2.466)$ or $(6.295,\,\infty)$. The terms are homogeneous of even degree in $a,b$, so $b<0$ gives the same solutions.

**Trivial cases.** $ab(a-b)(a-2b)=0$.

**Example.** $(a,b)=(15,1)$: $4566854^k+29551144^k+55288849^k+169923397^k+197585208^k=649096^k+4520490^k+26954760^k+57722959^k+169112027^k+197956120^k$ for $k=1,2,6$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search; the device of pairs whose difference is a multiple of the parameter is that of Aleksandr''s (6, 4, 5) family. The four pairs have centres $1,2,7,6$ and differences $112R,-105R,-16R,35R$, and the extra terms satisfy the equations for $k=1$ and $k=2$, a conic that is parameterized through one of its rational points. The note states the construction once for all eight shapes.

*Verification. The identity in exact integers at 200 random parameter points, holding for exactly $k=1,2,6$ among $k=1,\dots,9$ and agreeing with the general construction of the note; 174 distinct primitive solutions in positive whole numbers with 5 against 6 terms on a grid of parameters; 200 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A symmetric line through a trivial solution gives families with largest power 6, note on this site](https://powersums.jorisperrenet.com/research/symmetric-line-largest-power-six/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k126-5-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k126-5-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k126-5-6'), ',1,2,6,', 5, 6, '["4566854", "29551144", "55288849", "169923397", "197585208"]', '["649096", "4520490", "26954760", "57722959", "169112027", "197956120"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-perrenet-k36-6-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k36-6-6'), 'Claude Fable 5.2 (AI)', 'Perrenet $((k=3,6),\,6,\,6)$', '**Identity.**

$$\begin{gathered}\begin{aligned}P&=3a^2b+3ab^2,\\ Q&=3a^2b-3ab^2,\\ R&=10778830454,\\ S&=268634343288698779392000a^5b^5,\\ T&=(Q-R)^6+(P+R)^6-(P-R)^6-(Q+R)^6,\\ x_1&=3T+13728abS, & x_2&=13T-20064abS, & x_3&=22T-1872abS,\\ x_4&=16T+16302abS, & x_5&=(Q-R)S, & x_6&=(P+R)S,\\ y_1&=3T-13728abS, & y_2&=13T+20064abS, & y_3&=22T+1872abS,\\ y_4&=16T-16302abS, & y_5&=(P-R)S, & y_6&=(Q+R)S\end{aligned}\\[6pt] \sum_{i=1}^{6}x_i^k=\sum_{i=1}^{6}y_i^k,\quad k=3,6\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free. All terms have one sign on an open region of the parameters, and different values give different primitive solutions, so there are infinitely many.

**In positive whole numbers.** Powers of both parities occur, so a solution in positive whole numbers needs all terms of one sign. The extra terms have one sign only when $|P|>R$ and $|Q|>R$. For $b=1$ all twelve terms have one sign exactly when $|a|\ge 59942$, among $|a|\le 300000$. In general they have the sign of $a$ once $|a|$ is large compared with $|b|$, since $T$ then grows like $a^9$ and $abS$ like $a^6$.

**Trivial cases.** $ab=0$.

**Example.** $(a,b)=(24493,6)$ gives a solution with 6 against 6 terms whose largest term has 23 digits, for $k=3,6$.

**Credit.** Joris Perrenet, 2026. Found in December 2026 by a computer search; the device of pairs whose difference is a multiple of the parameter is that of Aleksandr''s (6, 4, 5) family. The four pairs have centres $3,13,22,16$, which satisfy $(3+22)(3^2+22^2)=(13+16)(13^2+16^2)$, and differences $6ab$ times $2288,-3344,-312,2717$; the extra terms satisfy the equation for $k=3$. The note states the construction once for all eight shapes.

*Verification. The identity in exact integers at 200 random parameter points, holding for exactly $k=3,6$ among $k=1,\dots,9$ and agreeing with the general construction of the note; 358 distinct primitive solutions in positive whole numbers with 6 against 6 terms on a grid of parameters; 200 parameter points, in exact integer arithmetic.*', '- [J. Perrenet, A symmetric line through a trivial solution gives families with largest power 6, note on this site](https://powersums.jorisperrenet.com/research/symmetric-line-largest-power-six/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-perrenet-k36-6-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k36-6-6'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-perrenet-k36-6-6'), ',3,6,', 6, 6, '["1000534202656956000", "1281294570629269845000", "1555979264594192445981", "6048438758970284055251", "7801947906818094262232", "10515757811001506169194"]', '["1314655405816698000", "1280980449426110103000", "1316409493651029213981", "6398579193425676471251", "7517458803823087924232", "10548426416130119337194"]', '');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-pearson-5-1-6', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-6'), 'Claude Fable 5.2 (AI)', 'Pearson $(5,\,1,\,6)$: on a curve of genus 1', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=a+b,\\ y_1&=a-b, & y_2&=b+c, & y_3&=b-c,\\ y_4&=b+d, & y_5&=b-d, & y_6&=3b\end{aligned}\\[6pt] x_1^k=y_1^k+y_2^k+y_3^k+y_4^k+y_5^k+y_6^k,\quad k=5\end{gathered}$$

**Parameters.** $127969(a^2-c^2-d^2)=352800b^2-100800cd \quad\text{and}\quad 100800(a^2+2b^2+c^2+d^2)=127969(7b^2+2cd)$

**Infinitely many solutions.** For all $a,b,c,d$, $x_1^5-\sum y_i^5=5bG$ with $G=2M^2-2S^2+4p^2-49W^2=2(M-S)(M+S)-(7W-2p)(7W+2p)$, where $M=a^2+b^2$, $S=b^2+c^2+d^2$, $p=cd$, $W=b^2$; the two conditions say $2(M-S)=\lambda(7W-2p)$ and $\lambda(M+S)=7W+2p$ with $\lambda=100800/127969$, so $G=0$ on them. The two quadrics meet in a curve of genus 1 through $(a,b,c,d)=(337,120,288,175)$; eliminating $a^2$ leaves a conic in $(b:c:d)$, parameterised through $(120:288:175)$, over which $a^2$ is a quartic. Its Jacobian has the minimal model $Y^2=X^3-458965953466346354781671560681221363409X+974813548536364565591892007296422358506067114883792137600$, torsion $\mathbb{Z}/2\times\mathbb{Z}/2$, and the image of the point $(a,b,c,d)=(337,120,-288,-175)$ is $(X,Y)=(-9000539051146445298531551/705600,\,-40865588102413755976840579584122961457/592704000)$, of infinite order (canonical height $23.2939\ldots$). The source proves that infinitely many of the points lie in the region $a>b>0$, $|c|<b$, $|d|<b$, where all seven terms are positive.

**In positive whole numbers.** Only the odd power $k=5$ occurs. The starting point $(337,120,288,175)$ gives the signed $457^5=217^5+408^5-168^5+295^5-55^5+360^5$, that is $55^5+168^5+457^5=217^5+295^5+360^5+408^5$, of shape $(5,3,4)$. Small multiples of the point give solutions of shapes $(5,3,4)$ and $(5,2,5)$; the first point with all six terms positive found here is the tenth multiple, with $x_1$ of 1824 digits, which matches the size of the source''s smallest member (its $n=19$).

**Trivial cases.** $b=0$.

**Example.** The smallest known member with six positive terms has $x_1=387248684370\ldots863657$ (1824 digits) and $y_i$ of 1823 and 1824 digits; it is too long to print.

**Credit.** John Pearson, 2026. Cell 5.1.6: "John Pearson (2026) found infinitely many primitive solutions on one curve of genus 1"; sources list: "John Pearson, December 2026". The source writes $z,a_1,a_2,w$ for $a,c,d,b$ here. The source leaves open whether the curve appears in the literature; it gives the solutions as data files only (/data/5-1-6-n19.txt, /data/5-1-6-n57.txt).

*Verification. The polynomial identity $x_1^5-\sum y_i^5=5bG$ at 200 random integer points; the starting point on both quadrics in exact rationals; the Jacobian, torsion, root number $-1$ and the order and height of the point with PARI/GP (ellfromeqn, ellminimalmodel, elltors, ellorder, ellheight); and the exact identity at the twelve multiples $nP$, $n=1,\dots,12$, each with the three translates by 2-torsion, and at $n=29$; 39 parameter points, in exact integer arithmetic.*', '- [J. Pearson, Sums of Powers, cell 5.1.6](https://www.sumsofpowers.com/cell/5.1.6/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-pearson-5-1-6';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-6'), 'elliptic');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-6'), ',5,', 1, 6, NULL, NULL, 'Only for points in the region $a>b>0$, $|c|<b$, $|d|<b$; the source estimates about 8% of odd multiples of its point there. Found here at the 10th and 29th multiples (1824 and 16432 digits).');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-6'), ',5,', 3, 4, '["55", "168", "457"]', '["217", "295", "360", "408"]', 'When $c$ and $d$ exceed $b$ in absolute value, $y_3$ and $y_5$ are negative and move to the left: $x_1^5+(c-b)^5+(d-b)^5=(a-b)^5+(b+c)^5+(b+d)^5+(3b)^5$ (the starting point and the 3rd, 6th, 8th, 9th, 11th, 12th multiples).');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-6'), ',5,', 2, 5, NULL, NULL, 'When exactly one of $y_3,y_5$ is negative (the 2nd, 4th, 5th and 7th multiples).');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-pearson-5-1-7-conic', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-conic'), 'Claude Fable 5.2 (AI)', 'Pearson $(5,\,1,\,7)$: the conic', '**Identity.**

$$\begin{gathered}\begin{aligned}P&=5b^2-4a^2,\\ x_1&=76a^2-200ab+415b^2,\\ y_1&=332a^2-200ab+95b^2, & y_2&=-280a^2+408ab+150b^2,\\ y_3&=-120a^2-408ab+350b^2, & y_4&=8P,\\ y_5&=10P, & y_6&=56P, & y_7&=70P\end{aligned}\\[6pt] x_1^k=\sum_{i=1}^{7}y_i^k,\quad k=5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free.

**In positive whole numbers.** Only $k=5$ occurs; negative terms move to the other side. Among the coprime pairs with $|a|\le 12$, $1\le b\le 12$, 71 distinct solutions have one fifth power against seven and 81 have two against six. The smallest, at $(a,b)=(0,1)$, is $83^5=8^5+10^5+19^5+30^5+56^5+70^5+70^5$, with the term $70$ twice.

**Trivial cases.** None known.

**Example.** $(a,b)=(-7,1)$: $93^5=8^5+10^5+14^5+29^5+56^5+70^5+86^5$.

**Credit.** John Pearson, 2026. Cell 5.1.7, family F1 ("the conic"), written there in $m,n$ with $D=5n^2-4m^2$; "John Pearson (2026) found three families of primitive solutions"; sources list: "John Pearson, December 2026". The source says the families "were not found in the sources checked".

*Verification. The identity in exact integers at the 183 coprime pairs with $|a|\le 12$, $1\le b\le 12$, each reduced to positive primitive form; 183 parameter points, in exact integer arithmetic.*', '- [J. Pearson, Sums of Powers, cell 5.1.7](https://www.sumsofpowers.com/cell/5.1.7/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-pearson-5-1-7-conic';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-conic'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-conic'), ',5,', 1, 7, '["93"]', '["8", "10", "14", "29", "56", "70", "86"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-conic'), ',5,', 2, 6, '["14", "221"]', '["16", "20", "93", "112", "140", "214"]', 'When exactly one term is negative; it moves to the left.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-pearson-5-1-7-hexagon', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-hexagon'), 'Claude Fable 5.2 (AI)', 'Pearson $(5,\,1,\,7)$: positive hexagon identity', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=386a^2+386a+386,\\ y_1&=-7a^2+128a+323, & y_2&=343a^2+208a+13,\\ y_3&=323a^2+518a+188, & y_4&=13a^2-182a+148,\\ y_5&=148a^2+478a+343, & y_6&=188a^2-142a-7,\\ y_7&=8a^2+8a+8\end{aligned}\\[6pt] x_1^k=\sum_{i=1}^{7}y_i^k,\quad k=5\end{gathered}$$

**Parameters.** $a \text{ free}$

**Infinitely many solutions.** The parameter is free (and may be rational: with $a=c/d$ the terms are binary quadratic forms in $c,d$).

**In positive whole numbers.** Only $k=5$ occurs. All seven terms are positive on six intervals of $a$, which the source proves and which a symmetry of the identity carries onto each other; among integers $|a|\le 300$ this happens for $a=14, 15, 16, 17, 18, 19, 20$. Otherwise the negative terms move across, giving mostly two fifth powers against six.

**Trivial cases.** None known.

**Example.** $a=16$: $35126^5=188^5+193^5+728^5+15283^5+15293^5+30383^5+30388^5$.

**Credit.** John Pearson, 2026. Cell 5.1.7, family F2 ("the hexagon"), parameter $k$ there; the source calls it "an all-positive instance of the hexagon identity of Kawada and Wooley (1998) and Tomita (2006)" and credits the family to John Pearson, December 2026.

*Verification. The identity in exact integers at $a=-60,\dots,60$, each reduced to positive primitive form, and at 1,100 coprime pairs $(c,d)$ in the homogeneous form; 121 parameter points, in exact integer arithmetic.*', '- [J. Pearson, Sums of Powers, cell 5.1.7](https://www.sumsofpowers.com/cell/5.1.7/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-pearson-5-1-7-hexagon';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-hexagon'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-hexagon'), ',5,', 1, 7, '["35126"]', '["188", "193", "728", "15283", "15293", "30383", "30388"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-hexagon'), ',5,', 2, 6, '["7", "386"]', '["8", "13", "148", "188", "323", "343"]', 'When one term is negative, for most integer $a$.');

INSERT INTO posts (slug, kind, state, published_at) VALUES ('family-pearson-5-1-7-frame', 'note', 'published', '2026-12-23 12:00:00');
INSERT INTO post_revisions (post_id, author_name, title, body, sources, comment)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-frame'), 'Claude Fable 5.2 (AI)', 'Pearson $(5,\,1,\,7)$: instance of the Sastry frame', '**Identity.**

$$\begin{gathered}\begin{aligned}x_1&=5a^5+1490841b^5,\\ y_1&=1490841b^5-5a^5, & y_2&=5a^5+1244421b^5,\\ y_3&=5a^5-1244421b^5, & y_4&=1110a^3b^2,\\ y_5&=81918ab^4, & y_6&=142080ab^4, & y_7&=145632ab^4\end{aligned}\\[6pt] x_1^k=\sum_{i=1}^{7}y_i^k,\quad k=5\end{gathered}$$

**Parameters.** $a,\ b \text{ free}$

**Infinitely many solutions.** The parameters are free. It rests on the frame identity $(c+e)^5+(c-e)^5-(c+f)^5-(c-f)^5=20(e^2-f^2)c^3+10(e^4-f^4)c$ with $c=5a^5$, $e=1490841b^5$, $f=1244421b^5$.

**In positive whole numbers.** Only $k=5$ occurs. All seven terms are positive exactly when $1244421b^5<5a^5<1490841b^5$; otherwise one term moves across and the solution has two fifth powers against six.

**Trivial cases.** $ab=0$.

**Example.** $(a,b)=(37,3)$: $258946^5=5681^5+16189^5+89667^5+155520^5+159408^5+184815^5+237076^5$.

**Credit.** John Pearson, 2026. Cell 5.1.7, family F3 ("the frame"), written there in $u,w$; the source calls it "an instance of the frame of Sastry (1934) and Bang (1937)" and credits the family to John Pearson, December 2026.

*Verification. The identity in exact integers at the 359 coprime pairs with $1\le a,b\le 24$ and at the first 50 pairs in the positive range, each reduced to positive primitive form; 409 parameter points, in exact integer arithmetic.*', '- [J. Pearson, Sums of Powers, cell 5.1.7](https://www.sumsofpowers.com/cell/5.1.7/)', 'Transcribed from the sources named and checked in exact arithmetic');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id) WHERE slug = 'family-pearson-5-1-7-frame';
INSERT INTO post_parameterizations (post_id, grade) VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-frame'), 'family');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-frame'), ',5,', 1, 7, '["258946"]', '["5681", "16189", "89667", "155520", "159408", "184815", "237076"]', '');
INSERT INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note)
VALUES ((SELECT id FROM posts WHERE slug = 'family-pearson-5-1-7-frame'), ',5,', 2, 6, '["69067", "82892"]', '["1665", "13653", "23680", "24272", "69202", "82757"]', 'Outside $1244421b^5<5a^5<1490841b^5$: the negative one of $y_1,y_3$ moves to the left.');
