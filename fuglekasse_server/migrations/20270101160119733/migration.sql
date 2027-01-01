BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "app_settings" ADD COLUMN "alertEmail" text;
ALTER TABLE "app_settings" ADD COLUMN "alertSender" text;
ALTER TABLE "app_settings" ADD COLUMN "smtpHost" text;
ALTER TABLE "app_settings" ADD COLUMN "smtpPort" bigint NOT NULL DEFAULT 587;
ALTER TABLE "app_settings" ADD COLUMN "smtpSecurity" text NOT NULL DEFAULT 'startTls'::text;
ALTER TABLE "app_settings" ADD COLUMN "smtpUsername" text;
ALTER TABLE "app_settings" ADD COLUMN "smtpPassword" text;
ALTER TABLE "app_settings" ADD COLUMN "alertLanguage" text NOT NULL DEFAULT 'en'::text;
ALTER TABLE "app_settings" ADD COLUMN "diskAlertGigabytes" bigint NOT NULL DEFAULT 5;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "open_alert" (
    "id" bigserial PRIMARY KEY,
    "cameraId" bigint
);

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "open_alert"
    ADD CONSTRAINT "open_alert_fk_0"
    FOREIGN KEY("cameraId")
    REFERENCES "camera"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR fuglekasse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('fuglekasse', '20270101160119733', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20270101160119733', "timestamp" = now();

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
