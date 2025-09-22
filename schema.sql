-- Represent the status for different users working at the store
CREATE TABLE "statuses" (
    "id" INTEGER,
    "type" TEXT NOT NULL,
    "name" TEXT NOT NULL,
    PRIMARY KEY("id")
);

-- Represent all of roles that are available for store's workers
CREATE TABLE "roles" (
    "id" INTEGER,
    "role" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);

-- Represent the people with access to the system as supervisors
CREATE TABLE "users" (
    "id" INTEGER,
    "first_name" TEXT NOT NULL,
    "last_name" TEXT NOT NULL,
    "email" TEXT NOT NULL UNIQUE CHECK("email" LIKE '%@%'),
    "phone" TEXT NOT NULL,
    "password_hash" TEXT NOT NULL,
    "role_id" INTEGER NOT NULL,
    "status_id" INTEGER NOT NULL,
    "register_at" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY("id"),
    FOREIGN KEY("status_id") REFERENCES "statuses"("id"),
    FOREIGN KEY("role_id") REFERENCES "roles"("id")
);

-- Represent the labor seniority of every worker
CREATE TABLE "labor_seniority" (
    "id" INTEGER,
    "user_id" INTEGER NOT NULL,
    "entry_date" NUMERIC NOT NULL,
    "exit_date" NUMERIC CHECK("exit_date" IS NULL OR "exit_date" >= "entry_date"),
    PRIMARY KEY("id"),
    FOREIGN KEY("user_id") REFERENCES "users"("id")
);

-- Represent the types of customers like people or business
CREATE TABLE "customer_types" (
    "id" INTEGER,
    "type" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);

-- Represent the customers who bought something in the store
CREATE TABLE "customers" (
    "id" INTEGER,
    "customer_type_id" INTEGER NOT NULL,
    "identifier" TEXT NOT NULL UNIQUE,
    "first_name" TEXT NOT NULL,
    "last_name" TEXT NOT NULL,
    "phone" TEXT NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("customer_type_id") REFERENCES "customer_types"("id")
);

-- Represent suppliers for the store (like factories or wholesalers)
CREATE TABLE "suppliers" (
    "id" INTEGER,
    "name" TEXT NOT NULL,
    "rif" TEXT NOT NULL UNIQUE,
    "contact_name" TEXT NOT NULL,
    "phone" TEXT NOT NULL,
    "contact_email" TEXT CHECK("contact_email" LIKE '%@%'),
    "location" TEXT NOT NULL,
    PRIMARY KEY("id")
);

-- Represents all the categories to which the products may belong
CREATE TABLE "categories" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);

-- Represent all the products that at least one time was available in the store
CREATE TABLE "products" (
    "id" INTEGER,
    "category_id" INTEGER NOT NULL,
    "description" TEXT NOT NULL,
    "sap" TEXT NOT NULL UNIQUE,
    "stock" INTEGER NOT NULL CHECK("stock" >= 0),
    "cost_cents" INTEGER NOT NULL CHECK("cost_cents" > 0),
    "price_cents" INTEGER NOT NULL CHECK("price_cents" >= 0),
    "created_at" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "by_user_id" INTEGER NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("category_id") REFERENCES "categories"("id"),
    FOREIGN KEY("by_user_id") REFERENCES "users"("id")
);

-- Represent the history of changes in costs and prices of products
CREATE TABLE "history_products_changes" (
    "id" INTEGER,
    "product_id" INTEGER NOT NULL,
    "change_type" TEXT NOT NULL CHECK("change_type" IN('cost', 'price')),
    "old_value_cents" INTEGER NOT NULL CHECK("old_value_cents" >= 0),
    "new_value_cents" INTEGER NOT NULL CHECK("new_value_cents" >= 0),
    "changed_at" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "by_user_id" INTEGER,
    PRIMARY KEY("id"),
    FOREIGN KEY("product_id") REFERENCES "products"("id"),
    FOREIGN KEY("by_user_id") REFERENCES "users"("id")
);

-- Represents all the currencies accepted in the store
CREATE TABLE "currencies" (
    "id" INTEGER,
    "code" TEXT NOT NULL UNIQUE,
    "name" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);

-- Represent the exchange rates between two currencies
CREATE TABLE "exchange_rates" (
    "id" INTEGER,
    "date" NUMERIC NOT NULL,
    "from_currency_id" INTEGER NOT NULL CHECK("from_currency_id" != "to_currency_id"),
    "to_currency_id" INTEGER NOT NULL,
    "rate" REAL NOT NULL CHECK("rate" > 0),
    PRIMARY KEY("id"),
    FOREIGN KEY("from_currency_id") REFERENCES "currencies"("id"),
    FOREIGN KEY("to_currency_id") REFERENCES "currencies"("id")
);

-- Represent all banks available
CREATE TABLE "banks" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);

-- Represent the types of store's bank accounts
CREATE TABLE "account_types" (
    "id" INTEGER,
    "account_type" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);

-- Represent all accounts available to receive the payments
CREATE TABLE "bank_accounts" (
    "id" INTEGER,
    "bank_id" INTEGER NOT NULL,
    "account_type_id" INTEGER NOT NULL,
    "account_number" TEXT NOT NULL UNIQUE,
    "currency_id" INTEGER NOT NULL,
    "account_holder" TEXT NOT NULL,
    "status_id" INTEGER NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("bank_id") REFERENCES "banks"("id"),
    FOREIGN KEY("account_type_id") REFERENCES "account_types"("id"),
    FOREIGN KEY("currency_id") REFERENCES "currencies"("id"),
    FOREIGN KEY("status_id") REFERENCES "statuses"("id")
);

-- Represent all payment methods that are available in the store
CREATE TABLE "payment_methods" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    "bank_account_id" INTEGER NOT NULL,
    "status_id" INTEGER NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("bank_account_id") REFERENCES "bank_accounts"("id"),
    FOREIGN KEY("status_id") REFERENCES "statuses"("id")
);

-- Represent the invoices generated by customers purchases
CREATE TABLE "invoices" (
    "id" INTEGER,
    "number" TEXT NOT NULL UNIQUE,
    "customer_id" INTEGER NOT NULL,
    "user_id" INTEGER NOT NULL,
    "created_at" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "status_id" INTEGER NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("customer_id") REFERENCES "customers"("id"),
    FOREIGN KEY("user_id") REFERENCES "users"("id"),
    FOREIGN KEY("status_id") REFERENCES "statuses"("id")
);

-- Represent the sales made for seller (detail of invoices)
CREATE TABLE "sales" (
    "id" INTEGER,
    "invoice_id" INTEGER NOT NULL,
    "product_id" INTEGER NOT NULL,
    "quantity" INTEGER NOT NULL CHECK("quantity" > 0),
    "price_cents" INTEGER NOT NULL CHECK("price_cents" >= 0),
    PRIMARY KEY("id"),
    FOREIGN KEY("invoice_id") REFERENCES "invoices"("id"),
    FOREIGN KEY("product_id") REFERENCES "products"("id")
);

-- Represent the inventory purchases to suppliers
CREATE TABLE "purchases" (
    "id" INTEGER,
    "supplier_id" INTEGER NOT NULL,
    "user_id" INTEGER NOT NULL,
    "invoice_number" TEXT NOT NULL UNIQUE,
    "created_at" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY("id"),
    FOREIGN KEY("supplier_id") REFERENCES "suppliers"("id"),
    FOREIGN KEY("user_id") REFERENCES "users"("id")
);

-- Represent the detail of any inventory purchases to suppliers
CREATE TABLE "purchase_detail" (
    "id" INTEGER,
    "purchase_id" INTEGER NOT NULL,
    "category_id" INTEGER NOT NULL,
    "description" TEXT NOT NULL,
    "sap" TEXT NOT NULL,
    "quantity" INTEGER NOT NULL CHECK("quantity" > 0),
    "cost_cents" INTEGER NOT NULL CHECK("cost_cents" > 0),
    "price_cents" INTEGER NOT NULL CHECK("price_cents" > 0),
    PRIMARY KEY("id"),
    FOREIGN KEY("purchase_id") REFERENCES "purchases"("id"),
    FOREIGN KEY("category_id") REFERENCES "categories"("id")
);

-- Represent all transactions that can be performed
CREATE TABLE "transaction_types" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    PRIMARY KEY("id")
);

-- Represent all money transactions (payments or expenses) in the store's bank accounts
CREATE TABLE "transactions" (
    "id" INTEGER,
    "invoice_id" INTEGER,
    "method_id" INTEGER NOT NULL,
    "transaction_type_id" INTEGER NOT NULL,
    "reference" TEXT NOT NULL,
    "amount_cents" INTEGER NOT NULL CHECK("amount_cents" > 0),
    "concept" TEXT,
    "created_at" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "by_user_id" INTEGER NOT NULL,
    PRIMARY KEY("id"),
    FOREIGN KEY("invoice_id") REFERENCES "invoices"("id"),
    FOREIGN KEY("method_id") REFERENCES "payment_methods"("id"),
    FOREIGN KEY("transaction_type_id") REFERENCES "transaction_types"("id"),
    FOREIGN KEY("by_user_id") REFERENCES "users"("id")
);

-------------------------------------
-- Indexes to speed common researches
-------------------------------------
CREATE INDEX "product_description_index" ON "products" ("description");
CREATE INDEX "currencies_pair_index" ON "exchange_rates" ("from_currency_id", "to_currency_id");
CREATE INDEX "invoice_customer_index" ON "invoices" ("customer_id");
CREATE INDEX "invoice_date_index" ON "invoices" ("created_at");
CREATE INDEX "sales_invoices_products_index" ON "sales" ("invoice_id", "product_id");
CREATE INDEX "transactions_reference_index" ON "transactions"("reference");
CREATE INDEX "transactions_date_index" ON "transactions"("created_at");

---------------------------------
-- Views to create virtual tables
---------------------------------

-- Represent the total amount on sales
CREATE VIEW "sales_total" AS
SELECT "sales"."invoice_id",
    SUM("sales"."quantity" * "sales"."price_cents") AS "total"
FROM "sales"
GROUP BY "sales"."invoice_id";

-- Represent the total amount for each invoice
CREATE VIEW "invoice_total" AS
SELECT "invoices"."number" AS "number",
    "sales_total"."total" AS "total"
FROM "invoices"
JOIN "sales_total" ON "invoices"."id" = "sales_total"."invoice_id";

-- Represents the total amount purchased by a single customer
CREATE VIEW "customer_balance" AS
SELECT "customers"."id",
    "customers"."identifier",
    "customers"."first_name",
    "customers"."last_name",
    SUM("sales_total"."total") AS "total"
FROM "customers"
JOIN "invoices" ON "customers"."id" = "invoices"."customer_id"
JOIN "sales_total" ON "invoices"."id" = "sales_total"."invoice_id"
GROUP BY "customers"."id","customers"."identifier","customers"."first_name", "customers"."last_name";

-- Represent the total debt for each invoice
CREATE VIEW "invoices_debt" AS
SELECT "invoices"."id",
    "sales_total"."total" - COALESCE(SUM("transactions"."amount_cents"), 0) AS "debt"
FROM "invoices"
JOIN "sales_total" ON "invoices"."id" = "sales_total"."invoice_id"
LEFT JOIN "transactions" ON "invoices"."id" = "transactions"."invoice_id" AND "transactions"."transaction_type_id" = (SELECT "id" FROM "transaction_types" WHERE "name"='payments')
GROUP BY "invoices"."id", "sales_total"."total";

-- Represent the total amount for each purchase
CREATE VIEW "purchase_total" AS
SELECT "purchases"."invoice_number" AS "invoice_number",
    SUM(("purchase_detail"."quantity" * "purchase_detail"."price_cents")) AS "total"
FROM "purchases"
JOIN "purchase_detail" ON "purchases"."id" = "purchase_detail"."purchase_id"
GROUP BY "purchases"."id";

-- Represent the products that actually available in the store
CREATE VIEW "stock_available" AS
SELECT "sap",
    "description",
    "stock",
    "price_cents"
FROM "products"
WHERE "stock" > 0;

-- Represent a list of the bestsellers products
CREATE VIEW "ranking_products" AS
SELECT "products"."sap",
    "products"."description",
    SUM("sales"."quantity") AS "total_quantity",
    SUM(("sales"."quantity" * "sales"."price_cents")) AS "sub_total"
FROM "products"
JOIN "sales" ON "products"."id" = "sales"."product_id"
GROUP BY "products"."id", "products"."sap", "products"."description"
ORDER BY "total_quantity" DESC;

-- Represent the balance of payments for each bank account
CREATE VIEW "bank_account_payments_balance" AS
SELECT "transactions"."bank_account_id",
    COALESCE(SUM("transactions"."amount_cents"), 0) AS "balance"
FROM "transactions"
WHERE "transaction_type_id" = (SELECT "id" FROM "transaction_types" WHERE "name" = 'payments')
GROUP BY "bank_account_id";

-- Represent the balance of expenses for each bank account
CREATE VIEW "bank_account_expenses_balance" AS
SELECT "transactions"."bank_account_id",
    COALESCE(SUM("transactions"."amount_cents"), 0) AS "balance"
FROM "transactions"
JOIN "transaction_types" ON "transactions"."transaction_type_id" = "transaction_types"."id"
WHERE "transaction_types"."name" IN ('salaries', 'purchases', 'taxes')
GROUP BY "bank_account_id";

----------------------------------
-- triggers to automate some tasks
----------------------------------

-- Prevent the changes on sales, guarantee the immutability
CREATE TRIGGER "block_update_sales"
BEFORE UPDATE ON "sales"
BEGIN
    SELECT RAISE(ABORT, 'sales rows are inmutable, delete and reinsert');
END;

-- Restore stock after delete sales
CREATE TRIGGER "revert_stock_on_sales_delete"
AFTER DELETE ON "sales"
BEGIN
    UPDATE "products" SET "stock" = "stock" + OLD."quantity"
    WHERE "id" = OLD."product_id";
END;

-- Check transaction_type if it is payment
CREATE TRIGGER "check_transaction_type"
BEFORE INSERT ON "transactions"
FOR EACH ROW
WHEN NEW."transaction_type_id" = (SELECT "id" FROM "transaction_types" WHERE "name" = 'payments')
    AND NEW."invoice_id" IS NULL
BEGIN
    SELECT RAISE(ABORT, 'payments must reference an invoice');
END;

-- Check stock before insert on sales
CREATE TRIGGER "check_stock"
BEFORE INSERT ON "sales"
FOR EACH ROW
WHEN NEW."quantity" > (SELECT "stock" FROM "products" WHERE "id" = NEW."product_id")
BEGIN
    SELECT RAISE(ABORT, 'insufficient stock');
END;

-- Update stock after sales
CREATE TRIGGER "update_stock_after_sales"
AFTER INSERT ON "sales"
FOR EACH ROW
BEGIN
    UPDATE "products" SET "stock" = "stock" - NEW."quantity"
    WHERE "id" = NEW."product_id";
END;

-- Record cost changes over time
CREATE TRIGGER "register_history_cost_changes"
AFTER UPDATE OF "cost_cents" ON "products"
FOR EACH ROW
WHEN NEW."cost_cents" != OLD."cost_cents"
BEGIN
    INSERT INTO "history_products_changes" ("product_id", "change_type", "old_value_cents", "new_value_cents", "by_user_id")
    VALUES (OLD."id", 'cost', OLD."cost_cents", NEW."cost_cents", NULL); -- The “by_user_id” column will be managed by the application logic.
END;

-- Record price changes over time
CREATE TRIGGER "register_history_price_changes"
AFTER UPDATE OF "price_cents" ON "products"
FOR EACH ROW
WHEN NEW."price_cents" != OLD."price_cents"
BEGIN
    INSERT INTO "history_products_changes" ("product_id", "change_type", "old_value_cents", "new_value_cents", "by_user_id")
    VALUES (OLD."id", 'price', OLD."price_cents", NEW."price_cents", NULL); -- The “by_user_id” column will be managed by the application logic.
END;