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
