-- Candidate question import, revision 2 (task 4). NOT RUN. Gate C only.
-- Run only after: (1) the owner's yes naming the target database, (2) the test in
-- test_notes.md passes on a disposable copy. Single transaction; safe to run twice.
BEGIN;
DO $do$
DECLARE
  v_q integer; v_o integer; v_s integer; v_correct integer; v_n integer; v_s_id integer;
BEGIN
  -- [jed-01] subtopic 1, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 1 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši jednačinu: $3x + 5 = 20$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši jednačinu: $3x + 5 = 20$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      1, 1, $tx$Prvo oduzmi $5$ sa obe strane, pa podeli sa $3$: $x = 5$.$tx$, $tx$x = \frac{c - b}{a}$tx$, $tx$Izoluj član sa x, pa podeli koeficijentom ispred x.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$6$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$15$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$5$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the equation: $3x + 5 = 20$.$tx$, $tx$First subtract $5$ on both sides, then divide by $3$: $x = 5$.$tx$, $tx$x = \frac{c - b}{a}$tx$, $tx$Isolate the term with x, then divide by the coefficient of x.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo oduzmi $5$ sa obe strane: $3x = 15$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First subtract $5$ on both sides: $3x = 15$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli obe strane sa $3$: $x = \frac{15}{3}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide both sides by $3$: $x = \frac{15}{3}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj količnik: $x = 5$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the quotient: $x = 5$.$tx$);
  END IF;

  -- [jed-02] subtopic 1, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 1 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši jednačinu: $4x - 7 = 9$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši jednačinu: $4x - 7 = 9$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      1, 1, $tx$Prvo dodaj $7$ sa obe strane, pa podeli sa $4$: $x = 4$.$tx$, $tx$x = \frac{c - b}{a}$tx$, $tx$Izoluj član sa x, pa podeli koeficijentom ispred x.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$5$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$4$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the equation: $4x - 7 = 9$.$tx$, $tx$First add $7$ on both sides, then divide by $4$: $x = 4$.$tx$, $tx$x = \frac{c - b}{a}$tx$, $tx$Isolate the term with x, then divide by the coefficient of x.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo dodaj $7$ sa obe strane: $4x = 16$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First add $7$ on both sides: $4x = 16$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli obe strane sa $4$: $x = \frac{16}{4}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide both sides by $4$: $x = \frac{16}{4}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj količnik: $x = 4$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the quotient: $x = 4$.$tx$);
  END IF;

  -- [jed-03] subtopic 1, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 1 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši jednačinu: $5x + 2 = 27$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši jednačinu: $5x + 2 = 27$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      1, 1, $tx$Prvo oduzmi $2$ sa obe strane, pa podeli sa $5$: $x = 5$.$tx$, $tx$x = \frac{c - b}{a}$tx$, $tx$Izoluj član sa x, pa podeli koeficijentom ispred x.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$6$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$5$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$25$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the equation: $5x + 2 = 27$.$tx$, $tx$First subtract $2$ on both sides, then divide by $5$: $x = 5$.$tx$, $tx$x = \frac{c - b}{a}$tx$, $tx$Isolate the term with x, then divide by the coefficient of x.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo oduzmi $2$ sa obe strane: $5x = 25$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First subtract $2$ on both sides: $5x = 25$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli obe strane sa $5$: $x = \frac{25}{5}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide both sides by $5$: $x = \frac{25}{5}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj količnik: $x = 5$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the quotient: $x = 5$.$tx$);
  END IF;

  -- [jed-04] subtopic 1, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 1 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši jednačinu: $6x - 4 = 14$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši jednačinu: $6x - 4 = 14$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      1, 1, $tx$Prvo dodaj $4$ sa obe strane, pa podeli sa $6$: $x = 3$.$tx$, $tx$x = \frac{c - b}{a}$tx$, $tx$Izoluj član sa x, pa podeli koeficijentom ispred x.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$18$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$3$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$2$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the equation: $6x - 4 = 14$.$tx$, $tx$First add $4$ on both sides, then divide by $6$: $x = 3$.$tx$, $tx$x = \frac{c - b}{a}$tx$, $tx$Isolate the term with x, then divide by the coefficient of x.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo dodaj $4$ sa obe strane: $6x = 18$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First add $4$ on both sides: $6x = 18$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli obe strane sa $6$: $x = \frac{18}{6}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide both sides by $6$: $x = \frac{18}{6}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj količnik: $x = 3$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the quotient: $x = 3$.$tx$);
  END IF;

  -- [ner-01] subtopic 2, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $2x + 1 > 9$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $2x + 1 > 9$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      2, 1, $tx$Prvo oduzmi $1$ na obe strane, pa podeli sa $2$. Rešenje: $x > 4$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > -4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 5$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 4$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $2x + 1 > 9$.$tx$, $tx$First subtract $1$ on both sides, then divide by $2$. Solution: $x > 4$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo oduzmi $1$ na obe strane: $2x > 8$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First subtract $1$ on both sides: $2x > 8$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $2$, znak ostaje isti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $2$, the sign stays the same.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x > 4$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x > 4$.$tx$);
  END IF;

  -- [ner-02] subtopic 2, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $3x - 2 > 7$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $3x - 2 > 7$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      2, 1, $tx$Prvo dodaj $2$ na obe strane, pa podeli sa $3$. Rešenje: $x > 3$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 3$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > -3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $3x - 2 > 7$.$tx$, $tx$First add $2$ on both sides, then divide by $3$. Solution: $x > 3$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo dodaj $2$ na obe strane: $3x > 9$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First add $2$ on both sides: $3x > 9$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $3$, znak ostaje isti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $3$, the sign stays the same.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x > 3$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x > 3$.$tx$);
  END IF;

  -- [ner-03] subtopic 2, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $5x + 3 > 28$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $5x + 3 > 28$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      2, 1, $tx$Prvo oduzmi $3$ na obe strane, pa podeli sa $5$. Rešenje: $x > 5$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > -5$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 5$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 5$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 6$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $5x + 3 > 28$.$tx$, $tx$First subtract $3$ on both sides, then divide by $5$. Solution: $x > 5$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo oduzmi $3$ na obe strane: $5x > 25$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First subtract $3$ on both sides: $5x > 25$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $5$, znak ostaje isti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $5$, the sign stays the same.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x > 5$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x > 5$.$tx$);
  END IF;

  -- [ner-04] subtopic 2, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $2x + 7 < 1$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $2x + 7 < 1$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      2, 1, $tx$Prvo oduzmi $7$ na obe strane, pa podeli sa $2$. Rešenje: $x < -3$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < -3$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > -3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < -2$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $2x + 7 < 1$.$tx$, $tx$First subtract $7$ on both sides, then divide by $2$. Solution: $x < -3$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo oduzmi $7$ na obe strane: $2x < -6$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First subtract $7$ on both sides: $2x < -6$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $2$, znak ostaje isti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $2$, the sign stays the same.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x < -3$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x < -3$.$tx$);
  END IF;

  -- [ner-05] subtopic 2, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $4x - 3 < 9$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $4x - 3 < 9$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      2, 1, $tx$Prvo dodaj $3$ na obe strane, pa podeli sa $4$. Rešenje: $x < 3$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < -3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 3$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $4x - 3 < 9$.$tx$, $tx$First add $3$ on both sides, then divide by $4$. Solution: $x < 3$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo dodaj $3$ na obe strane: $4x < 12$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First add $3$ on both sides: $4x < 12$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $4$, znak ostaje isti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $4$, the sign stays the same.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x < 3$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x < 3$.$tx$);
  END IF;

  -- [ner-06] subtopic 2, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $-2x + 5 > 1$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $-2x + 5 > 1$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      2, 1, $tx$Prvo oduzmi $5$ na obe strane, pa podeli sa $-2$. Deljenje negativnim brojem okreće znak nejednakosti. Rešenje: $x < 2$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 2$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < -2$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 2$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $-2x + 5 > 1$.$tx$, $tx$First subtract $5$ on both sides, then divide by $-2$. Dividing by a negative number reverses the inequality sign. Solution: $x < 2$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo oduzmi $5$ na obe strane: $-2x > -4$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First subtract $5$ on both sides: $-2x > -4$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $-2$, pa okreni znak nejednakosti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $-2$, then reverse the inequality sign.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x < 2$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x < 2$.$tx$);
  END IF;

  -- [ner-07] subtopic 2, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $3x + 4 < -8$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $3x + 4 < -8$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      2, 1, $tx$Prvo oduzmi $4$ na obe strane, pa podeli sa $3$. Rešenje: $x < -4$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < -4$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > -4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < -3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $3x + 4 < -8$.$tx$, $tx$First subtract $4$ on both sides, then divide by $3$. Solution: $x < -4$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo oduzmi $4$ na obe strane: $3x < -12$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First subtract $4$ on both sides: $3x < -12$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $3$, znak ostaje isti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $3$, the sign stays the same.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x < -4$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x < -4$.$tx$);
  END IF;

  -- [ner-08] subtopic 2, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $6x + 1 > 13$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $6x + 1 > 13$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      2, 1, $tx$Prvo oduzmi $1$ na obe strane, pa podeli sa $6$. Rešenje: $x > 2$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > -2$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 2$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x < 2$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x > 3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $6x + 1 > 13$.$tx$, $tx$First subtract $1$ on both sides, then divide by $6$. Solution: $x > 2$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo oduzmi $1$ na obe strane: $6x > 12$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First subtract $1$ on both sides: $6x > 12$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $6$, znak ostaje isti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $6$, the sign stays the same.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x > 2$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x > 2$.$tx$);
  END IF;

  -- [ner-09] subtopic 2, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $4x + 1 \geq 9$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $4x + 1 \geq 9$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      2, 1, $tx$Prvo oduzmi $1$ na obe strane, pa podeli sa $4$. Rešenje: $x \geq 2$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x \geq 3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x \leq 2$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x \geq 2$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x \geq -2$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $4x + 1 \geq 9$.$tx$, $tx$First subtract $1$ on both sides, then divide by $4$. Solution: $x \geq 2$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo oduzmi $1$ na obe strane: $4x \geq 8$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First subtract $1$ on both sides: $4x \geq 8$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $4$, znak ostaje isti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $4$, the sign stays the same.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x \geq 2$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x \geq 2$.$tx$);
  END IF;

  -- [ner-10] subtopic 2, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 2 AND "IsDeleted" = FALSE AND "Text" = $tx$Reši nejednačinu: $5x - 5 \leq 10$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Reši nejednačinu: $5x - 5 \leq 10$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      2, 1, $tx$Prvo dodaj $5$ na obe strane, pa podeli sa $5$. Rešenje: $x \leq 3$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Oduzmi b sa obe strane, pa podeli koeficijentom; proveri da li se znak menja.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x \geq 3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x \leq 4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x \leq 3$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$x \leq -3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Solve the inequality: $5x - 5 \leq 10$.$tx$, $tx$First add $5$ on both sides, then divide by $5$. Solution: $x \leq 3$.$tx$, $tx$ax + b \; \square \; c \;\Rightarrow\; ax \; \square \; c - b$tx$, $tx$Subtract b from both sides, then divide by the coefficient; check whether the sign flips.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Prvo dodaj $5$ na obe strane: $5x \leq 15$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$First add $5$ on both sides: $5x \leq 15$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli sa $5$, znak ostaje isti.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide by $5$, the sign stays the same.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zapiši rešenje: $x \leq 3$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the solution: $x \leq 3$.$tx$);
  END IF;

  -- [tro-01] subtopic 3, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$U trouglu su dva ugla $50^\circ$ i $60^\circ$. Koliki je treći ugao?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$U trouglu su dva ugla $50^\circ$ i $60^\circ$. Koliki je treći ugao?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      3, 1, $tx$Zbir uglova u trouglu je $180^\circ$, pa je treći ugao $180^\circ - 110^\circ = 70^\circ$.$tx$, $tx$\alpha + \beta + \gamma = 180^\circ$tx$, $tx$Treći ugao dobijaš kada od 180° oduzmeš zbir poznatih uglova.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$70^\circ$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$110^\circ$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$130^\circ$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$80^\circ$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A triangle has two angles of $50^\circ$ and $60^\circ$. What is the third angle?$tx$, $tx$The angles of a triangle sum to $180^\circ$, so the third angle is $180^\circ - 110^\circ = 70^\circ$.$tx$, $tx$\alpha + \beta + \gamma = 180^\circ$tx$, $tx$The third angle is 180° minus the sum of the known angles.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zbir uglova trougla je $180^\circ$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The angles of a triangle sum to $180^\circ$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi poznata dva ugla: $50 + 60 = 110$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the two known angles: $50 + 60 = 110$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Oduzmi od $180^\circ$: $180 - 110 = 70$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Subtract from $180^\circ$: $180 - 110 = 70$.$tx$);
  END IF;

  -- [tro-02] subtopic 3, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$U trouglu su dva ugla $35^\circ$ i $85^\circ$. Koliki je treći ugao?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$U trouglu su dva ugla $35^\circ$ i $85^\circ$. Koliki je treći ugao?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      3, 1, $tx$Zbir uglova u trouglu je $180^\circ$, pa je treći ugao $180^\circ - 120^\circ = 60^\circ$.$tx$, $tx$\alpha + \beta + \gamma = 180^\circ$tx$, $tx$Treći ugao dobijaš kada od 180° oduzmeš zbir poznatih uglova.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$120^\circ$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$60^\circ$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$145^\circ$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$70^\circ$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A triangle has two angles of $35^\circ$ and $85^\circ$. What is the third angle?$tx$, $tx$The angles of a triangle sum to $180^\circ$, so the third angle is $180^\circ - 120^\circ = 60^\circ$.$tx$, $tx$\alpha + \beta + \gamma = 180^\circ$tx$, $tx$The third angle is 180° minus the sum of the known angles.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zbir uglova trougla je $180^\circ$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The angles of a triangle sum to $180^\circ$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi poznata dva ugla: $35 + 85 = 120$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the two known angles: $35 + 85 = 120$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Oduzmi od $180^\circ$: $180 - 120 = 60$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Subtract from $180^\circ$: $180 - 120 = 60$.$tx$);
  END IF;

  -- [tro-03] subtopic 3, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$U trouglu su dva ugla $25^\circ$ i $45^\circ$. Koliki je treći ugao?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$U trouglu su dva ugla $25^\circ$ i $45^\circ$. Koliki je treći ugao?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      3, 1, $tx$Zbir uglova u trouglu je $180^\circ$, pa je treći ugao $180^\circ - 70^\circ = 110^\circ$.$tx$, $tx$\alpha + \beta + \gamma = 180^\circ$tx$, $tx$Treći ugao dobijaš kada od 180° oduzmeš zbir poznatih uglova.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$120^\circ$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$70^\circ$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$155^\circ$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$110^\circ$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A triangle has two angles of $25^\circ$ and $45^\circ$. What is the third angle?$tx$, $tx$The angles of a triangle sum to $180^\circ$, so the third angle is $180^\circ - 70^\circ = 110^\circ$.$tx$, $tx$\alpha + \beta + \gamma = 180^\circ$tx$, $tx$The third angle is 180° minus the sum of the known angles.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zbir uglova trougla je $180^\circ$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The angles of a triangle sum to $180^\circ$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi poznata dva ugla: $25 + 45 = 70$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the two known angles: $25 + 45 = 70$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Oduzmi od $180^\circ$: $180 - 70 = 110$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Subtract from $180^\circ$: $180 - 70 = 110$.$tx$);
  END IF;

  -- [tro-04] subtopic 3, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$Katete pravouglog trougla su $6$ i $8$. Kolika je hipotenuza?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Katete pravouglog trougla su $6$ i $8$. Kolika je hipotenuza?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      3, 1, $tx$Po Pitagorinoj teoremi je $c^2 = 6^2 + 8^2 = 100$, pa je $c = 10$.$tx$, $tx$c^2 = a^2 + b^2$tx$, $tx$Hipotenuza je naspram pravog ugla i najduža je stranica.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$9$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$12$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$10$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$14$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$The legs of a right triangle are $6$ and $8$. What is the hypotenuse?$tx$, $tx$By Pythagoras, $c^2 = 6^2 + 8^2 = 100$, so $c = 10$.$tx$, $tx$c^2 = a^2 + b^2$tx$, $tx$The hypotenuse is opposite the right angle and is the longest side.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Kvadriraj katete: $6^2 = 36$ i $8^2 = 64$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Square the legs: $6^2 = 36$ and $8^2 = 64$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi kvadrate: $36 + 64 = 100$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the squares: $36 + 64 = 100$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izvuci koren: $c = \sqrt{100} = 10$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Take the square root: $c = \sqrt{100} = 10$.$tx$);
  END IF;

  -- [tro-05] subtopic 3, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$Katete pravouglog trougla su $9$ i $12$. Kolika je hipotenuza?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Katete pravouglog trougla su $9$ i $12$. Kolika je hipotenuza?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      3, 1, $tx$Po Pitagorinoj teoremi je $c^2 = 9^2 + 12^2 = 225$, pa je $c = 15$.$tx$, $tx$c^2 = a^2 + b^2$tx$, $tx$Hipotenuza je naspram pravog ugla i najduža je stranica.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$17$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$15$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$14$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$21$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$The legs of a right triangle are $9$ and $12$. What is the hypotenuse?$tx$, $tx$By Pythagoras, $c^2 = 9^2 + 12^2 = 225$, so $c = 15$.$tx$, $tx$c^2 = a^2 + b^2$tx$, $tx$The hypotenuse is opposite the right angle and is the longest side.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Kvadriraj katete: $9^2 = 81$ i $12^2 = 144$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Square the legs: $9^2 = 81$ and $12^2 = 144$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi kvadrate: $81 + 144 = 225$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the squares: $81 + 144 = 225$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izvuci koren: $c = \sqrt{225} = 15$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Take the square root: $c = \sqrt{225} = 15$.$tx$);
  END IF;

  -- [tro-06] subtopic 3, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$Katete pravouglog trougla su $5$ i $12$. Kolika je hipotenuza?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Katete pravouglog trougla su $5$ i $12$. Kolika je hipotenuza?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      3, 1, $tx$Po Pitagorinoj teoremi je $c^2 = 5^2 + 12^2 = 169$, pa je $c = 13$.$tx$, $tx$c^2 = a^2 + b^2$tx$, $tx$Hipotenuza je naspram pravog ugla i najduža je stranica.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$13$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$12$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$15$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$17$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$The legs of a right triangle are $5$ and $12$. What is the hypotenuse?$tx$, $tx$By Pythagoras, $c^2 = 5^2 + 12^2 = 169$, so $c = 13$.$tx$, $tx$c^2 = a^2 + b^2$tx$, $tx$The hypotenuse is opposite the right angle and is the longest side.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Kvadriraj katete: $5^2 = 25$ i $12^2 = 144$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Square the legs: $5^2 = 25$ and $12^2 = 144$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi kvadrate: $25 + 144 = 169$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the squares: $25 + 144 = 169$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izvuci koren: $c = \sqrt{169} = 13$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Take the square root: $c = \sqrt{169} = 13$.$tx$);
  END IF;

  -- [tro-07] subtopic 3, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$Katete pravouglog trougla su $8$ i $15$. Kolika je hipotenuza?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Katete pravouglog trougla su $8$ i $15$. Kolika je hipotenuza?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      3, 1, $tx$Po Pitagorinoj teoremi je $c^2 = 8^2 + 15^2 = 289$, pa je $c = 17$.$tx$, $tx$c^2 = a^2 + b^2$tx$, $tx$Hipotenuza je naspram pravog ugla i najduža je stranica.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$23$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$17$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$19$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$The legs of a right triangle are $8$ and $15$. What is the hypotenuse?$tx$, $tx$By Pythagoras, $c^2 = 8^2 + 15^2 = 289$, so $c = 17$.$tx$, $tx$c^2 = a^2 + b^2$tx$, $tx$The hypotenuse is opposite the right angle and is the longest side.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Kvadriraj katete: $8^2 = 64$ i $15^2 = 225$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Square the legs: $8^2 = 64$ and $15^2 = 225$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi kvadrate: $64 + 225 = 289$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the squares: $64 + 225 = 289$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izvuci koren: $c = \sqrt{289} = 17$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Take the square root: $c = \sqrt{289} = 17$.$tx$);
  END IF;

  -- [tro-08] subtopic 3, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$Jednakostranični trougao ima stranicu $6$. Koliki je obim?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Jednakostranični trougao ima stranicu $6$. Koliki je obim?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      3, 1, $tx$Obim je zbir tri jednake stranice: $3 \cdot 6 = 18$.$tx$, $tx$O = a + b + c$tx$, $tx$Kod jednakostraničnog trougla sve tri stranice su iste.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$24$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$12$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$36$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$18$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$An equilateral triangle has side $6$. What is its perimeter?$tx$, $tx$The perimeter is the sum of three equal sides: $3 \cdot 6 = 18$.$tx$, $tx$O = a + b + c$tx$, $tx$In an equilateral triangle all three sides are equal.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Sve tri stranice su jednake: $6$, $6$, $6$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$All three sides are equal: $6$, $6$, $6$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi stranice: $6 + 6 + 6 = 18$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the sides: $6 + 6 + 6 = 18$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Obim je $18$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The perimeter is $18$.$tx$);
  END IF;

  -- [tro-09] subtopic 3, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$Osnovica trougla je $12$, a visina $7$. Kolika je površina?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Osnovica trougla je $12$, a visina $7$. Kolika je površina?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      3, 1, $tx$$P = \frac{a \cdot h}{2} = \frac{12 \cdot 7}{2} = 42$.$tx$, $tx$P = \frac{a \cdot h}{2}$tx$, $tx$Površina trougla je polovina proizvoda osnovice i visine.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$19$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$21$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$84$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$42$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A triangle has base $12$ and height $7$. What is its area?$tx$, $tx$$A = \frac{b \cdot h}{2} = \frac{12 \cdot 7}{2} = 42$.$tx$, $tx$P = \frac{a \cdot h}{2}$tx$, $tx$The area of a triangle is half the product of base and height.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Pomnoži osnovicu i visinu: $12 \cdot 7 = 84$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply base and height: $12 \cdot 7 = 84$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli proizvod sa $2$: $84 : 2 = 42$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide the product by $2$: $84 : 2 = 42$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Površina je $P = 42$ kvadratnih jedinica.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The area is $A = 42$ square units.$tx$);
  END IF;

  -- [tro-10] subtopic 3, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 3 AND "IsDeleted" = FALSE AND "Text" = $tx$Osnovica trougla je $8$, a visina $5$. Kolika je površina?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Osnovica trougla je $8$, a visina $5$. Kolika je površina?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      3, 1, $tx$$P = \frac{a \cdot h}{2} = \frac{8 \cdot 5}{2} = 20$.$tx$, $tx$P = \frac{a \cdot h}{2}$tx$, $tx$Površina trougla je polovina proizvoda osnovice i visine.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$10$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$20$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$40$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$13$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A triangle has base $8$ and height $5$. What is its area?$tx$, $tx$$A = \frac{b \cdot h}{2} = \frac{8 \cdot 5}{2} = 20$.$tx$, $tx$P = \frac{a \cdot h}{2}$tx$, $tx$The area of a triangle is half the product of base and height.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Pomnoži osnovicu i visinu: $8 \cdot 5 = 40$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply base and height: $8 \cdot 5 = 40$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli proizvod sa $2$: $40 : 2 = 20$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide the product by $2$: $40 : 2 = 20$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Površina je $P = 20$ kvadratnih jedinica.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The area is $A = 20$ square units.$tx$);
  END IF;

  -- [krug-01] subtopic 8, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Površina kruga je $49\pi$. Koliki je poluprečnik?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Površina kruga je $49\pi$. Koliki je poluprečnik?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      8, 1, $tx$Iz $r^2\pi = 49\pi$ sledi $r^2 = 49$, pa je $r = 7$.$tx$, $tx$P = r^2\pi \;\Rightarrow\; r = \sqrt{\frac{P}{\pi}}$tx$, $tx$Podeli površinu sa π, pa izvuci koren.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$49$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$24{,}5$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$7$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$14$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$The area of a circle is $49\pi$. What is its radius?$tx$, $tx$From $r^2\pi = 49\pi$ we get $r^2 = 49$, so $r = 7$.$tx$, $tx$P = r^2\pi \;\Rightarrow\; r = \sqrt{\frac{P}{\pi}}$tx$, $tx$Divide the area by π, then take the square root.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Podeli obe strane sa $\pi$: $r^2 = 49$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide both sides by $\pi$: $r^2 = 49$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Izvuci koren: $r = \sqrt{49}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Take the square root: $r = \sqrt{49}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Poluprečnik je $r = 7$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The radius is $r = 7$.$tx$);
  END IF;

  -- [krug-02] subtopic 8, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Poluprečnik kruga je $5$. Kolika je površina kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Poluprečnik kruga je $5$. Kolika je površina kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      8, 1, $tx$$P = r^2\pi = 5^2\pi = 25\pi$.$tx$, $tx$P = r^2 \pi$tx$, $tx$Površina kruga koristi kvadrat poluprečnika.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$25\pi$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$5\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$10\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$50\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A circle has radius $5$. What is its area?$tx$, $tx$$A = r^2\pi = 5^2\pi = 25\pi$.$tx$, $tx$P = r^2 \pi$tx$, $tx$The area of a circle uses the square of the radius.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Kvadriraj poluprečnik: $5^2 = 25$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Square the radius: $5^2 = 25$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $\pi$: $25 \cdot \pi = 25\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $\pi$: $25 \cdot \pi = 25\pi$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Površina je $P = 25\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The area is $A = 25\pi$.$tx$);
  END IF;

  -- [krug-03] subtopic 8, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Poluprečnik kruga je $4$. Kolika je površina kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Poluprečnik kruga je $4$. Kolika je površina kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      8, 1, $tx$$P = r^2\pi = 4^2\pi = 16\pi$.$tx$, $tx$P = r^2 \pi$tx$, $tx$Površina kruga koristi kvadrat poluprečnika.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$32\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$8\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16\pi$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$4\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A circle has radius $4$. What is its area?$tx$, $tx$$A = r^2\pi = 4^2\pi = 16\pi$.$tx$, $tx$P = r^2 \pi$tx$, $tx$The area of a circle uses the square of the radius.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Kvadriraj poluprečnik: $4^2 = 16$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Square the radius: $4^2 = 16$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $\pi$: $16 \cdot \pi = 16\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $\pi$: $16 \cdot \pi = 16\pi$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Površina je $P = 16\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The area is $A = 16\pi$.$tx$);
  END IF;

  -- [krug-04] subtopic 8, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Poluprečnik kruga je $6$. Kolika je površina kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Poluprečnik kruga je $6$. Kolika je površina kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      8, 1, $tx$$P = r^2\pi = 6^2\pi = 36\pi$.$tx$, $tx$P = r^2 \pi$tx$, $tx$Površina kruga koristi kvadrat poluprečnika.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$72\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$12\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$6\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$36\pi$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A circle has radius $6$. What is its area?$tx$, $tx$$A = r^2\pi = 6^2\pi = 36\pi$.$tx$, $tx$P = r^2 \pi$tx$, $tx$The area of a circle uses the square of the radius.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Kvadriraj poluprečnik: $6^2 = 36$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Square the radius: $6^2 = 36$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $\pi$: $36 \cdot \pi = 36\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $\pi$: $36 \cdot \pi = 36\pi$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Površina je $P = 36\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The area is $A = 36\pi$.$tx$);
  END IF;

  -- [krug-05] subtopic 8, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Poluprečnik kruga je $3$. Koliki je obim kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Poluprečnik kruga je $3$. Koliki je obim kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      8, 1, $tx$$O = 2r\pi = 2 \cdot 3\pi = 6\pi$.$tx$, $tx$O = 2r\pi$tx$, $tx$Obim kruga je dvostruki poluprečnik puta π.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$8\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$9\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$6\pi$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$3\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A circle has radius $3$. What is its circumference?$tx$, $tx$$C = 2r\pi = 2 \cdot 3\pi = 6\pi$.$tx$, $tx$O = 2r\pi$tx$, $tx$The circumference is twice the radius times π.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Pomnoži poluprečnik brojem $2$: $2 \cdot 3 = 6$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the radius by $2$: $2 \cdot 3 = 6$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $\pi$: $6 \cdot \pi = 6\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $\pi$: $6 \cdot \pi = 6\pi$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Obim je $O = 6\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The circumference is $C = 6\pi$.$tx$);
  END IF;

  -- [krug-06] subtopic 8, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Poluprečnik kruga je $4$. Koliki je obim kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Poluprečnik kruga je $4$. Koliki je obim kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      8, 1, $tx$$O = 2r\pi = 2 \cdot 4\pi = 8\pi$.$tx$, $tx$O = 2r\pi$tx$, $tx$Obim kruga je dvostruki poluprečnik puta π.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$4\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$10\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$8\pi$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A circle has radius $4$. What is its circumference?$tx$, $tx$$C = 2r\pi = 2 \cdot 4\pi = 8\pi$.$tx$, $tx$O = 2r\pi$tx$, $tx$The circumference is twice the radius times π.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Pomnoži poluprečnik brojem $2$: $2 \cdot 4 = 8$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the radius by $2$: $2 \cdot 4 = 8$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $\pi$: $8 \cdot \pi = 8\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $\pi$: $8 \cdot \pi = 8\pi$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Obim je $O = 8\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The circumference is $C = 8\pi$.$tx$);
  END IF;

  -- [krug-07] subtopic 8, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Poluprečnik kruga je $6$. Koliki je obim kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Poluprečnik kruga je $6$. Koliki je obim kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      8, 1, $tx$$O = 2r\pi = 2 \cdot 6\pi = 12\pi$.$tx$, $tx$O = 2r\pi$tx$, $tx$Obim kruga je dvostruki poluprečnik puta π.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$12\pi$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$6\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$14\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$36\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A circle has radius $6$. What is its circumference?$tx$, $tx$$C = 2r\pi = 2 \cdot 6\pi = 12\pi$.$tx$, $tx$O = 2r\pi$tx$, $tx$The circumference is twice the radius times π.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Pomnoži poluprečnik brojem $2$: $2 \cdot 6 = 12$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the radius by $2$: $2 \cdot 6 = 12$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $\pi$: $12 \cdot \pi = 12\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $\pi$: $12 \cdot \pi = 12\pi$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Obim je $O = 12\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The circumference is $C = 12\pi$.$tx$);
  END IF;

  -- [krug-08] subtopic 8, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Poluprečnik kruga je $8$. Koliki je obim kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Poluprečnik kruga je $8$. Koliki je obim kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 2,
      8, 1, $tx$$O = 2r\pi = 2 \cdot 8\pi = 16\pi$.$tx$, $tx$O = 2r\pi$tx$, $tx$Obim kruga je dvostruki poluprečnik puta π.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$64\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$8\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16\pi$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$18\pi$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A circle has radius $8$. What is its circumference?$tx$, $tx$$C = 2r\pi = 2 \cdot 8\pi = 16\pi$.$tx$, $tx$O = 2r\pi$tx$, $tx$The circumference is twice the radius times π.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Pomnoži poluprečnik brojem $2$: $2 \cdot 8 = 16$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the radius by $2$: $2 \cdot 8 = 16$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $\pi$: $16 \cdot \pi = 16\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $\pi$: $16 \cdot \pi = 16\pi$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Obim je $O = 16\pi$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The circumference is $C = 16\pi$.$tx$);
  END IF;

  -- [krug-09] subtopic 8, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Obim kruga je $12\pi$. Koliki je prečnik kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Obim kruga je $12\pi$. Koliki je prečnik kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      8, 1, $tx$$O = d\pi$, pa je $d = \frac{12\pi}{\pi} = 12$.$tx$, $tx$d = \frac{O}{\pi}$tx$, $tx$Podeli obim sa π da dobiješ prečnik.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$6$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$12$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$24$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$3$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$The circumference of a circle is $12\pi$. What is its diameter?$tx$, $tx$$C = d\pi$, so $d = \frac{12\pi}{\pi} = 12$.$tx$, $tx$d = \frac{O}{\pi}$tx$, $tx$Divide the circumference by π to get the diameter.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Iz $O = d\pi$ sledi $d = \frac{O}{\pi}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$From $C = d\pi$ it follows that $d = \frac{C}{\pi}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Zameni $O = 12\pi$: $d = \frac{12\pi}{\pi}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Substitute $C = 12\pi$: $d = \frac{12\pi}{\pi}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Skrati $\pi$: $d = 12$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Cancel $\pi$: $d = 12$.$tx$);
  END IF;

  -- [krug-10] subtopic 8, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Obim kruga je $16\pi$. Koliki je prečnik kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Obim kruga je $16\pi$. Koliki je prečnik kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      8, 1, $tx$$O = d\pi$, pa je $d = \frac{16\pi}{\pi} = 16$.$tx$, $tx$d = \frac{O}{\pi}$tx$, $tx$Podeli obim sa π da dobiješ prečnik.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$8$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$4$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$32$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$The circumference of a circle is $16\pi$. What is its diameter?$tx$, $tx$$C = d\pi$, so $d = \frac{16\pi}{\pi} = 16$.$tx$, $tx$d = \frac{O}{\pi}$tx$, $tx$Divide the circumference by π to get the diameter.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Iz $O = d\pi$ sledi $d = \frac{O}{\pi}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$From $C = d\pi$ it follows that $d = \frac{C}{\pi}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Zameni $O = 16\pi$: $d = \frac{16\pi}{\pi}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Substitute $C = 16\pi$: $d = \frac{16\pi}{\pi}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Skrati $\pi$: $d = 16$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Cancel $\pi$: $d = 16$.$tx$);
  END IF;

  -- [krug-11] subtopic 8, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 8 AND "IsDeleted" = FALSE AND "Text" = $tx$Obim kruga je $20\pi$. Koliki je prečnik kruga?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Obim kruga je $20\pi$. Koliki je prečnik kruga?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 2,
      8, 1, $tx$$O = d\pi$, pa je $d = \frac{20\pi}{\pi} = 20$.$tx$, $tx$d = \frac{O}{\pi}$tx$, $tx$Podeli obim sa π da dobiješ prečnik.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$40$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$10$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$20$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$5$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$The circumference of a circle is $20\pi$. What is its diameter?$tx$, $tx$$C = d\pi$, so $d = \frac{20\pi}{\pi} = 20$.$tx$, $tx$d = \frac{O}{\pi}$tx$, $tx$Divide the circumference by π to get the diameter.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Iz $O = d\pi$ sledi $d = \frac{O}{\pi}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$From $C = d\pi$ it follows that $d = \frac{C}{\pi}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Zameni $O = 20\pi$: $d = \frac{20\pi}{\pi}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Substitute $C = 20\pi$: $d = \frac{20\pi}{\pi}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Skrati $\pi$: $d = 20$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Cancel $\pi$: $d = 20$.$tx$);
  END IF;

  -- [sab-01] subtopic 4, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 4 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $37 + 46$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $37 + 46$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      4, 1, $tx$$37 + 46 = 83$. Računaj posebno desetice i jedinice.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Računaj posebno desetice i posebno jedinice.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$84$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$83$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$73$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$93$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $37 + 46$?$tx$, $tx$$37 + 46 = 83$. Work with the tens and the ones separately.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Work with the tens and the ones separately.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Saberi desetice: $30 + 40 = 70$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the tens: $30 + 40 = 70$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi jedinice: $7 + 6 = 13$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the ones: $7 + 6 = 13$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Spoji: $70 + 13 = 83$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Combine: $70 + 13 = 83$.$tx$);
  END IF;

  -- [sab-02] subtopic 4, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 4 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $58 + 29$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $58 + 29$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      4, 1, $tx$$58 + 29 = 87$. Računaj posebno desetice i jedinice.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Računaj posebno desetice i posebno jedinice.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$88$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$97$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$87$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$77$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $58 + 29$?$tx$, $tx$$58 + 29 = 87$. Work with the tens and the ones separately.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Work with the tens and the ones separately.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Saberi desetice: $50 + 20 = 70$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the tens: $50 + 20 = 70$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi jedinice: $8 + 9 = 17$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the ones: $8 + 9 = 17$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Spoji: $70 + 17 = 87$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Combine: $70 + 17 = 87$.$tx$);
  END IF;

  -- [sab-03] subtopic 4, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 4 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $64 + 25$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $64 + 25$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      4, 1, $tx$$64 + 25 = 89$. Računaj posebno desetice i jedinice.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Računaj posebno desetice i posebno jedinice.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$89$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$79$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$99$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$90$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $64 + 25$?$tx$, $tx$$64 + 25 = 89$. Work with the tens and the ones separately.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Work with the tens and the ones separately.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Saberi desetice: $60 + 20 = 80$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the tens: $60 + 20 = 80$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi jedinice: $4 + 5 = 9$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the ones: $4 + 5 = 9$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Spoji: $80 + 9 = 89$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Combine: $80 + 9 = 89$.$tx$);
  END IF;

  -- [sab-04] subtopic 4, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 4 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $71 + 17$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $71 + 17$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      4, 1, $tx$$71 + 17 = 88$. Računaj posebno desetice i jedinice.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Računaj posebno desetice i posebno jedinice.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$88$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$78$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$98$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$89$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $71 + 17$?$tx$, $tx$$71 + 17 = 88$. Work with the tens and the ones separately.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Work with the tens and the ones separately.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Saberi desetice: $70 + 10 = 80$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the tens: $70 + 10 = 80$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Saberi jedinice: $1 + 7 = 8$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the ones: $1 + 7 = 8$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Spoji: $80 + 8 = 88$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Combine: $80 + 8 = 88$.$tx$);
  END IF;

  -- [sab-05] subtopic 4, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 4 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $84 - 37$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $84 - 37$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      4, 1, $tx$$84 - 37 = 47$. Računaj posebno desetice i jedinice.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Računaj posebno desetice i posebno jedinice.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$48$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$37$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$57$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$47$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $84 - 37$?$tx$, $tx$$84 - 37 = 47$. Work with the tens and the ones separately.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Work with the tens and the ones separately.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Oduzmi desetice: $84 - 30 = 54$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Subtract the tens: $84 - 30 = 54$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Oduzmi jedinice: $54 - 7 = 47$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Subtract the ones: $54 - 7 = 47$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Rezultat je $47$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The result is $47$.$tx$);
  END IF;

  -- [sab-06] subtopic 4, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 4 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $100 - 36$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $100 - 36$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      4, 1, $tx$$100 - 36 = 64$. Računaj posebno desetice i jedinice.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Računaj posebno desetice i posebno jedinice.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$54$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$65$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$74$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$64$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $100 - 36$?$tx$, $tx$$100 - 36 = 64$. Work with the tens and the ones separately.$tx$, $tx$(10d_1 + j_1) \pm (10d_2 + j_2)$tx$, $tx$Work with the tens and the ones separately.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Oduzmi desetice: $100 - 30 = 70$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Subtract the tens: $100 - 30 = 70$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Oduzmi jedinice: $70 - 6 = 64$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Subtract the ones: $70 - 6 = 64$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Rezultat je $64$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The result is $64$.$tx$);
  END IF;

  -- [mul-01] subtopic 5, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 5 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $7 \cdot 8$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $7 \cdot 8$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      5, 1, $tx$Razloži $8 = 5 + 3$, pa je $7 \cdot 8 = 7 \cdot 5 + 7 \cdot 3 = 56$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$Množenje možeš da raširiš na zbir.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$49$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$15$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$56$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$64$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $7 \cdot 8$?$tx$, $tx$Split $8 = 5 + 3$, then $7 \cdot 8 = 7 \cdot 5 + 7 \cdot 3 = 56$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$You can distribute multiplication over a sum.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Razloži drugi činilac: $8 = 5 + 3$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Split the second factor: $8 = 5 + 3$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Izračunaj delove: $7 \cdot 5 = 35$ i $7 \cdot 3 = 21$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the parts: $7 \cdot 5 = 35$ and $7 \cdot 3 = 21$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Saberi delove: $35 + 21 = 56$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the parts: $35 + 21 = 56$.$tx$);
  END IF;

  -- [mul-02] subtopic 5, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 5 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $6 \cdot 13$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $6 \cdot 13$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      5, 1, $tx$Razloži $13 = 10 + 3$, pa je $6 \cdot 13 = 6 \cdot 10 + 6 \cdot 3 = 78$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$Množenje možeš da raširiš na zbir.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$78$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$91$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$19$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$72$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $6 \cdot 13$?$tx$, $tx$Split $13 = 10 + 3$, then $6 \cdot 13 = 6 \cdot 10 + 6 \cdot 3 = 78$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$You can distribute multiplication over a sum.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Razloži drugi činilac: $13 = 10 + 3$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Split the second factor: $13 = 10 + 3$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Izračunaj delove: $6 \cdot 10 = 60$ i $6 \cdot 3 = 18$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the parts: $6 \cdot 10 = 60$ and $6 \cdot 3 = 18$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Saberi delove: $60 + 18 = 78$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the parts: $60 + 18 = 78$.$tx$);
  END IF;

  -- [mul-03] subtopic 5, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 5 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $12 \cdot 4$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $12 \cdot 4$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      5, 1, $tx$Razloži $12 = 10 + 2$, pa je $12 \cdot 4 = 10 \cdot 4 + 2 \cdot 4 = 48$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$Množenje možeš da raširiš na zbir.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$52$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$48$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$36$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $12 \cdot 4$?$tx$, $tx$Split $12 = 10 + 2$, then $12 \cdot 4 = 10 \cdot 4 + 2 \cdot 4 = 48$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$You can distribute multiplication over a sum.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Razloži prvi činilac: $12 = 10 + 2$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Split the first factor: $12 = 10 + 2$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Izračunaj delove: $10 \cdot 4 = 40$ i $2 \cdot 4 = 8$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the parts: $10 \cdot 4 = 40$ and $2 \cdot 4 = 8$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Saberi delove: $40 + 8 = 48$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the parts: $40 + 8 = 48$.$tx$);
  END IF;

  -- [mul-04] subtopic 5, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 5 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $6 \cdot 11$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $6 \cdot 11$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      5, 1, $tx$Razloži $11 = 10 + 1$, pa je $6 \cdot 11 = 6 \cdot 10 + 6 \cdot 1 = 66$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$Množenje možeš da raširiš na zbir.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$17$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$60$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$77$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$66$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $6 \cdot 11$?$tx$, $tx$Split $11 = 10 + 1$, then $6 \cdot 11 = 6 \cdot 10 + 6 \cdot 1 = 66$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$You can distribute multiplication over a sum.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Razloži drugi činilac: $11 = 10 + 1$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Split the second factor: $11 = 10 + 1$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Izračunaj delove: $6 \cdot 10 = 60$ i $6 \cdot 1 = 6$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the parts: $6 \cdot 10 = 60$ and $6 \cdot 1 = 6$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Saberi delove: $60 + 6 = 66$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the parts: $60 + 6 = 66$.$tx$);
  END IF;

  -- [mul-05] subtopic 5, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 5 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $8 \cdot 9$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $8 \cdot 9$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      5, 1, $tx$Razloži $9 = 6 + 3$, pa je $8 \cdot 9 = 8 \cdot 6 + 8 \cdot 3 = 72$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$Množenje možeš da raširiš na zbir.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$64$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$17$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$72$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$81$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $8 \cdot 9$?$tx$, $tx$Split $9 = 6 + 3$, then $8 \cdot 9 = 8 \cdot 6 + 8 \cdot 3 = 72$.$tx$, $tx$a \cdot (b_1 + b_2) = a b_1 + a b_2$tx$, $tx$You can distribute multiplication over a sum.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Razloži drugi činilac: $9 = 6 + 3$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Split the second factor: $9 = 6 + 3$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Izračunaj delove: $8 \cdot 6 = 48$ i $8 \cdot 3 = 24$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the parts: $8 \cdot 6 = 48$ and $8 \cdot 3 = 24$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Saberi delove: $48 + 24 = 72$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add the parts: $48 + 24 = 72$.$tx$);
  END IF;

  -- [mul-06] subtopic 5, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 5 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $72 : 8$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $72 : 8$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      5, 1, $tx$Tražimo broj $q$ takav da je $8 \cdot q = 72$; to je $q = 9$.$tx$, $tx$a : b = q \;\Leftrightarrow\; b \cdot q = a$tx$, $tx$Deljenje je obrnuto množenje.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$18$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$10$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$17$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$9$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $72 : 8$?$tx$, $tx$We look for $q$ with $8 \cdot q = 72$; it is $q = 9$.$tx$, $tx$a : b = q \;\Leftrightarrow\; b \cdot q = a$tx$, $tx$Division is the inverse of multiplication.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zapiši kao množenje: $8 \cdot q = 72$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write it as a multiplication: $8 \cdot q = 72$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Probaj $q = 9$: $8 \cdot 9 = 72$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Try $q = 9$: $8 \cdot 9 = 72$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $72 : 8 = 9$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Therefore $72 : 8 = 9$.$tx$);
  END IF;

  -- [mul-07] subtopic 5, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 5 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $56 : 7$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $56 : 7$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      5, 1, $tx$Tražimo broj $q$ takav da je $7 \cdot q = 56$; to je $q = 8$.$tx$, $tx$a : b = q \;\Leftrightarrow\; b \cdot q = a$tx$, $tx$Deljenje je obrnuto množenje.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$15$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$8$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$9$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $56 : 7$?$tx$, $tx$We look for $q$ with $7 \cdot q = 56$; it is $q = 8$.$tx$, $tx$a : b = q \;\Leftrightarrow\; b \cdot q = a$tx$, $tx$Division is the inverse of multiplication.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zapiši kao množenje: $7 \cdot q = 56$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write it as a multiplication: $7 \cdot q = 56$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Probaj $q = 8$: $7 \cdot 8 = 56$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Try $q = 8$: $7 \cdot 8 = 56$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $56 : 7 = 8$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Therefore $56 : 7 = 8$.$tx$);
  END IF;

  -- [mul-08] subtopic 5, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 5 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $63 : 9$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $63 : 9$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      5, 1, $tx$Tražimo broj $q$ takav da je $9 \cdot q = 63$; to je $q = 7$.$tx$, $tx$a : b = q \;\Leftrightarrow\; b \cdot q = a$tx$, $tx$Deljenje je obrnuto množenje.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$14$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$7$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$8$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $63 : 9$?$tx$, $tx$We look for $q$ with $9 \cdot q = 63$; it is $q = 7$.$tx$, $tx$a : b = q \;\Leftrightarrow\; b \cdot q = a$tx$, $tx$Division is the inverse of multiplication.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zapiši kao množenje: $9 \cdot q = 63$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write it as a multiplication: $9 \cdot q = 63$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Probaj $q = 7$: $9 \cdot 7 = 63$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Try $q = 7$: $9 \cdot 7 = 63$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $63 : 9 = 7$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Therefore $63 : 9 = 7$.$tx$);
  END IF;

  -- [mul-09] subtopic 5, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 5 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $48 : 6$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $48 : 6$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      5, 1, $tx$Tražimo broj $q$ takav da je $6 \cdot q = 48$; to je $q = 8$.$tx$, $tx$a : b = q \;\Leftrightarrow\; b \cdot q = a$tx$, $tx$Deljenje je obrnuto množenje.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$9$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$14$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$16$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$8$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $48 : 6$?$tx$, $tx$We look for $q$ with $6 \cdot q = 48$; it is $q = 8$.$tx$, $tx$a : b = q \;\Leftrightarrow\; b \cdot q = a$tx$, $tx$Division is the inverse of multiplication.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zapiši kao množenje: $6 \cdot q = 48$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write it as a multiplication: $6 \cdot q = 48$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Probaj $q = 8$: $6 \cdot 8 = 48$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Try $q = 8$: $6 \cdot 8 = 48$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $48 : 6 = 8$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Therefore $48 : 6 = 8$.$tx$);
  END IF;

  -- [raz-01] subtopic 6, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{1}{2} + \frac{1}{3}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{1}{2} + \frac{1}{3}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      6, 1, $tx$Zajednički imenilac je $6$: $\frac{1}{2} = \frac{3}{6}$, $\frac{1}{3} = \frac{2}{6}$, pa je $\frac{1}{2} + \frac{1}{3} = \frac{5}{6}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Sabiranje i oduzimanje: svedi na zajednički imenilac, pa saberi ili oduzmi brojioce. Imenioce ne sabiraj.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{6}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{2}{5}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{6}{5}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{5}{6}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{1}{2} + \frac{1}{3}$.$tx$, $tx$Common denominator $6$: $\frac{1}{2} = \frac{3}{6}$, $\frac{1}{3} = \frac{2}{6}$, so $\frac{1}{2} + \frac{1}{3} = \frac{5}{6}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Addition and subtraction: use a common denominator, then add or subtract the numerators. Do not add denominators.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zajednički imenilac je $6$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The common denominator is $6$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Prebaci: $\frac{1}{2} = \frac{3}{6}$ i $\frac{1}{3} = \frac{2}{6}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Convert: $\frac{1}{2} = \frac{3}{6}$ and $\frac{1}{3} = \frac{2}{6}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Računaj brojioce: $3 + 2 = 5$, pa je rezultat $\frac{5}{6}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the numerators: $3 + 2 = 5$, so the result is $\frac{5}{6}$.$tx$);
  END IF;

  -- [raz-02] subtopic 6, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{1}{4} + \frac{1}{2}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{1}{4} + \frac{1}{2}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      6, 1, $tx$Zajednički imenilac je $4$: $\frac{1}{4} = \frac{1}{4}$, $\frac{1}{2} = \frac{2}{4}$, pa je $\frac{1}{4} + \frac{1}{2} = \frac{3}{4}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Sabiranje i oduzimanje: svedi na zajednički imenilac, pa saberi ili oduzmi brojioce. Imenioce ne sabiraj.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{8}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{4}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{4}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{1}{4} + \frac{1}{2}$.$tx$, $tx$Common denominator $4$: $\frac{1}{4} = \frac{1}{4}$, $\frac{1}{2} = \frac{2}{4}$, so $\frac{1}{4} + \frac{1}{2} = \frac{3}{4}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Addition and subtraction: use a common denominator, then add or subtract the numerators. Do not add denominators.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zajednički imenilac je $4$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The common denominator is $4$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Prebaci: $\frac{1}{4} = \frac{1}{4}$ i $\frac{1}{2} = \frac{2}{4}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Convert: $\frac{1}{4} = \frac{1}{4}$ and $\frac{1}{2} = \frac{2}{4}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Računaj brojioce: $1 + 2 = 3$, pa je rezultat $\frac{3}{4}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the numerators: $1 + 2 = 3$, so the result is $\frac{3}{4}$.$tx$);
  END IF;

  -- [raz-03] subtopic 6, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{5}{6} - \frac{1}{4}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{5}{6} - \frac{1}{4}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      6, 1, $tx$Zajednički imenilac je $12$: $\frac{5}{6} = \frac{10}{12}$, $\frac{1}{4} = \frac{3}{12}$, pa je $\frac{5}{6} - \frac{1}{4} = \frac{7}{12}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Sabiranje i oduzimanje: svedi na zajednički imenilac, pa saberi ili oduzmi brojioce. Imenioce ne sabiraj.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{7}{12}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{12}{7}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{5}{24}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{5}{6} - \frac{1}{4}$.$tx$, $tx$Common denominator $12$: $\frac{5}{6} = \frac{10}{12}$, $\frac{1}{4} = \frac{3}{12}$, so $\frac{5}{6} - \frac{1}{4} = \frac{7}{12}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Addition and subtraction: use a common denominator, then add or subtract the numerators. Do not add denominators.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zajednički imenilac je $12$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The common denominator is $12$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Prebaci: $\frac{5}{6} = \frac{10}{12}$ i $\frac{1}{4} = \frac{3}{12}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Convert: $\frac{5}{6} = \frac{10}{12}$ and $\frac{1}{4} = \frac{3}{12}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Računaj brojioce: $10 - 3 = 7$, pa je rezultat $\frac{7}{12}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the numerators: $10 - 3 = 7$, so the result is $\frac{7}{12}$.$tx$);
  END IF;

  -- [raz-04] subtopic 6, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{2}{5} \cdot \frac{3}{4}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{2}{5} \cdot \frac{3}{4}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      6, 1, $tx$$\frac{2}{5} \cdot \frac{3}{4} = \frac{6}{20} = \frac{3}{10}$.$tx$, $tx$\frac{a}{b} \cdot \frac{c}{d} = \frac{ac}{bd}$tx$, $tx$Množenje: pomnoži brojioce međusobno i imenioce međusobno.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{10}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{6}{5}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{10}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{5}{9}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{2}{5} \cdot \frac{3}{4}$.$tx$, $tx$$\frac{2}{5} \cdot \frac{3}{4} = \frac{6}{20} = \frac{3}{10}$.$tx$, $tx$\frac{a}{b} \cdot \frac{c}{d} = \frac{ac}{bd}$tx$, $tx$Multiplication: multiply numerators together and denominators together.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Pomnoži brojioce: $2 \cdot 3 = 6$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the numerators: $2 \cdot 3 = 6$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži imenioce: $5 \cdot 4 = 20$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the denominators: $5 \cdot 4 = 20$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Dobijaš $\frac{6}{20} = \frac{3}{10}$ (posle skraćivanja).$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$You get $\frac{6}{20} = \frac{3}{10}$ (after simplifying).$tx$);
  END IF;

  -- [raz-05] subtopic 6, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{3}{4} : \frac{1}{2}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{3}{4} : \frac{1}{2}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      6, 1, $tx$Deljenje je množenje recipročnom vrednošću: $\frac{3}{4} : \frac{1}{2} = \frac{3}{2}$.$tx$, $tx$\frac{a}{b} : \frac{c}{d} = \frac{a}{b} \cdot \frac{d}{c}$tx$, $tx$Deljenje: drugi razlomak zameni recipročnom vrednošću, pa pomnoži.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{2}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{8}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{2}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{3}{4} : \frac{1}{2}$.$tx$, $tx$Division is multiplication by the reciprocal: $\frac{3}{4} : \frac{1}{2} = \frac{3}{2}$.$tx$, $tx$\frac{a}{b} : \frac{c}{d} = \frac{a}{b} \cdot \frac{d}{c}$tx$, $tx$Division: replace the second fraction by its reciprocal, then multiply.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Recipročna vrednost drugog razlomka je $\frac{2}{1}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The reciprocal of the second fraction is $\frac{2}{1}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži: $\frac{3}{4} \cdot \frac{2}{1} = \frac{6}{4}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply: $\frac{3}{4} \cdot \frac{2}{1} = \frac{6}{4}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Skrati: $\frac{6}{4} = \frac{3}{2}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Simplify: $\frac{6}{4} = \frac{3}{2}$.$tx$);
  END IF;

  -- [raz-06] subtopic 6, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{5}{6} - \frac{1}{3}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{5}{6} - \frac{1}{3}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      6, 1, $tx$Zajednički imenilac je $6$: $\frac{5}{6} = \frac{5}{6}$, $\frac{1}{3} = \frac{2}{6}$, pa je $\frac{5}{6} - \frac{1}{3} = \frac{1}{2}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Sabiranje i oduzimanje: svedi na zajednički imenilac, pa saberi ili oduzmi brojioce. Imenioce ne sabiraj.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{4}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{2}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{5}{6} - \frac{1}{3}$.$tx$, $tx$Common denominator $6$: $\frac{5}{6} = \frac{5}{6}$, $\frac{1}{3} = \frac{2}{6}$, so $\frac{5}{6} - \frac{1}{3} = \frac{1}{2}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Addition and subtraction: use a common denominator, then add or subtract the numerators. Do not add denominators.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zajednički imenilac je $6$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The common denominator is $6$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Prebaci: $\frac{5}{6} = \frac{5}{6}$ i $\frac{1}{3} = \frac{2}{6}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Convert: $\frac{5}{6} = \frac{5}{6}$ and $\frac{1}{3} = \frac{2}{6}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Računaj brojioce: $5 - 2 = 3$, pa je rezultat $\frac{1}{2}$ (posle skraćivanja).$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the numerators: $5 - 2 = 3$, so the result is $\frac{1}{2}$ (after simplifying).$tx$);
  END IF;

  -- [raz-07] subtopic 6, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{2}{7} + \frac{3}{7}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{2}{7} + \frac{3}{7}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      6, 1, $tx$Zajednički imenilac je $7$: $\frac{2}{7} = \frac{2}{7}$, $\frac{3}{7} = \frac{3}{7}$, pa je $\frac{2}{7} + \frac{3}{7} = \frac{5}{7}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Sabiranje i oduzimanje: svedi na zajednički imenilac, pa saberi ili oduzmi brojioce. Imenioce ne sabiraj.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{5}{7}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{6}{49}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{5}{14}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{7}{5}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{2}{7} + \frac{3}{7}$.$tx$, $tx$Common denominator $7$: $\frac{2}{7} = \frac{2}{7}$, $\frac{3}{7} = \frac{3}{7}$, so $\frac{2}{7} + \frac{3}{7} = \frac{5}{7}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Addition and subtraction: use a common denominator, then add or subtract the numerators. Do not add denominators.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zajednički imenilac je $7$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The common denominator is $7$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Prebaci: $\frac{2}{7} = \frac{2}{7}$ i $\frac{3}{7} = \frac{3}{7}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Convert: $\frac{2}{7} = \frac{2}{7}$ and $\frac{3}{7} = \frac{3}{7}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Računaj brojioce: $2 + 3 = 5$, pa je rezultat $\frac{5}{7}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the numerators: $2 + 3 = 5$, so the result is $\frac{5}{7}$.$tx$);
  END IF;

  -- [raz-08] subtopic 6, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{5}{8} \cdot \frac{4}{5}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{5}{8} \cdot \frac{4}{5}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      6, 1, $tx$$\frac{5}{8} \cdot \frac{4}{5} = \frac{20}{40} = \frac{1}{2}$.$tx$, $tx$\frac{a}{b} \cdot \frac{c}{d} = \frac{ac}{bd}$tx$, $tx$Množenje: pomnoži brojioce međusobno i imenioce međusobno.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{5}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{4}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{9}{13}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{5}{8} \cdot \frac{4}{5}$.$tx$, $tx$$\frac{5}{8} \cdot \frac{4}{5} = \frac{20}{40} = \frac{1}{2}$.$tx$, $tx$\frac{a}{b} \cdot \frac{c}{d} = \frac{ac}{bd}$tx$, $tx$Multiplication: multiply numerators together and denominators together.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Pomnoži brojioce: $5 \cdot 4 = 20$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the numerators: $5 \cdot 4 = 20$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži imenioce: $8 \cdot 5 = 40$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the denominators: $8 \cdot 5 = 40$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Dobijaš $\frac{20}{40} = \frac{1}{2}$ (posle skraćivanja).$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$You get $\frac{20}{40} = \frac{1}{2}$ (after simplifying).$tx$);
  END IF;

  -- [raz-09] subtopic 6, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{3}{5} \cdot \frac{10}{1}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{3}{5} \cdot \frac{10}{1}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      6, 1, $tx$$\frac{3}{5} \cdot \frac{10}{1} = \frac{30}{5} = 6$.$tx$, $tx$\frac{a}{b} \cdot \frac{c}{d} = \frac{ac}{bd}$tx$, $tx$Množenje: pomnoži brojioce međusobno i imenioce međusobno.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{13}{5}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{50}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$6$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$20$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{3}{5} \cdot \frac{10}{1}$.$tx$, $tx$$\frac{3}{5} \cdot \frac{10}{1} = \frac{30}{5} = 6$.$tx$, $tx$\frac{a}{b} \cdot \frac{c}{d} = \frac{ac}{bd}$tx$, $tx$Multiplication: multiply numerators together and denominators together.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Pomnoži brojioce: $3 \cdot 10 = 30$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the numerators: $3 \cdot 10 = 30$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži imenioce: $5 \cdot 1 = 5$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply the denominators: $5 \cdot 1 = 5$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Dobijaš $\frac{30}{5} = 6$ (posle skraćivanja).$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$You get $\frac{30}{5} = 6$ (after simplifying).$tx$);
  END IF;

  -- [raz-10] subtopic 6, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{4}{9} + \frac{2}{9}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{4}{9} + \frac{2}{9}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      6, 1, $tx$Zajednički imenilac je $9$: $\frac{4}{9} = \frac{4}{9}$, $\frac{2}{9} = \frac{2}{9}$, pa je $\frac{4}{9} + \frac{2}{9} = \frac{2}{3}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Sabiranje i oduzimanje: svedi na zajednički imenilac, pa saberi ili oduzmi brojioce. Imenioce ne sabiraj.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{2}{3}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{8}{81}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{4}{9} + \frac{2}{9}$.$tx$, $tx$Common denominator $9$: $\frac{4}{9} = \frac{4}{9}$, $\frac{2}{9} = \frac{2}{9}$, so $\frac{4}{9} + \frac{2}{9} = \frac{2}{3}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Addition and subtraction: use a common denominator, then add or subtract the numerators. Do not add denominators.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zajednički imenilac je $9$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The common denominator is $9$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Prebaci: $\frac{4}{9} = \frac{4}{9}$ i $\frac{2}{9} = \frac{2}{9}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Convert: $\frac{4}{9} = \frac{4}{9}$ and $\frac{2}{9} = \frac{2}{9}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Računaj brojioce: $4 + 2 = 6$, pa je rezultat $\frac{2}{3}$ (posle skraćivanja).$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the numerators: $4 + 2 = 6$, so the result is $\frac{2}{3}$ (after simplifying).$tx$);
  END IF;

  -- [raz-11] subtopic 6, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 6 AND "IsDeleted" = FALSE AND "Text" = $tx$Izračunaj: $\frac{1}{3} + \frac{1}{4}$.$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Izračunaj: $\frac{1}{3} + \frac{1}{4}$.$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      6, 1, $tx$Zajednički imenilac je $12$: $\frac{1}{3} = \frac{4}{12}$, $\frac{1}{4} = \frac{3}{12}$, pa je $\frac{1}{3} + \frac{1}{4} = \frac{7}{12}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Sabiranje i oduzimanje: svedi na zajednički imenilac, pa saberi ili oduzmi brojioce. Imenioce ne sabiraj.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{12}{7}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{2}{7}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{12}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{7}{12}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Calculate: $\frac{1}{3} + \frac{1}{4}$.$tx$, $tx$Common denominator $12$: $\frac{1}{3} = \frac{4}{12}$, $\frac{1}{4} = \frac{3}{12}$, so $\frac{1}{3} + \frac{1}{4} = \frac{7}{12}$.$tx$, $tx$\frac{a}{b} \pm \frac{c}{d} = \frac{ad \pm bc}{bd}$tx$, $tx$Addition and subtraction: use a common denominator, then add or subtract the numerators. Do not add denominators.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zajednički imenilac je $12$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The common denominator is $12$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Prebaci: $\frac{1}{3} = \frac{4}{12}$ i $\frac{1}{4} = \frac{3}{12}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Convert: $\frac{1}{3} = \frac{4}{12}$ and $\frac{1}{4} = \frac{3}{12}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Računaj brojioce: $4 + 3 = 7$, pa je rezultat $\frac{7}{12}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the numerators: $4 + 3 = 7$, so the result is $\frac{7}{12}$.$tx$);
  END IF;

  -- [pro-01] subtopic 7, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $20\%$ od $150$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $20\%$ od $150$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      7, 1, $tx$$20\% = \frac{20}{100}$, pa je $20\% \cdot 150 = 30$.$tx$, $tx$p\% \cdot N$tx$, $tx$Procenat je deo celine, zapisan kao razlomak sa imeniocem sto.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$50$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$120$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$30$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$3000$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $20\%$ of $150$?$tx$, $tx$$20\% = \frac{20}{100}$, so $20\% \cdot 150 = 30$.$tx$, $tx$p\% \cdot N$tx$, $tx$A percent is a part of the whole, written as a fraction with denominator one hundred.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Procenat pretvori u razlomak: $20\% = \frac{20}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the percent as a fraction: $20\% = \frac{20}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $150$: $\frac{20}{100} \cdot 150 = \frac{3000}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $150$: $\frac{20}{100} \cdot 150 = \frac{3000}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj: $30$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute: $30$.$tx$);
  END IF;

  -- [pro-02] subtopic 7, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $15\%$ od $240$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $15\%$ od $240$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      7, 1, $tx$$15\% = \frac{15}{100}$, pa je $15\% \cdot 240 = 36$.$tx$, $tx$p\% \cdot N$tx$, $tx$Procenat je deo celine, zapisan kao razlomak sa imeniocem sto.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$204$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$51$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$3600$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$36$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $15\%$ of $240$?$tx$, $tx$$15\% = \frac{15}{100}$, so $15\% \cdot 240 = 36$.$tx$, $tx$p\% \cdot N$tx$, $tx$A percent is a part of the whole, written as a fraction with denominator one hundred.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Procenat pretvori u razlomak: $15\% = \frac{15}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the percent as a fraction: $15\% = \frac{15}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $240$: $\frac{15}{100} \cdot 240 = \frac{3600}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $240$: $\frac{15}{100} \cdot 240 = \frac{3600}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj: $36$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute: $36$.$tx$);
  END IF;

  -- [pro-03] subtopic 7, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $25\%$ od $80$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $25\%$ od $80$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      7, 1, $tx$$25\% = \frac{25}{100}$, pa je $25\% \cdot 80 = 20$.$tx$, $tx$p\% \cdot N$tx$, $tx$Procenat je deo celine, zapisan kao razlomak sa imeniocem sto.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$45$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$60$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$2000$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$20$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $25\%$ of $80$?$tx$, $tx$$25\% = \frac{25}{100}$, so $25\% \cdot 80 = 20$.$tx$, $tx$p\% \cdot N$tx$, $tx$A percent is a part of the whole, written as a fraction with denominator one hundred.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Procenat pretvori u razlomak: $25\% = \frac{25}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the percent as a fraction: $25\% = \frac{25}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $80$: $\frac{25}{100} \cdot 80 = \frac{2000}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $80$: $\frac{25}{100} \cdot 80 = \frac{2000}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj: $20$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute: $20$.$tx$);
  END IF;

  -- [pro-04] subtopic 7, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $40\%$ od $250$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $40\%$ od $250$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      7, 1, $tx$$40\% = \frac{40}{100}$, pa je $40\% \cdot 250 = 100$.$tx$, $tx$p\% \cdot N$tx$, $tx$Procenat je deo celine, zapisan kao razlomak sa imeniocem sto.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$10000$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$100$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 1)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$150$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$140$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $40\%$ of $250$?$tx$, $tx$$40\% = \frac{40}{100}$, so $40\% \cdot 250 = 100$.$tx$, $tx$p\% \cdot N$tx$, $tx$A percent is a part of the whole, written as a fraction with denominator one hundred.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Procenat pretvori u razlomak: $40\% = \frac{40}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the percent as a fraction: $40\% = \frac{40}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $250$: $\frac{40}{100} \cdot 250 = \frac{10000}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $250$: $\frac{40}{100} \cdot 250 = \frac{10000}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj: $100$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute: $100$.$tx$);
  END IF;

  -- [pro-05] subtopic 7, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $12\%$ od $300$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $12\%$ od $300$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 3,
      7, 1, $tx$$12\% = \frac{12}{100}$, pa je $12\% \cdot 300 = 36$.$tx$, $tx$p\% \cdot N$tx$, $tx$Procenat je deo celine, zapisan kao razlomak sa imeniocem sto.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$48$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$3600$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$264$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$36$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $12\%$ of $300$?$tx$, $tx$$12\% = \frac{12}{100}$, so $12\% \cdot 300 = 36$.$tx$, $tx$p\% \cdot N$tx$, $tx$A percent is a part of the whole, written as a fraction with denominator one hundred.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Procenat pretvori u razlomak: $12\% = \frac{12}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the percent as a fraction: $12\% = \frac{12}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Pomnoži sa $300$: $\frac{12}{100} \cdot 300 = \frac{3600}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $300$: $\frac{12}{100} \cdot 300 = \frac{3600}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj: $36$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute: $36$.$tx$);
  END IF;

  -- [pro-06] subtopic 7, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Broj $200$ povećaj za $10\%$. Koliki je rezultat?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Broj $200$ povećaj za $10\%$. Koliki je rezultat?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      7, 1, $tx$$200 + 200 \cdot \frac{10}{100} = 220$.$tx$, $tx$N + N \cdot p\%$tx$, $tx$Povećanje se dodaje na početni broj, ne zamenjuje ga.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$210$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$2000$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$220$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$180$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Increase $200$ by $10\%$. What is the result?$tx$, $tx$$200 + 200 \cdot \frac{10}{100} = 220$.$tx$, $tx$N + N \cdot p\%$tx$, $tx$An increase is added to the original number, not a replacement.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Izračunaj $10\%$ od $200$: $20$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute $10\%$ of $200$: $20$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Dodaj to broju $200$: $200 + 20$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add it to $200$: $200 + 20$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Rezultat je $220$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The result is $220$.$tx$);
  END IF;

  -- [pro-07] subtopic 7, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Broj $80$ povećaj za $25\%$. Koliki je rezultat?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Broj $80$ povećaj za $25\%$. Koliki je rezultat?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      7, 1, $tx$$80 + 80 \cdot \frac{25}{100} = 100$.$tx$, $tx$N + N \cdot p\%$tx$, $tx$Povećanje se dodaje na početni broj, ne zamenjuje ga.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$100$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$60$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$105$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$2000$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Increase $80$ by $25\%$. What is the result?$tx$, $tx$$80 + 80 \cdot \frac{25}{100} = 100$.$tx$, $tx$N + N \cdot p\%$tx$, $tx$An increase is added to the original number, not a replacement.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Izračunaj $25\%$ od $80$: $20$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute $25\%$ of $80$: $20$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Dodaj to broju $80$: $80 + 20$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add it to $80$: $80 + 20$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Rezultat je $100$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The result is $100$.$tx$);
  END IF;

  -- [pro-08] subtopic 7, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Broj $150$ povećaj za $20\%$. Koliki je rezultat?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Broj $150$ povećaj za $20\%$. Koliki je rezultat?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      7, 1, $tx$$150 + 150 \cdot \frac{20}{100} = 180$.$tx$, $tx$N + N \cdot p\%$tx$, $tx$Povećanje se dodaje na početni broj, ne zamenjuje ga.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$120$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$3000$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$170$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$180$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$Increase $150$ by $20\%$. What is the result?$tx$, $tx$$150 + 150 \cdot \frac{20}{100} = 180$.$tx$, $tx$N + N \cdot p\%$tx$, $tx$An increase is added to the original number, not a replacement.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Izračunaj $20\%$ od $150$: $30$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute $20\%$ of $150$: $30$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Dodaj to broju $150$: $150 + 30$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Add it to $150$: $150 + 30$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Rezultat je $180$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The result is $180$.$tx$);
  END IF;

  -- [pro-09] subtopic 7, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Cena proizvoda je $500$ dinara. Popust je $20\%$. Kolika je nova cena?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Cena proizvoda je $500$ dinara. Popust je $20\%$. Kolika je nova cena?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      7, 1, $tx$Popust je $20\% \cdot 500 = 100$ din., pa je nova cena $500 - 100 = 400$ din.$tx$, $tx$\text{nova cena} = C - C \cdot \frac{p}{100}$tx$, $tx$Popust se oduzima od početne cene.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$480$ din.$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "OptionTranslations" ("OptionId", "Lang", "Text")
      VALUES (v_o, 'en', $tx$$480$ RSD$tx$);
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$520$ din.$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "OptionTranslations" ("OptionId", "Lang", "Text")
      VALUES (v_o, 'en', $tx$$520$ RSD$tx$);
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$100$ din.$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "OptionTranslations" ("OptionId", "Lang", "Text")
      VALUES (v_o, 'en', $tx$$100$ RSD$tx$);
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$400$ din.$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "OptionTranslations" ("OptionId", "Lang", "Text")
      VALUES (v_o, 'en', $tx$$400$ RSD$tx$);
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$A product costs $500$ RSD. The discount is $20\%$. What is the new price?$tx$, $tx$The discount is $20\% \cdot 500 = 100$ RSD, so the new price is $500 - 100 = 400$ RSD.$tx$, $tx$\text{nova cena} = C - C \cdot \frac{p}{100}$tx$, $tx$The discount is subtracted from the original price.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Izračunaj popust: $20\%$ od $500$ je $\frac{20}{100} \cdot 500 = 100$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute the discount: $20\%$ of $500$ is $\frac{20}{100} \cdot 500 = 100$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Oduzmi popust od početne cene: $500 - 100 = 400$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Subtract the discount from the price: $500 - 100 = 400$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Nova cena je $400$ din.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The new price is $400$ RSD.$tx$);
  END IF;

  -- [pro-10] subtopic 7, difficulty 3
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$$25$ je $20\%$ nekog broja. Koliki je taj broj?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$$25$ je $20\%$ nekog broja. Koliki je taj broj?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 3, 3,
      7, 1, $tx$Iz $\frac{20}{100} \cdot x = 25$ sledi $x = 25 : \frac{20}{100} = 125$.$tx$, $tx$p\% \cdot x = y \;\Rightarrow\; x = \frac{y}{p/100}$tx$, $tx$Celi broj dobijaš deljenjem dela procentom napisanim kao razlomak.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$45$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$100$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$5$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$125$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$$25$ is $20\%$ of some number. What is that number?$tx$, $tx$From $\frac{20}{100} \cdot x = 25$ we get $x = 25 : \frac{20}{100} = 125$.$tx$, $tx$p\% \cdot x = y \;\Rightarrow\; x = \frac{y}{p/100}$tx$, $tx$Get the whole by dividing the part by the percent written as a fraction.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Zapiši: $\frac{20}{100} \cdot x = 25$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write: $\frac{20}{100} \cdot x = 25$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Podeli obe strane sa $\frac{20}{100}$: $x = 25 : \frac{20}{100}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide both sides by $\frac{20}{100}$: $x = 25 : \frac{20}{100}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Izračunaj: $x = 25 \cdot \frac{100}{20} = 125$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Compute: $x = 25 \cdot \frac{100}{20} = 125$.$tx$);
  END IF;

  -- [pro-11] subtopic 7, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 7 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko procenata broja $60$ iznosi broj $15$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko procenata broja $60$ iznosi broj $15$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 3,
      7, 1, $tx$$\frac{15}{60} = \frac{1}{4} = 25\%$.$tx$, $tx$\frac{\text{deo}}{\text{celina}} \cdot 100\%$tx$, $tx$Podeli deo celinom, pa dodaj znak procenta.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$40\%$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$9\%$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$4\%$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$25\%$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What percent of $60$ is $15$?$tx$, $tx$$\frac{15}{60} = \frac{1}{4} = 25\%$.$tx$, $tx$\frac{\text{deo}}{\text{celina}} \cdot 100\%$tx$, $tx$Divide the part by the whole, then add the percent sign.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Podeli deo sa celinom: $\frac{15}{60}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Divide the part by the whole: $\frac{15}{60}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Skrati razlomak: $\frac{15}{60} = \frac{1}{4}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Simplify the fraction: $\frac{15}{60} = \frac{1}{4}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Pomnoži sa $100\%$: $\frac{1}{4} = 25\%$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Multiply by $100\%$: $\frac{1}{4} = 25\%$.$tx$);
  END IF;

  -- [tri-01] subtopic 9, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $\sin 60^\circ$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $\sin 60^\circ$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      9, 1, $tx$Tačka jedinične kružnice za ugao $60^\circ$ je $(\frac{1}{2}, \frac{\sqrt{3}}{2})$, a $\sin 60^\circ$ je $= \frac{\sqrt{3}}{2}$ (y-koordinata).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$Sinus i kosinus komplementnih uglova (30° i 60°) međusobno se menjaju.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{\sqrt{2}}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{\sqrt{3}}{2}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{\sqrt{3}}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $\sin 60^\circ$?$tx$, $tx$The unit-circle point for $60^\circ$ is $(\frac{1}{2}, \frac{\sqrt{3}}{2})$, and $\sin 60^\circ = \frac{\sqrt{3}}{2}$ (y-coordinate).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$The sine and cosine of complementary angles (30° and 60°) swap values.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Nađi tačku jedinične kružnice za ugao $60^\circ$: $(\frac{1}{2}, \frac{\sqrt{3}}{2})$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Find the unit-circle point for $60^\circ$: $(\frac{1}{2}, \frac{\sqrt{3}}{2})$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$$\sin$ je y-koordinata te tačke.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$$\sin$ is the y-coordinate of that point.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\sin 60^\circ = \frac{\sqrt{3}}{2}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\sin 60^\circ = \frac{\sqrt{3}}{2}$.$tx$);
  END IF;

  -- [tri-02] subtopic 9, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $\cos 60^\circ$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $\cos 60^\circ$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      9, 1, $tx$Tačka jedinične kružnice za ugao $60^\circ$ je $(\frac{1}{2}, \frac{\sqrt{3}}{2})$, a $\cos 60^\circ$ je $= \frac{1}{2}$ (x-koordinata).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$Sinus i kosinus komplementnih uglova (30° i 60°) međusobno se menjaju.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$0$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{\sqrt{3}}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $\cos 60^\circ$?$tx$, $tx$The unit-circle point for $60^\circ$ is $(\frac{1}{2}, \frac{\sqrt{3}}{2})$, and $\cos 60^\circ = \frac{1}{2}$ (x-coordinate).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$The sine and cosine of complementary angles (30° and 60°) swap values.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Nađi tačku jedinične kružnice za ugao $60^\circ$: $(\frac{1}{2}, \frac{\sqrt{3}}{2})$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Find the unit-circle point for $60^\circ$: $(\frac{1}{2}, \frac{\sqrt{3}}{2})$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$$\cos$ je x-koordinata te tačke.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$$\cos$ is the x-coordinate of that point.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\cos 60^\circ = \frac{1}{2}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\cos 60^\circ = \frac{1}{2}$.$tx$);
  END IF;

  -- [tri-03] subtopic 9, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $\cos 30^\circ$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $\cos 30^\circ$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      9, 1, $tx$Tačka jedinične kružnice za ugao $30^\circ$ je $(\frac{\sqrt{3}}{2}, \frac{1}{2})$, a $\cos 30^\circ$ je $= \frac{\sqrt{3}}{2}$ (x-koordinata).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$Sinus i kosinus komplementnih uglova (30° i 60°) međusobno se menjaju.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{\sqrt{3}}{2}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{\sqrt{2}}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\sqrt{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $\cos 30^\circ$?$tx$, $tx$The unit-circle point for $30^\circ$ is $(\frac{\sqrt{3}}{2}, \frac{1}{2})$, and $\cos 30^\circ = \frac{\sqrt{3}}{2}$ (x-coordinate).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$The sine and cosine of complementary angles (30° and 60°) swap values.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Nađi tačku jedinične kružnice za ugao $30^\circ$: $(\frac{\sqrt{3}}{2}, \frac{1}{2})$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Find the unit-circle point for $30^\circ$: $(\frac{\sqrt{3}}{2}, \frac{1}{2})$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$$\cos$ je x-koordinata te tačke.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$$\cos$ is the x-coordinate of that point.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\cos 30^\circ = \frac{\sqrt{3}}{2}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\cos 30^\circ = \frac{\sqrt{3}}{2}$.$tx$);
  END IF;

  -- [tri-04] subtopic 9, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $\sin 45^\circ$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $\sin 45^\circ$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      9, 1, $tx$Tačka jedinične kružnice za ugao $45^\circ$ je $(\frac{\sqrt{2}}{2}, \frac{\sqrt{2}}{2})$, a $\sin 45^\circ$ je $= \frac{\sqrt{2}}{2}$ (y-koordinata).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$Na 45° su sinus i kosinus jednaki, jer tačka leži na pravoj y = x.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{\sqrt{3}}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{\sqrt{2}}{2}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $\sin 45^\circ$?$tx$, $tx$The unit-circle point for $45^\circ$ is $(\frac{\sqrt{2}}{2}, \frac{\sqrt{2}}{2})$, and $\sin 45^\circ = \frac{\sqrt{2}}{2}$ (y-coordinate).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$At 45° sine and cosine are equal, because the point lies on the line y = x.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Nađi tačku jedinične kružnice za ugao $45^\circ$: $(\frac{\sqrt{2}}{2}, \frac{\sqrt{2}}{2})$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Find the unit-circle point for $45^\circ$: $(\frac{\sqrt{2}}{2}, \frac{\sqrt{2}}{2})$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$$\sin$ je y-koordinata te tačke.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$$\sin$ is the y-coordinate of that point.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\sin 45^\circ = \frac{\sqrt{2}}{2}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\sin 45^\circ = \frac{\sqrt{2}}{2}$.$tx$);
  END IF;

  -- [tri-05] subtopic 9, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $\cos 0^\circ$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $\cos 0^\circ$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      9, 1, $tx$Tačka jedinične kružnice za ugao $0^\circ$ je $(1, 0)$, a $\cos 0^\circ$ je $= 1$ (x-koordinata).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$Za uglove 0° i 90° tačka leži na jednoj od koordinatnih osa.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$-1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$0$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $\cos 0^\circ$?$tx$, $tx$The unit-circle point for $0^\circ$ is $(1, 0)$, and $\cos 0^\circ = 1$ (x-coordinate).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$For 0° and 90° the point lies on one of the coordinate axes.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Nađi tačku jedinične kružnice za ugao $0^\circ$: $(1, 0)$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Find the unit-circle point for $0^\circ$: $(1, 0)$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$$\cos$ je x-koordinata te tačke.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$$\cos$ is the x-coordinate of that point.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\cos 0^\circ = 1$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\cos 0^\circ = 1$.$tx$);
  END IF;

  -- [tri-06] subtopic 9, difficulty 1
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $\sin 90^\circ$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $\sin 90^\circ$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 1, 1,
      9, 1, $tx$Tačka jedinične kružnice za ugao $90^\circ$ je $(0, 1)$, a $\sin 90^\circ$ je $= 1$ (y-koordinata).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$Za uglove 0° i 90° tačka leži na jednoj od koordinatnih osa.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{\sqrt{2}}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$0$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $\sin 90^\circ$?$tx$, $tx$The unit-circle point for $90^\circ$ is $(0, 1)$, and $\sin 90^\circ = 1$ (y-coordinate).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$For 0° and 90° the point lies on one of the coordinate axes.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Nađi tačku jedinične kružnice za ugao $90^\circ$: $(0, 1)$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Find the unit-circle point for $90^\circ$: $(0, 1)$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$$\sin$ je y-koordinata te tačke.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$$\sin$ is the y-coordinate of that point.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\sin 90^\circ = 1$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\sin 90^\circ = 1$.$tx$);
  END IF;

  -- [tri-07] subtopic 9, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $\sin 0^\circ$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $\sin 0^\circ$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      9, 1, $tx$Tačka jedinične kružnice za ugao $0^\circ$ je $(1, 0)$, a $\sin 0^\circ$ je $= 0$ (y-koordinata).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$Za uglove 0° i 90° tačka leži na jednoj od koordinatnih osa.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$0$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$-1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $\sin 0^\circ$?$tx$, $tx$The unit-circle point for $0^\circ$ is $(1, 0)$, and $\sin 0^\circ = 0$ (y-coordinate).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$For 0° and 90° the point lies on one of the coordinate axes.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Nađi tačku jedinične kružnice za ugao $0^\circ$: $(1, 0)$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Find the unit-circle point for $0^\circ$: $(1, 0)$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$$\sin$ je y-koordinata te tačke.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$$\sin$ is the y-coordinate of that point.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\sin 0^\circ = 0$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\sin 0^\circ = 0$.$tx$);
  END IF;

  -- [tri-08] subtopic 9, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $\cos 90^\circ$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $\cos 90^\circ$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      9, 1, $tx$Tačka jedinične kružnice za ugao $90^\circ$ je $(0, 1)$, a $\cos 90^\circ$ je $= 0$ (x-koordinata).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$Za uglove 0° i 90° tačka leži na jednoj od koordinatnih osa.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$-1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$0$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 3)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $\cos 90^\circ$?$tx$, $tx$The unit-circle point for $90^\circ$ is $(0, 1)$, and $\cos 90^\circ = 0$ (x-coordinate).$tx$, $tx$\sin\theta = y, \qquad \cos\theta = x$tx$, $tx$For 0° and 90° the point lies on one of the coordinate axes.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Nađi tačku jedinične kružnice za ugao $90^\circ$: $(0, 1)$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Find the unit-circle point for $90^\circ$: $(0, 1)$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$$\cos$ je x-koordinata te tačke.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$$\cos$ is the x-coordinate of that point.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\cos 90^\circ = 0$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\cos 90^\circ = 0$.$tx$);
  END IF;

  -- [tri-09] subtopic 9, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$Koliko je $\sin^2 40^\circ + \cos^2 40^\circ$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$Koliko je $\sin^2 40^\circ + \cos^2 40^\circ$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      9, 1, $tx$Osnovni identitet $\sin^2 x + \cos^2 x = 1$ važi za svaki ugao, pa je zbir $1$.$tx$, $tx$\sin^2 x + \cos^2 x = \square$tx$, $tx$Traži identitet, ne računaj sinus i kosinus posebno.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$2$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$0$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$What is $\sin^2 40^\circ + \cos^2 40^\circ$?$tx$, $tx$The basic identity $\sin^2 x + \cos^2 x = 1$ holds for every angle, so the sum is $1$.$tx$, $tx$\sin^2 x + \cos^2 x = \square$tx$, $tx$Look for an identity; do not compute sine and cosine separately.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Napiši osnovni identitet: $\sin^2 x + \cos^2 x = 1$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Write the basic identity: $\sin^2 x + \cos^2 x = 1$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Uzmi $x = 40^\circ$; vrednost ugla ne menja zbir.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Take $x = 40^\circ$; the value of the angle does not change the sum.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je zbir $1$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So the sum is $1$.$tx$);
  END IF;

  -- [tri-10] subtopic 9, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$U pravouglom trouglu katete su $3$ i $4$, hipotenuza $5$. Koliko je $\sin\alpha$, ako je $\alpha$ ugao naspram katete $3$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$U pravouglom trouglu katete su $3$ i $4$, hipotenuza $5$. Koliko je $\sin\alpha$, ako je $\alpha$ ugao naspram katete $3$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      9, 1, $tx$Sinus je naspramna kateta kroz hipotenuzu: $\sin\alpha = \frac{3}{5}$.$tx$, $tx$\sin\alpha = \frac{\text{naspramna kateta}}{\text{hipotenuza}}$tx$, $tx$Naspramna kateta je ona koja leži preko ugla α.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{5}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 0)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{4}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{5}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 2)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{4}{5}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$In a right triangle the legs are $3$ and $4$, the hypotenuse is $5$. What is $\sin\alpha$, where $\alpha$ is opposite the leg $3$?$tx$, $tx$Sine is the opposite leg over the hypotenuse: $\sin\alpha = \frac{3}{5}$.$tx$, $tx$\sin\alpha = \frac{\text{naspramna kateta}}{\text{hipotenuza}}$tx$, $tx$The opposite leg is the one across from the angle α.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Naspramna kateta je $3$, hipotenuza je $5$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The opposite leg is $3$, the hypotenuse is $5$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Primeni $\sin\alpha = \frac{\text{naspramna}}{\text{hipotenuza}}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Apply $\sin\alpha = \frac{\text{opposite}}{\text{hypotenuse}}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\sin\alpha = \frac{3}{5}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\sin\alpha = \frac{3}{5}$.$tx$);
  END IF;

  -- [tri-11] subtopic 9, difficulty 2
  IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "SubtopicId" = 9 AND "IsDeleted" = FALSE AND "Text" = $tx$U pravouglom trouglu je nalegla kateta uz ugao $\alpha$ jednaka $4$, a hipotenuza $5$. Koliko je $\cos\alpha$?$tx$) THEN
    INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
      "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
      "SubtopicId", "HintDifficulty", "Explanation", "HintFormula", "HintClue",
      "PublishState", "PublishedAtUtc", "PublishedByUserId", "CurrentVersionNumber",
      "CreatedAt", "UpdatedAt", "IsDeleted")
    VALUES ($tx$U pravouglom trouglu je nalegla kateta uz ugao $\alpha$ jednaka $4$, a hipotenuza $5$. Koliko je $\cos\alpha$?$tx$, 'multiple_choice', 'MarkdownWithMath', 'MarkdownWithMath', 'MarkdownWithMath',
      'Auto', 'Auto', 'Auto', 2, 1,
      9, 1, $tx$Kosinus je nalegla kateta kroz hipotenuzu: $\cos\alpha = \frac{4}{5}$.$tx$, $tx$\cos\alpha = \frac{\text{nalegla kateta}}{\text{hipotenuza}}$tx$, $tx$Nalegla kateta je krak uz ugao α, a nije hipotenuza.$tx$,
      'published', now(), 'task4-import', 1,
      now(), now(), FALSE)
    RETURNING "Id" INTO v_q;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{4}{5}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{4}{3}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{5}{4}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (v_q, $tx$$\frac{3}{5}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = v_q;
    INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text", "Explanation", "HintFormula", "HintClue")
      VALUES (v_q, 'en', $tx$In a right triangle the leg adjacent to the angle $\alpha$ is $4$ and the hypotenuse is $5$. What is $\cos\alpha$?$tx$, $tx$Cosine is the adjacent leg over the hypotenuse: $\cos\alpha = \frac{4}{5}$.$tx$, $tx$\cos\alpha = \frac{\text{nalegla kateta}}{\text{hipotenuza}}$tx$, $tx$The adjacent leg is the one next to the angle α, not the hypotenuse.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 1, $tx$Nalegla kateta je $4$, hipotenuza je $5$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$The adjacent leg is $4$, the hypotenuse is $5$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 2, $tx$Primeni $\cos\alpha = \frac{\text{nalegla}}{\text{hipotenuza}}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$Apply $\cos\alpha = \frac{\text{adjacent}}{\text{hypotenuse}}$.$tx$);
    INSERT INTO "QuestionSteps" ("QuestionId", "StepIndex", "Text", "TextFormat", "HintFormat",
      "TextRenderMode", "HintRenderMode", "Highlight")
      VALUES (v_q, 3, $tx$Zato je $\cos\alpha = \frac{4}{5}$.$tx$, 'MarkdownWithMath', 'MarkdownWithMath', 'Auto', 'Auto', FALSE)
      RETURNING "Id" INTO v_s_id;
    INSERT INTO "QuestionStepTranslations" ("QuestionStepId", "Lang", "Text")
      VALUES (v_s_id, 'en', $tx$So $\cos\alpha = \frac{4}{5}$.$tx$);
  END IF;

  -- [proposal] existing question 29: sin 30 degrees. Options are added only while it has none.
  IF EXISTS (SELECT 1 FROM "Questions" WHERE "Id" = 29 AND "IsDeleted" = FALSE)
     AND NOT EXISTS (SELECT 1 FROM "Options" WHERE "QuestionId" = 29) THEN
    IF NOT EXISTS (SELECT 1 FROM "Questions" WHERE "Id" = 29 AND "Text" LIKE '%30%') THEN
      RAISE EXCEPTION 'question 29 is not the sin 30 question; nothing imported';
    END IF;
    v_correct := NULL;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (29, $tx$$\frac{1}{2}$$tx$, 'MarkdownWithMath', 'Auto', TRUE, 0)
      RETURNING "Id" INTO v_o;
    v_correct := v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (29, $tx$$\frac{\sqrt{3}}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 1)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (29, $tx$$\frac{\sqrt{2}}{2}$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 2)
      RETURNING "Id" INTO v_o;
    INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
      VALUES (29, $tx$$1$$tx$, 'MarkdownWithMath', 'Auto', FALSE, 3)
      RETURNING "Id" INTO v_o;
    UPDATE "Questions" SET "CorrectOptionId" = v_correct WHERE "Id" = 29;
    IF NOT EXISTS (SELECT 1 FROM "QuestionTranslations" WHERE "QuestionId" = 29 AND "Lang" = 'en') THEN
      INSERT INTO "QuestionTranslations" ("QuestionId", "Lang", "Text")
        VALUES (29, 'en', $tx$What is $\sin 30^\circ$?$tx$);
    END IF;
  END IF;

  -- validation (raises before COMMIT; nothing is kept)
  SELECT count(*) INTO v_n FROM "Questions" WHERE "PublishedByUserId" = 'task4-import' AND "IsDeleted" = FALSE;
  IF v_n <> 83 THEN RAISE EXCEPTION 'expected 83 import rows, found %', v_n; END IF;
  FOR v_q IN SELECT "Id" FROM "Questions" WHERE "PublishedByUserId" = 'task4-import' AND "IsDeleted" = FALSE LOOP
    IF (SELECT count(*) FROM "Options" WHERE "QuestionId" = v_q) <> 4 THEN RAISE EXCEPTION 'question % has not 4 options', v_q; END IF;
    IF (SELECT count(*) FROM "Options" WHERE "QuestionId" = v_q AND "IsCorrect") <> 1 THEN RAISE EXCEPTION 'question % has not exactly 1 correct option', v_q; END IF;
    IF NOT EXISTS (SELECT 1 FROM "Questions" q JOIN "Options" o ON o."Id" = q."CorrectOptionId"
                   WHERE q."Id" = v_q AND o."QuestionId" = v_q AND o."IsCorrect") THEN
      RAISE EXCEPTION 'question % has no CorrectOptionId that points to its correct option', v_q;
    END IF;
    IF (SELECT count(*) FROM "QuestionSteps" WHERE "QuestionId" = v_q) <> 3 THEN RAISE EXCEPTION 'question % has not 3 steps', v_q; END IF;
    IF NOT EXISTS (SELECT 1 FROM "QuestionTranslations" WHERE "QuestionId" = v_q AND "Lang" = 'en') THEN
      RAISE EXCEPTION 'question % has no English translation', v_q;
    END IF;
    IF EXISTS (SELECT 1 FROM "QuestionSteps" s WHERE s."QuestionId" = v_q AND NOT EXISTS
               (SELECT 1 FROM "QuestionStepTranslations" t WHERE t."QuestionStepId" = s."Id" AND t."Lang" = 'en')) THEN
      RAISE EXCEPTION 'question % has a step without English text', v_q;
    END IF;
  END LOOP;
  FOR s IN 1..9 LOOP
    SELECT count(*) INTO v_n FROM "Questions" q
     WHERE q."SubtopicId" = s AND q."IsDeleted" = FALSE AND q."PublishState" = 'published'
       AND q."Text" <> '' AND q."CorrectOptionId" IS NOT NULL
       AND (SELECT count(*) FROM "Options" o WHERE o."QuestionId" = q."Id" AND o."Text" <> '') >= 2
       AND (SELECT count(*) FROM "Options" o WHERE o."QuestionId" = q."Id" AND o."IsCorrect") = 1;
    IF v_n < 12 THEN RAISE EXCEPTION 'subtopic % has % playable questions, needs 12', s, v_n; END IF;
  END LOOP;
END
$do$;
COMMIT;
