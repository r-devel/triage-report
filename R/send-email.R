library(curl)

source("R/common.R")

report_date <- read_report_date("README.md")

body <- readLines("monthly-email.txt", warn = FALSE, encoding = "UTF-8")

from <- Sys.getenv("EMAIL_FROM")
to <- Sys.getenv("EMAIL_TO")

message <- paste(
  c(
    paste0("From: ", from),
    paste0("To: ", to),
    paste0("Subject: Current TRIAGED bugs and patches from Triage Team (",
           next_month_name(report_date), ")"),
    "Content-Type: text/plain; charset=UTF-8",
    "",
    body
  ),
  collapse = "\r\n"
)

pos <- 1L
raw_message <- charToRaw(message)

read_fun <- function(nbytes, ...) {
  if (pos > length(raw_message)) return(raw(0))
  
  end <- min(pos + nbytes - 1L, length(raw_message))
  out <- raw_message[pos:end]
  pos <<- end + 1L
  out
}

handle <- new_handle(
  username = Sys.getenv("SMTP_USERNAME"),
  password = Sys.getenv("SMTP_PASSWORD"),
  mail_from = from,
  mail_rcpt = to,
  upload = TRUE,
  readfunction = read_fun
)

smtp_url <- paste0(
  "smtp://",
  Sys.getenv("SMTP_HOST"),
  ":",
  Sys.getenv("SMTP_PORT", "587")
)

handle_setopt(handle, use_ssl = 1)
curl_fetch_memory(smtp_url, handle = handle)