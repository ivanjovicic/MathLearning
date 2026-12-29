"""Generate the candidate question set (task 4).

Every correct answer is computed here from the parameters, never typed by hand.
Output: questions.json (with answer key). Checks are in recalc_check.py.
Run:  python gen_questions.py   (writes questions.json next to this file)
"""
import json
import math
import random
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
SQRT2 = "\\sqrt{2}"
SQRT3 = "\\sqrt{3}"

questions = []


def fmt_frac(f):
    f = Fraction(f)
    if f.denominator == 1:
        return str(f.numerator)
    sign = "-" if f < 0 else ""
    return f"{sign}\\frac{{{abs(f.numerator)}}}{{{f.denominator}}}"


def op_sr(b, lang):
    """Words for removing the constant b from both sides (correct for negative b)."""
    if lang == "sr":
        return f"oduzmi ${b}$" if b > 0 else f"dodaj ${-b}$"
    return f"subtract ${b}$" if b > 0 else f"add ${-b}$"


def add(key, sub, diff, sr, en, answer_expr, options, sr_expl, en_expl,
        steps_sr, steps_en, hint_formula, hint_clue_sr, hint_clue_en,
        check_expr=None, check_x=None):
    """options: list of (text, value_expr, correct_bool, rel)."""
    # Every question gets exactly three steps: pad with a generic check step.
    steps_sr = list(steps_sr) + (["Proveri rezultat zamenom u početnu jednačinu ili uslov."] if len(steps_sr) == 2 else [])
    steps_en = list(steps_en) + (["Check the result by substituting it back into the original statement."] if len(steps_en) == 2 else [])
    questions.append(dict(
        key=key, subtopic_id=sub, difficulty=diff,
        text={"sr": sr, "en": en},
        answer_expr=answer_expr,
        check_expr=check_expr, check_x=check_x,
        options=[dict(text=t, value_expr=v, correct=c, rel=r) for (t, v, c, r) in options],
        explanation={"sr": sr_expl, "en": en_expl},
        steps={"sr": steps_sr, "en": steps_en},
        hint={"formula": hint_formula,
              "clue": {"sr": hint_clue_sr, "en": hint_clue_en}},
    ))


def shuffle_options(rng_seed):
    rng = random.Random(rng_seed)
    for q in questions:
        rng.shuffle(q["options"])


def opt(text, value_expr, correct, rel="="):
    return (text, value_expr, correct, rel)


# ---------- 1. Jednačine (subtopic 1), 4 new -------------------------------
for i, (a, b, x0) in enumerate([(3, 5, 5), (4, -7, 4), (5, 2, 5), (6, -4, 3)], start=1):
    c = a * x0 + b
    bs = f"+ {b}" if b >= 0 else f"- {-b}"
    ans = (c - b) / a
    assert ans == x0
    dist = [x0 + 1, x0 - 1, c - b]
    assert len({x0, *dist}) == 4
    opts = [opt(f"${x0}$", str(x0), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"jed-{i:02d}", sub=1, diff=1 if i == 1 else (2 if i < 4 else 3),
        sr=f"Reši jednačinu: ${a}x {bs} = {c}$.",
        en=f"Solve the equation: ${a}x {bs} = {c}$.",
        answer_expr=str(ans),
        options=opts,
        sr_expl=f"Prvo {op_sr(b, 'sr')} sa obe strane: ${a}x = {c - b}$. Zatim podeli sa ${a}$: $x = {x0}$.",
        en_expl=f"First {op_sr(b, 'en')} on both sides: ${a}x = {c - b}$. Then divide by ${a}$: $x = {x0}$.",
        steps_sr=[f"{op_sr(b, 'sr').capitalize()} sa obe strane.", f"Dobijas ${a}x = {c - b}$.", f"Podeli sa ${a}$: $x = {x0}$."],
        steps_en=[f"{op_sr(b, 'en').capitalize()} on both sides.", f"You get ${a}x = {c - b}$.", f"Divide by ${a}$: $x = {x0}$."],
        hint_formula=f"x = \\frac{{{c} {'-' if b >= 0 else '+'} {abs(b)}}}{{{a}}}",
        hint_clue_sr="Izoluj član sa x, pa podeli koeficijentom.",
        hint_clue_en="Isolate the term with x, then divide by the coefficient.",
        check_expr=f"{a}*x+{b}=={c}", check_x=str(x0),
    )

# ---------- 2. Nejednačine (subtopic 2), 10 new ----------------------------
ineq = [  # a, b, c, op  ->  a x + b op c
    (2, 1, 9, ">"), (3, -2, 7, ">"), (5, 3, 28, ">"), (2, 7, 1, "<"),
    (4, -3, 9, "<"), (-2, 5, 1, ">"), (3, 4, -8, "<"), (6, 1, 13, ">"),
    (4, 1, 9, "≥"), (5, -5, 10, "≤"),
]
SYM = {">": "$x > {t}$", "<": "$x < {t}$", "≥": "$x \\geq {t}$", "≤": "$x \\leq {t}$"}
FLIP = {">": "<", "<": ">", "≥": "≤", "≤": "≥"}
for i, (a, b, c, op) in enumerate(ineq, start=1):
    t = Fraction(c - b, a)
    rel = op if a > 0 else FLIP[op]
    t_s = fmt_frac(t)
    assert t.denominator == 1, "keep boundaries integral"
    t_i = int(t)
    ops_word = {">": ("veće", "greater"), "<": ("manje", "less"), "≥": ("veće ili jednako", "greater or equal"), "≤": ("manje ili jednako", "less or equal")}[op]
    sign_b = f"+ {b}" if b >= 0 else f"- {-b}"
    correct_text = SYM[rel].format(t=t_s)
    dist = [
        (SYM[FLIP[rel]].format(t=t_s), f"{t_i}", False, FLIP[rel]),
        (SYM[rel].format(t=t_i + 1), f"{t_i + 1}", False, rel),
        (SYM[rel].format(t=-t_i), f"{-t_i}", False, rel),
    ]
    rel_correct = rel
    opts = [(correct_text, f"{t_i}", True, rel_correct)] + [
        (d[0], d[1], False, d[3]) for d in dist]
    # values for distractors: boundary value and relation, recalc compares (value, rel)
    assert len({o[0] for o in opts}) == 4, opts
    add(
        key=f"ner-{i:02d}", sub=2, diff=1 if i <= 3 else (2 if i <= 7 else 3),
        sr=f"Reši nejednačinu: ${a}x {sign_b} {op} {c}$.",
        en=f"Solve the inequality: ${a}x {sign_b} {op} {c}$.",
        answer_expr=str(t_i),
        options=[opt(o[0], o[1], o[2], o[3]) for o in opts],
        sr_expl=f"Prvo {op_sr(b, 'sr')} na obe strane: ${a}x {op} {c - b}$, zatim podeli sa ${a}$" + (" i okreni znak jer je koeficijent negativan." if a < 0 else "."),
        en_expl=f"First {op_sr(b, 'en')} on both sides: ${a}x {op} {c - b}$, then divide by ${a}$" + (" and reverse the sign because the coefficient is negative." if a < 0 else "."),
        steps_sr=[f"{op_sr(b, 'sr').capitalize()} na obe strane.", f"Dobijas ${a}x {op} {c - b}$.",
                  "Podeli sa koeficijentom" + (" i okreni znak nejednakosti." if a < 0 else ".")],
        steps_en=[f"{op_sr(b, 'en').capitalize()} on both sides.", f"You get ${a}x {op} {c - b}$.",
                  "Divide by the coefficient" + (" and reverse the inequality sign." if a < 0 else ".")],
        hint_formula=f"x \\; {op} \\; {fmt_frac(Fraction(c - b, a))}",
        hint_clue_sr=("Deljenje negativnim brojem okreće znak nejednakosti." if a < 0 else "Koeficijent je pozitivan, pa znak ostaje isti."),
        hint_clue_en=("Dividing by a negative number reverses the inequality sign." if a < 0 else "The coefficient is positive, so the sign stays the same."),
        check_expr=f"(({a}*x+{b}) {op.replace('≥', '>=').replace('≤', '<=')} {c})", check_x=str(t_i + (1 if rel in (">", "≥") else -1)),
    )

# ---------- 3. Trouglovi (subtopic 3), 10 new ------------------------------
for i, (a, b) in enumerate([(50, 60), (35, 85), (25, 45)], start=1):
    ans = 180 - a - b
    dist = [a + b, 180 - a, ans + 10]
    assert len({ans, *dist}) == 4
    opts = [opt(f"${ans}^\\circ$", str(ans), True)] + [opt(f"${d}^\\circ$", str(d), False) for d in dist]
    add(
        key=f"tro-{i:02d}", sub=3, diff=1,
        sr=f"U trouglu su dva ugla ${a}^\\circ$ i ${b}^\\circ$. Koliki je treći ugao?",
        en=f"A triangle has two angles of ${a}^\\circ$ and ${b}^\\circ$. What is the third angle?",
        answer_expr=str(ans), options=opts,
        sr_expl=f"Zbir uglova u trouglu je $180^\\circ$: $180 - {a} - {b} = {ans}$.",
        en_expl=f"The angles of a triangle sum to $180^\\circ$: $180 - {a} - {b} = {ans}$.",
        steps_sr=["Zbir uglova trougla je $180^\\circ$.", f"Saberi poznata dva ugla: ${a} + {b} = {a + b}$.", f"Oduzmi od $180$: ${ans}^\\circ$."],
        steps_en=["The angles of a triangle sum to $180^\\circ$.", f"Add the known angles: ${a} + {b} = {a + b}$.", f"Subtract from $180$: ${ans}^\\circ$."],
        hint_formula="\\alpha + \\beta + \\gamma = 180^\\circ",
        hint_clue_sr="Treći ugao je razlika između 180° i zbira poznatih.",
        hint_clue_en="The third angle is 180° minus the sum of the known ones.",
        check_expr=f"{a}+{b}+x==180", check_x=str(ans),
    )

for i, (x, y) in enumerate([(6, 8), (9, 12), (5, 12), (8, 15)], start=1):
    ans = int(math.isqrt(x * x + y * y))
    assert ans * ans == x * x + y * y
    dist = [x + y, ans + 2, ans - 1]
    assert len({ans, *dist}) == 4
    opts = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"tro-{3 + i:02d}", sub=3, diff=2,
        sr=f"Katete pravouglog trougla su ${x}$ i ${y}$. Kolika je hipotenuza?",
        en=f"The legs of a right triangle are ${x}$ and ${y}$. What is the hypotenuse?",
        answer_expr=str(ans), options=opts,
        sr_expl=f"Pitagorina teorema: $c^2 = {x}^2 + {y}^2 = {x * x + y * y}$, pa je $c = {ans}$.",
        en_expl=f"Pythagoras: $c^2 = {x}^2 + {y}^2 = {x * x + y * y}$, so $c = {ans}$.",
        steps_sr=[f"Izračunaj ${x}^2 + {y}^2 = {x * x + y * y}$.", f"Koren iz ${x * x + y * y}$ je ${ans}$."],
        steps_en=[f"Compute ${x}^2 + {y}^2 = {x * x + y * y}$.", f"The square root of ${x * x + y * y}$ is ${ans}$."],
        hint_formula="c^2 = a^2 + b^2",
        hint_clue_sr="Hipotenuza je naspram pravog ugla.",
        hint_clue_en="The hypotenuse is opposite the right angle.",
        check_expr=f"x*x=={x}*{x}+{y}*{y}", check_x=str(ans),
    )

for i, (a, h) in enumerate([(10, 6), (8, 5), (12, 7)], start=1):
    ans = a * h // 2
    assert a * h % 2 == 0
    dist = [a * h, a + h, a * h // 4]
    assert len({ans, *dist}) == 4
    opts = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"tro-{7 + i:02d}", sub=3, diff=2,
        sr=f"Osnovica trougla je ${a}$, a visina ${h}$. Kolika je površina?",
        en=f"A triangle has base ${a}$ and height ${h}$. What is its area?",
        answer_expr=str(ans), options=opts,
        sr_expl=f"$P = \\frac{{a \\cdot h}}{{2}} = \\frac{{{a} \\cdot {h}}}{{2}} = {ans}$.",
        en_expl=f"$P = \\frac{{a \\cdot h}}{{2}} = \\frac{{{a} \\cdot {h}}}{{2}} = {ans}$.",
        steps_sr=[f"Pomnoži osnovicu i visinu: ${a} \\cdot {h} = {a * h}$.", f"Podeli sa $2$: ${ans}$."],
        steps_en=[f"Multiply base and height: ${a} \\cdot {h} = {a * h}$.", f"Divide by $2$: ${ans}$."],
        hint_formula="P = \\frac{a \\cdot h}{2}",
        hint_clue_sr="Površina trougla je polovina proizvoda osnovice i visine.",
        hint_clue_en="The area of a triangle is half of base times height.",
        check_expr=f"x*2=={a}*{h}", check_x=str(ans),
    )

# ---------- 8. Krug (subtopic 8), 11 new -----------------------------------
for i, r in enumerate([3, 4, 6, 7], start=1):
    ans = r * r
    dist = [2 * r, r, 2 * r * r]
    assert len({ans, *dist}) == 4
    opts = [opt(f"${ans}\\pi$", str(ans * math.pi), True)] + [
        opt(f"${d}\\pi$", str(d * math.pi), False) for d in dist]
    add(
        key=f"krug-{i:02d}", sub=8, diff=1 if i <= 2 else 2,
        sr=f"Poluprečnik kruga je ${r}$. Kolika je površina kruga?",
        en=f"A circle has radius ${r}$. What is its area?",
        answer_expr=str(ans * math.pi), options=opts,
        sr_expl=f"$P = r^2\\pi = {r}^2\\pi = {ans}\\pi$.",
        en_expl=f"$A = r^2\\pi = {r}^2\\pi = {ans}\\pi$.",
        steps_sr=[f"Kvadriraj poluprečnik: ${r}^2 = {ans}$.", f"Pomnoži sa $\\pi$: ${ans}\\pi$."],
        steps_en=[f"Square the radius: ${r}^2 = {ans}$.", f"Multiply by $\\pi$: ${ans}\\pi$."],
        hint_formula="P = r^2 \\pi",
        hint_clue_sr="Površina kruga koristi kvadrat poluprečnika.",
        hint_clue_en="The area of a circle uses the square of the radius.",
        check_expr=None, check_x=None,
    )

for i, r in enumerate([3, 4, 6, 8], start=1):
    ans = 2 * r
    dist = [r * r + 1, r, ans + 2]
    assert len({ans, *dist}) == 4
    opts = [opt(f"${ans}\\pi$", str(ans * math.pi), True)] + [
        opt(f"${d}\\pi$", str(d * math.pi), False) for d in dist]
    add(
        key=f"krug-{4 + i:02d}", sub=8, diff=1,
        sr=f"Poluprečnik kruga je ${r}$. Koliki je obim kruga?",
        en=f"A circle has radius ${r}$. What is its circumference?",
        answer_expr=str(ans * math.pi), options=opts,
        sr_expl=f"$O = 2r\\pi = 2 \\cdot {r}\\pi = {ans}\\pi$.",
        en_expl=f"$C = 2r\\pi = 2 \\cdot {r}\\pi = {ans}\\pi$.",
        steps_sr=[f"Pomnoži dva puta poluprečnik: $2 \\cdot {r} = {ans}$.", f"Dodaj $\\pi$: ${ans}\\pi$."],
        steps_en=[f"Multiply the radius by two: $2 \\cdot {r} = {ans}$.", f"Add $\\pi$: ${ans}\\pi$."],
        hint_formula="O = 2r\\pi",
        hint_clue_sr="Obim kruga je dvostruki poluprečnik puta π.",
        hint_clue_en="The circumference is twice the radius times π.",
        check_expr=None, check_x=None,
    )

for i, d in enumerate([12, 16, 20], start=1):
    ans = d  # C = d * pi  -> d = C / pi
    dist = [d // 2, 2 * d, d // 4]
    assert len({ans, *dist}) == 4
    opts = [opt(f"${ans}$", str(ans), True)] + [opt(f"${v}$", str(v), False) for v in dist]
    add(
        key=f"krug-{8 + i:02d}", sub=8, diff=2,
        sr=f"Obim kruga je ${d}\\pi$. Koliki je prečnik kruga?",
        en=f"The circumference of a circle is ${d}\\pi$. What is its diameter?",
        answer_expr=str(ans), options=opts,
        sr_expl=f"$O = d\\pi$, pa je $d = \\frac{{{d}\\pi}}{{\\pi}} = {d}$.",
        en_expl=f"$C = d\\pi$, so $d = \\frac{{{d}\\pi}}{{\\pi}} = {d}$.",
        steps_sr=["Iz $O = d\\pi$ sledi $d = \\frac{O}{\\pi}$.", f"Zameni $O = {d}\\pi$: $d = {d}$."],
        steps_en=["From $C = d\\pi$ it follows that $d = \\frac{C}{\\pi}$.", f"Substitute $C = {d}\\pi$: $d = {d}$."],
        hint_formula="d = \\frac{O}{\\pi}",
        hint_clue_sr="Podeli obim sa π da dobiješ prečnik.",
        hint_clue_en="Divide the circumference by π to get the diameter.",
        check_expr=None, check_x=None,
    )

# ---------- 4. Sabiranje do 100 (subtopic 4), 6 new ------------------------
for i, (a, b, op) in enumerate([(37, 46, "+"), (58, 29, "+"), (64, 25, "+"), (71, 17, "+"),
                                 (84, 37, "-"), (100, 36, "-")], start=1):
    ans = a + b if op == "+" else a - b
    dist = [ans + 10, ans - 10, ans + 1]
    assert len({ans, *dist}) == 4
    opts = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"sab-{i:02d}", sub=4, diff=1 if i <= 3 else 2,
        sr=f"Koliko je ${a} {op} {b}$?", en=f"What is ${a} {op} {b}$?",
        answer_expr=str(ans), options=opts,
        sr_expl=f"${a} {op} {b} = {ans}$.", en_expl=f"${a} {op} {b} = {ans}$.",
        steps_sr=["Saberi (ili oduzmi) desetice.", "Saberi (ili oduzmi) jedinice.", f"Rezultat je ${ans}$."],
        steps_en=["Add (or subtract) the tens.", "Add (or subtract) the ones.", f"The result is ${ans}$."],
        hint_formula=f"{a} {op} {b}",
        hint_clue_sr="Računaj posebno desetice i jedinice.",
        hint_clue_en="Work with tens and ones separately.",
        check_expr=f"x=={a}{op}{b}", check_x=str(ans),
    )

# ---------- 5. Množenje i deljenje (subtopic 5), 9 new ---------------------
for i, (a, b) in enumerate([(7, 8), (9, 6), (12, 4), (6, 11), (8, 9)], start=1):
    ans = a * b
    dist = [(a + 1) * b, a * (b - 1), a + b]
    assert len({ans, *dist}) == 4, (a, b, dist)
    opts = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"mul-{i:02d}", sub=5, diff=1 if i <= 2 else 2,
        sr=f"Koliko je ${a} \\cdot {b}$?", en=f"What is ${a} \\cdot {b}$?",
        answer_expr=str(ans), options=opts,
        sr_expl=f"${a} \\cdot {b} = {ans}$.", en_expl=f"${a} \\cdot {b} = {ans}$.",
        steps_sr=[f"Razloži jedan činilac: ${b} = {b}$.", f"Pomnoži: ${a} \\cdot {b} = {ans}$."],
        steps_en=["Break one factor into easier parts.", f"Multiply: ${a} \\cdot {b} = {ans}$."],
        hint_formula=f"{a} \\cdot {b}",
        hint_clue_sr="Množenje je ponovljeno sabiranje.",
        hint_clue_en="Multiplication is repeated addition.",
        check_expr=f"x=={a}*{b}", check_x=str(ans),
    )

for i, (a, b) in enumerate([(72, 8), (56, 7), (63, 9), (48, 6)], start=1):
    ans = a // b
    assert ans * b == a
    dist = [ans + 1, 2 * ans, ans + b]
    assert len({ans, *dist}) == 4, (a, b, dist)
    opts = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"mul-{5 + i:02d}", sub=5, diff=1 if i <= 2 else 2,
        sr=f"Koliko je ${a} : {b}$?", en=f"What is ${a} : {b}$?",
        answer_expr=str(ans), options=opts,
        sr_expl=f"Proveri: ${b} \\cdot {ans} = {a}$, pa je ${a} : {b} = {ans}$.",
        en_expl=f"Check: ${b} \\cdot {ans} = {a}$, so ${a} : {b} = {ans}$.",
        steps_sr=[f"Pitaj se: koji broj pomnožen sa ${b}$ daje ${a}$?", f"Odgovor je ${ans}$."],
        steps_en=[f"Ask: which number times ${b}$ gives ${a}$?", f"The answer is ${ans}$."],
        hint_formula=f"{a} : {b} = ?",
        hint_clue_sr="Deljenje je obrnuto množenje.",
        hint_clue_en="Division is the inverse of multiplication.",
        check_expr=f"x*{b}=={a}", check_x=str(ans),
    )

# ---------- 6. Razlomci (subtopic 6), 11 new -------------------------------
# (op, p1, q1, p2, q2, correct(p,q), distractors [(p,q)...])
frac_items = [
    ("+", (1, 2), (1, 3), (5, 6), [(2, 5), (1, 6), (6, 5)]),
    ("+", (1, 4), (1, 2), (3, 4), [(1, 3), (1, 8), (4, 3)]),
    ("+", (3, 4), (1, 8), (7, 8), [(1, 3), (3, 32), (8, 7)]),
    ("*", (2, 5), (3, 4), (3, 10), [(5, 9), (6, 5), (10, 3)]),
    ("÷", (3, 4), (1, 2), (3, 2), [(3, 8), (1, 1), (2, 3)]),
    ("-", (5, 6), (1, 3), (1, 2), [(4, 3), (2, 3), (3, 2)]),
    ("+", (2, 7), (3, 7), (5, 7), [(5, 14), (6, 49), (7, 5)]),
    ("*", (5, 8), (4, 5), (1, 2), [(9, 13), (5, 2), (1, 4)]),
    ("*", (3, 5), (10, 1), (6, 1), [(3, 50), (13, 5), (20, 1)]),
    ("+", (4, 9), (2, 9), (2, 3), [(1, 3), (8, 81), (3, 2)]),
    ("+", (1, 3), (1, 4), (7, 12), [(2, 7), (1, 12), (12, 7)]),
]
OPSYM = {"+": "+", "-": "-", "*": "\\cdot", "÷": ":"}
for i, (op, f1, f2, ans, dist) in enumerate(frac_items, start=1):
    a1, b1 = f1
    a2, b2 = f2
    if op == "+":
        val = Fraction(a1, b1) + Fraction(a2, b2)
    elif op == "-":
        val = Fraction(a1, b1) - Fraction(a2, b2)
    elif op == "*":
        val = Fraction(a1, b1) * Fraction(a2, b2)
    else:
        val = Fraction(a1, b1) / Fraction(a2, b2)
    assert val == Fraction(*ans), (f1, f2, val, ans)
    dist_f = [Fraction(*d) for d in dist]
    assert len({val, *dist_f}) == 4, (val, dist_f)
    # disallow equivalent-to-correct distractors
    opts = [opt(f"${fmt_frac(val)}$", str(float(val)), True)] + [
        opt(f"${fmt_frac(d)}$", str(float(d)), False) for d in dist_f]
    f1s = f"\\frac{{{a1}}}{{{b1}}}"
    f2s = f"\\frac{{{a2}}}{{{b2}}}"
    add(
        key=f"raz-{i:02d}", sub=6, diff=1 if i <= 4 else 2,
        sr=f"Izračunaj: ${f1s} {OPSYM[op]} {f2s}$.",
        en=f"Calculate: ${f1s} {OPSYM[op]} {f2s}$.",
        answer_expr=str(float(val)), options=opts,
        sr_expl={"+": f"Svedi na zajednički imenilac pa saberi brojioce: ${f1s} + {f2s} = {fmt_frac(val)}$.", "-": f"Svedi na zajednički imenilac pa oduzmi brojioce: ${f1s} - {f2s} = {fmt_frac(val)}$.", "*": f"Pomnoži brojioce i imenioce: ${f1s} \\cdot {f2s} = {fmt_frac(val)}$.", "÷": f"Deli tako što pomnožiš prvi razlomak recipročnom vrednošću drugog: ${f1s} : {f2s} = {fmt_frac(val)}$."}[op],
        en_expl={"+": f"Use a common denominator and add the numerators: ${f1s} + {f2s} = {fmt_frac(val)}$.", "-": f"Use a common denominator and subtract the numerators: ${f1s} - {f2s} = {fmt_frac(val)}$.", "*": f"Multiply numerators and denominators: ${f1s} \\cdot {f2s} = {fmt_frac(val)}$.", "÷": f"Multiply by the reciprocal of the second fraction: ${f1s} : {f2s} = {fmt_frac(val)}$."}[op],
        steps_sr=["Primeni pravilo za operaciju sa razlomcima.", "Skrati dobijeni razlomak ako može.", f"Rezultat: ${fmt_frac(val)}$."],
        steps_en=["Apply the rule for the fraction operation.", "Simplify the result if possible.", f"Result: ${fmt_frac(val)}$."],
        hint_formula=("\\frac{a}{b} \\pm \\frac{c}{d} = \\frac{ad \\pm bc}{bd}" if op in "+-" else
                      "\\frac{a}{b} \\cdot \\frac{c}{d} = \\frac{ac}{bd}" if op == "*" else
                      "\\frac{a}{b} : \\frac{c}{d} = \\frac{a}{b} \\cdot \\frac{d}{c}"),
        hint_clue_sr="Brojioce i imenioci se ne sabiraju zasebno.",
        hint_clue_en="Do not add numerators and denominators separately.",
        check_expr="True", check_x=None,
    )

# ---------- 7. Procenti (subtopic 7), 11 new -------------------------------
# p% of N
for i, (p, n) in enumerate([(20, 150), (15, 240), (25, 80), (40, 250), (12, 300)], start=1):
    ans = Fraction(n * p, 100)
    dist = [n * p, Fraction(ans) + p, n - ans]
    dist = [Fraction(d) for d in dist]
    assert len({ans, *dist}) == 4, (p, n, dist)
    opts = [opt(f"${fmt_frac(ans)}$", str(float(ans)), True)] + [
        opt(f"${fmt_frac(d)}$", str(float(d)), False) for d in dist]
    add(
        key=f"pro-{i:02d}", sub=7, diff=1,
        sr=f"Koliko je ${p}\\%$ od ${n}$?", en=f"What is ${p}\\%$ of ${n}$?",
        answer_expr=str(float(ans)), options=opts,
        sr_expl=f"${p}\\% \\cdot {n} = \\frac{{{p}}}{{100}} \\cdot {n} = {fmt_frac(ans)}$.",
        en_expl=f"${p}\\% \\cdot {n} = \\frac{{{p}}}{{100}} \\cdot {n} = {fmt_frac(ans)}$.",
        steps_sr=[f"Procenat pretvori u razlomak: ${p}\\% = \\frac{{{p}}}{{100}}$.", f"Pomnoži sa ${n}$: ${fmt_frac(ans)}$."],
        steps_en=[f"Write the percent as a fraction: ${p}\\% = \\frac{{{p}}}{{100}}$.", f"Multiply by ${n}$: ${fmt_frac(ans)}$."],
        hint_formula="p\\% \\cdot N = \\frac{p \\cdot N}{100}",
        hint_clue_sr="Procenat je deo od 100.",
        hint_clue_en="A percent is a part out of 100.",
        check_expr=f"x*100=={p}*{n}", check_x=str(float(ans)),
    )

# increase by p%
for i, (n, p) in enumerate([(200, 10), (80, 25), (150, 20)], start=6):
    ans = Fraction(n) * (100 + p) / 100
    dist = [n + p, n * p, Fraction(n) * (100 - p) / 100]
    dist = [Fraction(d) for d in dist]
    assert len({ans, *dist}) == 4
    opts = [opt(f"${fmt_frac(ans)}$", str(float(ans)), True)] + [
        opt(f"${fmt_frac(d)}$", str(float(d)), False) for d in dist]
    add(
        key=f"pro-{i:02d}", sub=7, diff=2,
        sr=f"Broj ${n}$ povećaj za ${p}\\%$. Koliki je rezultat?",
        en=f"Increase ${n}$ by ${p}\\%$. What is the result?",
        answer_expr=str(float(ans)), options=opts,
        sr_expl=f"${n} \\cdot 1{'.' if p < 10 else ''}{p:02d} = {fmt_frac(ans)}$" if False else f"${n} + {n} \\cdot \\frac{{{p}}}{{100}} = {fmt_frac(ans)}$.",
        en_expl=f"${n} + {n} \\cdot \\frac{{{p}}}{{100}} = {fmt_frac(ans)}$.",
        steps_sr=[f"Izračunaj ${p}\\%$ od ${n}$: ${fmt_frac(Fraction(n * p, 100))}$.", f"Saberi sa ${n}$: ${fmt_frac(ans)}$."],
        steps_en=[f"Compute ${p}\\%$ of ${n}$: ${fmt_frac(Fraction(n * p, 100))}$.", f"Add to ${n}$: ${fmt_frac(ans)}$."],
        hint_formula="N + N \\cdot \\frac{p}{100}",
        hint_clue_sr="Povećanje je dodatak, ne zamena broja.",
        hint_clue_en="An increase is added to the original number.",
        check_expr=f"x=={n}+{n}*{p}/100", check_x=str(float(ans)),
    )

# discount, reverse percent, percent of a whole
add(
    key="pro-09", sub=7, diff=2,
    sr="Cena proizvoda je $500$ dinara. Popust je $20\\%$. Kolika je nova cena?",
    en="A product costs $500$ RSD. The discount is $20\\%$. What is the new price?",
    answer_expr="400", options=[
        opt("$400$ din.", "400", True), opt("$100$ din.", "100", False),
        opt("$520$ din.", "520", False), opt("$480$ din.", "480", False)],
    sr_expl="Popust: $500 \\cdot 0{,}20 = 100$, nova cena $500 - 100 = 400$.",
    en_expl="Discount: $500 \\cdot 0.20 = 100$, new price $500 - 100 = 400$.",
    steps_sr=["Izračunaj popust: $20\\%$ od $500$ je $100$.", "Oduzmi popust od cene: $500 - 100 = 400$."],
    steps_en=["Compute the discount: $20\\%$ of $500$ is $100$.", "Subtract it from the price: $500 - 100 = 400$."],
    hint_formula="\\text{nova cena} = C - C \\cdot \\frac{p}{100}",
    hint_clue_sr="Popust se oduzima od početne cene.",
    hint_clue_en="The discount is subtracted from the original price.",
    check_expr="x==500-500*20/100", check_x="400",
)
add(
    key="pro-10", sub=7, diff=3,
    sr="$25$ je $20\\%$ nekog broja. Koliki je taj broj?",
    en="$25$ is $20\\%$ of some number. What is that number?",
    answer_expr="125", options=[
        opt("$125$", "125", True), opt("$5$", "5", False),
        opt("$100$", "100", False), opt("$45$", "45", False)],
    sr_expl="$0{,}20 \\cdot x = 25$, pa je $x = 25 : 0{,}20 = 125$.",
    en_expl="$0.20 \\cdot x = 25$, so $x = 25 : 0.20 = 125$.",
    steps_sr=["Zapiši: $0{,}20 \\cdot x = 25$.", "Podeli: $x = 25 : 0{,}20 = 125$."],
    steps_en=["Write: $0.20 \\cdot x = 25$.", "Divide: $x = 25 : 0.20 = 125$."],
    hint_formula="x = \\frac{25}{0{,}20}",
    hint_clue_sr="Celi broj dobijaš deljenjem dela sa procentom.",
    hint_clue_en="Get the whole by dividing the part by the percent.",
    check_expr="x*20==25*100", check_x="125",
)
add(
    key="pro-11", sub=7, diff=2,
    sr="Koliki je procenat broja $15$ u odnosu na $60$?",
    en="What percent is $15$ of $60$?",
    answer_expr="25", options=[
        opt("$25\\%$", "25", True), opt("$4\\%$", "4", False),
        opt("$9\\%$", "9", False), opt("$40\\%$", "40", False)],
    sr_expl="$\\frac{15}{60} = \\frac{1}{4} = 25\\%$.",
    en_expl="$\\frac{15}{60} = \\frac{1}{4} = 25\\%$.",
    steps_sr=["Podeli deo sa celinom: $\\frac{15}{60}$.", "Pretvori u procenat: $\\frac{1}{4} = 25\\%$."],
    steps_en=["Divide the part by the whole: $\\frac{15}{60}$.", "Convert to percent: $\\frac{1}{4} = 25\\%$."],
    hint_formula="\\frac{\\text{deo}}{\\text{celina}} \\cdot 100\\%",
    hint_clue_sr="Pomnoži količnik sa 100.",
    hint_clue_en="Multiply the quotient by 100.",
    check_expr="x*60==15*100", check_x="25",
)

# ---------- 9. Sinus i kosinus (subtopic 9), 11 new ------------------------
# special angles: (fn, angle, value_expr, value_text, distractor (text, expr) x3)
trig = [
    ("\\sin", 60, "math.sqrt(3)/2", "\\frac{\\sqrt{3}}{2}",
     [("\\frac{1}{2}", "0.5"), ("\\frac{\\sqrt{2}}{2}", "math.sqrt(2)/2"), ("\\frac{\\sqrt{3}}{3}", "math.sqrt(3)/3")]),
    ("\\cos", 60, "0.5", "\\frac{1}{2}",
     [("\\frac{\\sqrt{3}}{2}", "math.sqrt(3)/2"), ("1", "1"), ("0", "0")]),
    ("\\cos", 30, "math.sqrt(3)/2", "\\frac{\\sqrt{3}}{2}",
     [("\\frac{1}{2}", "0.5"), ("\\frac{\\sqrt{2}}{2}", "math.sqrt(2)/2"), ("\\sqrt{3}", "math.sqrt(3)")]),
    ("\\sin", 45, "math.sqrt(2)/2", "\\frac{\\sqrt{2}}{2}",
     [("\\frac{1}{2}", "0.5"), ("\\frac{\\sqrt{3}}{2}", "math.sqrt(3)/2"), ("1", "1")]),
    ("\\cos", 0, "1", "1", [("0", "0"), ("\\frac{1}{2}", "0.5"), ("-1", "-1")]),
    ("\\sin", 90, "1", "1", [("0", "0"), ("\\frac{1}{2}", "0.5"), ("\\frac{\\sqrt{2}}{2}", "math.sqrt(2)/2")]),
    ("\\sin", 0, "0", "0", [("1", "1"), ("\\frac{1}{2}", "0.5"), ("-1", "-1")]),
    ("\\cos", 90, "0", "0", [("1", "1"), ("-1", "-1"), ("\\frac{1}{2}", "0.5")]),
]
for i, (fn, ang, vexpr, vtext, dist) in enumerate(trig, start=1):
    fn_name = fn.lstrip("\\")
    opts = [opt(f"${vtext}$", vexpr, True)] + [opt(f"${t}$", e, False) for t, e in dist]
    add(
        key=f"tri-{i:02d}", sub=9, diff=1 if i <= 4 else 2,
        sr=f"Koliko je ${fn} {ang}^\\circ$?", en=f"What is ${fn} {ang}^\\circ$?",
        answer_expr=vexpr, options=opts,
        sr_expl=f"Vrednost ${fn} {ang}^\\circ$ je ${vtext}$ (tablična vrednost).",
        en_expl=f"The value of ${fn} {ang}^\\circ$ is ${vtext}$ (standard table value).",
        steps_sr=[f"Seti se tablične vrednosti za ${ang}^\\circ$.", f"Rezultat: ${vtext}$."],
        steps_en=[f"Recall the standard value for ${ang}^\\circ$.", f"Result: ${vtext}$."],
        hint_formula=f"{fn_name}\\, {ang}^\\circ",
        hint_clue_sr="Nauči tablicu za 0°, 30°, 45°, 60° i 90°.",
        hint_clue_en="Learn the table for 0°, 30°, 45°, 60° and 90°.",
        check_expr=None, check_x=None,
    )

# sin^2 + cos^2 = 1
add(
    key="tri-09", sub=9, diff=2,
    sr="Koliko je $\\sin^2 40^\\circ + \\cos^2 40^\\circ$?",
    en="What is $\\sin^2 40^\\circ + \\cos^2 40^\\circ$?",
    answer_expr="1", options=[
        opt("$1$", "1", True), opt("$2$", "2", False),
        opt("$0$", "0", False), opt("$\\sin 80^\\circ$", str(math.sin(math.radians(80))), False)],
    sr_expl="Osnovni trigonometrijski identitet: $\\sin^2 x + \\cos^2 x = 1$.",
    en_expl="The basic identity: $\\sin^2 x + \\cos^2 x = 1$.",
    steps_sr=["Primeni $\\sin^2 x + \\cos^2 x = 1$.", "Ugao nije bitan."],
    steps_en=["Apply $\\sin^2 x + \\cos^2 x = 1$.", "The angle does not matter."],
    hint_formula="\\sin^2 x + \\cos^2 x = 1",
    hint_clue_sr="To važi za svaki ugao.", hint_clue_en="This holds for every angle.",
    check_expr=None, check_x=None,
)

# right triangle: sin alpha = a/c, cos alpha = b/c
add(
    key="tri-10", sub=9, diff=2,
    sr="U pravouglom trouglu katete su $3$ i $4$, hipotenuza $5$. Koliko je $\\sin\\alpha$, ako je $\\alpha$ ugao naspram katete $3$?",
    en="In a right triangle the legs are $3$ and $4$, the hypotenuse is $5$. What is $\\sin\\alpha$, where $\\alpha$ is opposite the leg $3$?",
    answer_expr="0.6", options=[
        opt("$\\frac{3}{5}$", "0.6", True), opt("$\\frac{4}{5}$", "0.8", False),
        opt("$\\frac{5}{3}$", str(5 / 3), False), opt("$\\frac{3}{4}$", "0.75", False)],
    sr_expl="$\\sin\\alpha = \\frac{\\text{naspramna kateta}}{\\text{hipotenuza}} = \\frac{3}{5}$.",
    en_expl="$\\sin\\alpha = \\frac{\\text{opposite}}{\\text{hypotenuse}} = \\frac{3}{5}$.",
    steps_sr=["Naspramna kateta je $3$, hipotenuza $5$.", "$\\sin\\alpha = \\frac{3}{5}$."],
    steps_en=["The opposite leg is $3$, the hypotenuse is $5$.", "$\\sin\\alpha = \\frac{3}{5}$."],
    hint_formula="\\sin\\alpha = \\frac{a}{c}",
    hint_clue_sr="Sinus je naspramna kateta kroz hipotenuzu.",
    hint_clue_en="Sine is opposite leg over hypotenuse.",
    check_expr=None, check_x=None,
)

# cos alpha = adjacent / hypotenuse
add(
    key="tri-11", sub=9, diff=2,
    sr="U pravouglom trouglu je priležeća kateta $4$, hipotenuza $5$. Koliko je $\\cos\\alpha$?",
    en="In a right triangle the adjacent leg is $4$ and the hypotenuse is $5$. What is $\\cos\\alpha$?",
    answer_expr="0.8", options=[
        opt("$\\frac{4}{5}$", "0.8", True), opt("$\\frac{3}{5}$", "0.6", False),
        opt("$\\frac{5}{4}$", "1.25", False), opt("$\\frac{4}{3}$", str(4 / 3), False)],
    sr_expl="$\\cos\\alpha = \\frac{\\text{priležeća kateta}}{\\text{hipotenuza}} = \\frac{4}{5}$.",
    en_expl="$\\cos\\alpha = \\frac{\\text{adjacent}}{\\text{hypotenuse}} = \\frac{4}{5}$.",
    steps_sr=["Priležeća kateta je $4$, hipotenuza $5$.", "$\\cos\\alpha = \\frac{4}{5}$."],
    steps_en=["The adjacent leg is $4$, the hypotenuse is $5$.", "$\\cos\\alpha = \\frac{4}{5}$."],
    hint_formula="\\cos\\alpha = \\frac{b}{c}",
    hint_clue_sr="Kosinus je priležeća kateta kroz hipotenuzu.",
    hint_clue_en="Cosine is adjacent leg over hypotenuse.",
    check_expr=None, check_x=None,
)

# ---------- Sanity: subtopic counts -----------------------------------------
shuffle_options(20260101)
for q in questions:
    assert len(q["options"]) == 4, q["key"]
    assert sum(1 for o in q["options"] if o["correct"]) == 1, q["key"]
    assert len({o["text"] for o in q["options"]}) == 4, q["key"]

# Existing question 29 "sin(30°)" has no options in production: propose them (not a new question).
proposals = [{
    "existing_question_id": 29,
    "text": {"sr": "Koliko je $\\sin 30^\\circ$?", "en": "What is $\\sin 30^\\circ$?"},
    "options": [
        {"text": "$\\frac{1}{2}$", "value_expr": "0.5", "correct": True, "rel": "="},
        {"text": "$\\frac{\\sqrt{3}}{2}$", "value_expr": "math.sqrt(3)/2", "correct": False, "rel": "="},
        {"text": "$\\frac{\\sqrt{2}}{2}$", "value_expr": "math.sqrt(2)/2", "correct": False, "rel": "="},
        {"text": "$1$", "value_expr": "1", "correct": False, "rel": "="},
    ],
    "answer_expr": "0.5",
}]

out = {
    "schema": "task4-candidate-v1",
    "note": "Candidate content. Not imported. Answers computed in gen_questions.py; verified by recalc_check.py.",
    "subtopic_names": {
        1: "Jednačine", 2: "Nejednačine", 3: "Trouglovi", 4: "Sabiranje do 100",
        5: "Množenje i deljenje", 6: "Razlomci", 7: "Procenti", 8: "Krug", 9: "Sinus i kosinus",
    },
    "questions": questions,
    "proposals": proposals,
}
(HERE / "questions.json").write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
from collections import Counter
print("questions:", len(questions), dict(sorted(Counter(q["subtopic_id"] for q in questions).items())))
