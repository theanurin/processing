
-- CreateTable
CREATE TABLE "account" (
    "id" BIGSERIAL NOT NULL,
    "domain_id" CHAR(14) NOT NULL,
    "name" VARCHAR(1024) NOT NULL,
    "description" VARCHAR(4096),
    "income" DECIMAL(28,18) NOT NULL DEFAULT 0,
    "outcome" DECIMAL(28,18) NOT NULL DEFAULT 0,
    "balance" DECIMAL(28,18) NOT NULL DEFAULT 0,
    "transactions" INTEGER NOT NULL DEFAULT 0,
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),
    "utc_updated_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__account" PRIMARY KEY ("id")
);

-- === Create trigger function to generate domain_id on INSERT ===
CREATE FUNCTION "tr__account__compute_domain_id"()
    RETURNS trigger  LANGUAGE plpgsql SECURITY DEFINER AS $BODY$
BEGIN
    NEW."domain_id" = 'acc' || "sp_short_id"("sp_obfuscate_id"(NEW."id"));
    RETURN NEW;
END$BODY$;

-- === Attach trigger to automatically generate `domain_id` on INSERT ===
CREATE TRIGGER "tr_domain_id"
    BEFORE INSERT ON "account"
    FOR EACH ROW
    EXECUTE FUNCTION "tr__account__compute_domain_id"();


-- CreateTable
CREATE TABLE "transaction" (
    "id" BIGSERIAL NOT NULL,
    "domain_id" CHAR(14) NOT NULL,
    "name" VARCHAR(256) NOT NULL,
    "source_asset_id" BIGINT NOT NULL,
    "amount" DECIMAL(28,18) NOT NULL,
    "destination_asset_id" BIGINT NOT NULL,
    "description" VARCHAR(4096),
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__transaction" PRIMARY KEY ("id")
);

-- === Create trigger function to generate domain_id on INSERT ===
CREATE FUNCTION "tr__transaction__compute_domain_id"()
    RETURNS trigger  LANGUAGE plpgsql SECURITY DEFINER AS $BODY$
BEGIN
    NEW."domain_id" = 'trn' || "sp_short_id"("sp_obfuscate_id"(NEW."id"));
    RETURN NEW;
END$BODY$;

-- === Attach trigger to automatically generate `domain_id` on INSERT ===
CREATE TRIGGER "tr_domain_id"
    BEFORE INSERT ON "transaction"
    FOR EACH ROW
    EXECUTE FUNCTION "tr__transaction__compute_domain_id"();

-- CreateTable
CREATE TABLE "merchant" (
    "id" BIGSERIAL NOT NULL,
    "domain_id" CHAR(14) NOT NULL,
    "enabled" BOOLEAN NOT NULL,
    "description" VARCHAR(4096) NOT NULL,
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),
    "utc_updated_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__merchant" PRIMARY KEY ("id")
);

-- === Create trigger function to generate domain_id on INSERT ===
CREATE FUNCTION "tr__merchant__compute_domain_id"()
    RETURNS trigger  LANGUAGE plpgsql SECURITY DEFINER AS $BODY$
BEGIN
    NEW."domain_id" = 'mer' || "sp_short_id"("sp_obfuscate_id"(NEW."id"));
    RETURN NEW;
END$BODY$;

-- === Attach trigger to automatically generate `domain_id` on INSERT ===
CREATE TRIGGER "tr_domain_id"
    BEFORE INSERT ON "merchant"
    FOR EACH ROW
    EXECUTE FUNCTION "tr__merchant__compute_domain_id"();

-- CreateTable
CREATE TABLE "instrument" (
    "id" BIGSERIAL NOT NULL,
    "domain_id" CHAR(14) NOT NULL,
    "merchant_id" BIGINT NOT NULL,
    "description" VARCHAR(4096) NOT NULL,
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__instrument" PRIMARY KEY ("id")
);

-- === Create trigger function to generate domain_id on INSERT ===
CREATE FUNCTION "tr__instrument__compute_domain_id"()
    RETURNS trigger  LANGUAGE plpgsql SECURITY DEFINER AS $BODY$
BEGIN
    NEW."domain_id" = 'ins' || "sp_short_id"("sp_obfuscate_id"(NEW."id"));
    RETURN NEW;
END$BODY$;

-- === Attach trigger to automatically generate `domain_id` on INSERT ===
CREATE TRIGGER "tr_domain_id"
    BEFORE INSERT ON "instrument"
    FOR EACH ROW
    EXECUTE FUNCTION "tr__instrument__compute_domain_id"();


-- CreateTable
CREATE TABLE "settlement" (
    "id" BIGSERIAL NOT NULL,
    "domain_id" CHAR(14) NOT NULL,
    "merchant_id" BIGINT NOT NULL,
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__settlement" PRIMARY KEY ("id")
);

-- === Create trigger function to generate domain_id on INSERT ===
CREATE FUNCTION "tr__settlement__compute_domain_id"()
    RETURNS trigger  LANGUAGE plpgsql SECURITY DEFINER AS $BODY$
BEGIN
    NEW."domain_id" = 'smt' || "sp_short_id"("sp_obfuscate_id"(NEW."id"));
    RETURN NEW;
END$BODY$;

-- === Attach trigger to automatically generate `domain_id` on INSERT ===
CREATE TRIGGER "tr_domain_id"
    BEFORE INSERT ON "settlement"
    FOR EACH ROW
    EXECUTE FUNCTION "tr__settlement__compute_domain_id"();

-- CreateTable
CREATE TABLE "commission_rule" (
    "id" SERIAL NOT NULL,
    "body" JSONB NOT NULL,
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__commission_rule" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "limit_rule" (
    "id" SERIAL NOT NULL,
    "body" JSONB NOT NULL,
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__limit_rule" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "instrument_commission" (
    "id" BIGSERIAL NOT NULL,
    "instrument_id" BIGINT NOT NULL,
    "commission_rule_id" INTEGER NOT NULL,
    "utc_activated_at" TIMESTAMP(6) NOT NULL,
    "utc_deactivated_at" TIMESTAMP(6),
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__instrument_commission" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "instrument_limit" (
    "id" BIGSERIAL NOT NULL,
    "instrument_id" BIGINT NOT NULL,
    "limit_rule_id" INTEGER NOT NULL,
    "utc_activated_at" TIMESTAMP(6) NOT NULL,
    "utc_deactivated_at" TIMESTAMP(6),
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__instrument_limit" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "order" (
    "id" BIGSERIAL NOT NULL,
    "domain_id" CHAR(14) NOT NULL,
    "merchant_id" BIGINT NOT NULL,
    "instrument_id" BIGINT NOT NULL,
    "amount" DECIMAL NOT NULL,
    "utc_created_at" TIMESTAMP(6) NOT NULL DEFAULT timezone('utc'::text, now()),

    CONSTRAINT "pk__order" PRIMARY KEY ("id")
);

-- === Create trigger function to generate domain_id on INSERT ===
CREATE FUNCTION "tr__order__compute_domain_id"()
    RETURNS trigger  LANGUAGE plpgsql SECURITY DEFINER AS $BODY$
BEGIN
    NEW."domain_id" = 'ord' || "sp_short_id"("sp_obfuscate_id"(NEW."id"));
    RETURN NEW;
END$BODY$;

-- === Attach trigger to automatically generate `domain_id` on INSERT ===
CREATE TRIGGER "tr_domain_id"
    BEFORE INSERT ON "order"
    FOR EACH ROW
    EXECUTE FUNCTION "tr__order__compute_domain_id"();

-- CreateIndex
CREATE INDEX "ix__settlement__merchant_id" ON "settlement"("merchant_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__account__name" ON "account"("name");

-- CreateIndex
CREATE UNIQUE INDEX "uq__account__domain_id" ON "account"("domain_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__instrument__description" ON "instrument"("merchant_id", "description");

-- CreateIndex
CREATE UNIQUE INDEX "uq__instrument__domain_id" ON "instrument"("domain_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__instrument_commission__commission_per_instrument" ON "instrument_commission"("instrument_id", "commission_rule_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__instrument_limit__limit_per_instrument" ON "instrument_limit"("instrument_id", "limit_rule_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__merchant__domain_id" ON "merchant"("domain_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__order__domain_id" ON "order"("domain_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__settlement__domain_id" ON "settlement"("domain_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__transaction__id_destination" ON "transaction"("id", "destination_asset_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__transaction__id_source" ON "transaction"("id", "source_asset_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__transaction__name_destination" ON "transaction"("name", "destination_asset_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__transaction__name_source" ON "transaction"("name", "source_asset_id");

-- CreateIndex
CREATE UNIQUE INDEX "uq__transaction__domain_id" ON "transaction"("domain_id");

-- AddForeignKey
ALTER TABLE "transaction" ADD CONSTRAINT "fk__transaction__account__destination" FOREIGN KEY ("destination_asset_id") REFERENCES "account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "transaction" ADD CONSTRAINT "fk__transaction__account__source" FOREIGN KEY ("source_asset_id") REFERENCES "account"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "instrument" ADD CONSTRAINT "fk__instrument__merchant" FOREIGN KEY ("merchant_id") REFERENCES "merchant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "instrument_commission" ADD CONSTRAINT "fk__instrument_commission__instrument" FOREIGN KEY ("instrument_id") REFERENCES "instrument"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "instrument_commission" ADD CONSTRAINT "fk__instrument_commission__commission_rule" FOREIGN KEY ("commission_rule_id") REFERENCES "commission_rule"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "instrument_limit" ADD CONSTRAINT "fk__instrument_limit__instrument" FOREIGN KEY ("instrument_id") REFERENCES "instrument"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "instrument_limit" ADD CONSTRAINT "fk__instrument_limit__limit_rule" FOREIGN KEY ("limit_rule_id") REFERENCES "limit_rule"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order" ADD CONSTRAINT "fk__order__merchant" FOREIGN KEY ("merchant_id") REFERENCES "merchant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "order" ADD CONSTRAINT "fk__order__instrument" FOREIGN KEY ("instrument_id") REFERENCES "instrument"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "settlement" ADD CONSTRAINT "fk__settlement__merchant" FOREIGN KEY ("merchant_id") REFERENCES "merchant"("id") ON DELETE RESTRICT ON UPDATE CASCADE;
