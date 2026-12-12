library(testthat)
source("../../R/functions.R")

test_that("clean_arrests drops identifiers and parses times", {
  raw <- data.frame(Statute = "211", Statute_Description = "ROBBERY", Date_and_Time = "2026/11/15 22:13:00+00",
                    Arrest_Number = 1, Arrest_Type = "On-View Arrest IBR", Case_Number = " 2026-1 ",
                    Subject = "SECRET NAME", Date_of_Birth = "1990/01/01")
  out <- clean_arrests(raw)
  expect_false(any(c("Subject", "Date_of_Birth") %in% names(out)))
  expect_equal(out$case_number, "2026-1")
  expect_equal(format(out$arrest_time, "%H:%M", tz = "UTC"), "22:13")
})

test_that("call types map to categories", {
  x <- c("CFS 484 - Theft", "CFS 459A - Auto Burglary", "CFS 211 - Robbery", "CFS SEC - Security Check", "A4TECH")
  expect_equal(categorize_call_type(x),
               c("theft_fraud", "burglary", "robbery", "not offense-specific", "not offense-specific"))
})

test_that("charges map to a set of categories", {
  d <- c("GRAND THEFT (ALL OTHER); BURGLARY - BREAKING AND ENTERING; Outside Warrant Felony", "", NA, "SOMETHING NEW")
  expect_equal(categorize_charges(d), c("burglary|theft_fraud|warrant_court", "other", "other", "other"))
})

test_that("arrests link to calls and matches are flagged", {
  arrests <- clean_arrests(data.frame(
    Statute = c("484", "647", "1"), Statute_Description = c("PETTY THEFT", "DISORDERLY CONDUCT:ALCOHOL", "PETTY THEFT"),
    Date_and_Time = c("2026/01/01 10:00:00+00", "2026/01/01 12:00:00+00", "2026/01/01 12:00:00+00"),
    Arrest_Number = 1:3, Arrest_Type = "x", Case_Number = c("A", "B", "C")))
  calls <- data.frame(Incident_Number = c("A", "B", "A"), CreateDatetime = c("2026/01/01 09:30:00+00", "2026/01/01 12:00:00+00", "2026/01/01 08:00:00+00"),
                      Call_Type = c("CFS 484 - Theft", "CFS SEC - Security Check", "CFS 484 - Theft"),
                      Source = c("911 Call", "Officer Initiated", "911 Call"))
  out <- link_arrests_to_calls(arrests, calls)
  expect_equal(nrow(out), 3)
  expect_equal(out$gap_minutes[out$case_number == "A"], 30)   # duplicate incident row ignored
  expect_true(out$matched[out$case_number == "A"])
  expect_true(is.na(out$matched[out$case_number == "B"]))     # call names no offense
  expect_true(is.na(out$call_time[out$case_number == "C"]))   # arrest without a call is kept
  s <- summarise_match(out)
  expect_equal(s$n, 1); expect_equal(s$match_rate, 1)
})

test_that("gap groups", {
  expect_equal(as.character(gap_group(c(-1, 3, 60, 2000, 20000, NA))),
               c("within 5 min", "within 5 min", "5 min to 1 day", "1 to 7 days", "over 7 days", NA))
})
