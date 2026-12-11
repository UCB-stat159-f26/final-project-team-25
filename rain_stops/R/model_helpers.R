suppressPackageStartupMessages({
    library(dplyr)
    library(sandwich)
})

fit_poisson = function(data, terms, outcome = "n_stops") {
    model_formula = reformulate(
        c(terms, "day_of_week", "year_month"), 
        response = outcome)
    glm(
        model_formula, 
        family = poisson(link = "log"), 
        data = data)
}

rain_effects = function(model, data, terms) {
    stopifnot(nobs(model) == nrow(data))
    vc = vcovCL(model, cluster = data$week)
    estimate = coef(model)[terms]
    std_error = sqrt(diag(vc)[terms])
    bind_cols(
        tibble(term = terms), 
        pct_change(estimate, std_error))
}

raw_means = function(data, outcome = "n_stops") {
    tibble(
        mean_dry_day = mean(data[[outcome]][data$rainy == 0]),
        mean_rainy_day = mean(data[[outcome]][data$rainy == 1]))
}

compare_categories = function(category_data, dim, reference, comparison) {
    data = category_data %>%
    filter(
        dimension == dim,
        category %in% c(reference, comparison)) %>%
    mutate(category = factor(category, levels = c(reference, comparison)))
    model = glm(
        n_stops ~ category * (rainy + day_of_week + year_month),
        family = poisson(link = "log"),
        data = data)
    term = paste0("category", comparison, ":rainy")
    rain_effects(model, data, term) %>%
    transmute(
        dimension = dim,
        comparison = paste(comparison, "vs", reference),
        difference_in_rain_effect_pct = pct_change,
        ci_low,
        ci_high,
        p_value)
}