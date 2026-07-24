# Budget Planner (R + MySQL)

A terminal-based personal budgeting app written in R. Users can create an account, log in, and manage a simple budget across five categories — Salary, Saving, Spending, Investment, and Healthcare.

## Features

- User sign-up and login stored in a MySQL `users` table
- View, add to, or fully edit budget figures after logging in
- Export any budget snapshot to a formatted `.xlsx` file (via `openxlsx`)
- Simple looped CLI menu for navigation

## Tech Stack

- R
- DBI
- RMySQL
- openxlsx

## Project Structure

| File | Description |
|---|---|
| `main.R` | Main application — connects to MySQL, handles sign-up/login, budget CRUD, and Excel export |
| `signin.R` | Standalone sign-in prompt utility |
| `usermanagement.R` | Standalone sign-in + budget lookup against MySQL |

## Prerequisites

- R (4.x recommended)
- A running MySQL server
- The following R packages (installed automatically on first run if missing):
  - `DBI`
  - `RMySQL`
  - `openxlsx`

## Database Setup

Create a database and a `users` table before running the app:

```sql
CREATE DATABASE budget;

USE budget;

CREATE TABLE users (
  id INT AUTO_INCREMENT PRIMARY KEY,
  username VARCHAR(255) NOT NULL,
  password VARCHAR(255) NOT NULL UNIQUE,
  salary DECIMAL(12,2) DEFAULT 0,
  saving DECIMAL(12,2) DEFAULT 0,
  spending DECIMAL(12,2) DEFAULT 0,
  investment DECIMAL(12,2) DEFAULT 0,
  healthcare DECIMAL(12,2) DEFAULT 0
);
```

## Configuration

⚠️ **Important:** the current scripts connect to MySQL with hardcoded credentials. Before pushing to GitHub or sharing this project, replace the hardcoded values with environment variables so no secrets end up in version control.

Example using `Sys.getenv()`:

```r
con <- dbConnect(
  RMySQL::MySQL(),
  dbname = Sys.getenv("BUDGET_DB_NAME", "budget"),
  host = Sys.getenv("BUDGET_DB_HOST", "127.0.0.1"),
  port = as.integer(Sys.getenv("BUDGET_DB_PORT", "3306")),
  user = Sys.getenv("BUDGET_DB_USER"),
  password = Sys.getenv("BUDGET_DB_PASSWORD")
)
```

Then set these in your shell or an `.Renviron` file (which should be added to `.gitignore`):

```
BUDGET_DB_NAME=budget
BUDGET_DB_HOST=127.0.0.1
BUDGET_DB_PORT=3306
BUDGET_DB_USER=root
BUDGET_DB_PASSWORD=your_password_here
```

The Excel export path in `main.R` is also currently a hardcoded local Windows path — update it to a relative path (e.g. `./exports/`) so it works on any machine.

## Usage

Run the main application from an R console or terminal:

```r
source("main.R")
```

You'll see a menu:

```
========================================
     BUDGET PLANNER APPLICATION
========================================

1. Sign In (Create New Account)
2. Login (Existing User)
3. Exit
```

- **Sign In** — create a new account and enter your initial budget figures
- **Login** — access an existing account to view, add to, or edit your budget, and optionally export it to Excel

## License

Add a license of your choice (e.g. MIT) if you'd like others to be able to reuse this code.
