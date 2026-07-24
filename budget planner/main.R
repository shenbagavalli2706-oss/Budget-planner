if (!requireNamespace("DBI", quietly = TRUE)) {
  install.packages("DBI")
}

if (!requireNamespace("RMySQL", quietly = TRUE)) {
  install.packages("RMySQL")
}

if (!requireNamespace("openxlsx", quietly = TRUE)) {
  install.packages("openxlsx")
}

library(DBI)
library(RMySQL)
library(openxlsx)

# Function to create database connection
create_connection <- function() {
  con <- dbConnect(
    RMySQL::MySQL(),
    dbname = "budget",
    host = "127.0.0.1",
    port = 3306,
    user = "root",
    password = "*********" #use your own password here
  )
  return(con)
}

# Function to display data in table format
display_budget_table <- function(data_result) {
  budget_table <- data.frame(
    Category = c("Salary", "Saving", "Spending", "Investment", "Healthcare"),
    Amount = c(
      data_result$salary[1],
      data_result$saving[1],
      data_result$spending[1],
      data_result$investment[1],
      data_result$healthcare[1]
    )
  )
  
  budget_table$Amount <- paste0("$", format(budget_table$Amount, big.mark = ",", nsmall = 2))
  
  print(budget_table, row.names = FALSE)
  cat("\n")
}

# Function to export data to Excel
export_to_excel <- function(username, password, data_result) {
  tryCatch({
    filename <- paste0(password, "_budget.xlsx")
    filepath <- paste0("c:\\Users\\shenb\\OneDrive\\Desktop\\budget planner\\", filename)
    
    # Extract values
    salary_val <- as.numeric(data_result$salary[1])
    saving_val <- as.numeric(data_result$saving[1])
    spending_val <- as.numeric(data_result$spending[1])
    investment_val <- as.numeric(data_result$investment[1])
    healthcare_val <- as.numeric(data_result$healthcare[1])
    
    cat("Creating Excel file with data:\n")
    cat("Salary: $", salary_val, "\n")
    cat("Saving: $", saving_val, "\n")
    cat("Spending: $", spending_val, "\n")
    cat("Investment: $", investment_val, "\n")
    cat("Healthcare: $", healthcare_val, "\n\n")
    
    # Create workbook
    wb <- createWorkbook()
    addWorksheet(wb, "Budget")
    
    # Write title
    writeData(wb, "Budget", paste(username, "Budget Details"), startRow = 1, startCol = 1)
    
    # Write headers
    writeData(wb, "Budget", "Category", startRow = 3, startCol = 1)
    writeData(wb, "Budget", "Amount", startRow = 3, startCol = 2)
    
    # Write data rows
    writeData(wb, "Budget", "Salary", startRow = 4, startCol = 1)
    writeData(wb, "Budget", salary_val, startRow = 4, startCol = 2)
    
    writeData(wb, "Budget", "Saving", startRow = 5, startCol = 1)
    writeData(wb, "Budget", saving_val, startRow = 5, startCol = 2)
    
    writeData(wb, "Budget", "Spending", startRow = 6, startCol = 1)
    writeData(wb, "Budget", spending_val, startRow = 6, startCol = 2)
    
    writeData(wb, "Budget", "Investment", startRow = 7, startCol = 1)
    writeData(wb, "Budget", investment_val, startRow = 7, startCol = 2)
    
    writeData(wb, "Budget", "Healthcare", startRow = 8, startCol = 1)
    writeData(wb, "Budget", healthcare_val, startRow = 8, startCol = 2)
    
    # Apply styles
    addStyle(wb, "Budget", createStyle(fontSize = 14, textDecoration = "bold"), rows = 1, cols = 1:2)
    addStyle(wb, "Budget", createStyle(textDecoration = "bold", bgFill = "#4472C4", fontColour = "white"), rows = 3, cols = 1:2)
    addStyle(wb, "Budget", createStyle(numFmt = "$#,##0.00"), rows = 4:8, cols = 2)
    
    # Set column widths
    setColWidths(wb, "Budget", cols = 1, widths = 20)
    setColWidths(wb, "Budget", cols = 2, widths = 15)
    
    # Save workbook
    saveWorkbook(wb, filepath, overwrite = TRUE)
    
    cat("Excel file created successfully!\n")
    cat("File path: ", filepath, "\n\n")
    
  }, error = function(e) {
    cat("Error creating Excel file: ", e$message, "\n\n")
  })
}

# Function for Sign In (Register new user)
signin_user <- function(con) {
  cat("\n=== Sign In (Register New User) ===\n\n")
  
  username <- readline(prompt = "Enter username: ")
  password <- readline(prompt = "Enter password: ")
  
  cat("\n--- Enter Your Budget Information ---\n\n")
  
  salary <- as.numeric(readline(prompt = "Salary: $"))
  saving <- as.numeric(readline(prompt = "Saving: $"))
  spending <- as.numeric(readline(prompt = "Spending: $"))
  investment <- as.numeric(readline(prompt = "Investment: $"))
  healthcare <- as.numeric(readline(prompt = "Healthcare: $"))
  
  username_value <- dbQuoteString(con, username)
  password_value <- dbQuoteString(con, password)
  
  insert_query <- paste0(
    "INSERT INTO users (username, password, salary, saving, spending, investment, healthcare) ",
    "VALUES (", username_value, ", ", password_value, ", ",
    salary, ", ", saving, ", ", spending, ", ",
    investment, ", ", healthcare, ")"
  )
  
  tryCatch({
    dbExecute(con, insert_query)
    cat("\nAccount created successfully!\n\n")
    cat("--- Your Budget Information ---\n\n")
    
    data_result <- data.frame(
      salary = salary,
      saving = saving,
      spending = spending,
      investment = investment,
      healthcare = healthcare
    )
    
    display_budget_table(data_result)
  }, error = function(e) {
    if (grepl("Duplicate entry", e$message)) {
      cat("Error: This password is already in use. Please try with a different password.\n")
    } else {
      cat("Error:", e$message, "\n")
    }
    return(invisible())
  })
  
  # Ask user if they want to export to Excel
  export_choice <- readline(prompt = "\nDo you want to export your budget to Excel? (yes/no): ")
  
  if (tolower(export_choice) == "yes" || tolower(export_choice) == "y") {
    export_to_excel(username, password, data.frame(
      salary = salary,
      saving = saving,
      spending = spending,
      investment = investment,
      healthcare = healthcare
    ))
  } else {
    cat("Budget not exported to Excel.\n\n")
  }
}

# Function for Login (Existing user)
login_user <- function(con) {
  cat("\n=== Login ===\n\n")
  
  username <- readline(prompt = "Enter username: ")
  password <- readline(prompt = "Enter password: ")
  
  username_value <- dbQuoteString(con, username)
  password_value <- dbQuoteString(con, password)
  
  query <- paste0(
    "SELECT id FROM users WHERE username = ", username_value,
    " AND password = ", password_value
  )
  
  result <- suppressWarnings(dbGetQuery(con, query))
  
  if (nrow(result) > 0) {
    cat("\nLogin successful!\n")
    
    # Display login menu
    repeat {
      cat("\n=== What would you like to do? ===\n")
      cat("1. View My Budget\n")
      cat("2. Add New Details\n")
      cat("3. Edit Budget (Replace Values)\n")
      cat("4. Logout\n")
      choice <- readline(prompt = "Enter your choice (1, 2, 3, or 4): ")
      
      if (choice == "1") {
        # View My Budget
        data_query <- paste0(
          "SELECT salary, saving, spending, investment, healthcare FROM users WHERE username = ", username_value,
          " AND password = ", password_value
        )
        data_result <- suppressWarnings(dbGetQuery(con, data_query))
        
        if (nrow(data_result) > 0) {
          cat("\n--- Your Budget Information ---\n\n")
          display_budget_table(data_result)
          
          export_choice <- readline(prompt = "Do you want to export this to Excel? (yes/no): ")
          if (tolower(export_choice) == "yes" || tolower(export_choice) == "y") {
            export_to_excel(username, password, data_result)
          }
        }
      } else if (choice == "2") {
        # Add New Details
        cat("\n--- Add New Budget Details ---\n\n")
        
        add_salary <- as.numeric(readline(prompt = "Additional Salary: $"))
        add_saving <- as.numeric(readline(prompt = "Additional Saving: $"))
        add_spending <- as.numeric(readline(prompt = "Additional Spending: $"))
        add_investment <- as.numeric(readline(prompt = "Additional Investment: $"))
        add_healthcare <- as.numeric(readline(prompt = "Additional Healthcare: $"))
        
        # Update database with new values (add to existing)
        update_query <- paste0(
          "UPDATE users SET ",
          "salary = salary + ", add_salary, ", ",
          "saving = saving + ", add_saving, ", ",
          "spending = spending + ", add_spending, ", ",
          "investment = investment + ", add_investment, ", ",
          "healthcare = healthcare + ", add_healthcare,
          " WHERE username = ", username_value, " AND password = ", password_value
        )
        
        dbExecute(con, update_query)
        cat("\nDetails updated successfully!\n\n")
        
        # Display updated data
        data_query <- paste0(
          "SELECT salary, saving, spending, investment, healthcare FROM users WHERE username = ", username_value,
          " AND password = ", password_value
        )
        data_result <- suppressWarnings(dbGetQuery(con, data_query))
        
        if (nrow(data_result) > 0) {
          cat("--- Your Updated Budget Information ---\n\n")
          display_budget_table(data_result)
          
          export_choice <- readline(prompt = "Do you want to export this to Excel? (yes/no): ")
          if (tolower(export_choice) == "yes" || tolower(export_choice) == "y") {
            export_to_excel(username, password, data_result)
          }
        }
      } else if (choice == "3") {
        # Edit Budget (Replace existing values)
        cat("\n--- Edit Your Budget Details ---\n\n")
        
        new_salary <- as.numeric(readline(prompt = "New Salary: $"))
        new_saving <- as.numeric(readline(prompt = "New Saving: $"))
        new_spending <- as.numeric(readline(prompt = "New Spending: $"))
        new_investment <- as.numeric(readline(prompt = "New Investment: $"))
        new_healthcare <- as.numeric(readline(prompt = "New Healthcare: $"))
        
        # Update database with new values (replace existing)
        update_query <- paste0(
          "UPDATE users SET ",
          "salary = ", new_salary, ", ",
          "saving = ", new_saving, ", ",
          "spending = ", new_spending, ", ",
          "investment = ", new_investment, ", ",
          "healthcare = ", new_healthcare,
          " WHERE username = ", username_value, " AND password = ", password_value
        )
        
        dbExecute(con, update_query)
        cat("\nBudget updated successfully and saved to MySQL!\n\n")
        
        # Display updated data
        data_query <- paste0(
          "SELECT salary, saving, spending, investment, healthcare FROM users WHERE username = ", username_value,
          " AND password = ", password_value
        )
        data_result <- suppressWarnings(dbGetQuery(con, data_query))
        
        if (nrow(data_result) > 0) {
          cat("--- Your Updated Budget Information ---\n\n")
          display_budget_table(data_result)
          
          export_choice <- readline(prompt = "Do you want to export this to Excel? (yes/no): ")
          if (tolower(export_choice) == "yes" || tolower(export_choice) == "y") {
            export_to_excel(username, password, data_result)
          }
        }
      } else if (choice == "4") {
        cat("\nLogging out...\n")
        break
      } else {
        cat("Invalid choice. Please try again.\n")
      }
    }
  } else {
    cat("Invalid username or password. Please try again.\n")
  }
}

# Main Menu
main_menu <- function() {
  con <- create_connection()
  
  repeat {
    cat("\n")
    cat("========================================\n")
    cat("     BUDGET PLANNER APPLICATION\n")
    cat("========================================\n\n")
    cat("1. Sign In (Create New Account)\n")
    cat("2. Login (Existing User)\n")
    cat("3. Exit\n")
    
    choice <- readline(prompt = "\nEnter your choice (1, 2, or 3): ")
    
    if (choice == "1") {
      signin_user(con)
    } else if (choice == "2") {
      login_user(con)
    } else if (choice == "3") {
      cat("\nThank you for using Budget Planner. Goodbye!\n")
      break
    } else {
      cat("Invalid choice. Please enter 1, 2, or 3.\n")
    }
  }
  
  dbDisconnect(con)
}

# Run the main application
main_menu()
