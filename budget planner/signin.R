library(DBI)
library(RMySQL)

signin <- function() {
  username <- readline(prompt = "Please enter your username: ")
  password <- readline(prompt = "Please enter your password: ")
}
signin()