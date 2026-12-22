-- Date notes say where a date or a credit comes from. Many also recorded what the
-- site showed before a correction ("Previously credited to ...", "The date
-- shown before ... was the date of entry"). The site owner asked on 22 December
-- 2026 to drop that history: the first mention is the first mention, and the
-- earlier state of the site is of no use to a reader.
--
-- Each statement below replaces one distinct note by the same note without its
-- history sentence. Credits and dates are untouched. A note that is not found is
-- skipped, so the migration is safe to run on a database that differs.

UPDATE submissions SET date_note = 'No. 7 of Table VI of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 452, the 45 primitive (5,3,3) solutions with sum up to 8·10^12.'
WHERE date_note = 'No. 7 of Table VI of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 452, the 45 primitive (5,3,3) solutions with sum up to 8·10^12. Previously credited to Duncan Moore, 3 July 2026.';

UPDATE submissions SET date_note = 'In Moore''s file 3_3_5.txt of (5,3,3) solutions, last modified 1 September 2009 (archived copy), so found by then.'
WHERE date_note = 'In Moore''s file 3_3_5.txt of (5,3,3) solutions, last modified 1 September 2009 (archived copy), so found by then. The date shown before, June or July 2026, was the date of entry on this site.';

UPDATE submissions SET date_note = 'Subba Rao, J. London Math. Soc. 9 (1934), 172–173, as cited in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table IX, p. 456.'
WHERE date_note = 'Subba Rao, J. London Math. Soc. 9 (1934), 172–173, as cited in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table IX, p. 456. Previously credited to Jarosław Wróblewski with the placeholder date 2006.';

UPDATE submissions SET date_note = 'In Table IX of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456: the ten primitive solutions with sum up to 2.5·10^14.'
WHERE date_note = 'In Table IX of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456: the ten primitive solutions with sum up to 2.5·10^14. Previously credited to Jarosław Wróblewski with the placeholder date 2006.';

UPDATE submissions SET date_note = 'No. 8 of Table IX of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456.'
WHERE date_note = 'No. 8 of Table IX of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456. Previously credited to Jarosław Wróblewski with the placeholder date 2006.';

UPDATE submissions SET date_note = 'Printed in Brudno, Math. Comp. 30 (1976), Table 1, p. 647: the members of his family with terms below 1000 (manuscript received 28 July 1975).'
WHERE date_note = 'Printed in Brudno, Math. Comp. 30 (1976), Table 1, p. 647: the members of his family with terms below 1000 (manuscript received 28 July 1975). Previously credited to Jarosław Wróblewski with the placeholder date 2006.';

UPDATE submissions SET date_note = 'A numerical example of Choudhry''s 1999 method for the system h = 1, 2, 6, according to Chen Shuwen (eslpower.org).'
WHERE date_note = 'A numerical example of Choudhry''s 1999 method for the system h = 1, 2, 6, according to Chen Shuwen (eslpower.org). Previously credited to Jarosław Wróblewski with a placeholder date.';

UPDATE submissions SET date_note = 'Found by Chen Shuwen in 1997 as the first solution of the system h = 1, 2, 6 (with signs: -372, 43, 371 and -405, 140, 307), according to his site eslpower.org.'
WHERE date_note = 'Found by Chen Shuwen in 1997 as the first solution of the system h = 1, 2, 6 (with signs: -372, 43, 371 and -405, 140, 307), according to his site eslpower.org. Previously credited to Jarosław Wróblewski with a placeholder date.';

UPDATE submissions SET date_note = 'Found by Aloril in 2002 with Meyrignac''s EulerNet program, according to Chen Shuwen (eslpower.org, ideal prime solutions), who noticed in 2016 that it also holds for squares.'
WHERE date_note = 'Found by Aloril in 2002 with Meyrignac''s EulerNet program, according to Chen Shuwen (eslpower.org, ideal prime solutions), who noticed in 2016 that it also holds for squares. Previously credited to Jarosław Wróblewski with a placeholder date.';

UPDATE submissions SET date_note = 'Printed in Ekl, Math. Comp. 67 (1998), Table 1, p. 1310, marked New (manuscript received 30 September 1996). Ekl is the sole author; Sakellariou''s name is from Meyrignac''s records page.'
WHERE date_note = 'Printed in Ekl, Math. Comp. 67 (1998), Table 1, p. 1310, marked New (manuscript received 30 September 1996). Ekl is the sole author; Sakellariou''s name is from Meyrignac''s records page. The date shown before, 2006, was a placeholder.';

UPDATE submissions SET date_note = 'Obtained by Choudhry in early 1999 as the first solution of the system k = 1, 3, 7, according to Chen Shuwen (eslpower.org).'
WHERE date_note = 'Obtained by Choudhry in early 1999 as the first solution of the system k = 1, 3, 7, according to Chen Shuwen (eslpower.org). The date shown before, 2006, was a placeholder.';

UPDATE submissions SET date_note = 'Printed in Ekl, Math. Comp. 67 (1998), Table 3, p. 1311 (manuscript received 30 September 1996). Rediscovered by Michael Lau on 12 May 1999 (Meyrignac''s AVL results page).'
WHERE date_note = 'Printed in Ekl, Math. Comp. 67 (1998), Table 3, p. 1311 (manuscript received 30 September 1996). Rediscovered by Michael Lau on 12 May 1999 (Meyrignac''s AVL results page), to whom it was credited before.';

UPDATE submissions SET date_note = 'Printed as the second smallest solution in Ekl, Math. Comp. 65 (1996), p. 1755 (manuscript received 10 May 1995).'
WHERE date_note = 'Printed as the second smallest solution in Ekl, Math. Comp. 65 (1996), p. 1755 (manuscript received 10 May 1995). Previously credited to Jarosław Wróblewski with a placeholder date.';

UPDATE submissions SET date_note = 'Printed as the smallest solution in Ekl, Math. Comp. 65 (1996), p. 1755 (manuscript received 10 May 1995, published October 1996).'
WHERE date_note = 'Printed as the smallest solution in Ekl, Math. Comp. 65 (1996), p. 1755 (manuscript received 10 May 1995, published October 1996). The date shown before, 2006, was a placeholder.';

UPDATE submissions SET date_note = '1998 in Durman''s list of the known solutions (euler413.narod.ru, update of 1 April 2009), which gives 1997 for MacLeod''s other solution, 2813001.'
WHERE date_note = '1998 in Durman''s list of the known solutions (euler413.narod.ru, update of 1 April 2009), which gives 1997 for MacLeod''s other solution, 2813001. Dated 1997 here before; no primary source located.';

UPDATE submissions SET date_note = 'Found in October 2025 and posted on Reddit, as stated in Piezas''s Math.SE question 5130571 of 28 March 2026.'
WHERE date_note = 'Found in October 2025 and posted on Reddit, as stated in Piezas''s Math.SE question 5130571 of 28 March 2026. The date shown before, 21 September 2026, was the date of entry on this site.';

UPDATE submissions SET date_note = 'Printed as a joint result in Choudhry and Wróblewski, Hardy–Ramanujan J. 31 (2008), pp. 7–8.'
WHERE date_note = 'Printed as a joint result in Choudhry and Wróblewski, Hardy–Ramanujan J. 31 (2008), pp. 7–8. Previously credited to Jarosław Wróblewski alone, with the same date.';

UPDATE submissions SET date_note = 'Printed in full as the second solution in Elkies, Math. Comp. 51 (1988), p. 833 (manuscript received 14 October 1987).'
WHERE date_note = 'Printed in full as the second solution in Elkies, Math. Comp. 51 (1988), p. 833 (manuscript received 14 October 1987). Previously credited to M. A. Fajjal, 31 May 2009.';

UPDATE submissions SET date_note = 'Found by Resta and, independently, by E. Brisse: Resta and Meyrignac, Math. Comp. 72 (2003), pp. 1053–1054 (manuscript received 24 May 1999).'
WHERE date_note = 'Found by Resta and, independently, by E. Brisse: Resta and Meyrignac, Math. Comp. 72 (2003), pp. 1053–1054 (manuscript received 24 May 1999). Previously credited to Greg Childers, the name in the BOINC list of 2011.';

UPDATE submissions SET date_note = 'Found by Resta''s first program: Resta and Meyrignac, Math. Comp. 72 (2003), p. 1054 (manuscript received 24 May 1999).'
WHERE date_note = 'Found by Resta''s first program: Resta and Meyrignac, Math. Comp. 72 (2003), p. 1054 (manuscript received 24 May 1999). Previously credited to Greg Childers, 6 June 2002, the name in the BOINC list of 2011.';

UPDATE submissions SET date_note = 'Found by Broadhurst in 2007 (NMBRTHRY posting of September 2007), as cited in Choudhry and Wróblewski, Hardy–Ramanujan J. 31 (2008), p. 2.'
WHERE date_note = 'Found by Broadhurst in 2007 (NMBRTHRY posting of September 2007), as cited in Choudhry and Wróblewski, Hardy–Ramanujan J. 31 (2008), p. 2. The date shown before, 22 November 2026, was the date of entry on this site.';

UPDATE submissions SET date_note = 'Printed in Choudhry and Wróblewski, Hardy–Ramanujan J. 31 (2008), pp. 6–8 (received 31 March 2008).'
WHERE date_note = 'Printed in Choudhry and Wróblewski, Hardy–Ramanujan J. 31 (2008), pp. 6–8 (received 31 March 2008). The date shown before, 22 November 2026, was the date of entry on this site.';

UPDATE submissions SET date_note = 'In Table X of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456: the five primitive solutions with sum up to 2.9·10^12.'
WHERE date_note = 'In Table X of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456: the five primitive solutions with sum up to 2.9·10^12. Credited before to Resta and Waldby, who noticed that it also holds for squares (Piezas, 22 February 2010).';

UPDATE submissions SET date_note = 'In Table X of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456: the five primitive solutions with sum up to 2.9·10^12.'
WHERE date_note = 'In Table X of Lander, Parkin and Selfridge, Math. Comp. 21 (1967), p. 456: the five primitive solutions with sum up to 2.9·10^12. Previously credited to Jarosław Wróblewski, 6 December 2026.';

UPDATE submissions SET date_note = 'In Table 2 of Ekl, Math. Comp. 67 (1998), p. 1311: the 28 smallest primitive solutions (manuscript received 30 September 1996).'
WHERE date_note = 'In Table 2 of Ekl, Math. Comp. 67 (1998), p. 1311: the 28 smallest primitive solutions (manuscript received 30 September 1996). Previously credited to Jarosław Wróblewski, 6 December 2026.';

UPDATE submissions SET date_note = 'In Table 2 of Ekl, Math. Comp. 67 (1998), p. 1311: the 28 smallest primitive solutions (manuscript received 30 September 1996).'
WHERE date_note = 'In Table 2 of Ekl, Math. Comp. 67 (1998), p. 1311: the 28 smallest primitive solutions (manuscript received 30 September 1996). Previously credited to Aleksandr, 8 December 2026.';

UPDATE submissions SET date_note = 'In Table 2 of Ekl, Math. Comp. 67 (1998), p. 1311: the 28 smallest primitive solutions (manuscript received 30 September 1996).'
WHERE date_note = 'In Table 2 of Ekl, Math. Comp. 67 (1998), p. 1311: the 28 smallest primitive solutions (manuscript received 30 September 1996). Credited before to Resta and Waldby, who noticed that it also holds for squares (Piezas, 22 February 2010).';

UPDATE submissions SET date_note = 'Found by Lander and Parkin: Math. Comp. 21 (1967), Table 2, p. 102 (manuscript received 30 June 1966).'
WHERE date_note = 'Found by Lander and Parkin: Math. Comp. 21 (1967), Table 2, p. 102 (manuscript received 30 June 1966). Previously credited to Lander, Parkin and Selfridge, whose survey of 1967 lists it.';

UPDATE submissions SET date_note = 'The case u = 2, v = 1 of Sastry''s identity of 1934; so credited in Lander and Parkin, Math. Comp. 21 (1967), p. 102, and in Lander, Parkin and Selfridge (1967), Table III, p. 449.'
WHERE date_note = 'The case u = 2, v = 1 of Sastry''s identity of 1934; so credited in Lander and Parkin, Math. Comp. 21 (1967), p. 102, and in Lander, Parkin and Selfridge (1967), Table III, p. 449. Previously credited to the latter.';

UPDATE submissions SET date_note = 'Credited to Subba Rao (1934) in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table IV, p. 450.'
WHERE date_note = 'Credited to Subba Rao (1934) in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table IV, p. 450, to whom it was credited before.';

UPDATE submissions SET date_note = 'Derived from Sastry''s identity of 1934 in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table IV, p. 450.'
WHERE date_note = 'Derived from Sastry''s identity of 1934 in Lander, Parkin and Selfridge, Math. Comp. 21 (1967), Table IV, p. 450, to whom it was credited before.';

UPDATE submissions SET date_note = 'Example x = 2, y = 1 in Moessner, Boll. Un. Mat. Ital. (3) 6 (1951), p. 117, printed with signs as a solution of the system k = 1, 5.'
WHERE date_note = 'Example x = 2, y = 1 in Moessner, Boll. Un. Mat. Ital. (3) 6 (1951), p. 117, printed with signs as a solution of the system k = 1, 5. Previously credited to Seiji Tomita, 2 March 2012, whose page lists it.';

