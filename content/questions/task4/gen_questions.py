"""Candidate practice questions, revision 2 (task 4).

Each correct answer is computed here from integer or fraction parameters. Every
question also stores a "spec" that recalc_check.py uses to recompute the answer
with separate code. Output: questions.json. Nothing here touches a database.
Run:  python -I gen_questions.py
"""
import json
import math
import random
from fractions import Fraction
from pathlib import Path

HERE = Path(__file__).resolve().parent
SUBTOPIC_NAMES = {1: "Jednačine", 2: "Nejednačine", 3: "Trouglovi", 4: "Sabiranje do 100",
                  5: "Množenje i deljenje", 6: "Razlomci", 7: "Procenti", 8: "Krug",
                  9: "Sinus i kosinus"}
# Production categories: 1 Algebra, 2 Geometrija, 3 Aritmetika (ids to be verified before import).
CATEGORY_BY_SUBTOPIC = {1: 1, 2: 1, 3: 2, 4: 3, 5: 3, 6: 3, 7: 3, 8: 2, 9: 1}
FLIP = {">": "<", "<": ">", "≥": "≤", "≤": "≥"}
LATEX_REL = {"≥": "\\geq", "≤": "\\leq", ">": ">", "<": "<"}
OPSYM = {"+": "+", "-": "-", "*": "\\cdot", "÷": ":"}

questions = []


def opt(text, value, correct, text_en=None, rel=None):
    d = {"text": text, "text_en": text_en or text, "value": value, "correct": correct}
    if rel is not None:
        d["rel"] = rel
    return d


def sign_part(b):
    return f"+ {b}" if b >= 0 else f"- {-b}"


def undo_sr(b):
    """Serbian words for removing constant b from both sides."""
    return f"oduzmi ${b}$" if b > 0 else f"dodaj ${-b}$"


def undo_en(b):
    return f"subtract ${b}$" if b > 0 else f"add ${-b}$"


def add(key, sub, diff, sr, en, spec, options, expl, steps, hint):
    assert len(steps[0]) == 3 and len(steps[1]) == 3, key
    assert len(options) == 4, key
    questions.append({
        "key": key, "subtopic_id": sub, "difficulty": diff,
        "category_id": CATEGORY_BY_SUBTOPIC[sub],
        "text": {"sr": sr, "en": en},
        "spec": spec,
        "options": options,
        "explanation": {"sr": expl[0], "en": expl[1]},
        "steps": {"sr": steps[0], "en": steps[1]},
        "hint": {"formula": hint[0], "clue": {"sr": hint[1], "en": hint[2]}},
    })


# ---------------------------------------------------------------- 1. Jednačine (4)
for i, (a, b, x0, diff) in enumerate([(3, 5, 5, 1), (4, -7, 4, 1), (5, 2, 5, 2), (6, -4, 3, 2)], start=1):
    c = a * x0 + b
    if i == 4:  # jed-04 is level 1 like jed-01 (review item 9)
        diff = 1
    dist = [x0 + 1, x0 - 1, c - b]
    assert len({x0, *dist}) == 4
    options = [opt(f"${x0}$", str(x0), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"jed-{i:02d}", sub=1, diff=diff,
        sr=f"Reši jednačinu: ${a}x {sign_part(b)} = {c}$.",
        en=f"Solve the equation: ${a}x {sign_part(b)} = {c}$.",
        spec={"kind": "linear", "a": a, "b": b, "c": c},
        options=options,
        expl=(f"Prvo {undo_sr(b)} sa obe strane, pa podeli sa ${a}$: $x = {x0}$.",
              f"First {undo_en(b)} on both sides, then divide by ${a}$: $x = {x0}$."),
        steps=([f"Prvo {undo_sr(b)} sa obe strane: ${a}x = {c - b}$.",
                f"Podeli obe strane sa ${a}$: $x = \\frac{{{c - b}}}{{{a}}}$.",
                f"Izračunaj količnik: $x = {x0}$."],
               [f"First {undo_en(b)} on both sides: ${a}x = {c - b}$.",
                f"Divide both sides by ${a}$: $x = \\frac{{{c - b}}}{{{a}}}$.",
                f"Compute the quotient: $x = {x0}$."]),
        hint=("x = \\frac{c - b}{a}",
              "Izoluj član sa x, pa podeli koeficijentom ispred x.",
              "Isolate the term with x, then divide by the coefficient of x."),
    )

# ---------------------------------------------------------------- 2. Nejednačine (10)
INEQ = [  # (a, b, c, op, difficulty): a*x + b op c
    (2, 1, 9, ">", 1), (3, -2, 7, ">", 1), (5, 3, 28, ">", 1), (2, 7, 1, "<", 2),
    (4, -3, 9, "<", 2), (-2, 5, 1, ">", 2), (3, 4, -8, "<", 2), (6, 1, 13, ">", 2),
    (4, 1, 9, "≥", 2), (5, -5, 10, "≤", 2),
]
for i, (a, b, c, op, diff) in enumerate(INEQ, start=1):
    assert (c - b) % a == 0, "keep boundaries integral"
    t = (c - b) // a
    rel = op if a > 0 else FLIP[op]
    wrong_sign = FLIP[rel]
    options_raw = [(rel, t, True), (wrong_sign, t, False), (rel, t + 1, False), (rel, -t, False)]
    options = [opt(f"$x {LATEX_REL[r]} {v}$", str(v), ok,
                   text_en=f"$x {LATEX_REL[r]} {v}$", rel=r) for (r, v, ok) in options_raw]
    assert len({o["text"] for o in options}) == 4, key if (key := f"ner-{i:02d}") else ""
    flip_sr = " Deljenje negativnim brojem okreće znak nejednakosti." if a < 0 else ""
    flip_en = " Dividing by a negative number reverses the inequality sign." if a < 0 else ""
    add(
        key=f"ner-{i:02d}", sub=2, diff=diff,
        sr=f"Reši nejednačinu: ${a}x {sign_part(b)} {LATEX_REL[op]} {c}$.",
        en=f"Solve the inequality: ${a}x {sign_part(b)} {LATEX_REL[op]} {c}$.",
        spec={"kind": "ineq", "a": a, "b": b, "c": c, "op": op},
        options=options,
        expl=(f"Prvo {undo_sr(b)} na obe strane, pa podeli sa ${a}$.{flip_sr} Rešenje: $x {LATEX_REL[rel]} {t}$.",
              f"First {undo_en(b)} on both sides, then divide by ${a}$.{flip_en} Solution: $x {LATEX_REL[rel]} {t}$."),
        steps=([f"Prvo {undo_sr(b)} na obe strane: ${a}x {LATEX_REL[op]} {c - b}$.",
                f"Podeli sa ${a}$" + (", pa okreni znak nejednakosti." if a < 0 else ", znak ostaje isti."),
                f"Zapiši rešenje: $x {LATEX_REL[rel]} {t}$."],
               [f"First {undo_en(b)} on both sides: ${a}x {LATEX_REL[op]} {c - b}$.",
                f"Divide by ${a}$" + (", then reverse the inequality sign." if a < 0 else ", the sign stays the same."),
                f"Write the solution: $x {LATEX_REL[rel]} {t}$."]),
        hint=("ax + b \\; \\square \\; c \\;\\Rightarrow\\; ax \\; \\square \\; c - b",
              "Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.",
              "Subtract b from both sides, then divide by the coefficient; check whether the sign flips."),
    )

# ---------------------------------------------------------------- 3. Trouglovi (10)
for i, (a, b) in enumerate([(50, 60), (35, 85), (25, 45)], start=1):
    ans = 180 - a - b
    dist = [a + b, 180 - a, ans + 10]
    options = [opt(f"${ans}^\\circ$", str(ans), True)] + [opt(f"${d}^\\circ$", str(d), False) for d in dist]
    add(
        key=f"tro-{i:02d}", sub=3, diff=1,
        sr=f"U trouglu su dva ugla ${a}^\\circ$ i ${b}^\\circ$. Koliki je treći ugao?",
        en=f"A triangle has two angles of ${a}^\\circ$ and ${b}^\\circ$. What is the third angle?",
        spec={"kind": "triangle_angle", "angles": [a, b]},
        options=options,
        expl=(f"Zbir uglova u trouglu je $180^\\circ$, pa je treći ugao $180^\\circ - {a + b}^\\circ = {ans}^\\circ$.",
              f"The angles of a triangle sum to $180^\\circ$, so the third angle is $180^\\circ - {a + b}^\\circ = {ans}^\\circ$."),
        steps=(["Zbir uglova trougla je $180^\\circ$.",
                f"Saberi poznata dva ugla: ${a} + {b} = {a + b}$.",
                f"Oduzmi od $180^\\circ$: $180 - {a + b} = {ans}$."],
               ["The angles of a triangle sum to $180^\\circ$.",
                f"Add the two known angles: ${a} + {b} = {a + b}$.",
                f"Subtract from $180^\\circ$: $180 - {a + b} = {ans}$."]),
        hint=("\\alpha + \\beta + \\gamma = 180^\\circ",
              "Treći ugao dobijaš kada od 180° oduzmeš zbir poznatih uglova.",
              "The third angle is 180° minus the sum of the known angles."),
    )

for i, (x, y) in enumerate([(6, 8), (9, 12), (5, 12), (8, 15)], start=4):
    s2 = x * x + y * y
    ans = math.isqrt(s2)
    assert ans * ans == s2
    dist = [x + y, ans + 2, ans - 1]
    options = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"tro-{i:02d}", sub=3, diff=2,
        sr=f"Katete pravouglog trougla su ${x}$ i ${y}$. Kolika je hipotenuza?",
        en=f"The legs of a right triangle are ${x}$ and ${y}$. What is the hypotenuse?",
        spec={"kind": "hypotenuse", "legs": [x, y]},
        options=options,
        expl=(f"Po Pitagorinoj teoremi je $c^2 = {x}^2 + {y}^2 = {s2}$, pa je $c = {ans}$.",
              f"By Pythagoras, $c^2 = {x}^2 + {y}^2 = {s2}$, so $c = {ans}$."),
        steps=([f"Kvadriraj katete: ${x}^2 = {x * x}$ i ${y}^2 = {y * y}$.",
                f"Saberi kvadrate: ${x * x} + {y * y} = {s2}$.",
                f"Izvuci koren: $c = \\sqrt{{{s2}}} = {ans}$."],
               [f"Square the legs: ${x}^2 = {x * x}$ and ${y}^2 = {y * y}$.",
                f"Add the squares: ${x * x} + {y * y} = {s2}$.",
                f"Take the square root: $c = \\sqrt{{{s2}}} = {ans}$."]),
        hint=("c^2 = a^2 + b^2",
              "Hipotenuza je naspram pravog ugla i najduža je stranica.",
              "The hypotenuse is opposite the right angle and is the longest side."),
    )

# tro-08: equilateral perimeter (replaces the area item (10, 6) that duplicated production)
side = 6
options = [opt("$18$", "18", True), opt("$12$", "12", False), opt("$36$", "36", False), opt("$24$", "24", False)]
add(
    key="tro-08", sub=3, diff=1,
    sr=f"Jednakostranični trougao ima stranicu ${side}$. Koliki je obim?",
    en=f"An equilateral triangle has side ${side}$. What is its perimeter?",
    spec={"kind": "equilateral_perimeter", "side": side},
    options=options,
    expl=("Obim je zbir tri jednake stranice: $3 \\cdot 6 = 18$.",
          "The perimeter is the sum of three equal sides: $3 \\cdot 6 = 18$."),
    steps=(["Sve tri stranice su jednake: $6$, $6$, $6$.",
            "Saberi stranice: $6 + 6 + 6 = 18$.",
            "Obim je $18$."],
           ["All three sides are equal: $6$, $6$, $6$.",
            "Add the sides: $6 + 6 + 6 = 18$.",
            "The perimeter is $18$."]),
    hint=("O = a + b + c",
          "Kod jednakostraničnog trougla sve tri stranice su iste.",
          "In an equilateral triangle all three sides are equal."),
)

for i, (a, h) in enumerate([(12, 7), (8, 5)], start=9):
    assert a * h % 2 == 0
    ans = a * h // 2
    dist = [a * h, a + h, a * h // 4]
    options = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"tro-{i:02d}", sub=3, diff=2,
        sr=f"Osnovica trougla je ${a}$, a visina ${h}$. Kolika je površina?",
        en=f"A triangle has base ${a}$ and height ${h}$. What is its area?",
        spec={"kind": "triangle_area", "base": a, "height": h},
        options=options,
        expl=(f"$P = \\frac{{a \\cdot h}}{{2}} = \\frac{{{a} \\cdot {h}}}{{2}} = {ans}$.",
              f"$A = \\frac{{b \\cdot h}}{{2}} = \\frac{{{a} \\cdot {h}}}{{2}} = {ans}$."),
        steps=([f"Pomnoži osnovicu i visinu: ${a} \\cdot {h} = {a * h}$.",
                f"Podeli proizvod sa $2$: ${a * h} : 2 = {ans}$.",
                f"Površina je $P = {ans}$ kvadratnih jedinica."],
               [f"Multiply base and height: ${a} \\cdot {h} = {a * h}$.",
                f"Divide the product by $2$: ${a * h} : 2 = {ans}$.",
                f"The area is $A = {ans}$ square units."]),
        hint=("P = \\frac{a \\cdot h}{2}",
              "Površina trougla je polovina proizvoda osnovice i visine.",
              "The area of a triangle is half the product of base and height."),
    )

# ---------------------------------------------------------------- 8. Krug (11)
# krug-01: inverse problem (replaces "area of radius 3", which duplicated production)
add(
    key="krug-01", sub=8, diff=2,
    sr="Površina kruga je $49\\pi$. Koliki je poluprečnik?",
    en="The area of a circle is $49\\pi$. What is its radius?",
    spec={"kind": "radius_from_area", "area_over_pi": 49},
    options=[opt("$7$", "7", True), opt("$49$", "49", False),
             opt("$24{,}5$", "24.5", False), opt("$14$", "14", False)],
    expl=("Iz $r^2\\pi = 49\\pi$ sledi $r^2 = 49$, pa je $r = 7$.",
          "From $r^2\\pi = 49\\pi$ we get $r^2 = 49$, so $r = 7$."),
    steps=(["Podeli obe strane sa $\\pi$: $r^2 = 49$.",
            "Izvuci koren: $r = \\sqrt{49}$.",
            "Poluprečnik je $r = 7$."],
           ["Divide both sides by $\\pi$: $r^2 = 49$.",
            "Take the square root: $r = \\sqrt{49}$.",
            "The radius is $r = 7$."]),
    hint=("P = r^2\\pi \\;\\Rightarrow\\; r = \\sqrt{\\frac{P}{\\pi}}",
          "Podeli površinu sa π, pa izvuci koren.",
          "Divide the area by π, then take the square root."),
)
for i, r in enumerate([5, 4, 6], start=2):
    ans = r * r
    dist = [2 * r, r, 2 * r * r]
    options = [opt(f"${ans}\\pi$", str(ans * math.pi), True)] + [
        opt(f"${d}\\pi$", str(d * math.pi), False) for d in dist]
    add(
        key=f"krug-{i:02d}", sub=8, diff=1,
        sr=f"Poluprečnik kruga je ${r}$. Kolika je površina kruga?",
        en=f"A circle has radius ${r}$. What is its area?",
        spec={"kind": "circle_area", "r": r},
        options=options,
        expl=(f"$P = r^2\\pi = {r}^2\\pi = {ans}\\pi$.", f"$A = r^2\\pi = {r}^2\\pi = {ans}\\pi$."),
        steps=([f"Kvadriraj poluprečnik: ${r}^2 = {ans}$.",
                f"Pomnoži sa $\\pi$: ${ans} \\cdot \\pi = {ans}\\pi$.",
                f"Površina je $P = {ans}\\pi$."],
               [f"Square the radius: ${r}^2 = {ans}$.",
                f"Multiply by $\\pi$: ${ans} \\cdot \\pi = {ans}\\pi$.",
                f"The area is $A = {ans}\\pi$."]),
        hint=("P = r^2 \\pi", "Površina kruga koristi kvadrat poluprečnika.",
              "The area of a circle uses the square of the radius."),
    )
for i, r in enumerate([3, 4, 6, 8], start=5):
    ans = 2 * r
    options = [opt(f"${ans}\\pi$", str(ans * math.pi), True),
               opt(f"${r * r}\\pi$", str(r * r * math.pi), False),   # typical mistake: r^2 pi
               opt(f"${r}\\pi$", str(r * math.pi), False),
               opt(f"${2 * (r + 1)}\\pi$", str(2 * (r + 1) * math.pi), False)]
    add(
        key=f"krug-{i:02d}", sub=8, diff=1,
        sr=f"Poluprečnik kruga je ${r}$. Koliki je obim kruga?",
        en=f"A circle has radius ${r}$. What is its circumference?",
        spec={"kind": "circumference", "r": r},
        options=options,
        expl=(f"$O = 2r\\pi = 2 \\cdot {r}\\pi = {ans}\\pi$.", f"$C = 2r\\pi = 2 \\cdot {r}\\pi = {ans}\\pi$."),
        steps=([f"Pomnoži poluprečnik brojem $2$: $2 \\cdot {r} = {ans}$.",
                f"Pomnoži sa $\\pi$: ${ans} \\cdot \\pi = {ans}\\pi$.",
                f"Obim je $O = {ans}\\pi$."],
               [f"Multiply the radius by $2$: $2 \\cdot {r} = {ans}$.",
                f"Multiply by $\\pi$: ${ans} \\cdot \\pi = {ans}\\pi$.",
                f"The circumference is $C = {ans}\\pi$."]),
        hint=("O = 2r\\pi", "Obim kruga je dvostruki poluprečnik puta π.",
              "The circumference is twice the radius times π."),
    )
for i, d in enumerate([12, 16, 20], start=9):
    options = [opt(f"${d}$", str(d), True), opt(f"${d // 2}$", str(d // 2), False),
               opt(f"${2 * d}$", str(2 * d), False), opt(f"${d // 4}$", str(d // 4), False)]
    add(
        key=f"krug-{i:02d}", sub=8, diff=2,
        sr=f"Obim kruga je ${d}\\pi$. Koliki je prečnik kruga?",
        en=f"The circumference of a circle is ${d}\\pi$. What is its diameter?",
        spec={"kind": "diameter", "circumference_over_pi": d},
        options=options,
        expl=(f"$O = d\\pi$, pa je $d = \\frac{{{d}\\pi}}{{\\pi}} = {d}$.",
              f"$C = d\\pi$, so $d = \\frac{{{d}\\pi}}{{\\pi}} = {d}$."),
        steps=([f"Iz $O = d\\pi$ sledi $d = \\frac{{O}}{{\\pi}}$.",
                f"Zameni $O = {d}\\pi$: $d = \\frac{{{d}\\pi}}{{\\pi}}$.",
                f"Skrati $\\pi$: $d = {d}$."],
               ["From $C = d\\pi$ it follows that $d = \\frac{C}{\\pi}$.",
                f"Substitute $C = {d}\\pi$: $d = \\frac{{{d}\\pi}}{{\\pi}}$.",
                f"Cancel $\\pi$: $d = {d}$."]),
        hint=("d = \\frac{O}{\\pi}", "Podeli obim sa π da dobiješ prečnik.",
              "Divide the circumference by π to get the diameter."),
    )

# ---------------------------------------------------------------- 4. Sabiranje do 100 (6)
for i, (a, b, op) in enumerate([(37, 46, "+"), (58, 29, "+"), (64, 25, "+"),
                                 (71, 17, "+"), (84, 37, "-"), (100, 36, "-")], start=1):
    ans = a + b if op == "+" else a - b
    options = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False)
                                                   for d in [ans + 10, ans - 10, ans + 1]]
    if op == "+":
        at, ao, bt, bo = a // 10 * 10, a % 10, b // 10 * 10, b % 10
        steps = ([f"Saberi desetice: ${at} + {bt} = {at + bt}$.",
                  f"Saberi jedinice: ${ao} + {bo} = {ao + bo}$.",
                  f"Spoji: ${at + bt} + {ao + bo} = {ans}$."],
                 [f"Add the tens: ${at} + {bt} = {at + bt}$.",
                  f"Add the ones: ${ao} + {bo} = {ao + bo}$.",
                  f"Combine: ${at + bt} + {ao + bo} = {ans}$."])
    else:
        bt, bo = b // 10 * 10, b % 10
        mid = a - bt
        steps = ([f"Oduzmi desetice: ${a} - {bt} = {mid}$.",
                  f"Oduzmi jedinice: ${mid} - {bo} = {ans}$.",
                  f"Rezultat je ${ans}$."],
                 [f"Subtract the tens: ${a} - {bt} = {mid}$.",
                  f"Subtract the ones: ${mid} - {bo} = {ans}$.",
                  f"The result is ${ans}$."])
    add(
        key=f"sab-{i:02d}", sub=4, diff=1 if i <= 3 else 2,
        sr=f"Koliko je ${a} {op} {b}$?", en=f"What is ${a} {op} {b}$?",
        spec={"kind": "arith", "a": a, "op": op, "b": b},
        options=options,
        expl=(f"${a} {op} {b} = {ans}$. Računaj posebno desetice i jedinice.",
              f"${a} {op} {b} = {ans}$. Work with the tens and the ones separately."),
        steps=steps,
        hint=("(10d_1 + j_1) \\pm (10d_2 + j_2)",
              "Računaj posebno desetice i posebno jedinice.",
              "Work with the tens and the ones separately."),
    )

# ---------------------------------------------------------------- 5. Množenje i deljenje (9)
for i, (a, b) in enumerate([(7, 8), (6, 13), (12, 4), (6, 11), (8, 9)], start=1):
    ans = a * b
    dist = [(a + 1) * b, a * (b - 1), a + b]
    options = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    if i == 3:  # 12 · 4 = 10 · 4 + 2 · 4 (split the first factor)
        x1, x2 = 10, 2
        assert x1 + x2 == a
        q1, q2 = x1 * b, x2 * b
        expl = (f"Razloži ${a} = {x1} + {x2}$, pa je ${a} \\cdot {b} = {x1} \\cdot {b} + {x2} \\cdot {b} = {ans}$.",
                f"Split ${a} = {x1} + {x2}$, then ${a} \\cdot {b} = {x1} \\cdot {b} + {x2} \\cdot {b} = {ans}$.")
        steps = ([f"Razloži prvi činilac: ${a} = {x1} + {x2}$.",
                  f"Izračunaj delove: ${x1} \\cdot {b} = {q1}$ i ${x2} \\cdot {b} = {q2}$.",
                  f"Saberi delove: ${q1} + {q2} = {ans}$."],
                 [f"Split the first factor: ${a} = {x1} + {x2}$.",
                  f"Compute the parts: ${x1} \\cdot {b} = {q1}$ and ${x2} \\cdot {b} = {q2}$.",
                  f"Add the parts: ${q1} + {q2} = {ans}$."])
    else:
        # mul-01, 02, 05: split the second factor. mul-04: 11 = 10 + 1 (6 · 11 = 6 · 10 + 6 · 1).
        b1, b2 = (10, 1) if i == 4 else (b - 3, 3)
        assert b1 + b2 == b
        p1, p2 = a * b1, a * b2
        expl = (f"Razloži ${b} = {b1} + {b2}$, pa je ${a} \\cdot {b} = {a} \\cdot {b1} + {a} \\cdot {b2} = {ans}$.",
                f"Split ${b} = {b1} + {b2}$, then ${a} \\cdot {b} = {a} \\cdot {b1} + {a} \\cdot {b2} = {ans}$.")
        steps = ([f"Razloži drugi činilac: ${b} = {b1} + {b2}$.",
                  f"Izračunaj delove: ${a} \\cdot {b1} = {p1}$ i ${a} \\cdot {b2} = {p2}$.",
                  f"Saberi delove: ${p1} + {p2} = {ans}$."],
                 [f"Split the second factor: ${b} = {b1} + {b2}$.",
                  f"Compute the parts: ${a} \\cdot {b1} = {p1}$ and ${a} \\cdot {b2} = {p2}$.",
                  f"Add the parts: ${p1} + {p2} = {ans}$."])
    add(
        key=f"mul-{i:02d}", sub=5, diff=1 if i <= 2 else 2,
        sr=f"Koliko je ${a} \\cdot {b}$?", en=f"What is ${a} \\cdot {b}$?",
        spec={"kind": "mul", "a": a, "b": b},
        options=options,
        expl=expl,
        steps=steps,
        hint=("a \\cdot (b_1 + b_2) = a b_1 + a b_2",
              "Množenje možeš da raširiš na zbir.",
              "You can distribute multiplication over a sum."),
    )
for i, (a, b) in enumerate([(72, 8), (56, 7), (63, 9), (48, 6)], start=6):
    ans = a // b
    assert ans * b == a
    dist = [ans + 1, 2 * ans, ans + b]
    options = [opt(f"${ans}$", str(ans), True)] + [opt(f"${d}$", str(d), False) for d in dist]
    add(
        key=f"mul-{i:02d}", sub=5, diff=1 if i <= 7 else 2,
        sr=f"Koliko je ${a} : {b}$?", en=f"What is ${a} : {b}$?",
        spec={"kind": "div", "a": a, "b": b},
        options=options,
        expl=(f"Tražimo broj $q$ takav da je ${b} \\cdot q = {a}$; to je $q = {ans}$.",
              f"We look for $q$ with ${b} \\cdot q = {a}$; it is $q = {ans}$."),
        steps=([f"Zapiši kao množenje: ${b} \\cdot q = {a}$.",
                f"Probaj $q = {ans}$: ${b} \\cdot {ans} = {a}$.",
                f"Zato je ${a} : {b} = {ans}$."],
               [f"Write it as a multiplication: ${b} \\cdot q = {a}$.",
                f"Try $q = {ans}$: ${b} \\cdot {ans} = {a}$.",
                f"Therefore ${a} : {b} = {ans}$."]),
        hint=("a : b = q \\;\\Leftrightarrow\\; b \\cdot q = a",
              "Deljenje je obrnuto množenje.",
              "Division is the inverse of multiplication."),
    )

# ---------------------------------------------------------------- 6. Razlomci (11)
FRAC = [  # (op, (a1, b1), (a2, b2), distractors)
    ("+", (1, 2), (1, 3), [(2, 5), (1, 6), (6, 5)]),
    ("+", (1, 4), (1, 2), [(1, 3), (1, 8), (4, 3)]),
    ("-", (5, 6), (1, 4), [(2, 2), (5, 24), (12, 7)]),
    ("*", (2, 5), (3, 4), [(5, 9), (6, 5), (10, 3)]),
    ("÷", (3, 4), (1, 2), [(3, 8), (1, 1), (2, 3)]),
    ("-", (5, 6), (1, 3), [(4, 3), (2, 3), (3, 2)]),
    ("+", (2, 7), (3, 7), [(5, 14), (6, 49), (7, 5)]),
    ("*", (5, 8), (4, 5), [(9, 13), (5, 2), (1, 4)]),
    ("*", (3, 5), (10, 1), [(3, 50), (13, 5), (20, 1)]),
    ("+", (4, 9), (2, 9), [(1, 3), (8, 81), (3, 2)]),
    ("+", (1, 3), (1, 4), [(2, 7), (1, 12), (12, 7)]),
]
CLUE_ADD = ("Sabiranje i oduzimanje: svedi na zajednički imenilac, pa saberi ili oduzmi brojioce. Imenioce ne sabiraj.",
            "Addition and subtraction: use a common denominator, then add or subtract the numerators. Do not add denominators.")
CLUE = {
    "+": CLUE_ADD,
    "-": CLUE_ADD,
    "*": ("Množenje: pomnoži brojioce međusobno i imenioce međusobno.",
          "Multiplication: multiply numerators together and denominators together."),
    "÷": ("Deljenje: drugi razlomak zameni recipročnom vrednošću, pa pomnoži.",
          "Division: replace the second fraction by its reciprocal, then multiply."),
}
for i, (op, (a1, b1), (a2, b2), dist) in enumerate(FRAC, start=1):
    if op == "+":
        val = Fraction(a1, b1) + Fraction(a2, b2)
    elif op == "-":
        val = Fraction(a1, b1) - Fraction(a2, b2)
    elif op == "*":
        val = Fraction(a1, b1) * Fraction(a2, b2)
    else:
        val = Fraction(a1, b1) / Fraction(a2, b2)
    dist_f = [Fraction(*d) for d in dist]
    assert len({val, *dist_f}) == 4, (i, val, dist_f)
    f1s, f2s = f"\\frac{{{a1}}}{{{b1}}}", f"\\frac{{{a2}}}{{{b2}}}"
    def frac_tex(f):
        return f"\\frac{{{f.numerator}}}{{{f.denominator}}}" if f.denominator != 1 else str(f.numerator)

    options = [opt(f"${frac_tex(val)}$", str(float(val)), True)] + [
        opt(f"${frac_tex(d)}$", str(float(d)), False) for d in dist_f]
    if op in "+-":
        L = b1 * b2 // math.gcd(b1, b2)
        n1, n2 = a1 * (L // b1), a2 * (L // b2)
        comb = n1 + n2 if op == "+" else n1 - n2
        steps = ([f"Zajednički imenilac je ${L}$.",
                  f"Prebaci: ${f1s} = \\frac{{{n1}}}{{{L}}}$ i ${f2s} = \\frac{{{n2}}}{{{L}}}$.",
                  f"Računaj brojioce: ${n1} {OPSYM[op]} {n2} = {comb}$, pa je rezultat ${frac_tex(val)}$" + (" (posle skraćivanja)." if math.gcd(abs(comb), L) > 1 else ".")],
                 [f"The common denominator is ${L}$.",
                  f"Convert: ${f1s} = \\frac{{{n1}}}{{{L}}}$ and ${f2s} = \\frac{{{n2}}}{{{L}}}$.",
                  f"Compute the numerators: ${n1} {OPSYM[op]} {n2} = {comb}$, so the result is ${frac_tex(val)}$" + (" (after simplifying)." if math.gcd(abs(comb), L) > 1 else ".")])
        expl_sr = f"Zajednički imenilac je ${L}$: ${f1s} = \\frac{{{n1}}}{{{L}}}$, ${f2s} = \\frac{{{n2}}}{{{L}}}$, pa je ${f1s} {OPSYM[op]} {f2s} = {frac_tex(val)}$."
        expl_en = f"Common denominator ${L}$: ${f1s} = \\frac{{{n1}}}{{{L}}}$, ${f2s} = \\frac{{{n2}}}{{{L}}}$, so ${f1s} {OPSYM[op]} {f2s} = {frac_tex(val)}$."
        formula = "\\frac{a}{b} \\pm \\frac{c}{d} = \\frac{ad \\pm bc}{bd}"
    elif op == "*":
        p, q = a1 * a2, b1 * b2
        steps = ([f"Pomnoži brojioce: ${a1} \\cdot {a2} = {p}$.",
                  f"Pomnoži imenioce: ${b1} \\cdot {b2} = {q}$.",
                  f"Dobijaš $\\frac{{{p}}}{{{q}}} = {frac_tex(val)}$" + (" (posle skraćivanja)." if math.gcd(p, q) > 1 else ".")],
                 [f"Multiply the numerators: ${a1} \\cdot {a2} = {p}$.",
                  f"Multiply the denominators: ${b1} \\cdot {b2} = {q}$.",
                  f"You get $\\frac{{{p}}}{{{q}}} = {frac_tex(val)}$" + (" (after simplifying)." if math.gcd(p, q) > 1 else ".")])
        expl_sr = f"${f1s} \\cdot {f2s} = \\frac{{{p}}}{{{q}}} = {frac_tex(val)}$."
        expl_en = f"${f1s} \\cdot {f2s} = \\frac{{{p}}}{{{q}}} = {frac_tex(val)}$."
        formula = "\\frac{a}{b} \\cdot \\frac{c}{d} = \\frac{ac}{bd}"
    else:
        ra, rb = b2, a2
        p, q = a1 * ra, b1 * rb
        steps = ([f"Recipročna vrednost drugog razlomka je $\\frac{{{ra}}}{{{rb}}}$.",
                  f"Pomnoži: ${f1s} \\cdot \\frac{{{ra}}}{{{rb}}} = \\frac{{{p}}}{{{q}}}$.",
                  f"Skrati: $\\frac{{{p}}}{{{q}}} = {frac_tex(val)}$."],
                 [f"The reciprocal of the second fraction is $\\frac{{{ra}}}{{{rb}}}$.",
                  f"Multiply: ${f1s} \\cdot \\frac{{{ra}}}{{{rb}}} = \\frac{{{p}}}{{{q}}}$.",
                  f"Simplify: $\\frac{{{p}}}{{{q}}} = {frac_tex(val)}$."])
        expl_sr = f"Deljenje je množenje recipročnom vrednošću: ${f1s} : {f2s} = {frac_tex(val)}$."
        expl_en = f"Division is multiplication by the reciprocal: ${f1s} : {f2s} = {frac_tex(val)}$."
        formula = "\\frac{a}{b} : \\frac{c}{d} = \\frac{a}{b} \\cdot \\frac{d}{c}"
    add(
        key=f"raz-{i:02d}", sub=6, diff=1 if i <= 4 else 2,
        sr=f"Izračunaj: ${f1s} {OPSYM[op]} {f2s}$.",
        en=f"Calculate: ${f1s} {OPSYM[op]} {f2s}$.",
        spec={"kind": "frac", "op": op, "f1": [a1, b1], "f2": [a2, b2]},
        options=options,
        expl=(expl_sr, expl_en),
        steps=steps,
        hint=(formula, CLUE[op][0], CLUE[op][1]),
    )

# ---------------------------------------------------------------- 7. Procenti (11)
for i, (p, n) in enumerate([(20, 150), (15, 240), (25, 80), (40, 250), (12, 300)], start=1):
    ans = Fraction(n * p, 100)
    dist = [Fraction(n * p), ans + p, n - ans]
    options = [opt(f"${ans.numerator if ans.denominator == 1 else ans}$", str(float(ans)), True)] + [
        opt(f"${d.numerator if d.denominator == 1 else fmt}$", str(float(d)), False)
        for d, fmt in [(dist[0], None), (dist[1], None), (dist[2], None)]]
    add(
        key=f"pro-{i:02d}", sub=7, diff=1,
        sr=f"Koliko je ${p}\\%$ od ${n}$?", en=f"What is ${p}\\%$ of ${n}$?",
        spec={"kind": "percent_of", "p": p, "n": n},
        options=options,
        expl=(f"${p}\\% = \\frac{{{p}}}{{100}}$, pa je ${p}\\% \\cdot {n} = {ans}$.",
              f"${p}\\% = \\frac{{{p}}}{{100}}$, so ${p}\\% \\cdot {n} = {ans}$."),
        steps=([f"Procenat pretvori u razlomak: ${p}\\% = \\frac{{{p}}}{{100}}$.",
                f"Pomnoži sa ${n}$: $\\frac{{{p}}}{{100}} \\cdot {n} = \\frac{{{n * p}}}{{100}}$.",
                f"Izračunaj: ${ans}$."],
               [f"Write the percent as a fraction: ${p}\\% = \\frac{{{p}}}{{100}}$.",
                f"Multiply by ${n}$: $\\frac{{{p}}}{{100}} \\cdot {n} = \\frac{{{n * p}}}{{100}}$.",
                f"Compute: ${ans}$."]),
        hint=("p\\% \\cdot N", "Procenat je deo celine, zapisan kao razlomak sa imeniocem sto.",
              "A percent is a part of the whole, written as a fraction with denominator one hundred."),
    )
for i, (n, p) in enumerate([(200, 10), (80, 25), (150, 20)], start=6):
    ans = Fraction(n * (100 + p), 100)
    inc = Fraction(n * p, 100)
    dist = [Fraction(n + p), Fraction(n * p), Fraction(n * (100 - p), 100)]
    assert len({ans, *dist}) == 4
    options = [opt(f"${ans.numerator if ans.denominator == 1 else ans}$", str(float(ans)), True)] + [
        opt(f"${d.numerator if d.denominator == 1 else d}$", str(float(d)), False) for d in dist]
    add(
        key=f"pro-{i:02d}", sub=7, diff=2,
        sr=f"Broj ${n}$ povećaj za ${p}\\%$. Koliki je rezultat?",
        en=f"Increase ${n}$ by ${p}\\%$. What is the result?",
        spec={"kind": "percent_up", "n": n, "p": p},
        options=options,
        expl=(f"${n} + {n} \\cdot \\frac{{{p}}}{{100}} = {ans}$.", f"${n} + {n} \\cdot \\frac{{{p}}}{{100}} = {ans}$."),
        steps=([f"Izračunaj ${p}\\%$ od ${n}$: ${inc}$.",
                f"Dodaj to broju ${n}$: ${n} + {inc}$.",
                f"Rezultat je ${ans}$."],
               [f"Compute ${p}\\%$ of ${n}$: ${inc}$.",
                f"Add it to ${n}$: ${n} + {inc}$.",
                f"The result is ${ans}$."]),
        hint=("N + N \\cdot p\\%", "Povećanje se dodaje na početni broj, ne zamenjuje ga.",
              "An increase is added to the original number, not a replacement."),
    )

add(
    key="pro-09", sub=7, diff=2,
    sr="Cena proizvoda je $500$ dinara. Popust je $20\\%$. Kolika je nova cena?",
    en="A product costs $500$ RSD. The discount is $20\\%$. What is the new price?",
    spec={"kind": "discount", "price": 500, "p": 20},
    options=[opt("$400$ din.", "400", True, "$400$ RSD"), opt("$100$ din.", "100", False, "$100$ RSD"),
             opt("$520$ din.", "520", False, "$520$ RSD"), opt("$480$ din.", "480", False, "$480$ RSD")],
    expl=("Popust je $20\\% \\cdot 500 = 100$ din., pa je nova cena $500 - 100 = 400$ din.",
          "The discount is $20\\% \\cdot 500 = 100$ RSD, so the new price is $500 - 100 = 400$ RSD."),
    steps=(["Izračunaj popust: $20\\%$ od $500$ je $\\frac{20}{100} \\cdot 500 = 100$.",
            "Oduzmi popust od početne cene: $500 - 100 = 400$.",
            "Nova cena je $400$ din."],
           ["Compute the discount: $20\\%$ of $500$ is $\\frac{20}{100} \\cdot 500 = 100$.",
            "Subtract the discount from the price: $500 - 100 = 400$.",
            "The new price is $400$ RSD."]),
    hint=("\\text{nova cena} = C - C \\cdot \\frac{p}{100}", "Popust se oduzima od početne cene.",
          "The discount is subtracted from the original price."),
)
add(
    key="pro-10", sub=7, diff=3,
    sr="$25$ je $20\\%$ nekog broja. Koliki je taj broj?",
    en="$25$ is $20\\%$ of some number. What is that number?",
    spec={"kind": "whole_from_percent", "part": 25, "p": 20},
    options=[opt("$125$", "125", True), opt("$5$", "5", False),
             opt("$100$", "100", False), opt("$45$", "45", False)],
    expl=("Iz $\\frac{20}{100} \\cdot x = 25$ sledi $x = 25 : \\frac{20}{100} = 125$.",
          "From $\\frac{20}{100} \\cdot x = 25$ we get $x = 25 : \\frac{20}{100} = 125$."),
    steps=(["Zapiši: $\\frac{20}{100} \\cdot x = 25$.",
            "Podeli obe strane sa $\\frac{20}{100}$: $x = 25 : \\frac{20}{100}$.",
            "Izračunaj: $x = 25 \\cdot \\frac{100}{20} = 125$."],
           ["Write: $\\frac{20}{100} \\cdot x = 25$.",
            "Divide both sides by $\\frac{20}{100}$: $x = 25 : \\frac{20}{100}$.",
            "Compute: $x = 25 \\cdot \\frac{100}{20} = 125$."]),
    hint=("p\\% \\cdot x = y \\;\\Rightarrow\\; x = \\frac{y}{p/100}",
          "Celi broj dobijaš deljenjem dela procentom napisanim kao razlomak.",
          "Get the whole by dividing the part by the percent written as a fraction."),
)
add(
    key="pro-11", sub=7, diff=2,
    sr="Koliko procenata broja $60$ iznosi broj $15$?",
    en="What percent of $60$ is $15$?",
    spec={"kind": "part_percent", "part": 15, "whole": 60},
    options=[opt("$25\\%$", "25", True), opt("$4\\%$", "4", False),
             opt("$9\\%$", "9", False), opt("$40\\%$", "40", False)],
    expl=("$\\frac{15}{60} = \\frac{1}{4} = 25\\%$.", "$\\frac{15}{60} = \\frac{1}{4} = 25\\%$."),
    steps=(["Podeli deo sa celinom: $\\frac{15}{60}$.",
            "Skrati razlomak: $\\frac{15}{60} = \\frac{1}{4}$.",
            "Pomnoži sa $100\\%$: $\\frac{1}{4} = 25\\%$."],
           ["Divide the part by the whole: $\\frac{15}{60}$.",
            "Simplify the fraction: $\\frac{15}{60} = \\frac{1}{4}$.",
            "Multiply by $100\\%$: $\\frac{1}{4} = 25\\%$."]),
    hint=("\\frac{\\text{deo}}{\\text{celina}} \\cdot 100\\%", "Podeli deo celinom, pa dodaj znak procenta.",
          "Divide the part by the whole, then add the percent sign."),
)

# ---------------------------------------------------------------- 9. Sinus i kosinus (11)
TRIG = [  # (fn, angle, difficulty, distractor texts/values, hint clue key)
    ("sin", 60, 1, [("\\frac{1}{2}", "0.5"), ("\\frac{\\sqrt{2}}{2}", "math.sqrt(2)/2"), ("\\frac{\\sqrt{3}}{3}", "math.sqrt(3)/3")], "comp"),
    ("cos", 60, 1, [("\\frac{\\sqrt{3}}{2}", "math.sqrt(3)/2"), ("1", "1"), ("0", "0")], "comp"),
    ("cos", 30, 1, [("\\frac{1}{2}", "0.5"), ("\\frac{\\sqrt{2}}{2}", "math.sqrt(2)/2"), ("\\sqrt{3}", "math.sqrt(3)")], "comp"),
    ("sin", 45, 1, [("\\frac{1}{2}", "0.5"), ("\\frac{\\sqrt{3}}{2}", "math.sqrt(3)/2"), ("1", "1")], "eq45"),
    ("cos", 0, 1, [("0", "0"), ("\\frac{1}{2}", "0.5"), ("-1", "-1")], "axis"),
    ("sin", 90, 1, [("0", "0"), ("\\frac{1}{2}", "0.5"), ("\\frac{\\sqrt{2}}{2}", "math.sqrt(2)/2")], "axis"),
    ("sin", 0, 2, [("1", "1"), ("\\frac{1}{2}", "0.5"), ("-1", "-1")], "axis"),
    ("cos", 90, 2, [("1", "1"), ("-1", "-1"), ("\\frac{1}{2}", "0.5")], "axis"),
]
CLUES = {
    "comp": ("Sinus i kosinus komplementnih uglova (30° i 60°) međusobno se menjaju.",
             "The sine and cosine of complementary angles (30° and 60°) swap values."),
    "eq45": ("Na 45° su sinus i kosinus jednaki, jer tačka leži na pravoj y = x.",
             "At 45° sine and cosine are equal, because the point lies on the line y = x."),
    "axis": ("Za uglove 0° i 90° tačka leži na jednoj od koordinatnih osa.",
             "For 0° and 90° the point lies on one of the coordinate axes."),
}
for i, (fn, ang, diff, dist, clue) in enumerate(TRIG, start=1):
    val = math.sin(math.radians(ang)) if fn == "sin" else math.cos(math.radians(ang))
    texts = {0: ("1", "0"), 30: ("\\frac{\\sqrt{3}}{2}", "\\frac{1}{2}"), 45: ("\\frac{\\sqrt{2}}{2}", "\\frac{\\sqrt{2}}{2}"),
             60: ("\\frac{1}{2}", "\\frac{\\sqrt{3}}{2}"), 90: ("0", "1")}
    cos_t, sin_t = texts[ang]
    true_text = sin_t if fn == "sin" else cos_t
    true_text = {"\\frac{\\sqrt{3}}{2}": "\\frac{\\sqrt{3}}{2}"}.get(true_text, true_text)
    options = [opt(f"${true_text}$", str(val), True)] + [opt(f"${t}$", e, False) for t, e in dist]
    fn_tex = "\\sin" if fn == "sin" else "\\cos"
    coord = "y" if fn == "sin" else "x"
    add(
        key=f"tri-{i:02d}", sub=9, diff=diff,
        sr=f"Koliko je ${fn_tex} {ang}^\\circ$?", en=f"What is ${fn_tex} {ang}^\\circ$?",
        spec={"kind": "trig", "fn": fn, "deg": ang},
        options=options,
        expl=(f"Tačka jedinične kružnice za ugao ${ang}^\\circ$ je $({cos_t}, {sin_t})$, a ${fn_tex} {ang}^\\circ$ je $= {true_text}$ ({coord}-koordinata).",
              f"The unit-circle point for ${ang}^\\circ$ is $({cos_t}, {sin_t})$, and ${fn_tex} {ang}^\\circ = {true_text}$ ({coord}-coordinate)."),
        steps=([f"Nađi tačku jedinične kružnice za ugao ${ang}^\\circ$: $({cos_t}, {sin_t})$.",
                f"${fn_tex}$ je {coord}-koordinata te tačke.",
                f"Zato je ${fn_tex} {ang}^\\circ = {true_text}$."],
               [f"Find the unit-circle point for ${ang}^\\circ$: $({cos_t}, {sin_t})$.",
                f"${fn_tex}$ is the {coord}-coordinate of that point.",
                f"So ${fn_tex} {ang}^\\circ = {true_text}$."]),
        hint=("\\sin\\theta = y, \\qquad \\cos\\theta = x", CLUES[clue][0], CLUES[clue][1]),
    )

add(
    key="tri-09", sub=9, diff=2,
    sr="Koliko je $\\sin^2 40^\\circ + \\cos^2 40^\\circ$?",
    en="What is $\\sin^2 40^\\circ + \\cos^2 40^\\circ$?",
    spec={"kind": "pyth_identity", "deg": 40},
    options=[opt("$1$", "1", True), opt("$2$", "2", False), opt("$0$", "0", False),
             opt("$\\frac{1}{2}$", "0.5", False)],
    expl=("Osnovni identitet $\\sin^2 x + \\cos^2 x = 1$ važi za svaki ugao, pa je zbir $1$.",
          "The basic identity $\\sin^2 x + \\cos^2 x = 1$ holds for every angle, so the sum is $1$."),
    steps=(["Napiši osnovni identitet: $\\sin^2 x + \\cos^2 x = 1$.",
            "Uzmi $x = 40^\\circ$; vrednost ugla ne menja zbir.",
            "Zato je zbir $1$."],
           ["Write the basic identity: $\\sin^2 x + \\cos^2 x = 1$.",
            "Take $x = 40^\\circ$; the value of the angle does not change the sum.",
            "So the sum is $1$."]),
    hint=("\\sin^2 x + \\cos^2 x = \\square", "Traži identitet, ne računaj sinus i kosinus posebno.",
          "Look for an identity; do not compute sine and cosine separately."),
)
add(
    key="tri-10", sub=9, diff=2,
    sr="U pravouglom trouglu katete su $3$ i $4$, hipotenuza $5$. Koliko je $\\sin\\alpha$, ako je $\\alpha$ ugao naspram katete $3$?",
    en="In a right triangle the legs are $3$ and $4$, the hypotenuse is $5$. What is $\\sin\\alpha$, where $\\alpha$ is opposite the leg $3$?",
    spec={"kind": "sin_from_triangle", "opposite": 3, "hyp": 5},
    options=[opt("$\\frac{3}{5}$", "0.6", True), opt("$\\frac{4}{5}$", "0.8", False),
             opt("$\\frac{5}{3}$", str(5 / 3), False), opt("$\\frac{3}{4}$", "0.75", False)],
    expl=("Sinus je naspramna kateta kroz hipotenuzu: $\\sin\\alpha = \\frac{3}{5}$.",
          "Sine is the opposite leg over the hypotenuse: $\\sin\\alpha = \\frac{3}{5}$."),
    steps=(["Naspramna kateta je $3$, hipotenuza je $5$.",
            "Primeni $\\sin\\alpha = \\frac{\\text{naspramna}}{\\text{hipotenuza}}$.",
            "Zato je $\\sin\\alpha = \\frac{3}{5}$."],
           ["The opposite leg is $3$, the hypotenuse is $5$.",
            "Apply $\\sin\\alpha = \\frac{\\text{opposite}}{\\text{hypotenuse}}$.",
            "So $\\sin\\alpha = \\frac{3}{5}$."]),
    hint=("\\sin\\alpha = \\frac{\\text{naspramna kateta}}{\\text{hipotenuza}}",
          "Naspramna kateta je ona koja leži preko ugla α.",
          "The opposite leg is the one across from the angle α."),
)
add(
    key="tri-11", sub=9, diff=2,
    sr="U pravouglom trouglu je nalegla kateta uz ugao $\\alpha$ jednaka $4$, a hipotenuza $5$. Koliko je $\\cos\\alpha$?",
    en="In a right triangle the leg adjacent to the angle $\\alpha$ is $4$ and the hypotenuse is $5$. What is $\\cos\\alpha$?",
    spec={"kind": "cos_from_triangle", "adjacent": 4, "hyp": 5},
    options=[opt("$\\frac{4}{5}$", "0.8", True), opt("$\\frac{3}{5}$", "0.6", False),
             opt("$\\frac{5}{4}$", "1.25", False), opt("$\\frac{4}{3}$", str(4 / 3), False)],
    expl=("Kosinus je nalegla kateta kroz hipotenuzu: $\\cos\\alpha = \\frac{4}{5}$.",
          "Cosine is the adjacent leg over the hypotenuse: $\\cos\\alpha = \\frac{4}{5}$."),
    steps=(["Nalegla kateta je $4$, hipotenuza je $5$.",
            "Primeni $\\cos\\alpha = \\frac{\\text{nalegla}}{\\text{hipotenuza}}$.",
            "Zato je $\\cos\\alpha = \\frac{4}{5}$."],
           ["The adjacent leg is $4$, the hypotenuse is $5$.",
            "Apply $\\cos\\alpha = \\frac{\\text{adjacent}}{\\text{hypotenuse}}$.",
            "So $\\cos\\alpha = \\frac{4}{5}$."]),
    hint=("\\cos\\alpha = \\frac{\\text{nalegla kateta}}{\\text{hipotenuza}}",
          "Nalegla kateta je krak uz ugao α, a nije hipotenuza.",
          "The adjacent leg is the one next to the angle α, not the hypotenuse."),
)

# ---------------------------------------------------------------- shuffle options (fixed seed), validate
rng = random.Random(20260101)
for q in questions:
    rng.shuffle(q["options"])
    assert len(q["options"]) == 4, q["key"]
    assert sum(1 for o in q["options"] if o["correct"]) == 1, q["key"]
    assert len({o["text"] for o in q["options"]}) == 4, q["key"]

# ---------------------------------------------------------------- proposal for existing question 29
proposal_29 = {
    "existing_question_id": 29,
    "text": {"sr": "Koliko je $\\sin 30^\\circ$?", "en": "What is $\\sin 30^\\circ$?"},
    "spec": {"kind": "trig", "fn": "sin", "deg": 30},
    "options": [
        opt("$\\frac{1}{2}$", "0.5", True),
        opt("$\\frac{\\sqrt{3}}{2}$", "math.sqrt(3)/2", False),
        opt("$\\frac{\\sqrt{2}}{2}$", "math.sqrt(2)/2", False),
        opt("$1$", "1", False),
    ],
}

out = {
    "schema": "task4-candidate-v2",
    "note": "Candidate content, revision 2. Not imported. Answers computed here; recalculated by recalc_check.py.",
    "subtopic_names": {str(k): v for k, v in SUBTOPIC_NAMES.items()},
    "category_by_subtopic": {str(k): v for k, v in CATEGORY_BY_SUBTOPIC.items()},
    "questions": questions,
    "proposals": [proposal_29],
}
(HERE / "questions.json").write_text(json.dumps(out, ensure_ascii=False, indent=2), encoding="utf-8")
from collections import Counter
print("questions:", len(questions), dict(sorted(Counter(q["subtopic_id"] for q in questions).items())))
