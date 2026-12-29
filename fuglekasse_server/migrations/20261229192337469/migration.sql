BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "app_settings" (
    "id" bigserial PRIMARY KEY,
    "pictureIntervalMinutes" bigint NOT NULL DEFAULT 5,
    "motionPictureSeconds" bigint NOT NULL DEFAULT 60,
    "keepAllDays" bigint NOT NULL DEFAULT 14,
    "keepHourlyDays" bigint
);


--
-- MIGRATION VERSION FOR fuglekasse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('fuglekasse', '20261229192337469', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261229192337469', "timestamp" = now();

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
