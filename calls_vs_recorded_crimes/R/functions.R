# Functions for comparing BPD calls for service with recorded arrests.
# Both datasets are reduced to the same offense categories so they can be compared.

# Helper: label each string with the first category whose regex matches it.
# First-match-wins means the order of `rules` sets priority (e.g. robbery before theft).
first_match <- function(x, rules, default) {
  out <- rep(default, length(x))
  done <- rep(FALSE, length(x))
  for (label in names(rules)) {
    hit <- !done & grepl(rules[[label]], x)
    out[hit] <- label
    done <- done | hit
  }
  out
}

#' Clean the raw arrests log.
#'
#' @param raw data.frame read from the arrests CSV (extra columns are ignored,
#'   so personal identifiers can never leak into the cleaned data).
#' @return data.frame with case_number, arrest_number, arrest_type, arrest_time
#'   (POSIXct, UTC), statute and statute_description.
clean_arrests <- function(raw) {
  # The first column name can carry a byte-order mark depending on how it was read
  names(raw) <- sub("^.*Statute$", "Statute", names(raw))
  data.frame(
    case_number = trimws(raw$Case_Number),
    arrest_number = raw$Arrest_Number,
    arrest_type = raw$Arrest_Type,
    # Timestamps are stored in UTC; keep them that way so differences are exact
    arrest_time = as.POSIXct(raw$Date_and_Time, format = "%Y/%m/%d %H:%M:%S", tz = "UTC"),
    statute = raw$Statute,
    statute_description = raw$Statute_Description,
    stringsAsFactors = FALSE
  )
}

#' Group call types into broad offense categories.
#'
#' @param call_type character vector such as "CFS 484 - Theft".
#' @return character vector of categories. Calls that do not name an offense
#'   (security checks, welfare checks, traffic stops...) get "not offense-specific".
categorize_call_type <- function(call_type) {
  # Call types start with a penal/vehicle code or a short label, so match on that token
  rules <- list(
    robbery = "^CFS (211|212 5|215) - ",
    burglary = "^CFS 459A? - ",
    theft_fraud = "^CFS (484|484C|487|530 5|10851|10855|470|496|537|4390) - ",
    violence_weapons = "^CFS (242|243|243E1|244|245|273 5|417|GUN|220|261|288|207|246|1071|HATE) - ",
    drugs = "^CFS DRUGS - ",
    traffic_dui = "^CFS (23152|23103|23109|23110|20001|20002|VCVIO) - ",
    disorder_property = "^CFS (415|415E|415F|602L|594|647F|647J|647AB|148|DAMAGE|ILLDMP|451|314|653M|597|10852|BMCVIO|PCVIO) - ",
    warrant_court = "^CFS (WARARR|CRTVIO|CRTRPT|TROV|SEARCH) - "
  )
  first_match(toupper(trimws(call_type)), rules, "not offense-specific")
}

#' Group arrest charges into the same categories as call types.
#'
#' @param descriptions character vector; each entry lists the charges for one
#'   arrest separated by ";".
#' @return character vector; each entry holds the categories present among that
#'   arrest's charges, joined by "|" (an arrest can have several charges).
categorize_charges <- function(descriptions) {
  # Order matters: specific offenses come before broader ones
  rules <- list(
    robbery = "ROBBERY|CARJACK",
    burglary = "BURGLARY|BREAKING AND ENTERING",
    theft_fraud = "THEFT|LARCENY|SHOPLIFT|STOLEN|FALSE PRETENSES|FORGERY|FRAUD|EMBEZZL",
    violence_weapons = "BATTERY|ASSAULT|ADW|CORPORAL INJURY|THREATEN|BRANDISH|WEAPON|FIREARM|KIDNAP|MOLEST|RAPE|SEXUAL|HOMICIDE|MURDER|CRUELTY",
    drugs = "CONTROLLED SUBSTANCE|NARCOTIC|PARAPHERNALIA|DRUG|MARIJUANA",
    traffic_dui = "DUI|UNDER THE INFLUENCE|DRIV|HIT.{0,3}RUN|RECKLESS|VEHICLE",
    disorder_property = "DISORDERLY|TRESPASS|VANDAL|NOISE|LODGING|INTOXICAT|OBSTRUCT|RESIST|DISTURB|ARSON|DAMAGE",
    warrant_court = "WARRANT|PROBATION|PAROLE|CONTEMPT|COURT|REARREST|REVOKE"
  )
  vapply(descriptions, function(d) {
    if (is.na(d) || !nzchar(trimws(d))) return("other")
    # Classify each charge separately, then keep the distinct categories
    parts <- trimws(strsplit(d, ";")[[1]])
    paste(sort(unique(first_match(toupper(parts), rules, "other"))), collapse = "|")
  }, character(1), USE.NAMES = FALSE)
}

#' Link each arrest to the call that has the same case number.
#'
#' @param arrests data.frame from clean_arrests().
#' @param calls raw calls-for-service data.frame (needs Incident_Number,
#'   CreateDatetime, Call_Type, Source).
#' @return data.frame with one row per arrest: call and charge categories,
#'   call_time, gap_minutes (arrest minus call; positive = arrest later),
#'   source_group, and `matched` (TRUE if the call's category appears among the
#'   charges; NA when the call type names no offense).
link_arrests_to_calls <- function(arrests, calls) {
  # Calls whose number is blank cannot be linked; keep one row per incident number
  calls <- calls[nzchar(calls$Incident_Number) & !duplicated(calls$Incident_Number), ]
  calls$call_time <- as.POSIXct(calls$CreateDatetime, format = "%Y/%m/%d %H:%M:%S", tz = "UTC")
  calls <- calls[c("Incident_Number", "call_time", "Call_Type", "Source")]
  # Keep every arrest even if no call is found, so the match rate is not inflated
  out <- merge(arrests, calls, by.x = "case_number", by.y = "Incident_Number", all.x = TRUE)
  out$gap_minutes <- as.numeric(difftime(out$arrest_time, out$call_time, units = "mins"))
  out$call_category <- categorize_call_type(out$Call_Type)
  out$charge_categories <- categorize_charges(out$statute_description)
  # Officer-initiated calls are created by police, so they are not independent reports
  out$source_group <- ifelse(out$Source == "Officer Initiated", "officer initiated", "public report")
  out$matched <- mapply(function(cat, charges) {
    if (is.na(cat) || cat == "not offense-specific") return(NA)
    cat %in% strsplit(charges, "\\|")[[1]]
  }, out$call_category, out$charge_categories, USE.NAMES = FALSE)
  out
}

#' Bin time gaps between a call and its arrest.
#'
#' @param gap_minutes numeric vector (arrest time minus call time, in minutes).
#' @return factor with levels "within 5 min", "5 min to 1 day", "1 to 7 days",
#'   "over 7 days".
gap_group <- function(gap_minutes) {
  # Small negative gaps (a minute or so) are timestamp noise, so they join the first bin
  cut(gap_minutes, c(-Inf, 5, 1440, 10080, Inf), right = TRUE,
      labels = c("within 5 min", "5 min to 1 day", "1 to 7 days", "over 7 days"))
}

#' Share of arrests whose charges include the offense named by the call type.
#'
#' @param linked data.frame from link_arrests_to_calls().
#' @return data.frame with call_category, n, n_matched and match_rate, for
#'   offense-specific call types only.
summarise_match <- function(linked) {
  d <- linked[!is.na(linked$matched), ]
  # Counting arrests (not cases) because each arrest has its own charges
  res <- aggregate(matched ~ call_category, d, function(m) c(n = length(m), k = sum(m)))
  data.frame(call_category = res$call_category, n = res$matched[, "n"],
             n_matched = res$matched[, "k"], match_rate = res$matched[, "k"] / res$matched[, "n"])
}
