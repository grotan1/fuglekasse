BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "diary_entry" (
    "id" bigserial PRIMARY KEY,
    "birdhouseId" bigint NOT NULL,
    "kind" text NOT NULL,
    "happenedAt" timestamp without time zone NOT NULL,
    "note" text,
    "snapshotId" bigint,
    "clipId" bigint
);

-- Indexes
CREATE INDEX "diary_entry_birdhouse_idx" ON "diary_entry" USING btree ("birdhouseId", "happenedAt");
CREATE UNIQUE INDEX "diary_entry_snapshot_idx" ON "diary_entry" USING btree ("snapshotId");
CREATE UNIQUE INDEX "diary_entry_clip_idx" ON "diary_entry" USING btree ("clipId");

--
-- ACTION CREATE FOREIGN KEY
--
ALTER TABLE ONLY "diary_entry"
    ADD CONSTRAINT "diary_entry_fk_0"
    FOREIGN KEY("birdhouseId")
    REFERENCES "birdhouse"("id")
    ON DELETE CASCADE
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "diary_entry"
    ADD CONSTRAINT "diary_entry_fk_1"
    FOREIGN KEY("snapshotId")
    REFERENCES "snapshot"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;
ALTER TABLE ONLY "diary_entry"
    ADD CONSTRAINT "diary_entry_fk_2"
    FOREIGN KEY("clipId")
    REFERENCES "clip"("id")
    ON DELETE SET NULL
    ON UPDATE NO ACTION;


--
-- MIGRATION VERSION FOR fuglekasse
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('fuglekasse', '20270101193132250', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20270101193132250', "timestamp" = now();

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
