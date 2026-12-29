"""Write import_candidate.sql from questions.json. DOES NOT CONNECT TO ANY DATABASE.

The SQL is one transaction (a single DO block). It is safe to run twice:
- a question is inserted only if no non-deleted question with the same subtopic
  and Serbian text exists; child rows (options, steps, translations) are written
  only in that same branch, so a second run inserts nothing;
- question 29 gets options only while it has none;
- before COMMIT it raises an exception (psql ON_ERROR_STOP then ends the session,
  so nothing is kept) unless every row this import owns has 4 options, exactly one
  correct option that equals CorrectOptionId, 3 steps with English text and an
  English question translation, and every subtopic 1-9 has at least 12 playable
  questions.

Rows are inserted as published (PublishedByUserId 'task4-import'), as requested in
review. Table and column names come from the EF model (ApiDbContext) and were checked
against a disposable database built from that model (see test_notes.md).
"""
import json
import re
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = json.loads((HERE / "questions.json").read_text(encoding="utf-8"))
OWNER = "task4-import"
EXPECTED_NEW = len(DATA["questions"])


def lit(s):
    """Dollar-quoted literal. Guard against the closing tag and psql variable syntax."""
    assert "$tx$" not in s, s
    assert not re.search(r":[A-Za-z_]", s), f"psql would read a variable in: {s}"
    return f"$tx${s}$tx$"


def flag(b):
    return "TRUE" if b else "FALSE"


lines = []
w = lines.append
w("-- Candidate question import, revision 2 (task 4). NOT RUN. Gate C only.")
w("-- Run only after: (1) the owner's yes naming the target database, (2) the test in")
w("-- test_notes.md passes on a disposable copy. Single transaction; safe to run twice.")
w("BEGIN;")
w("DO $do$")
w("DECLARE")
w("  v_q integer; v_o integer; v_s integer; v_correct integer; v_n integer; v_s_id integer;")
w("BEGIN")

for q in DATA["questions"]:
    sub = q["subtopic_id"]
    sr = q["text"]["sr"]
    w(f"  -- [{q['key']}] subtopic {sub}, difficulty {q['difficulty']}")
    w(f"  IF NOT EXISTS (SELECT 1 FROM \"Questions\" WHERE \"SubtopicId\" = {sub} AND \"IsDeleted\" = FALSE AND \"Text\" = {lit(sr)}) THEN")
    w("    INSERT INTO \"Questions\" (\"Text\", \"Type\", \"TextFormat\", \"ExplanationFormat\", \"HintFormat\",")
    w("      \"TextRenderMode\", \"ExplanationRenderMode\", \"HintRenderMode\", \"Difficulty\", \"CategoryId\",")
    w("      \"SubtopicId\", \"HintDifficulty\", \"Explanation\", \"HintFormula\", \"HintClue\",")
    w("      \"PublishState\", \"PublishedAtUtc\", \"PublishedByUserId\", \"CurrentVersionNumber\",")
    w("      \"CreatedAt\", \"UpdatedAt\", \"IsDeleted\")")
    w(f"    VALUES ({lit(sr)}, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',")
    w(f"      'Auto', 'Auto', 'Auto', {q['difficulty']}, {q['category_id']},")
    w(f"      {sub}, 1, {lit(q['explanation']['sr'])}, {lit(q['hint']['formula'])}, {lit(q['hint']['clue']['sr'])},")
    w(f"      'published', now(), '{OWNER}', 1,")
    w("      now(), now(), FALSE)")
    w("    RETURNING \"Id\" INTO v_q;")
    w("    v_correct := NULL;")
    for i, o in enumerate(q["options"]):
        w("    INSERT INTO \"Options\" (\"QuestionId\", \"Text\", \"TextFormat\", \"RenderMode\", \"IsCorrect\", \"Order\")")
        w(f"      VALUES (v_q, {lit(o['text'])}, 'MarkdownWithMath', 'Auto', {flag(o['correct'])}, {i})")
        w("      RETURNING \"Id\" INTO v_o;")
        if o["correct"]:
            w("    v_correct := v_o;")
        if o["text_en"] != o["text"]:
            w("    INSERT INTO \"OptionTranslations\" (\"OptionId\", \"Lang\", \"Text\")")
            w(f"      VALUES (v_o, 'en', {lit(o['text_en'])});")
    w("    UPDATE \"Questions\" SET \"CorrectOptionId\" = v_correct WHERE \"Id\" = v_q;")
    w("    INSERT INTO \"QuestionTranslations\" (\"QuestionId\", \"Lang\", \"Text\", \"Explanation\", \"HintFormula\", \"HintClue\")")
    w(f"      VALUES (v_q, 'en', {lit(q['text']['en'])}, {lit(q['explanation']['en'])}, {lit(q['hint']['formula'])}, {lit(q['hint']['clue']['en'])});")
    for i in range(3):
        w("    INSERT INTO \"QuestionSteps\" (\"QuestionId\", \"StepIndex\", \"Text\", \"TextFormat\", \"HintFormat\",")
        w("      \"TextRenderMode\", \"HintRenderMode\", \"Highlight\")")
        w(f"      VALUES (v_q, {i + 1}, {lit(q['steps']['sr'][i])}, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)")
        w("      RETURNING \"Id\" INTO v_s_id;")
        w("    INSERT INTO \"QuestionStepTranslations\" (\"QuestionStepId\", \"Lang\", \"Text\")")
        w(f"      VALUES (v_s_id, 'en', {lit(q['steps']['en'][i])});")
    w("  END IF;")
    w("")

# ---- proposal for existing question 29 (options only while it has none)
p29 = DATA["proposals"][0]
assert p29["existing_question_id"] == 29
w("  -- [proposal] existing question 29: sin 30 degrees. Options are added only while it has none.")
w("  IF EXISTS (SELECT 1 FROM \"Questions\" WHERE \"Id\" = 29 AND \"IsDeleted\" = FALSE)")
w("     AND NOT EXISTS (SELECT 1 FROM \"Options\" WHERE \"QuestionId\" = 29) THEN")
w("    IF NOT EXISTS (SELECT 1 FROM \"Questions\" WHERE \"Id\" = 29 AND \"Text\" LIKE '%30%') THEN")
w("      RAISE EXCEPTION 'question 29 is not the sin 30 question; nothing imported';")
w("    END IF;")
w("    v_correct := NULL;")
for i, o in enumerate(p29["options"]):
    w("    INSERT INTO \"Options\" (\"QuestionId\", \"Text\", \"TextFormat\", \"RenderMode\", \"IsCorrect\", \"Order\")")
    w(f"      VALUES (29, {lit(o['text'])}, 'MarkdownWithMath', 'Auto', {flag(o['correct'])}, {i})")
    w("      RETURNING \"Id\" INTO v_o;")
    if o["correct"]:
        w("    v_correct := v_o;")
w("    UPDATE \"Questions\" SET \"CorrectOptionId\" = v_correct WHERE \"Id\" = 29;")
w("    IF NOT EXISTS (SELECT 1 FROM \"QuestionTranslations\" WHERE \"QuestionId\" = 29 AND \"Lang\" = 'en') THEN")
w("      INSERT INTO \"QuestionTranslations\" (\"QuestionId\", \"Lang\", \"Text\")")
w(f"        VALUES (29, 'en', {lit(p29['text']['en'])});")
w("    END IF;")
w("  END IF;")
w("")

# ---- validation: everything this import owns, and coverage. Any failure raises; nothing is committed.
w("  -- validation (raises before COMMIT; nothing is kept)")
w(f"  SELECT count(*) INTO v_n FROM \"Questions\" WHERE \"PublishedByUserId\" = '{OWNER}' AND \"IsDeleted\" = FALSE;")
w(f"  IF v_n <> {EXPECTED_NEW} THEN RAISE EXCEPTION 'expected {EXPECTED_NEW} import rows, found %', v_n; END IF;")
w(f"  FOR v_q IN SELECT \"Id\" FROM \"Questions\" WHERE \"PublishedByUserId\" = '{OWNER}' AND \"IsDeleted\" = FALSE LOOP")
w("    IF (SELECT count(*) FROM \"Options\" WHERE \"QuestionId\" = v_q) <> 4 THEN RAISE EXCEPTION 'question % has not 4 options', v_q; END IF;")
w("    IF (SELECT count(*) FROM \"Options\" WHERE \"QuestionId\" = v_q AND \"IsCorrect\") <> 1 THEN RAISE EXCEPTION 'question % has not exactly 1 correct option', v_q; END IF;")
w("    IF NOT EXISTS (SELECT 1 FROM \"Questions\" q JOIN \"Options\" o ON o.\"Id\" = q.\"CorrectOptionId\"")
w("                   WHERE q.\"Id\" = v_q AND o.\"QuestionId\" = v_q AND o.\"IsCorrect\") THEN")
w("      RAISE EXCEPTION 'question % has no CorrectOptionId that points to its correct option', v_q;")
w("    END IF;")
w("    IF (SELECT count(*) FROM \"QuestionSteps\" WHERE \"QuestionId\" = v_q) <> 3 THEN RAISE EXCEPTION 'question % has not 3 steps', v_q; END IF;")
w("    IF NOT EXISTS (SELECT 1 FROM \"QuestionTranslations\" WHERE \"QuestionId\" = v_q AND \"Lang\" = 'en') THEN")
w("      RAISE EXCEPTION 'question % has no English translation', v_q;")
w("    END IF;")
w("    IF EXISTS (SELECT 1 FROM \"QuestionSteps\" s WHERE s.\"QuestionId\" = v_q AND NOT EXISTS")
w("               (SELECT 1 FROM \"QuestionStepTranslations\" t WHERE t.\"QuestionStepId\" = s.\"Id\" AND t.\"Lang\" = 'en')) THEN")
w("      RAISE EXCEPTION 'question % has a step without English text', v_q;")
w("    END IF;")
w("  END LOOP;")
w("  FOR s IN 1..9 LOOP")
w("    SELECT count(*) INTO v_n FROM \"Questions\" q")
w("     WHERE q.\"SubtopicId\" = s AND q.\"IsDeleted\" = FALSE AND q.\"PublishState\" = 'published'")
w("       AND q.\"Text\" <> '' AND q.\"CorrectOptionId\" IS NOT NULL")
w("       AND (SELECT count(*) FROM \"Options\" o WHERE o.\"QuestionId\" = q.\"Id\" AND o.\"Text\" <> '') >= 2")
w("       AND (SELECT count(*) FROM \"Options\" o WHERE o.\"QuestionId\" = q.\"Id\" AND o.\"IsCorrect\") = 1;")
w("    IF v_n < 12 THEN RAISE EXCEPTION 'subtopic % has % playable questions, needs 12', s, v_n; END IF;")
w("  END LOOP;")
w("END")
w("$do$;")
w("COMMIT;")

out = HERE / "import_candidate.sql"
out.write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"wrote {out.name}: {EXPECTED_NEW} questions, 1 proposal (not executed)")
