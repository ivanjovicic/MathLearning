# Task 4, revision 2: test notes (candidate questions and import)

Scope: content and import SQL only. Nothing here connects to production. The import is
NOT run against any real database.

## What was checked

1. `gen_questions.py` writes `questions.json` (83 questions + 1 proposal for question 29).
   Each correct answer is computed from parameters; each question stores a `spec`.
2. `recalc_check.py` recomputes every correct answer from its `spec` with separate code and
   compares it with the answer key and with the option flagged correct. It also checks:
   4 options, exactly one correct, distinct options, difficulty 1-3, Serbian and English text,
   3 steps per language, no filler step ("Proveri rezultat..."), no identity step ("8 = 8"),
   no "Dodaj π" for multiplying by π, no "Dobijas" / "priležeća", the hint does not contain
   the correct option text, multiplication/division hints do not use addition wording, no
   duplicate Serbian text, no text equal to the four old items found in production, and
   coverage of at least 12 playable per subtopic after import.
   Result: `OK: every answer recalculated and matches the answer key.` (exit 0).
   Coverage after import: 1:12, 2:12, 3:12, 4:12, 5:12, 6:12, 7:12, 8:12, 9:13
   (9 includes question 29 once it has options).
3. `make_import_sql.py` writes `import_candidate.sql`: one transaction (a DO block).
   Child rows are written only in the insert branch, so a second run changes nothing.
   Before COMMIT it checks: 83 import rows, 4 options each, exactly one correct option that
   equals `CorrectOptionId`, 3 steps with English text, an English question translation, and
   at least 12 playable per subtopic 1-9. Any failure raises and nothing is kept.
4. Import test on a disposable PostgreSQL 18 database (`task4_import_disposable`, created by
   `run_import_test.sh` and dropped at the end). The schema is the EF Core create script for
   `ApiDbContext` (`schema_ef.sql`, generated from the code at origin/main 9acc4cf), not the
   production schema. The fixture (`test_fixture_disposable.sql`) mirrors the production
   playable counts (8,2,2,6,3,1,1,1,1) and question 29 without options.

## Results (from `test_run.log`)

| Step | questions | options | steps | q translations | step translations | option translations | import rows | q29 options | coverage 1..9 |
|---|---|---|---|---|---|---|---|---|---|
| A. before import | 26 | 50 | 0 | 0 | 0 | 0 | 0 | 0 | 8,2,2,6,3,1,1,1,1 |
| B. import run 1 | 109 | 386 | 249 | 84 | 249 | 4 | 83 | 4 | 12,12,12,12,12,12,12,12,13 |
| C. import run 2 | 109 | 386 | 249 | 84 | 249 | 4 | 83 | 4 | 12,12,12,12,12,12,12,12,13 |
| D. negative case | 109 | 370* | 249 | 84 | 249 | 4 | 83 | 4 | (subtopic 1 forced to 4) |

- B and C: `BEGIN / DO / COMMIT`, exit 0. Run 2 changed no row counts.
- D: subtopic 1 was made to have 4 playable (fixture rows set to draft and their options
  deleted to force the case). The import raised `subtopic 1 has 4 playable questions, needs 12`,
  exit 3. Import rows stayed at 83 and no duplicates were added.
  *The drop in options (386 to 370) comes from the D setup, not from the import.

## Not done

- Not run against production or any real database.
- Not checked against the production schema or production question texts. The four
  "already in production" items were replaced by reasoning from the review, not by comparing
  with production rows.
- Question 29's real text is unknown here; the import guards with `LIKE '%30%'` and raises if it
  does not match.
- Categories: the import uses CategoryId 1 Algebra, 2 Geometrija, 3 Aritmetika, as stated in the
  review; not confirmed against production ids.
- The import publishes rows (`PublishState = 'published'`, `PublishedByUserId = 'task4-import'`),
  as requested. DbSeeder was not changed.

## Reproduce

```
bash run_import_test.sh   (uses the local PostgreSQL on localhost:5432; needs the postgres password)
python -I gen_questions.py && python -I recalc_check.py
python -I make_import_sql.py
```
