-- uBudget Create.sql
-- Clean database-first schema. ItemType replaces the old Type table.

PRAGMA foreign_keys = OFF;

DROP VIEW IF EXISTS "BudgetView";
DROP VIEW IF EXISTS "AccrualLedgerView";
DROP VIEW IF EXISTS "LedgerView";
DROP VIEW IF EXISTS "WeeklyFoodYearView";
DROP VIEW IF EXISTS "YearlyExpenseView";
DROP VIEW IF EXISTS "CycleAmount";

DROP TABLE IF EXISTS "Transaction";
DROP TABLE IF EXISTS "Cycle";
DROP TABLE IF EXISTS "Member";
DROP TABLE IF EXISTS "Amount";
DROP TABLE IF EXISTS "Item";
DROP TABLE IF EXISTS "Ledger";
DROP TABLE IF EXISTS "Account";
DROP TABLE IF EXISTS "AccountType";
DROP TABLE IF EXISTS "Frequency";
DROP TABLE IF EXISTS "ItemType";
DROP TABLE IF EXISTS "Type";
DROP TABLE IF EXISTS "BudgetEntries";
DROP TABLE IF EXISTS "__EFMigrationsLock";
DROP TABLE IF EXISTS "__EFMigrationsHistory";

CREATE TABLE "ItemType"
(
    "Id"   INTEGER NOT NULL CONSTRAINT "PK_ItemType" PRIMARY KEY AUTOINCREMENT,
    "Name" TEXT NOT NULL,
    CONSTRAINT "UQ_ItemType_Name" UNIQUE ("Name")
);

CREATE TABLE "Frequency"
(
    "Id"       INTEGER NOT NULL CONSTRAINT "PK_Frequency" PRIMARY KEY AUTOINCREMENT,
    "Name"     TEXT NOT NULL,
    "Interval" INTEGER NOT NULL,
    "Unit"     TEXT NOT NULL,
    CONSTRAINT "UQ_Frequency_Name" UNIQUE ("Name"),
    CONSTRAINT "CK_Frequency_Interval" CHECK ("Interval" > 0),
    CONSTRAINT "CK_Frequency_Unit" CHECK ("Unit" IN ('Day','Week','Month','Year','Once'))
);

CREATE TABLE "Ledger"
(
    "Id"          INTEGER NOT NULL CONSTRAINT "PK_Ledger" PRIMARY KEY AUTOINCREMENT,
    "FrequencyId" INTEGER NOT NULL,
    "Name"        TEXT NOT NULL,
    "StartDate"   TEXT NOT NULL,
    "EndDate"     TEXT NULL,
    "IsActive"    INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT "FK_Ledger_Frequency" FOREIGN KEY ("FrequencyId") REFERENCES "Frequency" ("Id"),
    CONSTRAINT "UQ_Ledger_Name" UNIQUE ("Name"),
    CONSTRAINT "CK_Ledger_Dates" CHECK ("EndDate" IS NULL OR "EndDate" >= "StartDate"),
    CONSTRAINT "CK_Ledger_IsActive" CHECK ("IsActive" IN (0,1))
);

CREATE TABLE "Item"
(
    "Id"               INTEGER NOT NULL CONSTRAINT "PK_Item" PRIMARY KEY AUTOINCREMENT,
    "ItemTypeId"       INTEGER NOT NULL,
    "FrequencyId"      INTEGER NOT NULL,
    "Name"             TEXT NOT NULL,
    "Description"      TEXT NULL,
    "IsAccrual"        INTEGER NOT NULL DEFAULT 0,
    "OpeningDate"      TEXT NULL,
    "OpeningBalance"   NUMERIC NULL,
    "NextDueDate"      TEXT NULL,
    "DueFrequencyId"   INTEGER NULL,
    "IsActive"         INTEGER NOT NULL DEFAULT 1,
    CONSTRAINT "FK_Item_ItemType" FOREIGN KEY ("ItemTypeId") REFERENCES "ItemType" ("Id"),
    CONSTRAINT "FK_Item_Frequency" FOREIGN KEY ("FrequencyId") REFERENCES "Frequency" ("Id"),
    CONSTRAINT "FK_Item_DueFrequency" FOREIGN KEY ("DueFrequencyId") REFERENCES "Frequency" ("Id"),
    CONSTRAINT "UQ_Item_Name" UNIQUE ("Name"),
    CONSTRAINT "CK_Item_IsAccrual" CHECK ("IsAccrual" IN (0,1)),
    CONSTRAINT "CK_Item_Opening" CHECK
    (
        ("OpeningDate" IS NULL AND "OpeningBalance" IS NULL)
        OR ("OpeningDate" IS NOT NULL AND "OpeningBalance" IS NOT NULL)
    ),
    CONSTRAINT "CK_Item_IsActive" CHECK ("IsActive" IN (0,1))
);

CREATE TABLE "Amount"
(
    "Id"            INTEGER NOT NULL CONSTRAINT "PK_Amount" PRIMARY KEY AUTOINCREMENT,
    "ItemId"        INTEGER NOT NULL,
    "EffectiveDate" TEXT NOT NULL,
    "EndDate"       TEXT NULL,
    "Estimated"     NUMERIC NOT NULL,
    CONSTRAINT "FK_Amount_Item" FOREIGN KEY ("ItemId") REFERENCES "Item" ("Id"),
    CONSTRAINT "CK_Amount_Dates" CHECK ("EndDate" IS NULL OR "EndDate" >= "EffectiveDate"),
    CONSTRAINT "UQ_Amount_Item_EffectiveDate" UNIQUE ("ItemId","EffectiveDate")
);

CREATE TABLE "Member"
(
    "Id"        INTEGER NOT NULL CONSTRAINT "PK_Member" PRIMARY KEY AUTOINCREMENT,
    "LedgerId"  INTEGER NOT NULL,
    "ItemId"    INTEGER NOT NULL,
    "SortOrder" INTEGER NULL,
    CONSTRAINT "FK_Member_Ledger" FOREIGN KEY ("LedgerId") REFERENCES "Ledger" ("Id") ON DELETE CASCADE,
    CONSTRAINT "FK_Member_Item" FOREIGN KEY ("ItemId") REFERENCES "Item" ("Id") ON DELETE CASCADE,
    CONSTRAINT "UQ_Member_Ledger_Item" UNIQUE ("LedgerId","ItemId")
);

CREATE TABLE "Transaction"
(
    "Id"              INTEGER NOT NULL CONSTRAINT "PK_Transaction" PRIMARY KEY AUTOINCREMENT,
    "ItemId"          INTEGER NOT NULL,
    "TransactionDate" TEXT NOT NULL,
    "Amount"          NUMERIC NOT NULL,
    "Description"     TEXT NULL,
    "Note"            TEXT NULL,
    CONSTRAINT "FK_Transaction_Item" FOREIGN KEY ("ItemId") REFERENCES "Item" ("Id")
);

CREATE INDEX "IX_Ledger_FrequencyId" ON "Ledger" ("FrequencyId");
CREATE INDEX "IX_Item_ItemTypeId" ON "Item" ("ItemTypeId");
CREATE INDEX "IX_Item_FrequencyId" ON "Item" ("FrequencyId");
CREATE INDEX "IX_Item_DueFrequencyId" ON "Item" ("DueFrequencyId");
CREATE INDEX "IX_Amount_ItemId_EffectiveDate_EndDate" ON "Amount" ("ItemId","EffectiveDate","EndDate");
CREATE INDEX "IX_Member_ItemId" ON "Member" ("ItemId");
CREATE INDEX "IX_Transaction_ItemId_TransactionDate" ON "Transaction" ("ItemId","TransactionDate");

PRAGMA foreign_keys = ON;
