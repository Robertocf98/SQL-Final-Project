# Design Document

# By Roberto Cánovas Fernández

Video overview: <https://youtu.be/2CpAPw6yUEA>

## Scope

The objetive of this database is to facilitate the monitoring of a stock investment portfolio.
It is done by allowing the user to register stock transactions like purchases and sales, view current stock positions,
view useful information about the stock, and analize its historical performance.

The scope of the database includes:

* Portfolios, which groups together the user investments.
* Stocks, which contains the stock identification information like the name, symbol and sector.
* Transactions, when the user buys or sells a stock.
* Historical prices, to analize and evaluate the stock performance over time and make comparisons.
* Positions, current positions derived from the transactions of stocks.

Out of the scope of this database are features like:

* Real time connection with financial applications (APIs) and stock markets.
* Other type of inversions like criptocurrency, savings account, bonds, and deposits.
* Advanced simulation of taxes and dividends are excluded from this database to keep it simple.
* Automate price updates of stocks and shares.

## Functional Requirements

This database will support the following functions:

* Create, update, read, and delete data from portfolios, stocks, and transacions.
* Register data from purchase and sale transactions with an associated portfolio.
* Calculate the total amount invested in dollars and the quantity in each stock invested.
* View the price history of each stock to compare stock performance.
* View the performance of a portfolio based on total or by period of time.

This database won't support this functions:

* Create graphs to analize stock prices and portfolio performance.
* Take into account variations in tax issues and changes in dividends.
* Make recommendations of stocks based on performance by period.
* Update the prices and earnings/losses without user input.

## Representation

The database entities are represented in SQLite by the following tables.
Each one of this tables was created with the right amount of data required to provide useful information in a simple way.

### Entities

### 1. Portfolios

The table `portfolios` represents a group of investments in stocks that a user has made. The table contains the following columns:

* `id`, Which specifies the unique key identifier (ID) for the portfolio, as `INTEGER`. This column has the `PRIMARY KEY` constraint applied to it.
* `name`, Which specifies the name of the portfolio, as `TEXT`. This column has the `UNIQUE` constraint applied to it to prevent identical names.
* `creation`, Which specifies the creation date of the portfolio, as `NUMERIC`. This column has the `DEFAULT CURRENT_TIMESTAMP` constraint applied to it.

All of the columns in the table `portfolios` are required and should have the `NOT NULL` constraint applied to them.

### 2. Positions

The table `positions` represents the current positions of stocks in a portfolio, and gives the user a summary of stock transactions like total quantity and average cost of a stock.
The table contains the following columns:

* `id`, Which specifies the unique key identifier (ID) for the position, as `INTEGER`. This column has the `PRIMARY KEY` constraint applied to it.
* `portfolio_id`, Which is the ID of the portfolio table, as `INTEGER`. This column has the `FOREIGN KEY` constraint applied to it, referencing the `id` column in the `portfolios` table to ensure data integrity.
* `stock_id`, Which is the ID of the stock table, as `INTEGER`. This column has the `FOREIGN KEY` constraint applied to it, referencing the `id` column in the `stocks` table to ensure data integrity.
* `quantity`, Which specifies the total quantity of a given stock, as `INTEGER`. This column has the `NOT NULL` constraint applied to it.
* `average_cost`, Which specifies the average cost per stock, as `NUMERIC`. This column has the `NOT NULL` constraint applied to it.

### 3. Stocks

The table `stocks` contains the information of every stock open to the market. The table contains the following columns:

* `id`, Which specifies the unique key identifier (ID) for the stock, as `INTEGER`. This column has the `PRIMARY KEY` constraint applied to it.
* `name`, Which specifies the name of the stock, as `TEXT`. This column has the `UNIQUE` constraint applied to it to prevent identical names.
* `symbol`, Which specifies the stock icon (like "NVDA" for Nvidia stock), as `TEXT`. This column has the `UNIQUE` constraint applied to it to prevent identical symbols.
* `sector`, Which specifies the industrial sector of the stock, as `TEXT`.

All of the columns in `stocks` table are required and should have the `NOT NULL` constraint applied to them.

### 4. Transactions

The table `transactions` register all the operations done by the user, like buying and selling shares. The table contains the following columns:

* `id`, Which specifies the unique key identifier (ID) for the transaction, as `INTEGER`. This column has the `PRIMARY KEY` constraint applied to it.
* `portfolio_id`, Which is the ID of the portfolio table, as `INTEGER`. This column has the `FOREIGN KEY` constraint applied to it, referencing the `id` column in the `portfolios` table to ensure data integrity.
* `stock_id`, Which is the ID of the stock table, as `INTEGER`. This column has the `FOREIGN KEY` constraint applied to it, referencing the `id` column in the `stocks` table to ensure data integrity.
* `type`, Which specifies the type of the transaction that the user has made, wether the user bought or sold shares, as `TEXT`. This column has the `CHECK` constraint applied to it to check if the user 'Buy' or 'Sell' shares.
* `quantity`, Which counts the number of shares bought or sold, as `INTEGER`. This column has the `CHECK` constraint applied to it to check that the quantity is greater than 0.
* `price`, Which specifies the price per share of the transaction, as `NUMERIC`. This column has the `CHECK` constraint applied to it to check that the price is greater than 0.
* `date`, Which specifies the date of when the transaction was made, as `NUMERIC`. This column has the `DEFAULT CURRENT_TIMESTAMP` constraint applied to it.

All of the columns in `transactions` table are required and should have the `NOT NULL` constraint applied to them.

### 5. Prices

The table `prices` contains the historical prices for each stock by date. The table contains the following columns:

* `id`, Which specifies the unique key identifier (ID) for the price, as `INTEGER`. This column has the `PRIMARY KEY` constraint applied to it.
* `stock_id`, Which is the ID of the stock table, as `INTEGER`. This column has the `FOREIGN KEY` constraint applied to it, referencing the `id` column in the `stocks` table to ensure data integrity.
* `price`, Which specifies the market closing price of a stock, as `NUMERIC`. This column has the `CHECK` constraint applied to it to check that the price is greater than 0.
* `date`, Which specifies the date of the stock price, as `NUMERIC`. This column has the `NOT NULL` constraint applied to it.

Where each row represents the stock price by date.

### Relationships

The below entity relationship diagram describes the relationships among the entities in the database:

![ER Diagram](diagram.png)

The following conceptual diagram describes the relationships between each tables:

* One portfolio can have 0 or many transactions and positions, but every transaction and position belongs to only one portfolio. Example: "Stock portfolio 2025" where the user bought X stock and sold Y stock.
* A transaction belongs to a single stock, but a stock can appear in multiple transactions. Example: NVDA can have 10 different transactions wether the user sells or buys.
* A stock can have multiple historic prices by date, but the prices table belongs to a single stock. Example: NVDA market closing price 16-10-2025 = $182.11, NVDA market closing price 15-10-2025 = $181.50.
* A stock may appear in multiple portfolios and can have differents transactions. Example: Portfolio 1: NVDA, TSLA, Portfolio 2: NVDA, AMD.
* Positions represents the relationship between stocks and portfolios with the total of transactions, it is a very useful summary of the performance of a portfolio.
* Both positions and transactions function as union tables between portfolios and stocks.

## Optimizations

The database will be optimized by executing the most frequently used queries and creating indexes on the most frequently used columns, avoiding overuse of the indexes to optimize memory usage.
It is common for the user to use the querys in `querys.sql` related to:

* View and search stock data by name or symbol. For that reason indexes are created for the columns of `name`,`symbol` of the `stocks` table.
* View and search portfolio data by name. For that reason a index is created for the column of `name` of the `portfolios` table.
* View all the shares bought and sold in a portfolio, as well as performing profit or loss calculations. For that reason indexes are created for the columns of `portfolio_id`,`stock_id` of the `transactions` table.
* Search for historical prices, last price or price by date of a stock, probably the most used table. For that reason indexes are created for the columns of `stock_id`,`date` of the `prices` table.
* Check the current value of the shares as well as the total performance of stocks, used afer every transaction. For that reason indexes are created for the columns of `portfolio_id`,`stock_id` of the `positions` table.

## Limitations

* This database doesn't count with a script to auto update the data of share prices, so the user has to manually enter or use a csv archive to update the prices of the transactions.
* It doesn't include taxes, dividends or commissions to keep it simple, which can affect earnings o losses results.
* Currency conversion is not included in this version, the default currency is USD.
* In the case of multiple portfolios, the user must manually enter transactions in each one.
* It doesn't include a visual representation of the portfolio like a graph or dashboard.
* In order to avoid further complexity and extension, it was decided that this database assumes a single user and not multiple users.
