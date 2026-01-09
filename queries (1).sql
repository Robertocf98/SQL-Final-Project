-- Add a new portfolio
INSERT INTO "portfolios" ("name")
VALUES ('Portfolio 2025');

-- Add a new stock
INSERT INTO "stocks" ("name","symbol","sector")
VALUES ('NVIDIA','NVDA','Technology');

-- Add the closing price of a stock
INSERT INTO "prices" ("stock_id","price","date")
VALUES (
    (SELECT "id" FROM "stocks" WHERE "symbol" = 'NVDA'),
    188.65, -- Price
    '2025-10-14' -- Date
);

-- Add a buy transaction
INSERT INTO "transactions" ("portfolio_id","stock_id","type","quantity","price","date")
VALUES (
    (SELECT "id" FROM "portfolios" WHERE "name" = 'Portfolio 2025'),
    (SELECT "id" FROM "stocks" WHERE "name" = 'NVIDIA'),
    'BUY', -- Type
    100, -- Quantity
    (SELECT "price" FROM "prices" WHERE "stock_id" = (SELECT "id" FROM "stocks" WHERE "name" = 'NVIDIA') AND "date" = '09-24-2025'), -- Price
    '09-24-2025' -- Date
);

-- Add a sell transaction
INSERT INTO "transactions" ("portfolio_id","stock_id","type","quantity","price","date")
VALUES (
    (SELECT "id" FROM "portfolios" WHERE "name" = 'Portfolio 2025'),
    (SELECT "id" FROM "stocks" WHERE "name" = 'NVIDIA'),
    'SELL', -- Type
    50, -- Quantity
    (SELECT "price" FROM "prices" WHERE "stock_id" = (SELECT "id" FROM "stocks" WHERE "name" = 'NVIDIA') AND "date" = '10-09-2025'), -- Price
    '10-09-2025' -- Date
);

-- View all the transactions (SELECT * FROM "view_transactions";)
SELECT "id","portfolios"."name" AS "Portfolio","stocks"."name" AS "Stock","symbol","sector","type","quantity","price","date"
FROM "transactions"
JOIN "stocks" ON "transactions"."stock_id" = "stocks"."id"
JOIN "portfolios" ON "transactions"."portfolio_id" = "portfolios"."id"
ORDER BY "date" DESC;

-- View historical prices of a stock (SELECT * FROM "view_prices";)
SELECT "date","price" FROM "prices"
WHERE "stock_id" = (
    SELECT "id" FROM "stocks"
    WHERE "symbol" = 'GOOG'
)
ORDER BY "date" DESC;

-- View positions (SELECT * FROM "view_positions";)
SELECT "portfolios"."name" AS "Portfolio","stocks"."name" AS "Stock","symbol","sector","positions"."quantity", ROUND("average_cost", 2) AS "Average cost"
FROM "positions"
JOIN "stocks" ON "positions"."stock_id" = "stocks"."id"
JOIN "portfolios" ON "positions"."portfolio_id" = "portfolios"."id"
ORDER BY "portfolios"."name","stock"."name","symbol" ASC;

-- View unrealized gains/losses
SELECT "stocks"."symbol",
       "positions"."quantity",
       "positions"."average_cost",
       "prices"."price",
       ROUND(("prices"."price" - "positions"."average_cost") * "positions"."quantity", 2) AS "Unrealized Gains/Losses"
FROM "positions"
JOIN "stocks" ON "positions"."stock_id" = "stocks"."id"
JOIN "prices" ON "stocks"."id" = "prices"."stock_id"
WHERE "portfolio_id" = (
    SELECT "id" FROM "portfolios"
    WHERE "name" = 'Portfolio 2025' AND "date" = (
        SELECT MAX("date")
        FROM "prices"
        WHERE "stock_id" = "stocks"."id"
    )
);

-- View total value of a portfolio
SELECT * FROM "summary";

-- Update price of a stock
UPDATE "prices"
SET "price" = 188.34
WHERE "stock_id" = (
    SELECT "id" FROM "stocks"
    WHERE "symbol" = 'AMD'
    AND "date" = '2025-10-17'
);
