-- TEST FIXTURE ONLY, for the disposable database task4_import_disposable. Not production data.
-- Recreates the reference shape: topics, categories, subtopics 1-9, the 25 playable questions
-- as counted for production (8,2,2,6,3,1,1,1,1), and question 29 (sin 30) with no options.
INSERT INTO "Topics" ("Id", "Name") VALUES (1, 'Matematika');
INSERT INTO "Categories" ("Id", "Name") VALUES (1, 'Algebra'), (2, 'Geometrija'), (3, 'Aritmetika');
INSERT INTO "Subtopics" ("Id", "Name", "TopicId") VALUES
  (1, 'Jednačine', 1), (2, 'Nejednačine', 1), (3, 'Trouglovi', 1), (4, 'Sabiranje do 100', 1),
  (5, 'Množenje i deljenje', 1), (6, 'Razlomci', 1), (7, 'Procenti', 1), (8, 'Krug', 1), (9, 'Sinus i kosinus', 1);

DO $f$
DECLARE
  cnt int[] := ARRAY[8, 2, 2, 6, 3, 1, 1, 1, 1];
  cat int[] := ARRAY[1, 1, 2, 3, 3, 3, 3, 2, 1];
  s int; k int; qid int; oid int;
BEGIN
  FOR s IN 1..9 LOOP
    FOR k IN 1..cnt[s] LOOP
      INSERT INTO "Questions" ("Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
        "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId",
        "SubtopicId", "HintDifficulty", "PublishState", "CurrentVersionNumber", "CreatedAt", "UpdatedAt", "IsDeleted")
      VALUES ('fixture s' || s || ' #' || k, 'multiple_choice', 'PlainText', 'PlainText', 'PlainText',
        'Auto', 'Auto', 'Auto', 1, cat[s], s, 1, 'published', 1, now(), now(), FALSE)
      RETURNING "Id" INTO qid;
      INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
        VALUES (qid, 'fixture correct', 'PlainText', 'Auto', TRUE, 0) RETURNING "Id" INTO oid;
      UPDATE "Questions" SET "CorrectOptionId" = oid WHERE "Id" = qid;
      INSERT INTO "Options" ("QuestionId", "Text", "TextFormat", "RenderMode", "IsCorrect", "Order")
        VALUES (qid, 'fixture wrong', 'PlainText', 'Auto', FALSE, 1);
    END LOOP;
  END LOOP;
END $f$;

INSERT INTO "Questions" ("Id", "Text", "Type", "TextFormat", "ExplanationFormat", "HintFormat",
  "TextRenderMode", "ExplanationRenderMode", "HintRenderMode", "Difficulty", "CategoryId", "SubtopicId",
  "HintDifficulty", "PublishState", "CurrentVersionNumber", "CreatedAt", "UpdatedAt", "IsDeleted")
VALUES (29, 'Koliko je sin 30 stepeni?', 'multiple_choice', 'PlainText', 'PlainText', 'PlainText',
  'Auto', 'Auto', 'Auto', 1, 1, 9, 1, 'published', 1, now(), now(), FALSE);
-- keep the identity sequence above 29 so the import cannot collide with the explicit id
SELECT setval(pg_get_serial_sequence('"Questions"', 'Id'), 100);
