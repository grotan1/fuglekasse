BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "birdhouse" ADD COLUMN "recordClips" boolean NOT NULL DEFAULT false;
ALTER TABLE "birdhouse" ADD COLUMN "clipSeconds" bigint NOT NULL DEFAULT 20;
ALTER TABLE "birdhouse" ADD COLUMN "clipPauseMinutes" bigint NOT NULL DEFAULT 5;
ALTER TABLE "birdhouse" ADD COLUMN "keepClipsDays" bigint NOT NULL DEFAULT 14;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "clip" (
    "id" bigserial PRIMARY KEY,
    "cameraId" bigint NOT NULL,
    "startedAt" timestamp without time zone NOT NULL,
    "seconds" bigint NOT NULL,
    "fileKey" uuid NOT NULL
);

-- Indexes
CREATE INDEX "clip_camera_started_idx" ON "clip" USING btree ("cameraId", "startedAt");
CREATE UNIQUE INDEX "clip_file_key_idx" ON "clip" USING btree ("fileKey");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "clip"
    ADD CONSTRAINT "clip_fk_0"
    FOREIGN KEY("cameraId")
    REFERENCES "camera"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR fuglekasse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('fuglekasse', '20270101181641560', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20270101181641560', "timestamp" = now();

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
