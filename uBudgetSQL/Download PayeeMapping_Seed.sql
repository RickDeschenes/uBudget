-- uBudget PayeeMapping seed data
-- SQLite
-- Assumes Category and PayeeMapping tables already exist.
-- PayeePattern values are intended for case-insensitive contains/prefix matching.

BEGIN TRANSACTION;

-- Walmart purchases default to Weekly Food; transaction-level category may override.
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Wal-mart', 'Walmart', CategoryId FROM Category WHERE Name = 'Weekly Food';

-- Walmart credits/returns are Refunds, not ordinary income.
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Return Authorized Walmart.com', 'Walmart', CategoryId FROM Category WHERE Name = 'Refund';

-- Dining
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Domino''s Pizza', 'Domino''s', CategoryId FROM Category WHERE Name = 'Restaurants';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Grubhub', 'Grubhub', CategoryId FROM Category WHERE Name = 'Restaurants';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Doordash.com', 'DoorDash', CategoryId FROM Category WHERE Name = 'Restaurants';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Purchase Dd *doordash', 'DoorDash', CategoryId FROM Category WHERE Name = 'Restaurants';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Dunkin Donuts', 'Dunkin Donuts', CategoryId FROM Category WHERE Name = 'Coffee Shops';

-- Utilities
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'At&t', 'AT&T', CategoryId FROM Category WHERE Name = 'Mobile Phone';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'City Of Bentonville', 'City of Bentonville', CategoryId FROM Category WHERE Name = 'Gas & Electric';

-- Rent
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Waltoncrossingap', 'Walton Crossing', CategoryId FROM Category WHERE Name = 'Rent';

-- Vehicle insurance
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'United Fin Cas Ins Prem', 'Progressive', CategoryId FROM Category WHERE Name = 'Car Insurance';

-- Shopping / Entertainment
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Amazon', 'Amazon', CategoryId FROM Category WHERE Name = 'Shopping' AND ParentCategoryId IS NULL;

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Prime', 'Amazon Prime', CategoryId FROM Category WHERE Name = 'Home Supplies';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Fandango', 'Fandango', CategoryId FROM Category WHERE Name = 'Entertainment' AND ParentCategoryId IS NULL;

-- Quicken follows the reviewed workbook category.
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Quicken', 'Quicken', CategoryId FROM Category WHERE Name = 'Subscription';

-- Bank/service fees
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Monthly Service Fee', 'Wells Fargo Service Fee', CategoryId FROM Category WHERE Name = 'Service Fee';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Non-wells Fargo Atm Transaction Fee', 'Wells Fargo ATM Fee', CategoryId FROM Category WHERE Name = 'ATM Fee';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Usps', 'USPS', CategoryId FROM Category WHERE Name = 'Service Fee';

-- Credit card payments
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Capital One Mobile Payment', 'Capital One', CategoryId FROM Category WHERE Name = 'Credit Card Payment';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Capital One Online Payment', 'Capital One', CategoryId FROM Category WHERE Name = 'Credit Card Payment';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Chase Credit Crd Epay', 'Chase', CategoryId FROM Category WHERE Name = 'Credit Card Payment';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Onepay Cashrewrd', 'OnePay', CategoryId FROM Category WHERE Name = 'Credit Card Payment';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Wf Credit Card Auto Pay', 'Wells Fargo Visa', CategoryId FROM Category WHERE Name = 'Credit Card Payment';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Wells Fargo', 'Wells Fargo Visa', CategoryId FROM Category WHERE Name = 'Credit Card Payment';

-- Transfers
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Venmo', 'Venmo', CategoryId FROM Category WHERE Name = 'Transfer';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Zelle From Ester Deschenes', 'Zelle Transfer', CategoryId FROM Category WHERE Name = 'Transfer';

-- Income
INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Adws Ui Benefit', 'ADWS UI Benefit', CategoryId FROM Category WHERE Name = 'Unemployment';

INSERT OR IGNORE INTO PayeeMapping (PayeePattern, PayeeName, CategoryId)
SELECT 'Mobile Deposit : Ref Number :', 'Mobile Deposit', CategoryId
FROM Category WHERE Name = 'Personal Income' AND ParentCategoryId IS NULL;

-- Deliberately not seeded yet because their reviewed category/payee identity is uncertain:
-- 001 Debtorcc Inc...
-- On 10/30 Angel Www.angel.com...
-- On 10/06 Bv *beenverified...
-- Non-Wf ATM Withdrawal...
-- Www.mureka.ai...
-- Playon Www.playon.tv...
-- Venmo Cashout Richard (needs distinction from generic Venmo transfer matching)
-- Walmart.com positive credit (use transaction/refund detection rather than generic Walmart purchase rule)

COMMIT;
