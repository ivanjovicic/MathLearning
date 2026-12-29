"""Recalculate every answer in questions.json and check the candidate set.

Independent of gen_questions.py: it re-evaluates each option against the
question's expression (and, for inequalities, against the original relation),
then reports. It also writes the reviewer packet (no answer key) and the preview.

Run:  python -I recalc_check.py
Exit code 0 only if every check passes.
"""
import json
import math
import sys
from collections import Counter
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = json.loads((HERE / "questions.json").read_text(encoding="utf-8"))
QS = DATA["questions"]
NAMES = {int(k): v for k, v in DATA["subtopic_names"].items()}
# Playable counts in production now (from Ivan's message). Targets: >= 12 each.
EXISTING = {1: 8, 2: 2, 3: 2, 4: 6, 5: 3, 6: 1, 7: 1, 8: 1, 9: 1}
TARGET = 12
errors = []


def err(key, msg):
    errors.append(f"{key}: {msg}")


def ev(expr, x=None):
    env = {"math": math}
    if x is not None:
        env["x"] = x
    return eval(expr, {"__builtins__": {}}, env)


def holds(check_expr, x):
    return bool(ev(check_expr, x))


REL_LATEX = {">": ">", "<": "<", "≥": "\\geq", "≤": "\\leq", "=": None}

for q in QS:
    k = q["key"]
    opts = q["options"]
    if len(opts) != 4:
        err(k, f"{len(opts)} options, need 4")
    if len({o["text"] for o in opts}) != len(opts):
        err(k, "duplicate option text")
    if sum(o["correct"] for o in opts) != 1:
        err(k, "must have exactly one correct flag")
    if not (1 <= q["difficulty"] <= 3):
        err(k, "difficulty outside 1..3")
    for lang in ("sr", "en"):
        if not q["text"].get(lang, "").strip():
            err(k, f"missing question text {lang}")
        if not q["explanation"].get(lang, "").strip():
            err(k, f"missing explanation {lang}")
        if len(q["steps"].get(lang, [])) != 3:
            err(k, f"steps {lang} must have 3 items")
    if not q["hint"]["formula"] or not q["hint"]["clue"]["sr"]:
        err(k, "missing hint")

    answer = ev(q["answer_expr"])
    rels = {o["rel"] for o in opts}
    if rels == {"="}:
        # Numeric answer: correct iff the option value equals the recalculated answer.
        expected = []
        for o in opts:
            v = ev(o["value_expr"])
            is_ok = abs(v - answer) < 1e-9
            expected.append(is_ok)
            if is_ok != o["correct"]:
                err(k, f"option {o['text']!r} correct flag is {o['correct']}, recalculated {is_ok}")
        if not q.get("check_expr") in (None, "True"):
            if not holds(q["check_expr"], answer):
                err(k, "substitution check fails for the recalculated answer")
    else:
        # Inequality: derive the solution direction from the ORIGINAL relation.
        chk = q["check_expr"]
        for o in opts:
            v = ev(o["value_expr"])
            right = holds(chk, v + 1)
            left = holds(chk, v - 1)
            if right == left:
                # v is not the boundary of the original inequality: this option is wrong.
                is_ok = False
            else:
                direction = ">" if right else "<"
                nonstrict = holds(chk, v)
                want = {(">", False): ">", (">", True): "≥", ("<", False): "<", ("<", True): "≤"}[(direction, nonstrict)]
                is_ok = (want == o["rel"]) and abs(v - answer) < 1e-9
            if is_ok != o["correct"]:
                err(k, f"option {o['text']!r} correct flag is {o['correct']}, recalculated {is_ok}")
            latex = REL_LATEX[o["rel"]] or ""
            if latex and latex not in o["text"] and o["rel"] not in o["text"]:
                err(k, f"option text {o['text']!r} does not show relation {o['rel']}")

# Sentence-level duplicates
texts = Counter(q["text"]["sr"] for q in QS)
for t, n in texts.items():
    if n > 1:
        err("dup", f"question text repeated: {t}")

# Coverage after import
per_sub = Counter(q["subtopic_id"] for q in QS)
coverage = {}
for sid in sorted(NAMES):
    total = EXISTING.get(sid, 0) + per_sub.get(sid, 0)
    coverage[sid] = total
    if total < TARGET:
        err(f"subtopic {sid}", f"{total} playable after import, need {TARGET}")

# Proposals for existing questions
for p in DATA.get("proposals", []):
    ans = ev(p["answer_expr"])
    vals = [(o["correct"], abs(ev(o["value_expr"]) - ans) < 1e-9) for o in p["options"]]
    if any(c != ok for c, ok in vals):
        err(f"proposal Q{p['existing_question_id']}", "correct flags do not match recalculated answer")

print(f"questions: {len(QS)}")
print("new per subtopic:", dict(sorted(per_sub.items())))
print("playable after import (existing + new):", coverage)
print(f"checks run: {len(QS)} questions x 4 options, {len(DATA.get('proposals', []))} proposal(s)")
if errors:
    print(f"FAILED: {len(errors)} problem(s)")
    for e in errors:
        print(" -", e)
    sys.exit(1)
print("OK: every answer recalculated and matches the answer key.")

# Reviewer packet: no answer key, no explanations.
blind = ["# Blind review packet (no answer key)", "",
         "Solve each question yourself, then pick one option. Do not look at the key.", ""]
n = 0
for sid in sorted(NAMES):
    blind.append(f"## {NAMES[sid]} (subtopic {sid})")
    for q in QS:
        if q["subtopic_id"] != sid:
            continue
        n += 1
        blind.append(f"**{n}. [{q['key']}]** {q['text']['sr']}  ")
        blind.append(f"*EN:* {q['text']['en']}  ")
        for i, o in enumerate(q["options"]):
            blind.append(f"   {'ABCD'[i]}) {o['text']}")
        blind.append("")
(HERE / "reviewer_blind.md").write_text("\n".join(blind), encoding="utf-8")

# Preview with key and explanations for Ivan.
pv = ["# Candidate questions: preview (with answer key)", "",
      f"{len(QS)} new questions. Playable after import: {coverage}.", ""]
for sid in sorted(NAMES):
    pv.append(f"## {NAMES[sid]} (subtopic {sid})")
    for q in QS:
        if q["subtopic_id"] != sid:
            continue
        pv.append(f"### {q['key']} (difficulty {q['difficulty']})")
        pv.append(q["text"]["sr"] + "  ")
        pv.append("*EN:* " + q["text"]["en"] + "  ")
        for i, o in enumerate(q["options"]):
            mark = " **(correct)**" if o["correct"] else ""
            pv.append(f"   {'ABCD'[i]}) {o['text']}{mark}")
        pv.append(f"- Explanation (sr): {q['explanation']['sr']}")
        pv.append(f"- Explanation (en): {q['explanation']['en']}")
        pv.append(f"- Hint: {q['hint']['clue']['sr']} / {q['hint']['clue']['en']}")
        pv.append("")
(HERE / "preview.md").write_text("\n".join(pv), encoding="utf-8")
print("wrote reviewer_blind.md and preview.md")
