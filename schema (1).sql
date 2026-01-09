-- Table Schema

-- 1. Portfolios: Represents the group of investments in stocks
CREATE TABLE "portfolios" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    "creation" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id")
);

-- 2. Stocks: Contains the information of the stock
CREATE TABLE "stocks" (
    "id" INTEGER,
    "name" TEXT NOT NULL UNIQUE,
    "symbol" TEXT NOT NULL UNIQUE,
    "sector" TEXT NOT NULL,
    PRIMARY KEY ("id")
);

-- 3. Positions: Represents the current summary of transactions of stocks
CREATE TABLE "positions" (
    "id" INTEGER,
    "portfolio_id" INTEGER,
    "stock_id" INTEGER,
    "quantity" INTEGER NOT NULL DEFAULT 0,
    "average_cost" NUMERIC NOT NULL DEFAULT 0,
    PRIMARY KEY ("id"),
    UNIQUE ("portfolio_id", "stock_id"),
    FOREIGN KEY ("portfolio_id") REFERENCES "portfolios"("id"),
    FOREIGN KEY ("stock_id") REFERENCES "stocks"("id")
);

-- 4. Transactions: Represents the stock transactions made by the user like buying or selling shares
CREATE TABLE "transactions" (
    "id" INTEGER,
    "portfolio_id" INTEGER,
    "stock_id" INTEGER,
    "type" TEXT NOT NULL CHECK ("type" IN ('BUY','SELL')),
    "quantity" INTEGER NOT NULL CHECK ("quantity" > 0),
    "price" NUMERIC NOT NULL CHECK ("price" > 0),
    "date" NUMERIC NOT NULL DEFAULT CURRENT_TIMESTAMP,
    PRIMARY KEY ("id"),
    FOREIGN KEY ("portfolio_id") REFERENCES "portfolios"("id"),
    FOREIGN KEY ("stock_id") REFERENCES "stocks"("id")
);

-- 5. Prices: Represents the historic closing prices of a stock by date
CREATE TABLE "prices" (
    "id" INTEGER,
    "stock_id" INTEGER,
    "price" NUMERIC NOT NULL CHECK ("price" > 0),
    "date" NUMERIC NOT NULL,
    PRIMARY KEY ("id"),
    FOREIGN KEY ("stock_id") REFERENCES "stocks"("id")
);


-- Index Schema

CREATE INDEX "portfolios_name" ON "portfolios"("name"); -- Portfolios index created to optimize search by name
CREATE INDEX "stocks_search" ON "stocks"("name","symbol"); -- Stocks index created to optimize search by name and symbol
CREATE INDEX "transactions_search" ON "transactions"("portfolio_id","stock_id"); -- Transactions index created to optimize search by portfolio and stock
CREATE INDEX "prices_stock" ON "prices"("stock_id","date"); -- Prices index created to optimize search by stock and date
CREATE INDEX "positions_search" ON "positions"("portfolio_id","stock_id"); -- Positions index created to optimize search by portfolio and stock

-- Views Schema

-- View prices
CREATE VIEW "view_prices" AS
SELECT
    "stocks"."name" AS "Stock",
    "stocks"."symbol",
    "stocks"."sector",
    "prices"."date",
    "prices"."price"
FROM "prices"
JOIN "stocks" ON "stocks"."id" = "prices"."stock_id"
ORDER BY "stocks"."name", "prices"."date" DESC;

-- View the latest price of stocks
CREATE VIEW "last_price" AS
SELECT
    "stocks"."id",
    "stocks"."symbol",
    "stocks"."name" AS "Stock",
    "stocks"."sector",
    "prices"."price",
    "prices"."date" AS "Last price"
FROM "stocks"
JOIN "prices" ON "prices"."stock_id" = "stocks"."id"
WHERE "prices"."date" = (
    SELECT MAX("prices"."date")
    FROM "prices"
    WHERE "prices"."stock_id" = "stocks"."id"
);

-- View all the transactions
CREATE VIEW "view_transactions" AS
SELECT "transactions"."id","portfolios"."name" AS "Portfolio","stocks"."name" AS "Stock","symbol","sector","type","quantity","price","date"
FROM "transactions"
JOIN "stocks" ON "transactions"."stock_id" = "stocks"."id"
JOIN "portfolios" ON "transactions"."portfolio_id" = "portfolios"."id"
ORDER BY "date" DESC;

-- View positions
CREATE VIEW "view_positions" AS
SELECT "portfolios"."name" AS "Portfolio","stocks"."name" AS "Stock","symbol","sector","positions"."quantity", ROUND("average_cost", 2) AS "average cost"
FROM "positions"
JOIN "stocks" ON "positions"."stock_id" = "stocks"."id"
JOIN "portfolios" ON "positions"."portfolio_id" = "portfolios"."id"
ORDER BY "portfolios"."name","stocks"."name","symbol" ASC;

-- Summary of total investments, actual value of positions and total gains losses by portfolio
CREATE VIEW "summary" AS
WITH "realized" AS (
SELECT
        "transactions"."portfolio_id",
        SUM(CASE
            WHEN "type" = 'SELL' THEN ("transactions"."price" * "transactions"."quantity")
            ELSE 0
        END) -
        SUM(CASE
            WHEN "transactions"."type" = 'SELL' THEN ("positions"."average_cost" * "transactions"."quantity")
            ELSE 0
        END) AS "realized_gain"
    FROM "transactions"
    JOIN "positions" ON "positions"."portfolio_id" = "transactions"."portfolio_id" AND "positions"."stock_id" = "transactions"."stock_id"
    GROUP BY "transactions"."portfolio_id"
)
SELECT
    "portfolios"."name" AS "Portfolio",
    ROUND(SUM("positions"."quantity" * "positions"."average_cost"), 2) AS "Total Invested",
    ROUND(SUM("positions"."quantity" * "last_price"."price"), 2) AS "Current value",
    ROUND(SUM(("last_price"."price" - "positions"."average_cost") * "positions"."quantity"), 2) AS "Total Unrealized Gain/Loss",
    ROUND(COALESCE("realized_gain", 0), 2) AS "Total Realized Gain/Loss",
    ROUND(
       (SUM(("last_price"."price" - "positions"."average_cost") * "positions"."quantity")
       / NULLIF(SUM("positions"."quantity" * "positions"."average_cost"), 0)) * 100, 2) AS "% Unrealized Gain/Loss",
    ROUND(
      (COALESCE("realized_gain", 0)
      / NULLIF(SUM("positions"."quantity" * "positions"."average_cost"), 0)) * 100, 2) AS "% Realized Gain/Loss",
    ROUND(
      ((SUM(("last_price"."price" - "positions"."average_cost") * "positions"."quantity") + COALESCE("realized_gain", 0))
      / NULLIF(SUM("positions"."quantity" * "positions"."average_cost"), 0)) * 100, 2) AS "% Total Gain/Loss"
FROM "positions"
JOIN "portfolios" ON "portfolios"."id" = "positions"."portfolio_id"
JOIN "last_price" ON "last_price"."id" = "positions"."stock_id"
LEFT JOIN "realized" ON "realized"."portfolio_id" = "positions"."portfolio_id"
GROUP BY "portfolios"."id", "portfolios"."name"
ORDER BY "% Total Gain/Loss" DESC;

-- Triggers Schema

-- Updates positions table after a transaction
CREATE TRIGGER "transactions_trigger"
AFTER INSERT ON "transactions"
BEGIN
  INSERT INTO "positions"("portfolio_id", "stock_id", "quantity", "average_cost")
  VALUES (
      NEW."portfolio_id",
      NEW."stock_id",
      CASE WHEN NEW."type" = 'BUY' THEN NEW."quantity" ELSE -NEW."quantity" END,
      NEW."price"
  )
  ON CONFLICT("portfolio_id", "stock_id")
  DO UPDATE SET
    "quantity" = "quantity" + CASE WHEN NEW."type" = 'BUY' THEN NEW."quantity" ELSE -NEW."quantity" END,
    "average_cost" = CASE
        WHEN NEW."type" = 'BUY' THEN
            (
              ("average_cost" * ("quantity" - NEW."quantity")) + (NEW."price" * NEW."quantity")
            )
            / ("quantity")
        ELSE "average_cost"
    END;
END;

-- Trigger to delete empty positions
CREATE TRIGGER "delete_positions"
AFTER UPDATE OF "quantity" ON "positions"
WHEN NEW."quantity" = 0
BEGIN
  DELETE FROM "positions" WHERE "id" = NEW."id";
END;

-- Trigger to prevent over selling and selling with no positions
CREATE TRIGGER "oversell"
BEFORE INSERT ON "transactions"
WHEN NEW."type" = 'SELL'
BEGIN
  SELECT
    CASE
      -- If there isn't a transaction or there isn't enough shares to sell
      WHEN (
        COALESCE(
          (SELECT "quantity"
           FROM "positions"
           WHERE "portfolio_id" = NEW."portfolio_id"
             AND "stock_id" = NEW."stock_id"),
          0  -- No position = 0
        )
      ) < NEW."quantity"
      THEN
        RAISE(ABORT, 'Not enough shares to sell')
    END;
END;
