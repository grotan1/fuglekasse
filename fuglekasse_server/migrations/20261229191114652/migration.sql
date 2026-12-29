BEGIN;

--
-- ACTION ALTER TABLE
--
ALTER TABLE "camera" ADD COLUMN "motionEnabled" boolean NOT NULL DEFAULT true;
ALTER TABLE "camera" ADD COLUMN "motionLimit" double precision NOT NULL DEFAULT 0.5;
--
-- ACTION CREATE TABLE
--
CREATE TABLE "motion_event" (
    "id" bigserial PRIMARY KEY,
    "cameraId" bigint NOT NULL,
    "startedAt" timestamp without time zone NOT NULL,
    "endedAt" timestamp without time zone,
    "peakChange" double precision NOT NULL
);

-- Indexes
CREATE INDEX "motion_event_camera_started_idx" ON "motion_event" USING btree ("cameraId", "startedAt");

--
-- ACTION ALTER TABLE
--
ALTER TABLE "snapshot" ADD COLUMN "motionEventId" bigint;
--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "motion_event"
    ADD CONSTRAINT "motion_event_fk_0"
    FOREIGN KEY("cameraId")
    REFERENCES "camera"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "snapshot"
    ADD CONSTRAINT "snapshot_fk_1"
    FOREIGN KEY("motionEventId")
    REFERENCES "motion_event"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;

--
-- MIGRATION VERSION FOR fuglekasse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('fuglekasse', '20261229191114652', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261229191114652', "timestamp" = now();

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
