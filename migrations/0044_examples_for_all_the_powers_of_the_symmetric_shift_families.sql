-- The four families of Tomita that shift a symmetric seed, x = a + s b, hold
-- for every power from 1 to K as soon as a exceeds the largest s times b: all
-- the terms are then positive. Their pages gave an example at (a, b) = (1, 1),
-- which keeps the even powers only, and called the full list of powers rare.
-- Each page gets a revision with that corrected and an example for all the
-- powers, and the families get the shapes they were missing, so that they are
-- listed under those powers. The solution of Letac for k = 1, ..., 9 is the
-- family of nine powers at (23750, 1), where one term vanishes.

INSERT OR IGNORE INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
SELECT id, ',1,2,3,4,5,6,7,', 8, 8, '["1", "5", "10", "24", "28", "42", "47", "51"]', '["2", "3", "12", "21", "31", "40", "49", "50"]', '', 0 FROM posts WHERE slug = 'family-tomita-6-8-8-shifted-symmetric';

INSERT OR IGNORE INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
SELECT id, ',1,2,3,4,5,6,7,', 7, 8, '["4", "9", "23", "27", "41", "46", "50"]', '["1", "2", "11", "20", "30", "39", "48", "49"]', 'Occurs only for special parameters at which terms vanish, coincide, cancel or change sign, for example $(25, 1)$.', 1 FROM posts WHERE slug = 'family-tomita-6-8-8-shifted-symmetric';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT post_id, author_name, title,
  replace(replace(body, '**In positive whole numbers.** In positive whole numbers a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so a reduced solution keeps either the even powers up to $k$ or the odd powers up to $k$ (all of $k=1,\dots,7$ only in rare cases).', '**In positive whole numbers.** For $a>25b>0$ every term is positive and the identity holds for all of $k=1,\dots,7$. For smaller $a$ a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so the solution keeps either the odd powers or the even powers up to $7$.'), '**Example.** $(a,b)=(1,1)$: $1^k+3^k+17^k+20^k+26^k=4^k+6^k+13^k+23^k+25^k$ for $k=2,4,6$.', '**Example.** $(a,b)=(26,1)$: $1^k+5^k+10^k+24^k+28^k+42^k+47^k+51^k=2^k+3^k+12^k+21^k+31^k+40^k+49^k+50^k$ for $k=1,\dots,7$.'),
  sources, further, 'An example in positive whole numbers that holds for all the powers'
FROM post_revisions
WHERE id = (SELECT current_revision_id FROM posts WHERE slug = 'family-tomita-6-8-8-shifted-symmetric')
  AND instr(body, '**In positive whole numbers.** In positive whole numbers a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so a reduced solution keeps either the even powers up to $k$ or the odd powers up to $k$ (all of $k=1,\dots,7$ only in rare cases).') AND instr(body, '**Example.** $(a,b)=(1,1)$: $1^k+3^k+17^k+20^k+26^k=4^k+6^k+13^k+23^k+25^k$ for $k=2,4,6$.');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id AND comment = 'An example in positive whole numbers that holds for all the powers')
WHERE slug = 'family-tomita-6-8-8-shifted-symmetric' AND EXISTS (SELECT 1 FROM post_revisions WHERE post_id = posts.id AND comment = 'An example in positive whole numbers that holds for all the powers');

INSERT OR IGNORE INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
SELECT id, ',1,2,3,4,5,6,7,8,', 10, 10, '["1", "9", "21", "47", "55", "59", "83", "93", "115", "117"]', '["3", "5", "27", "37", "61", "65", "73", "99", "111", "119"]', '', 0 FROM posts WHERE slug = 'family-tomita-8-10-10-shifted-symmetric';

INSERT OR IGNORE INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
SELECT id, ',1,2,3,4,5,6,7,8,', 9, 10, '["8", "20", "46", "54", "58", "82", "92", "114", "116"]', '["2", "4", "26", "36", "60", "64", "72", "98", "110", "118"]', 'Occurs only for special parameters at which terms vanish, coincide, cancel or change sign, for example $(59, 1)$.', 1 FROM posts WHERE slug = 'family-tomita-8-10-10-shifted-symmetric';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT post_id, author_name, title,
  replace(replace(body, '**In positive whole numbers.** In positive whole numbers a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so a reduced solution keeps either the even powers up to $k$ or the odd powers up to $k$ (all of $k=1,\dots,8$ only in rare cases).', '**In positive whole numbers.** For $a>59b>0$ every term is positive and the identity holds for all of $k=1,\dots,8$. For smaller $a$ a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so the solution keeps either the odd powers or the even powers up to $8$.'), '**Example.** $(a,b)=(1,1)$: $2^k+6^k+12^k+17^k+19^k+25^k+29^k+29^k=1^k+3^k+7^k+11^k+16^k+20^k+26^k+27^k+30^k$ for $k=2,4,6,8$.', '**Example.** $(a,b)=(60,1)$: $1^k+9^k+21^k+47^k+55^k+59^k+83^k+93^k+115^k+117^k=3^k+5^k+27^k+37^k+61^k+65^k+73^k+99^k+111^k+119^k$ for $k=1,\dots,8$.'),
  sources, further, 'An example in positive whole numbers that holds for all the powers'
FROM post_revisions
WHERE id = (SELECT current_revision_id FROM posts WHERE slug = 'family-tomita-8-10-10-shifted-symmetric')
  AND instr(body, '**In positive whole numbers.** In positive whole numbers a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so a reduced solution keeps either the even powers up to $k$ or the odd powers up to $k$ (all of $k=1,\dots,8$ only in rare cases).') AND instr(body, '**Example.** $(a,b)=(1,1)$: $2^k+6^k+12^k+17^k+19^k+25^k+29^k+29^k=1^k+3^k+7^k+11^k+16^k+20^k+26^k+27^k+30^k$ for $k=2,4,6,8$.');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id AND comment = 'An example in positive whole numbers that holds for all the powers')
WHERE slug = 'family-tomita-8-10-10-shifted-symmetric' AND EXISTS (SELECT 1 FROM post_revisions WHERE post_id = posts.id AND comment = 'An example in positive whole numbers that holds for all the powers');

INSERT OR IGNORE INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
SELECT id, ',1,2,3,4,5,6,7,8,9,', 10, 10, '["1", "3084", "3302", "11894", "23315", "24187", "35608", "44200", "44418", "47501"]', '["13", "2866", "3520", "11870", "23739", "23763", "35632", "43982", "44636", "47489"]', '', 0 FROM posts WHERE slug = 'family-tomita-9-10-10-shifted-symmetric';

INSERT OR IGNORE INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
SELECT id, ',1,2,3,4,5,6,7,8,9,', 9, 10, '["3083", "3301", "11893", "23314", "24186", "35607", "44199", "44417", "47500"]', '["12", "2865", "3519", "11869", "23738", "23762", "35631", "43981", "44635", "47488"]', 'Occurs only for special parameters at which terms vanish, coincide, cancel or change sign, for example $(23750, 1)$.', 1 FROM posts WHERE slug = 'family-tomita-9-10-10-shifted-symmetric';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT post_id, author_name, title,
  replace(replace(body, '**In positive whole numbers.** In positive whole numbers a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so a reduced solution keeps either the even powers up to $k$ or the odd powers up to $k$ (all of $k=1,\dots,9$ only in rare cases).', '**In positive whole numbers.** For $a>23750b>0$ every term is positive and the identity holds for all of $k=1,\dots,9$. For smaller $a$ a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so the solution keeps either the odd powers or the even powers up to $9$.'), '**Example.** $(a,b)=(1,1)$: $435^k+437^k+11856^k+11858^k+20448^k+20450^k+20666^k+20668^k+23749^k+23751^k=11^k+13^k+11880^k+11882^k+20230^k+20232^k+20884^k+20886^k+23737^k+23739^k$ for $k=2,4,6,8$.', '**Example.** $(a,b)=(23751,1)$: $1^k+3084^k+3302^k+11894^k+23315^k+24187^k+35608^k+44200^k+44418^k+47501^k=13^k+2866^k+3520^k+11870^k+23739^k+23763^k+35632^k+43982^k+44636^k+47489^k$ for $k=1,\dots,9$.'),
  sources, further, 'An example in positive whole numbers that holds for all the powers'
FROM post_revisions
WHERE id = (SELECT current_revision_id FROM posts WHERE slug = 'family-tomita-9-10-10-shifted-symmetric')
  AND instr(body, '**In positive whole numbers.** In positive whole numbers a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so a reduced solution keeps either the even powers up to $k$ or the odd powers up to $k$ (all of $k=1,\dots,9$ only in rare cases).') AND instr(body, '**Example.** $(a,b)=(1,1)$: $435^k+437^k+11856^k+11858^k+20448^k+20450^k+20666^k+20668^k+23749^k+23751^k=11^k+13^k+11880^k+11882^k+20230^k+20232^k+20884^k+20886^k+23737^k+23739^k$ for $k=2,4,6,8$.');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id AND comment = 'An example in positive whole numbers that holds for all the powers')
WHERE slug = 'family-tomita-9-10-10-shifted-symmetric' AND EXISTS (SELECT 1 FROM post_revisions WHERE post_id = posts.id AND comment = 'An example in positive whole numbers that holds for all the powers');

INSERT OR IGNORE INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
SELECT id, ',1,2,3,4,5,6,7,8,9,10,11,', 12, 12, '["1", "12", "25", "66", "91", "130", "174", "213", "238", "279", "292", "303"]', '["4", "6", "31", "58", "105", "117", "187", "199", "246", "273", "298", "300"]', '', 0 FROM posts WHERE slug = 'family-tomita-10-12-12-shifted-symmetric';

INSERT OR IGNORE INTO parameterization_shapes (post_id, powers, left_count, right_count, example_left, example_right, note, finite)
SELECT id, ',1,2,3,4,5,6,7,8,9,10,11,', 11, 12, '["11", "24", "65", "90", "129", "173", "212", "237", "278", "291", "302"]', '["3", "5", "30", "57", "104", "116", "186", "198", "245", "272", "297", "299"]', 'Occurs only for special parameters at which terms vanish, coincide, cancel or change sign, for example $(151, 1)$.', 1 FROM posts WHERE slug = 'family-tomita-10-12-12-shifted-symmetric';

INSERT INTO post_revisions (post_id, author_name, title, body, sources, further, comment)
SELECT post_id, author_name, title,
  replace(replace(body, '**In positive whole numbers.** In positive whole numbers a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so a reduced solution keeps either the even powers up to $k$ or the odd powers up to $k$ (all of $k=1,\dots,11$ only in rare cases).', '**In positive whole numbers.** For $a>151b>0$ every term is positive and the identity holds for all of $k=1,\dots,11$. For smaller $a$ a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so the solution keeps either the odd powers or the even powers up to $11$.'), '**Example.** $(a,b)=(1,1)$: $21^k+23^k+60^k+62^k+85^k+87^k+126^k+128^k+139^k+141^k+150^k+152^k=34^k+36^k+46^k+48^k+93^k+95^k+120^k+122^k+145^k+147^k+147^k+149^k$ for $k=2,4,6,8,10$.', '**Example.** $(a,b)=(152,1)$: $1^k+12^k+25^k+66^k+91^k+130^k+174^k+213^k+238^k+279^k+292^k+303^k=4^k+6^k+31^k+58^k+105^k+117^k+187^k+199^k+246^k+273^k+298^k+300^k$ for $k=1,\dots,11$.'),
  sources, further, 'An example in positive whole numbers that holds for all the powers'
FROM post_revisions
WHERE id = (SELECT current_revision_id FROM posts WHERE slug = 'family-tomita-10-12-12-shifted-symmetric')
  AND instr(body, '**In positive whole numbers.** In positive whole numbers a term that becomes negative moves across for the odd powers or loses its sign for the even powers, so a reduced solution keeps either the even powers up to $k$ or the odd powers up to $k$ (all of $k=1,\dots,11$ only in rare cases).') AND instr(body, '**Example.** $(a,b)=(1,1)$: $21^k+23^k+60^k+62^k+85^k+87^k+126^k+128^k+139^k+141^k+150^k+152^k=34^k+36^k+46^k+48^k+93^k+95^k+120^k+122^k+145^k+147^k+147^k+149^k$ for $k=2,4,6,8,10$.');
UPDATE posts SET current_revision_id = (SELECT MAX(id) FROM post_revisions WHERE post_id = posts.id AND comment = 'An example in positive whole numbers that holds for all the powers')
WHERE slug = 'family-tomita-10-12-12-shifted-symmetric' AND EXISTS (SELECT 1 FROM post_revisions WHERE post_id = posts.id AND comment = 'An example in positive whole numbers that holds for all the powers');

