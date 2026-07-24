if (!requireNamespace("DBI", quietly = TRUE)) {
  install.packages("DBI")
}

if (!requireNamespace("RMySQL", quietly = TRUE)) {
  install.packages("RMySQL")
}

library(DBI)
library(RMySQL)

signin <- function() {
  username <- readline(prompt = "Please enter your username: ")
  password <- readline(prompt = "Please enter your password: ")

  con <- dbConnect(
    RMySQL::MySQL(),
    dbname = "budget",
    host = "127.0.0.1",
    port = 3306,
    user = "root",
    password = "Shenba@123"
  )

  on.exit(dbDisconnect(con), add = TRUE)

  username_value <- dbQuoteString(con, username)
  password_value <- dbQuoteString(con, password)

  query <- paste0(
    "SELECT username FROM users WHERE username = ", username_value,
    " AND password = ", password_value
  )

  result <- dbGetQuery(con, query)

  if (nrow(result) > 0) {
    cat("Sign-in successful!\n")
    
    # Retrieve user's budget data
    data_query <- paste0(
      "SELECT salary, saving, spending, investment, healthcare FROM users WHERE username = ", username_value
    )
    data_result <- dbGetQuery(con, data_query)
    
    if (nrow(data_result) > 0) {
      cat("\n--- Your Budget Information ---\n")
      cat("Salary:      $", data_result$salary[1], "\n")
      cat("Saving:      $", data_result$saving[1], "\n")
      cat("Spending:    $", data_result$spending[1], "\n")
      cat("Investment:  $", data_result$investment[1], "\n")
      cat("Healthcare:  $", data_result$healthcare[1], "\n")
    }
    
    return(TRUE)
  } else {
    cat("Invalid username or password.\n")
    return(FALSE)
  }
}

signin()