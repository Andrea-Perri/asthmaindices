#' Simulated preschool cohort
#'
#' 1,000 simulated children aged 1-6 years with every item used by the
#' indices and an asthma outcome, generated from a latent liability so that
#' the items are associated with the outcome. Blood eosinophils are missing in
#' 60% of children, as when they are not measured routinely, and a few
#' questionnaire answers are missing. Not real children; see
#' `data-raw/preschool_sim.R`.
#'
#' @format A data frame with 1,000 rows: `id`, the item columns listed by
#'   [index_items()], and `asthma` (logical outcome).
"preschool_sim"
