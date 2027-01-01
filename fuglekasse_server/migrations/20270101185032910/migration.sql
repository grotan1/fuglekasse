BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "birdhouse" ADD COLUMN "motionPictures" boolean NOT NULL DEFAULT true;
ALTER TABLE "birdhouse" ADD COLUMN "motionPictureSeconds" bigint NOT NULL DEFAULT 60;
ALTER TABLE "birdhouse" ADD COLUMN "keepAllDays" bigint NOT NULL DEFAULT 14;
ALTER TABLE "birdhouse" ADD COLUMN "keepHourlyDays" bigint;

--
-- Written by hand: every box keeps what applied to all of them. Without this,
-- pictures that should be kept for longer than the default would be deleted.
--
UPDATE "birdhouse" SET
    "motionPictureSeconds" = "app_settings"."motionPictureSeconds",
    "keepAllDays" = "app_settings"."keepAllDays",
    "keepHourlyDays" = "app_settings"."keepHourlyDays"
    FROM "app_settings";

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_settings" DROP COLUMN "motionPictureSeconds";
ALTER TABLE "app_settings" DROP COLUMN "keepAllDays";
ALTER TABLE "app_settings" DROP COLUMN "keepHourlyDays";

--
-- MIGRATION VERSION FOR fuglekasse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('fuglekasse', '20270101185032910', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20270101185032910', "timestamp" = now();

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
