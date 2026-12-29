"""Recalculate every answer in questions.json and check the candidate set.

Independent of gen_questions.py: each question's correct value is recomputed here
from its "spec" with separate code, then compared with the answer key and with the
option flagged correct. Also checks content rules from review (task 4, rev. 2).

Writes reviewer_blind.md (no answer key) and preview.md (with key).
Exit 0 only if every check passes. Run:  python -I recalc_check.py
"""
import json
import math
import re
import sys
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
DATA = json.loads((HERE / "questions.json").read_text(encoding="utf-8"))
EXISTING_PLAYABLE = {1: 8, 2: 2, 3: 2, 4: 6, 5: 3, 6: 1, 7: 1, 8: 1, 9: 1}  # production, read-only count
PRODUCTION_FLAGGED = [  # Serbian texts of the old items the review found already in production
    "Koliko je $9 \\cdot 6$?",                                        # old mul-02 (= Q8)
    "Izračunaj: $\\frac{3}{4} + \\frac{1}{8}$.",                      # old raz-03 (= Q15)
    "Osnovica trougla je $10$, a visina $6$. Kolika je površina?",   # old tro-08 (= Q12)
    "Poluprečnik kruga je $3$. Kolika je površina kruga?",           # old krug-01 (= Q21)
]
ERRORS = []
WARN = []


def err(msg):
    ERRORS.append(msg)


def latex_to_float(s):
    """Parse a simple LaTeX number (integers, decimals, \\frac, \\sqrt, \\pi, ^\\circ, \\%). None if unparseable."""
    t = s.replace("$", "").strip()
    t = t.replace("^\\circ", "").replace("\\%", "").replace("{,}", ".").replace("din.", "").replace("RSD", "")
    t = t.replace(" ", "")
    has_pi = "\\pi" in t
    t = t.replace("\\pi", "")
    if t == "":
        t = "1"
    t = re.sub(r"\\sqrt\{(\d+)\}", r"(\1**0.5)", t)
    for _ in range(3):
        t = re.sub(r"\\frac\{([^{}]+)\}\{([^{}]+)\}", r"((\1)/(\2))", t)
    if re.search(r"[\\{}a-zA-Z]", t.replace("e", "")) and t not in ("-1",):
        return None
    try:
        v = float(eval(t, {"__builtins__": {}}, {}))
    except Exception:
        return None
    return v * math.pi if has_pi else v


def expected_value(spec):
    """Recompute the correct value from the spec, with its own formulas. Returns float or (rel,value) for ineq."""
    k = spec["kind"]
    if k == "linear":
        return (spec["c"] - spec["b"]) / spec["a"]
    if k == "ineq":
        t = (spec["c"] - spec["b"]) / spec["a"]
        rel = spec["op"] if spec["a"] > 0 else {">": "<", "<": ">", "≥": "≤", "≤": "≥"}[spec["op"]]
        return rel, t
    if k == "triangle_angle":
        return 180 - sum(spec["angles"])
    if k == "hypotenuse":
        return math.sqrt(spec["legs"][0] ** 2 + spec["legs"][1] ** 2)
    if k == "equilateral_perimeter":
        return 3 * spec["side"]
    if k == "triangle_area":
        return spec["base"] * spec["height"] / 2
    if k == "radius_from_area":
        return math.sqrt(spec["area_over_pi"])
    if k == "circle_area":
        return spec["r"] ** 2 * math.pi
    if k == "circumference":
        return 2 * spec["r"] * math.pi
    if k == "diameter":
        return spec["circumference_over_pi"] * math.pi / math.pi
    if k == "arith":
        a, b = spec["a"], spec["b"]
        return {"+": a + b, "-": a - b}[spec["op"]]
    if k == "mul":
        return spec["a"] * spec["b"]
    if k == "div":
        return spec["a"] / spec["b"]
    if k == "frac":
        (a1, b1), (a2, b2) = spec["f1"], spec["f2"]
        f1, f2 = Fraction(a1, b1), Fraction(a2, b2)
        r = {"+": f1 + f2, "-": f1 - f2, "*": f1 * f2, "÷": f1 / f2}[spec["op"]]
        return float(r)
    if k == "percent_of":
        return spec["p"] * spec["n"] / 100
    if k == "percent_up":
        return spec["n"] * (100 + spec["p"]) / 100
    if k == "discount":
        return spec["price"] * (100 - spec["p"]) / 100
    if k == "whole_from_percent":
        return spec["part"] / (spec["p"] / 100)
    if k == "part_percent":
        return spec["part"] / spec["whole"] * 100
    if k == "trig":
        f = math.sin if spec["fn"] == "sin" else math.cos
        return f(math.radians(spec["deg"]))
    if k == "pyth_identity":
        x = math.radians(spec["deg"])
        return math.sin(x) ** 2 + math.cos(x) ** 2
    if k == "sin_from_triangle":
        return spec["opposite"] / spec["hyp"]
    if k == "cos_from_triangle":
        return spec["adjacent"] / spec["hyp"]
    raise ValueError(k)


def check_question(q):
    key = q["key"]
    opts = q["options"]
    if len(opts) != 4:
        err(f"{key}: {len(opts)} options")
    if sum(1 for o in opts if o["correct"]) != 1:
        err(f"{key}: not exactly one correct option")
    if len({o["text"].strip() for o in opts}) != 4:
        err(f"{key}: duplicate option text")
    if q["difficulty"] not in (1, 2, 3):
        err(f"{key}: difficulty {q['difficulty']} outside 1-3")
    if not q["text"]["sr"].strip() or not q["text"]["en"].strip():
        err(f"{key}: missing sr or en question text")
    for lang in ("sr", "en"):
        steps = q["steps"][lang]
        if len(steps) != 3 or any(not s.strip() for s in steps):
            err(f"{key}: steps[{lang}] must be 3 non-empty items")
        for s in steps:
            if re.search(r"Proveri rezultat|zamenom u|Check the result|substitut", s):
                err(f"{key}: filler step: {s}")
            if re.search(r"(\d+)\s*=\s*\1\b", s):
                err(f"{key}: identity step (a = a): {s}")
            if "Dodaj \\pi" in s or "Add \\pi" in s:
                err(f"{key}: wrong verb for multiply by pi: {s}")
            if "Dobijas" in s or "priležeća" in s:
                err(f"{key}: language fix needed: {s}")
        if not q["explanation"][lang].strip():
            err(f"{key}: empty explanation[{lang}]")
    for lang in ("sr", "en"):
        if not q["hint"]["clue"][lang].strip():
            err(f"{key}: empty hint clue[{lang}]")
    if not q["hint"]["formula"].strip():
        err(f"{key}: empty hint formula")
    if "Dobijas" in q["explanation"]["sr"]:
        err(f"{key}: 'Dobijas' in explanation")

    spec = q["spec"]
    ans = expected_value(spec)
    if spec["kind"] == "ineq":
        rel, t = ans
        for o in opts:
            if o["correct"]:
                if o.get("rel") != rel or abs(float(o["value"]) - t) > 1e-9:
                    err(f"{key}: correct option is {o.get('rel')} {o['value']}, expected {rel} {t}")
            else:
                if o.get("rel") == rel and abs(float(o["value"]) - t) < 1e-9:
                    err(f"{key}: distractor equals the answer {rel} {t}")
        q["_answer_text"] = f"x {rel} {t}"
        return
    correct =[o for o in opts if o["correct"]]
    for o in correct:
        val = float(eval(o["value"], {"math": math, "__builtins__": {}}))
        if abs(val - float(ans)) > 1e-9:
            err(f"{key}: correct value {val} != recalculated {ans}")
        text_val = latex_to_float(o["text"])
        if text_val is not None and abs(text_val - float(ans)) > 1e-6:
            err(f"{key}: option text '{o['text']}' does not match recalculated {ans}")
    for o in opts:
        if o["correct"]:
            continue
        val = float(eval(o["value"], {"math": math, "__builtins__": {}}))
        if abs(val - float(ans)) < 1e-9:
            err(f"{key}: distractor '{o['text']}' equals the answer")
        text_val = latex_to_float(o["text"])
        if text_val is not None and abs(text_val - val) > 1e-6:
            err(f"{key}: option text '{o['text']}' does not match its value {val}")
        if text_val is None:
            WARN.append(f"{key}: option text not parsed: {o['text']}")
    q["_answer_text"] = str(ans)

    # hint must not reveal the answer: no option text (without $) appears in formula or clue
    correct_core = correct[0]["text"].strip().strip("$").replace(" ", "")
    if len(correct_core) >= 3:
        for field in (q["hint"]["formula"], q["hint"]["clue"]["sr"], q["hint"]["clue"]["en"]):
            if correct_core in field.replace(" ", ""):
                err(f"{key}: hint reveals the answer '{correct_core}'")

    # raz clue: addition-only wording only for + and -
    if spec["kind"] == "frac":
        clue = q["hint"]["clue"]["sr"]
        if spec["op"] in "*÷" and "sabira" in clue:
            err(f"{key}: multiplication/division hint uses addition wording")


def main():
    qs = DATA["questions"]
    for q in qs:
        check_question(q)

    # duplicates: same Serbian text, normalised; also the production-flagged texts
    norm = lambda s: re.sub(r"\s+", " ", s.strip().lower())
    seen = {}
    for q in qs:
        n = norm(q["text"]["sr"])
        if n in seen:
            err(f"{q['key']}: duplicate question text with {seen[n]}")
        seen[n] = q["key"]
        for flagged in PRODUCTION_FLAGGED:
            if norm(flagged) == n:
                err(f"{q['key']}: same text as a question already in production: {flagged}")

    # coverage: existing playable + new (+ proposal for question 29 when it is added)
    counts = {s: EXISTING_PLAYABLE.get(s, 0) for s in range(1, 10)}
    for q in qs:
        counts[q["subtopic_id"]] += 1
    for p in DATA["proposals"]:
        if p["existing_question_id"] == 29:
            counts[9] += 1
    for s in range(1, 10):
        if counts[s] < 12:
            err(f"subtopic {s} has {counts[s]} playable < 12")

    # every expected answer is recomputed above; report
    total_new = len(qs)
    print(f"checks run: {total_new} questions x 4 options, {len(DATA['proposals'])} proposal(s)")
    print("coverage after import:", dict(sorted(counts.items())))
    for w in WARN:
        print("note:", w)
    if ERRORS:
        for e in ERRORS:
            print("ERROR:", e)
        print(f"FAILED: {len(ERRORS)} problem(s)")
    else:
        print("OK: every answer recalculated and matches the answer key.")

    write_packets(qs)
    print("wrote reviewer_blind.md and preview.md")
    return 1 if ERRORS else 0


def write_packets(qs):
    names = DATA["subtopic_names"]
    blind, prev = [], []
    blind.append("# Blind review packet (no answer key)\n\nSolve each question yourself, then pick one option. Do not look at the key.\n")
    prev.append("# Preview with answer key (for the author and the import check)\n")
    last = None
    for q in qs:
        if q["subtopic_id"] != last:
            last = q["subtopic_id"]
            h = f"\n## {names[str(last)]} (subtopic {last})\n"
            blind.append(h)
            prev.append(h)
        letters = "ABCD"
        blind.append(f"**{q['key']}** (difficulty {q['difficulty']})  \n{q['text']['sr']}  \n*EN:* {q['text']['en']}  ")
        blind.extend(f"   {letters[i]}) {o['text']}" for i, o in enumerate(q["options"]))
        blind.append("")
        prev.append(f"### {q['key']} (difficulty {q['difficulty']})")
        prev.append(f"{q['text']['sr']}  \n*EN:* {q['text']['en']}  ")
        for i, o in enumerate(q["options"]):
            mark = " **(correct)**" if o["correct"] else ""
            prev.append(f"   {letters[i]}) {o['text']}{mark}")
        prev.append(f"- Explanation (sr): {q['explanation']['sr']}")
        prev.append(f"- Explanation (en): {q['explanation']['en']}")
        prev.append("- Steps (sr): " + " / ".join(q["steps"]["sr"]))
        prev.append("- Steps (en): " + " / ".join(q["steps"]["en"]))
        prev.append(f"- Hint formula: ${q['hint']['formula']}$")
        prev.append(f"- Hint clue (sr): {q['hint']['clue']['sr']}")
        prev.append(f"- Hint clue (en): {q['hint']['clue']['en']}")
        prev.append("")
    (HERE / "reviewer_blind.md").write_text("\n".join(blind) + "\n", encoding="utf-8")
    (HERE / "preview.md").write_text("\n".join(prev) + "\n", encoding="utf-8")


if __name__ == "__main__":
    sys.exit(main())
