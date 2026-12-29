"""Write import_candidate.sql from questions.json. DOES NOT CONNECT TO ANY DATABASE.

Safe to run twice: each question is inserted only if no question with the same
subtopic and Serbian text exists. New rows are inserted as draft (PublishState
'draft'), so nothing becomes playable until they are published after review.

BEFORE ANY RUN (gate C): confirm with a read-only query that the table and column
names below match production. They follow EF Core defaults and are NOT verified.
"""
import json
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = json.loads((HERE / "questions.json").read_text(encoding="utf-8"))

# Category id per subtopic (Algebra / Geometrija / Aritmetika). Verify ids in production.
CATEGORY_BY_SUBTOPIC = {1: "Algebra", 2: "Algebra", 3: "Geometrija", 4: "Aritmetika",
                        5: "Aritmetika", 6: "Aritmetika", 7: "Aritmetika", 8: "Geometrija", 9: "Geometrija"}


def sql_str(s):
    return "'" + s.replace("'", "''") + "'"


lines = [
    "-- Candidate question import (task 4). NOT RUN. Gate C only.",
    "-- Verify table/column names and category ids read-only before running.",
    "BEGIN;",
]
for q in DATA["questions"]:
    cat = CATEGORY_BY_SUBTOPIC[q["subtopic_id"]]
    sr = sql_str(q["text"]["sr"])
    lines.append(
        "INSERT INTO \"Questions\" (\"Text\", \"Type\", \"Difficulty\", \"CategoryId\", \"SubtopicId\", "
        "\"Explanation\", \"PublishState\", \"CurrentVersionNumber\", \"CreatedAt\", \"UpdatedAt\", \"IsDeleted\")\n"
        f"SELECT {sr}, 'multiple_choice', {q['difficulty']}, "
        f"(SELECT \"Id\" FROM \"Categories\" WHERE \"Name\" = {sql_str(cat)} LIMIT 1), "
        f"{q['subtopic_id']}, {sql_str(q['explanation']['sr'])}, 'draft', 0, NOW(), NOW(), FALSE\n"
        f"WHERE NOT EXISTS (SELECT 1 FROM \"Questions\" WHERE \"SubtopicId\" = {q['subtopic_id']} "
        f"AND \"Text\" = {sr} AND \"IsDeleted\" = FALSE);"
    )
    for i, o in enumerate(q["options"]):
        lines.append(
            "INSERT INTO \"QuestionOptions\" (\"QuestionId\", \"Text\", \"IsCorrect\", \"Order\")\n"
            f"SELECT q.\"Id\", {sql_str(o['text'])}, {'TRUE' if o['correct'] else 'FALSE'}, {i}\n"
            f"FROM \"Questions\" q WHERE q.\"SubtopicId\" = {q['subtopic_id']} AND q.\"Text\" = {sr} "
            f"AND q.\"IsDeleted\" = FALSE "
            f"AND NOT EXISTS (SELECT 1 FROM \"QuestionOptions\" o WHERE o.\"QuestionId\" = q.\"Id\" AND o.\"Text\" = {sql_str(o['text'])});"
        )
lines.append("COMMIT;")
(HERE / "import_candidate.sql").write_text("\n".join(lines) + "\n", encoding="utf-8")
print(f"wrote import_candidate.sql with {len(DATA['questions'])} questions (not executed)")
