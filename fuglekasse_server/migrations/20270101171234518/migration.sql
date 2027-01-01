BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "birdhouse" ADD COLUMN "pictureIntervalMinutes" bigint NOT NULL DEFAULT 5;

--
-- Written by hand: every box keeps the interval that applied to all of them.
--
UPDATE "birdhouse" SET "pictureIntervalMinutes" = "app_settings"."pictureIntervalMinutes"
    FROM "app_settings";

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_settings" DROP COLUMN "pictureIntervalMinutes";

--
-- MIGRATION VERSION FOR fuglekasse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('fuglekasse', '20270101171234518', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20270101171234518', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
