BEGIN;

--
-- ACTION DROP TABLE
--
DROP TABLE "camera" CASCADE;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "camera" (
    "id" bigserial PRIMARY KEY,
    "birdhouseId" bigint NOT NULL,
    "name" text NOT NULL,
    "enabled" boolean NOT NULL DEFAULT true,
    "streamPath" text NOT NULL,
    "sourceUrl" text NOT NULL,
    "sourceUsername" text,
    "sourcePassword" text,
    "online" boolean NOT NULL DEFAULT false,
    "lastSeenAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "camera_stream_path_idx" ON "camera" USING btree ("streamPath");
CREATE INDEX "camera_birdhouse_idx" ON "camera" USING btree ("birdhouseId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "snapshot" (
    "id" bigserial PRIMARY KEY,
    "cameraId" bigint NOT NULL,
    "takenAt" timestamp without time zone NOT NULL,
    "fileKey" uuid NOT NULL
);

-- Indexes
CREATE INDEX "snapshot_camera_taken_idx" ON "snapshot" USING btree ("cameraId", "takenAt");
CREATE UNIQUE INDEX "snapshot_file_key_idx" ON "snapshot" USING btree ("fileKey");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "camera"
    ADD CONSTRAINT "camera_fk_0"
    FOREIGN KEY("birdhouseId")
    REFERENCES "birdhouse"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "snapshot"
    ADD CONSTRAINT "snapshot_fk_0"
    FOREIGN KEY("cameraId")
    REFERENCES "camera"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR fuglekasse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('fuglekasse', '20261229183906490', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261229183906490', "timestamp" = now();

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
