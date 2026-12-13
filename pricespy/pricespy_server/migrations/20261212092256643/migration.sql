BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "analytics_events" (
    "id" bigserial PRIMARY KEY,
    "eventType" text NOT NULL,
    "path" text NOT NULL,
    "authUserId" uuid,
    "metadataJson" text,
    "timestamp" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "analytics_type_idx" ON "analytics_events" USING btree ("eventType");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "audit_error_logs" (
    "id" bigserial PRIMARY KEY,
    "source" text NOT NULL,
    "errorMessage" text NOT NULL,
    "stackTrace" text,
    "path" text,
    "timestamp" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "error_source_idx" ON "audit_error_logs" USING btree ("source");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "backup_snapshots" (
    "id" bigserial PRIMARY KEY,
    "filename" text NOT NULL,
    "payloadJson" text NOT NULL,
    "sizeKb" double precision NOT NULL,
    "recordsBackedUp" bigint NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "backup_filename_idx" ON "backup_snapshots" USING btree ("filename");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "contact_tickets" (
    "id" bigserial PRIMARY KEY,
    "ticketId" text NOT NULL,
    "name" text NOT NULL,
    "email" text NOT NULL,
    "subject" text NOT NULL,
    "message" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "contact_ticket_idx" ON "contact_tickets" USING btree ("ticketId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "platform_listings" (
    "id" bigserial PRIMARY KEY,
    "productId" text NOT NULL,
    "productName" text NOT NULL,
    "platform" text NOT NULL,
    "price" double precision NOT NULL,
    "storeUrl" text NOT NULL,
    "imageUrl" text NOT NULL,
    "scrapedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "listing_product_idx" ON "platform_listings" USING btree ("productId");
CREATE INDEX "listing_platform_idx" ON "platform_listings" USING btree ("platform");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "price_alerts" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "productId" text NOT NULL,
    "productName" text NOT NULL,
    "platform" text NOT NULL,
    "currentPrice" double precision NOT NULL,
    "targetPrice" double precision NOT NULL,
    "storeUrl" text NOT NULL,
    "notifyMethod" text NOT NULL,
    "status" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE INDEX "alert_user_idx" ON "price_alerts" USING btree ("authUserId");
CREATE INDEX "alert_product_idx" ON "price_alerts" USING btree ("productId");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "pricespy_user_profile" (
    "id" bigserial PRIMARY KEY,
    "authUserId" uuid NOT NULL,
    "email" text NOT NULL,
    "fullName" text NOT NULL,
    "country" text NOT NULL,
    "stateName" text NOT NULL,
    "phoneNumber" text NOT NULL,
    "isEmailVerified" boolean NOT NULL,
    "isPhoneVerified" boolean NOT NULL,
    "phoneOtpHash" text,
    "phoneOtpExpiry" timestamp without time zone,
    "hasCompletedOnboarding" boolean NOT NULL,
    "isAdmin" boolean NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "pricespy_user_auth_idx" ON "pricespy_user_profile" USING btree ("authUserId");
CREATE INDEX "pricespy_user_email_idx" ON "pricespy_user_profile" USING btree ("email");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "products" (
    "id" bigserial PRIMARY KEY,
    "productId" text NOT NULL,
    "name" text NOT NULL,
    "category" text NOT NULL,
    "platform" text NOT NULL,
    "currentPrice" double precision NOT NULL,
    "predictedLow" double precision NOT NULL,
    "predictedDate" text NOT NULL,
    "savingsPercentage" double precision NOT NULL,
    "confidenceScore" bigint NOT NULL,
    "verdict" text NOT NULL,
    "imageUrl" text NOT NULL,
    "storeUrl" text NOT NULL,
    "rating" double precision NOT NULL,
    "reviewCount" bigint NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "product_id_unique_idx" ON "products" USING btree ("productId");
CREATE INDEX "product_platform_idx" ON "products" USING btree ("platform");


--
-- MIGRATION VERSION FOR pricespy
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('pricespy', '20261212092256643', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261212092256643', "timestamp" = now();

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
