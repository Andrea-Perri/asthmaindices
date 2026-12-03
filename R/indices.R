#' Asthma prediction indices
#'
#' Each function computes one published index for every row of `data` and
#' returns a data frame with `score` and `positive`. For the rule-based indices
#' (the API family) `score` is the positivity as 0/1. Input columns are listed
#' by [index_items()]; flags are logical or 0/1.
#'
#' **Missing items.** With `missing = "na"` (default) a missing item does not
#' count as absent. A rule is still decided when the known items settle it,
#' for example no frequent wheeze makes the stringent API negative whatever
#' else is missing, and so is a point score whose known points already reach
#' the cut-off. Otherwise the result is `NA`. With `missing = "absent"` every
#' missing item counts as absent, the usual clinical convention.
#'
#' @param data A data frame, one row per child.
#' @param missing `"na"` or `"absent"`.
#' @param cutoff Score at or above which the index is positive.
#' @return A data frame with columns `score` and `positive`, one row per child.
#' @name indices
#' @examples
#' head(api_stringent(preschool_sim))
#' head(piama(preschool_sim))
NULL

api_rule <- function(wheeze, major, minor) {
  as_out(wheeze & (at_least(1, major) | at_least(2, minor)))
}

as_out <- function(pos) data.frame(score = as.integer(pos), positive = pos)

#' @describeIn indices Stringent Asthma Predictive Index (Castro-Rodriguez et
#'   al. 2000): early frequent wheeze plus 1 major (parental asthma, eczema) or
#'   2 minor criteria (allergic rhinitis, wheeze apart from colds, blood
#'   eosinophils at least 4%). The original definition of frequent wheeze is a
#'   parental rating of 3 or more on a 1-5 scale in the first 3 years; many
#'   studies use at least 4 episodes in a year. Supply it as `wheeze_frequent`.
#' @export
api_stringent <- function(data, missing = c("na", "absent")) {
  missing <- match.arg(missing)
  f <- function(x) get_flag(data, x, missing)
  api_rule(
    f("wheeze_frequent"),
    cbind(f("parental_asthma"), f("eczema")),
    cbind(f("allergic_rhinitis"), f("wheeze_apart_from_colds"), f("eosinophilia_4"))
  )
}

#' @describeIn indices Loose Asthma Predictive Index: any wheeze in the first 3
#'   years (`wheeze_early`) plus the same major/minor criteria.
#' @export
api_loose <- function(data, missing = c("na", "absent")) {
  missing <- match.arg(missing)
  f <- function(x) get_flag(data, x, missing)
  api_rule(
    f("wheeze_early"),
    cbind(f("parental_asthma"), f("eczema")),
    cbind(f("allergic_rhinitis"), f("wheeze_apart_from_colds"), f("eosinophilia_4"))
  )
}

#' @describeIn indices Modified API (Guilbert et al. 2004): at least 4 wheezing
#'   episodes in a year plus 1 major (parental asthma, eczema, sensitisation to
#'   at least 1 aeroallergen) or 2 minor criteria (sensitisation to milk, egg or
#'   peanut, wheeze apart from colds, eosinophils at least 4%).
#' @export
api_modified <- function(data, missing = c("na", "absent")) {
  missing <- match.arg(missing)
  f <- function(x) get_flag(data, x, missing)
  api_rule(
    get_number(data, "wheeze_episodes_12m", missing) >= 4,
    cbind(f("parental_asthma"), f("eczema"), f("aeroallergen_sensitization")),
    cbind(f("food_sensitization"), f("wheeze_apart_from_colds"), f("eosinophilia_4"))
  )
}

#' @describeIn indices University of Cincinnati API (Amin et al. 2014): at least 2
#'   wheezing episodes in the previous 12 months plus 1 major (parental asthma,
#'   aeroallergen sensitisation, eczema) or 2 minor criteria (wheeze apart from
#'   colds, allergic rhinitis, sensitisation to milk or egg).
#' @export
api_cincinnati <- function(data, missing = c("na", "absent")) {
  missing <- match.arg(missing)
  f <- function(x) get_flag(data, x, missing)
  api_rule(
    get_number(data, "wheeze_episodes_12m", missing) >= 2,
    cbind(f("parental_asthma"), f("aeroallergen_sensitization"), f("eczema")),
    cbind(f("wheeze_apart_from_colds"), f("allergic_rhinitis"), f("milk_egg_sensitization"))
  )
}

#' @describeIn indices PIAMA risk score (Caudri et al. 2009, range 0-55):
#'   male 4.6, post-term delivery 7.3, medium/low education of at least one
#'   parent 4.2, inhaled medication of at least one parent 7.7, wheeze 1-3
#'   times/yr 4.2 or at least 4 times/yr 9.1, wheeze/dyspnoea apart from colds 7.1,
#'   serious infections 1-2 times/yr 4.6 or at least 3 times/yr 6.9, eczema 8.2.
#'   Default cut-off 20 (sensitivity 60%, specificity 76% in the development
#'   cohort).
#' @export
piama <- function(data, missing = c("na", "absent"), cutoff = 20) {
  missing <- match.arg(missing)
  f <- function(x) get_flag(data, x, missing)
  wh <- get_number(data, "wheeze_episodes_12m", missing)
  inf <- get_number(data, "serious_infections_12m", missing)
  point_score(
    list(4.6 * f("male"), 7.3 * f("post_term"), 4.2 * f("parental_education_low_medium"),
         7.7 * f("parental_inhaled_medication"),
         ifelse(wh >= 4, 9.1, ifelse(wh >= 1, 4.2, 0)),
         7.1 * f("wheeze_apart_from_colds"),
         ifelse(inf >= 3, 6.9, ifelse(inf >= 1, 4.6, 0)),
         8.2 * f("eczema")),
    max_points = c(4.6, 7.3, 4.2, 7.7, 9.1, 7.1, 6.9, 8.2),
    cutoff = cutoff
  )
}

#' @describeIn indices Leicester asthma prediction tool (Pescatore et al.
#'   2014, simplified score 0-15) for children aged 1-3 years: male 1; age 2 or
#'   3 completed years 1; wheeze without colds 1; more than 3 wheeze attacks in the past
#'   year 2; activity disturbance any 1, "a lot" 2; shortness of breath
#'   sometimes 2, always 3; exercise-related wheeze/cough 1;
#'   aeroallergen-related wheeze/cough 1; eczema 1; parental wheeze, asthma or
#'   bronchitis 1 per parent. `activity_disturbance` is coded 0 (none), 1
#'   (some), 2 (a lot); `shortness_of_breath` 0 (never), 1 (sometimes),
#'   2 (always). Default cut-off 5 (sensitivity 72%, specificity 71%); 10 is
#'   the high-specificity cut-off.
#' @export
leicester <- function(data, missing = c("na", "absent"), cutoff = 5) {
  missing <- match.arg(missing)
  f <- function(x) get_flag(data, x, missing)
  n <- function(x) get_number(data, x, missing)
  act <- n("activity_disturbance")
  sob <- n("shortness_of_breath")
  if (any(act > 2 | sob > 2, na.rm = TRUE)) {
    stop("activity_disturbance and shortness_of_breath are coded 0, 1, 2", call. = FALSE)
  }
  point_score(
    list(1 * f("male"), 1 * (floor(n("age_years")) >= 2), 1 * f("wheeze_apart_from_colds"),
         2 * (n("wheeze_episodes_12m") > 3), (act >= 1) + (act == 2), 2 * (sob >= 1) + (sob == 2),
         1 * f("exercise_wheeze_cough"), 1 * f("aeroallergen_wheeze_cough"), 1 * f("eczema"),
         pmin(n("parents_wheeze_asthma_bronchitis"), 2)),
    max_points = c(1, 1, 1, 2, 2, 3, 1, 1, 1, 2),
    cutoff = cutoff
  )
}

#' @describeIn indices Isle of Wight score (Kurukulaaratchy et al. 2003) for
#'   persistence of early-life wheeze, one point each: family history of asthma
#'   (parents or siblings), recurrent chest infections at 2 years, positive
#'   skin prick test at 4 years, and absence of recurrent nasal symptoms at 1
#'   year. Defined for early-life wheezers (wheeze in the first 4 years,
#'   `wheeze_before_4`); other children score 0. Default cut-off 3.
#' @export
isle_of_wight <- function(data, missing = c("na", "absent"), cutoff = 3) {
  missing <- match.arg(missing)
  f <- function(x) get_flag(data, x, missing)
  out <- point_score(
    list(1 * f("family_asthma"), 1 * f("recurrent_chest_infections_2y"),
         1 * f("spt_positive_4y"), 1 * !f("nasal_symptoms_1y")),
    max_points = c(1, 1, 1, 1),
    cutoff = cutoff
  )
  early <- f("wheeze_before_4")
  out$score[early %in% FALSE] <- 0
  out$positive[early %in% FALSE] <- FALSE
  out$score[is.na(early)] <- NA
  out$positive[is.na(early) & !out$positive %in% FALSE] <- NA
  out
}

#' @describeIn indices Pediatric Asthma Risk Score (Biagini Myers et al. 2019,
#'   range 0-14): parental asthma 2, eczema before age 3 years 2, wheeze apart
#'   from colds 3, wheeze before age 3 years 3, sensitisation to at least 2 aero- or
#'   food allergens 2, African ancestry 2. Default cut-off 6, the threshold used
#'   by the authors for the original score.
#' @export
pars <- function(data, missing = c("na", "absent"), cutoff = 6) {
  missing <- match.arg(missing)
  f <- function(x) get_flag(data, x, missing)
  point_score(
    list(2 * f("parental_asthma"), 2 * f("eczema_before_3"), 3 * f("wheeze_apart_from_colds"),
         3 * f("wheeze_early"), 2 * f("polysensitization"), 2 * f("african_ancestry")),
    max_points = c(2, 2, 3, 3, 2, 2),
    cutoff = cutoff
  )
}
