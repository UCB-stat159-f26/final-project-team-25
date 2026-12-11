test_that("stop types from both files map to the same labels", {
    expect_equal(
        harmonize_type(c("Vehicle", "Vehicular Stop", 
                         "Pedestrian", "Pedestrian Stop", 
                         "Bicycle", "Bicycle Stop")),
        c("Vehicle", "Vehicle", 
          "Pedestrian", "Pedestrian", 
          "Bicycle", "Bicycle"))
    expect_true(is.na(harmonize_type("Something else")))
})

test_that("call for service flags from both files map to the same labels", {
    expect_equal(
        harmonize_dispatched(c("Yes", "No", "Y", "N")),
        c("Dispatched (call for service)", "Self-initiated", 
          "Dispatched (call for service)", "Self-initiated"))
})

test_that("stop reason is rebuilt from the follow up fields", {
    expect_equal(
        classify_reason(
            traffic_violation_type = c("Moving violation", NA, NA, NA),
            basis_of_suspicion = c(NA, "Matched suspect description", NA, NA),
            probable_cause = c(NA, NA, "Officer witnessed commission of a crime", NA)),
        c("Traffic violation", "Suspected crime", 
          "Suspected crime", "Other (warrant, probation, consent, truancy)"))
    # the older file has no probable cause column
    expect_equal(
        classify_reason("Equipment violation", NA), "Traffic violation")
})

test_that("the most serious result wins", {
    expect_equal(
        classify_result(c(
            "Verbal warning| Custodial arrest without warrant",
            "Citation for infraction| Verbal warning",
            "Warning (verbal or written)",
            "Written warning",
            "In-field cite and release",
            "No action",
            NA)),
        c("Arrest or cite and release", "Citation", "Warning", 
          "Warning", "Arrest or cite and release",
          "No action or other", "No action or other"))
})

test_that("multiperson stops collapse to one row, keeping the lowest person number", {
    df = data.frame(
        id = c("A", "A", "B", "C", "C"),
        person = c("2", "1", "1", "10", "3"),
        value = c("a2", "a1", "b1", "c10", "c3"))
    out = one_row_per_stop(df, "id", "person")
    expect_equal(nrow(out), 3)
    expect_equal(out$value[out$id == "A"], "a1")
    expect_equal(out$value[out$id == "C"], "c3")
})

test_that("GHCN quality flag is the second attribute field", {
    expect_equal(
        ghcn_quality_flag(c(",,N", "T,,N", ",,7,2400", ",X,N", NA)),
        c("", "", "", "X", ""))
})

test_that("first_available fills gaps in station priority order", {
    values = data.frame(
        s1 = c(1, NA, NA),
        s2 = c(5, 2, NA),
        s3 = c(9, 9, 3))
    expect_equal(first_available(values, c("s1", "s2", "s3")), c(1, 2, 3))
    expect_equal(first_available(values, c("s3", "s1")), c(9, 9, 3))
})

test_that("rain intensity bins have the right edges", {
    expect_equal(
        as.character(rain_intensity(c(0, 0.3, 2.5, 2.6, 10, 10.1))),
        c("Dry (0 mm)", "Light (up to 2.5 mm)", "Light (up to 2.5 mm)",
          "Moderate (2.5 to 10 mm)", "Moderate (2.5 to 10 mm)", "Heavy (over 10 mm)"))
})

test_that("percent change converts log coefficients correctly", {
    out = pct_change(log(0.8), 0)
    expect_equal(out$pct_change, -20)
    expect_equal(out$ci_low, -20)
    expect_equal(pct_change(0, 1)$p_value, 1)
})