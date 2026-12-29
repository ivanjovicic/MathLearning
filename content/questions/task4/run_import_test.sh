#!/usr/bin/env bash
# Disposable-database test for import_candidate.sql. Never points at production.
# Creates task4_import_disposable from the EF schema, loads the test fixture, runs the import
# twice, then runs a negative case that must abort. Drops the database at the end.
set -u
export PGPASSWORD=postgres
PSQL="/c/Program Files/PostgreSQL/18/bin/psql.exe"
H="-h localhost -U postgres"
DB=task4_import_disposable
DIR="C:/Users/Ivan/w/task4-questions"
COUNTS="SELECT 'questions' AS what, count(*) FROM \"Questions\"
UNION ALL SELECT 'options', count(*) FROM \"Options\"
UNION ALL SELECT 'question_steps', count(*) FROM \"QuestionSteps\"
UNION ALL SELECT 'question_translations', count(*) FROM \"QuestionTranslations\"
UNION ALL SELECT 'step_translations', count(*) FROM \"QuestionStepTranslations\"
UNION ALL SELECT 'option_translations', count(*) FROM \"OptionTranslations\"
UNION ALL SELECT 'import_rows', count(*) FROM \"Questions\" WHERE \"PublishedByUserId\" = 'task4-import'
UNION ALL SELECT 'q29_options', count(*) FROM \"Options\" WHERE \"QuestionId\" = 29;"
COVER="SELECT \"SubtopicId\" AS subtopic, count(*) AS playable FROM \"Questions\" q
WHERE q.\"IsDeleted\" = FALSE AND q.\"PublishState\" = 'published' AND q.\"Text\" <> '' AND q.\"CorrectOptionId\" IS NOT NULL
AND (SELECT count(*) FROM \"Options\" o WHERE o.\"QuestionId\" = q.\"Id\" AND o.\"Text\" <> '') >= 2
AND (SELECT count(*) FROM \"Options\" o WHERE o.\"QuestionId\" = q.\"Id\" AND o.\"IsCorrect\") = 1
GROUP BY \"SubtopicId\" ORDER BY 1;"

q() { "$PSQL" $H -d "$DB" -v ON_ERROR_STOP=1 -At -c "$1"; }

echo "== reset disposable database"
"$PSQL" $H -d postgres -q -c "DROP DATABASE IF EXISTS $DB;" -c "CREATE DATABASE $DB;" || exit 1
"$PSQL" $H -d "$DB" -q -v ON_ERROR_STOP=1 -f "$DIR/schema_ef.sql" || exit 1
"$PSQL" $H -d "$DB" -q -v ON_ERROR_STOP=1 -f "$DIR/test_fixture_disposable.sql" || exit 1

echo "== A: before import"
q "$COUNTS"
q "$COVER" | tr '\n' ' '; echo

echo "== B: import run 1"
"$PSQL" $H -d "$DB" -v ON_ERROR_STOP=1 -f "$DIR/import_candidate.sql"; echo "exit=$?"
q "$COUNTS"
q "$COVER" | tr '\n' ' '; echo

echo "== C: import run 2 (must change nothing)"
"$PSQL" $H -d "$DB" -v ON_ERROR_STOP=1 -f "$DIR/import_candidate.sql"; echo "exit=$?"
q "$COUNTS"
q "$COVER" | tr '\n' ' '; echo

echo "== D: negative case: subtopic 1 fixture rows removed, so coverage is below 12; import must abort"
"$PSQL" $H -d "$DB" -v ON_ERROR_STOP=1 -q -c "DELETE FROM \"Options\" WHERE \"QuestionId\" IN (SELECT \"Id\" FROM \"Questions\" WHERE \"SubtopicId\" = 1 AND \"PublishedByUserId\" IS NULL);" \
  -c "UPDATE \"Questions\" SET \"PublishState\" = 'draft' WHERE \"SubtopicId\" = 1 AND \"PublishedByUserId\" IS NULL;" >/dev/null
"$PSQL" $H -d "$DB" -v ON_ERROR_STOP=1 -f "$DIR/import_candidate.sql"; echo "exit=$? (expected non-zero)"
q "$COUNTS"

echo "== cleanup"
"$PSQL" $H -d postgres -q -c "DROP DATABASE IF EXISTS $DB;" && echo "dropped $DB"
