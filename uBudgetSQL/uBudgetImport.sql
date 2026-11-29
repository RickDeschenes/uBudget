-- uBudget Import.sql
-- Corrected for ItemType schema.
-- Imports definitions and effective-dated values; calculated budget rows are not transactions.

DELETE FROM "Transaction";
DELETE FROM "Member";
DELETE FROM "Amount";
DELETE FROM "Item";
DELETE FROM "Ledger";
DELETE FROM "Frequency";
DELETE FROM "ItemType";

INSERT INTO "ItemType" ("Name") VALUES
('Carryover'),('Income'),('Expense'),('Food'),('Fund'),('Debt'),('Credit Card');

INSERT INTO "Frequency" ("Name","Interval","Unit") VALUES
('Weekly',1,'Week'),('Monthly',1,'Month'),('Quarterly',3,'Month'),('Yearly',1,'Year'),('Once',1,'Once');

INSERT INTO "Ledger" ("FrequencyId","Name","StartDate")
SELECT "Id",'Monthly Expenses','2027-01-01' FROM "Frequency" WHERE "Name"='Monthly';
INSERT INTO "Ledger" ("FrequencyId","Name","StartDate") SELECT "Id",'Weekly Food','2027-01-01' FROM "Frequency" WHERE "Name"='Weekly';
INSERT INTO "Ledger" ("FrequencyId","Name","StartDate") SELECT "Id",'Savings & Funds','2027-01-01' FROM "Frequency" WHERE "Name"='Monthly';
INSERT INTO "Ledger" ("FrequencyId","Name","StartDate") SELECT "Id",'Vehicle','2027-01-01' FROM "Frequency" WHERE "Name"='Monthly';
INSERT INTO "Ledger" ("FrequencyId","Name","StartDate") SELECT "Id",'Family Debt','2027-01-01' FROM "Frequency" WHERE "Name"='Monthly';
INSERT INTO "Ledger" ("FrequencyId","Name","StartDate") SELECT "Id",'Credit Cards','2027-01-01' FROM "Frequency" WHERE "Name"='Monthly';
INSERT INTO "Ledger" ("FrequencyId","Name","StartDate") SELECT "Id",'Income','2027-01-01' FROM "Frequency" WHERE "Name"='Monthly';

-- Stable non-accrual items.
INSERT INTO "Item" ("ItemTypeId","FrequencyId","Name","Description","NextDueDate","DueFrequencyId")
SELECT it."Id",f."Id",v.Name,v.Description,v.NextDueDate,f."Id"
FROM "ItemType" it,"Frequency" f
JOIN (SELECT 'Expense' T,'Monthly' F,'Rent' Name,'Walton Crossing Rent' Description,'2027-01-04' NextDueDate
UNION ALL SELECT 'Expense','Monthly','Utilities','Electric and Garbage','2027-01-05'
UNION ALL SELECT 'Expense','Monthly','Phone & Internet','Your phone plan','2027-01-25'
UNION ALL SELECT 'Expense','Monthly','Semaglutide','Monthly installment','2027-01-31'
UNION ALL SELECT 'Expense','Monthly','Streaming','Streaming services','2027-01-31'
UNION ALL SELECT 'Expense','Monthly','Gas','Minimal driving','2027-01-31'
UNION ALL SELECT 'Expense','Monthly','Healthcare','Christian Healthcare','2027-01-31'
UNION ALL SELECT 'Expense','Monthly','Misc. Expense','Miscellaneous expenses','2027-01-31'
UNION ALL SELECT 'Food','Weekly','Weekly Food','Weekly food purchases','2027-01-06'
UNION ALL SELECT 'Income','Monthly','SSI Income','Monthly Social Security income','2027-01-27'
UNION ALL SELECT 'Income','Weekly','ADWS UI Benefit','Unemployment benefit','2027-01-05') v
WHERE it."Name"=v.T AND f."Name"=v.F;

-- Opening budget position.
INSERT INTO "Item" ("ItemTypeId","FrequencyId","Name","Description","NextDueDate","DueFrequencyId")
SELECT it."Id",f."Id",'Balance Forward','Prior month ending balance','2026-12-31',f."Id"
FROM "ItemType" it,"Frequency" f WHERE it."Name"='Carryover' AND f."Name"='Once';

-- Accrual/fund items.
INSERT INTO "Item" ("ItemTypeId","FrequencyId","Name","Description","IsAccrual","OpeningDate","OpeningBalance")
SELECT it."Id",f."Id",v.Name,v.Description,1,'2026-12-31',v.Opening
FROM "ItemType" it,"Frequency" f
JOIN (SELECT 'Grandkids Fund' Name,'Grandkids Fund' Description,0.0 Opening
UNION ALL SELECT 'Savings','Savings',0
UNION ALL SELECT 'Walmart+ Renewal','Walmart+ renewal reserve',0
UNION ALL SELECT 'MS 365 Renewal','Microsoft 365 renewal reserve',0
UNION ALL SELECT 'FRDM+','Freedom+ renewal reserve',10
UNION ALL SELECT 'Quicken Simplifi','Quicken Simplifi renewal reserve',0
UNION ALL SELECT 'Tires','Vehicle tires',0
UNION ALL SELECT 'General Maintenance','Vehicle general maintenance',0
UNION ALL SELECT 'Registration & Taxes','Vehicle registration and taxes',13
UNION ALL SELECT 'Vehicle Insurance','Vehicle insurance reserve',58.82) v
WHERE it."Name"='Fund' AND f."Name"='Monthly';

-- Family debts.
INSERT INTO "Item" ("ItemTypeId","FrequencyId","Name","Description","IsAccrual","OpeningDate","OpeningBalance")
SELECT it."Id",f."Id",v.Name,v.Description,1,'2026-12-31',v.Opening
FROM "ItemType" it,"Frequency" f
JOIN (SELECT 'Dan Debt' Name,'Family debt: Dan' Description,600.0 Opening
UNION ALL SELECT 'Nathan Debt','Family debt: Nathan',400
UNION ALL SELECT 'Elisabeth Debt','Family debt: Elisabeth',2000
UNION ALL SELECT 'Amy Debt','Family debt: Amy',6000) v
WHERE it."Name"='Debt' AND f."Name"='Monthly';

-- Credit cards are budget Items only.
INSERT INTO "Item" ("ItemTypeId","FrequencyId","Name","Description","DueFrequencyId")
SELECT it."Id",f."Id",v.Name,'Credit-card payment',f."Id"
FROM "ItemType" it,"Frequency" f
JOIN (SELECT 'OnePay 2890' Name UNION ALL SELECT 'Wells Fargo 4293' UNION ALL SELECT 'Quicksilver 1545' UNION ALL SELECT 'Freedom 9967' UNION ALL SELECT 'Prime 0959') v
WHERE it."Name"='Credit Card' AND f."Name"='Monthly';

-- Effective-dated amounts.
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2026-12-31','2026-12-31',1633.86 FROM "Item" WHERE "Name"='Balance Forward';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,1074.41 FROM "Item" WHERE "Name"='Rent';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,107 FROM "Item" WHERE "Name"='Utilities';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,92.55 FROM "Item" WHERE "Name"='Phone & Internet';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01','2027-01-31',597 FROM "Item" WHERE "Name"='Semaglutide';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-02-01','2027-03-31',298.5 FROM "Item" WHERE "Name"='Semaglutide';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-04-01',NULL,199 FROM "Item" WHERE "Name"='Semaglutide';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,25 FROM "Item" WHERE "Name"='Streaming';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,0 FROM "Item" WHERE "Name" IN ('Gas','Misc. Expense','Savings','Tires','General Maintenance','Nathan Debt','Elisabeth Debt','Amy Debt');
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01','2027-03-31',0 FROM "Item" WHERE "Name"='Healthcare';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-04-01',NULL,111.55 FROM "Item" WHERE "Name"='Healthcare';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,100 FROM "Item" WHERE "Name"='Weekly Food';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,2544.42 FROM "Item" WHERE "Name"='SSI Income';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01','2027-01-19',451 FROM "Item" WHERE "Name"='ADWS UI Benefit';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01','2028-12-31',46.67 FROM "Item" WHERE "Name"='Grandkids Fund';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2029-01-01',NULL,22.5 FROM "Item" WHERE "Name"='Grandkids Fund';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,26 FROM "Item" WHERE "Name"='Walmart+ Renewal';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,14.4 FROM "Item" WHERE "Name"='MS 365 Renewal';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01','2027-04-30',30 FROM "Item" WHERE "Name"='FRDM+';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-05-01',NULL,10 FROM "Item" WHERE "Name"='FRDM+';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,6.99 FROM "Item" WHERE "Name"='Quicken Simplifi';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,13 FROM "Item" WHERE "Name"='Registration & Taxes';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,58.82 FROM "Item" WHERE "Name"='Vehicle Insurance';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01','2027-05-31',0 FROM "Item" WHERE "Name"='Dan Debt';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-06-01',NULL,400 FROM "Item" WHERE "Name"='Dan Debt';
INSERT INTO "Amount" ("ItemId","EffectiveDate","EndDate","Estimated") SELECT "Id",'2027-01-01',NULL,0 FROM "Item" WHERE "Name" IN ('OnePay 2890','Wells Fargo 4293','Quicksilver 1545','Freedom 9967','Prime 0959');

-- Ledger membership.
INSERT INTO "Member" ("LedgerId","ItemId","SortOrder") SELECT l."Id",i."Id",10 FROM "Ledger" l,"Item" i WHERE l."Name"='Weekly Food' AND i."Name"='Weekly Food';
INSERT INTO "Member" ("LedgerId","ItemId","SortOrder") SELECT l."Id",i."Id",CASE i."Name" WHEN 'Rent' THEN 10 WHEN 'Utilities' THEN 20 WHEN 'Phone & Internet' THEN 30 WHEN 'Semaglutide' THEN 40 WHEN 'Streaming' THEN 50 WHEN 'Gas' THEN 60 WHEN 'Healthcare' THEN 70 WHEN 'Misc. Expense' THEN 80 END FROM "Ledger" l JOIN "Item" i ON i."Name" IN ('Rent','Utilities','Phone & Internet','Semaglutide','Streaming','Gas','Healthcare','Misc. Expense') WHERE l."Name"='Monthly Expenses';
INSERT INTO "Member" ("LedgerId","ItemId","SortOrder") SELECT l."Id",i."Id",CASE i."Name" WHEN 'Grandkids Fund' THEN 10 WHEN 'Savings' THEN 20 WHEN 'Walmart+ Renewal' THEN 30 WHEN 'MS 365 Renewal' THEN 40 WHEN 'FRDM+' THEN 50 WHEN 'Quicken Simplifi' THEN 60 END FROM "Ledger" l JOIN "Item" i ON i."Name" IN ('Grandkids Fund','Savings','Walmart+ Renewal','MS 365 Renewal','FRDM+','Quicken Simplifi') WHERE l."Name"='Savings & Funds';
INSERT INTO "Member" ("LedgerId","ItemId","SortOrder") SELECT l."Id",i."Id",CASE i."Name" WHEN 'Tires' THEN 10 WHEN 'General Maintenance' THEN 20 WHEN 'Registration & Taxes' THEN 30 WHEN 'Vehicle Insurance' THEN 40 END FROM "Ledger" l JOIN "Item" i ON i."Name" IN ('Tires','General Maintenance','Registration & Taxes','Vehicle Insurance') WHERE l."Name"='Vehicle';
INSERT INTO "Member" ("LedgerId","ItemId","SortOrder") SELECT l."Id",i."Id",CASE i."Name" WHEN 'Dan Debt' THEN 10 WHEN 'Nathan Debt' THEN 20 WHEN 'Elisabeth Debt' THEN 30 WHEN 'Amy Debt' THEN 40 END FROM "Ledger" l JOIN "Item" i ON i."Name" IN ('Dan Debt','Nathan Debt','Elisabeth Debt','Amy Debt') WHERE l."Name"='Family Debt';
INSERT INTO "Member" ("LedgerId","ItemId","SortOrder") SELECT l."Id",i."Id",CASE i."Name" WHEN 'OnePay 2890' THEN 10 WHEN 'Wells Fargo 4293' THEN 20 WHEN 'Quicksilver 1545' THEN 30 WHEN 'Freedom 9967' THEN 40 WHEN 'Prime 0959' THEN 50 END FROM "Ledger" l JOIN "Item" i ON i."Name" IN ('OnePay 2890','Wells Fargo 4293','Quicksilver 1545','Freedom 9967','Prime 0959') WHERE l."Name"='Credit Cards';
INSERT INTO "Member" ("LedgerId","ItemId","SortOrder") SELECT l."Id",i."Id",CASE i."Name" WHEN 'SSI Income' THEN 10 WHEN 'ADWS UI Benefit' THEN 20 END FROM "Ledger" l JOIN "Item" i ON i."Name" IN ('SSI Income','ADWS UI Benefit') WHERE l."Name"='Income';

-- Only explicit actuals become Transactions.
INSERT INTO "Transaction" ("ItemId","TransactionDate","Amount","Description","Note") SELECT "Id",'2027-01-01',102.61,'Electric and Garbage','Imported Actual from Monthly Expenses Ledger' FROM "Item" WHERE "Name"='Utilities';
