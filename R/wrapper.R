INDEX_FUNS <- list(
  sAPI = "api_stringent", lAPI = "api_loose", mAPI = "api_modified", ucAPI = "api_cincinnati",
  PIAMA = "piama", Leicester = "leicester", IoW = "isle_of_wight", PARS = "pars"
)

#' Compute several indices at once
#'
#' @param data A data frame, one row per child, with the columns listed by
#'   [index_items()] for the indices requested.
#' @param indices Index names (see [index_items()]); default all.
#' @param missing `"na"` or `"absent"`, see [indices].
#' @param cutoffs Named list of cut-offs replacing the defaults, e.g.
#'   `list(Leicester = 10)`.
#' @param rename Named character vector mapping package names to your column
#'   names, e.g. `c(parental_asthma = "pasma")`.
#' @return `data` with two columns per index: `<index>_score` and `<index>_pos`.
#' @examples
#' res <- asthma_indices(preschool_sim)
#' colMeans(res[grep("_pos$", names(res))], na.rm = TRUE)
#' @export
asthma_indices <- function(data, indices = names(INDEX_FUNS), missing = c("na", "absent"),
                           cutoffs = list(), rename = NULL) {
  missing <- match.arg(missing)
  bad <- setdiff(indices, names(INDEX_FUNS))
  if (length(bad)) stop("unknown index: ", paste(bad, collapse = ", "), call. = FALSE)
  bad <- setdiff(names(cutoffs), indices)
  if (length(bad)) stop("cut-off given for an index not requested: ", paste(bad, collapse = ", "), call. = FALSE)
  d <- data
  if (length(rename)) {
    lost <- setdiff(rename, names(d))
    if (length(lost)) stop("columns not found: ", paste(lost, collapse = ", "), call. = FALSE)
    d[names(rename)] <- data[unname(rename)]
  }
  for (ix in indices) {
    args <- list(d, missing = missing)
    if (!is.null(cutoffs[[ix]])) args$cutoff <- cutoffs[[ix]]
    r <- do.call(INDEX_FUNS[[ix]], args)
    data[[paste0(ix, "_score")]] <- r$score
    data[[paste0(ix, "_pos")]] <- r$positive
  }
  data
}

#' Items, cut-offs and references of each index
#'
#' @return A data frame with one row per index: function, items (input
#'   columns), default cut-off, population the index was built for, and
#'   reference.
#' @examples
#' index_items()[, c("index", "items")]
#' @export
index_items <- function() {
  data.frame(
    index = names(INDEX_FUNS),
    fun = unlist(INDEX_FUNS, use.names = FALSE),
    items = c(
      "wheeze_frequent, parental_asthma, eczema, allergic_rhinitis, wheeze_apart_from_colds, eosinophilia_4",
      "wheeze_early, parental_asthma, eczema, allergic_rhinitis, wheeze_apart_from_colds, eosinophilia_4",
      "wheeze_episodes_12m, parental_asthma, eczema, aeroallergen_sensitization, food_sensitization, wheeze_apart_from_colds, eosinophilia_4",
      "wheeze_episodes_12m, parental_asthma, aeroallergen_sensitization, eczema, wheeze_apart_from_colds, allergic_rhinitis, milk_egg_sensitization",
      "male, post_term, parental_education_low_medium, parental_inhaled_medication, wheeze_episodes_12m, wheeze_apart_from_colds, serious_infections_12m, eczema",
      "male, age_years, wheeze_apart_from_colds, wheeze_episodes_12m, activity_disturbance, shortness_of_breath, exercise_wheeze_cough, aeroallergen_wheeze_cough, eczema, parents_wheeze_asthma_bronchitis",
      "wheeze_before_4, family_asthma, recurrent_chest_infections_2y, spt_positive_4y, nasal_symptoms_1y",
      "parental_asthma, eczema_before_3, wheeze_apart_from_colds, wheeze_early, polysensitization, african_ancestry"
    ),
    cutoff = c("rule", "rule", "rule", "rule", ">= 20 (0-55)", ">= 5 (0-15)", ">= 3 (0-4)", ">= 6 (0-14)"),
    population = c(
      "children <= 3 y with wheeze; asthma at 6-13 y",
      "children <= 3 y with wheeze; asthma at 6-13 y",
      "children <= 3 y with >= 4 wheezing episodes; asthma at school age",
      "high-risk birth cohort, assessed at 3 y; asthma at 7 y",
      "preschool children with wheeze or night cough, 0-4 y; asthma at 7-8 y",
      "children 1-3 y with wheeze or cough; asthma at 6-8 y",
      "early-life wheezers (first 4 y); persistent wheeze at 10 y",
      "children <= 3 y; asthma at 7 y"
    ),
    reference = c(
      "Castro-Rodriguez JA et al. Am J Respir Crit Care Med 2000;162:1403-6",
      "Castro-Rodriguez JA et al. Am J Respir Crit Care Med 2000;162:1403-6",
      "Guilbert TW et al. J Allergy Clin Immunol 2004;114:1282-7",
      "Amin P et al. J Allergy Clin Immunol Pract 2014;2:709-15",
      "Caudri D et al. J Allergy Clin Immunol 2009;124:903-10",
      "Pescatore AM et al. J Allergy Clin Immunol 2014;133:111-8",
      "Kurukulaaratchy RJ et al. Eur Respir J 2003;22:767-71",
      "Biagini Myers JM et al. J Allergy Clin Immunol 2019;143:1803-10"
    )
  )
}
