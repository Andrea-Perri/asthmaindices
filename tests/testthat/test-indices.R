child <- function(...) {
  base <- list(
    age_years = 2, male = FALSE, wheeze_early = FALSE, wheeze_frequent = FALSE,
    wheeze_episodes_12m = 0, wheeze_before_4 = FALSE, wheeze_apart_from_colds = FALSE,
    parental_asthma = FALSE, parental_inhaled_medication = FALSE,
    parents_wheeze_asthma_bronchitis = 0, family_asthma = FALSE, eczema = FALSE,
    eczema_before_3 = FALSE, allergic_rhinitis = FALSE, eosinophilia_4 = FALSE,
    aeroallergen_sensitization = FALSE, food_sensitization = FALSE,
    milk_egg_sensitization = FALSE, polysensitization = FALSE, spt_positive_4y = FALSE,
    african_ancestry = FALSE, post_term = FALSE, parental_education_low_medium = FALSE,
    serious_infections_12m = 0, recurrent_chest_infections_2y = FALSE,
    nasal_symptoms_1y = TRUE, activity_disturbance = 0, shortness_of_breath = 0,
    exercise_wheeze_cough = FALSE, aeroallergen_wheeze_cough = FALSE
  )
  as.data.frame(utils::modifyList(base, list(...)))
}

test_that("API family: wheeze requirement plus 1 major or 2 minor", {
  expect_false(api_stringent(child(parental_asthma = TRUE))$positive)       # no frequent wheeze
  expect_true(api_stringent(child(wheeze_frequent = TRUE, eczema = TRUE))$positive)
  expect_false(api_stringent(child(wheeze_frequent = TRUE, allergic_rhinitis = TRUE))$positive)
  expect_true(api_stringent(child(wheeze_frequent = TRUE, allergic_rhinitis = TRUE,
                                  eosinophilia_4 = TRUE))$positive)
  expect_true(api_loose(child(wheeze_early = TRUE, parental_asthma = TRUE))$positive)
  # aeroallergen sensitisation is major only in mAPI/ucAPI; mAPI needs >= 4 episodes
  x <- child(wheeze_episodes_12m = 3, aeroallergen_sensitization = TRUE)
  expect_false(api_stringent(transform(x, wheeze_frequent = TRUE))$positive)
  expect_false(api_modified(x)$positive)
  expect_true(api_modified(transform(x, wheeze_episodes_12m = 4))$positive)
  expect_true(api_cincinnati(transform(x, wheeze_episodes_12m = 2))$positive)
  # allergic rhinitis is minor in ucAPI, not in mAPI
  y <- child(wheeze_episodes_12m = 5, allergic_rhinitis = TRUE, wheeze_apart_from_colds = TRUE)
  expect_true(api_cincinnati(y)$positive)
  expect_false(api_modified(y)$positive)
})

test_that("missing items: decided when possible, NA otherwise, or absent", {
  x <- child(wheeze_frequent = TRUE, eczema = NA, parental_asthma = NA)
  expect_true(is.na(api_stringent(x)$positive))
  expect_false(api_stringent(x, missing = "absent")$positive)
  expect_false(api_stringent(transform(x, wheeze_frequent = FALSE))$positive) # rule settled
  expect_true(api_stringent(transform(x, parental_asthma = TRUE))$positive)   # one major known
  # minor: one known TRUE + one NA -> NA; two known TRUE -> TRUE
  z <- child(wheeze_frequent = TRUE, allergic_rhinitis = TRUE, eosinophilia_4 = NA)
  expect_true(is.na(api_stringent(z)$positive))
})

test_that("PIAMA points and range match Caudri et al. 2009", {
  top <- child(male = TRUE, post_term = TRUE, parental_education_low_medium = TRUE,
               parental_inhaled_medication = TRUE, wheeze_episodes_12m = 6,
               wheeze_apart_from_colds = TRUE, serious_infections_12m = 4, eczema = TRUE)
  expect_equal(piama(top)$score, 55.1)
  expect_equal(piama(child(wheeze_episodes_12m = 2, serious_infections_12m = 1))$score, 8.8)
  expect_equal(piama(child())$score, 0)
  r <- piama(child(eczema = TRUE, parental_inhaled_medication = TRUE, male = TRUE)) # 20.5
  expect_true(r$positive)
  expect_false(piama(child(eczema = TRUE, parental_inhaled_medication = TRUE))$positive)
  # known points already >= 20: positive even with a missing item
  m <- child(eczema = TRUE, parental_inhaled_medication = TRUE, male = TRUE, post_term = NA)
  expect_true(is.na(piama(m)$score) && piama(m)$positive)
  expect_false(piama(child(wheeze_episodes_12m = 4), cutoff = 10)$positive)
})

test_that("Leicester tool: maximum 15 and categorical items", {
  top <- child(male = TRUE, age_years = 3.5, wheeze_apart_from_colds = TRUE,
               wheeze_episodes_12m = 4, activity_disturbance = 2, shortness_of_breath = 2,
               exercise_wheeze_cough = TRUE, aeroallergen_wheeze_cough = TRUE, eczema = TRUE,
               parents_wheeze_asthma_bronchitis = 2)
  expect_equal(leicester(top)$score, 15)
  expect_equal(leicester(child(age_years = 1.9))$score, 0) # 1 completed year
  expect_equal(leicester(child(wheeze_episodes_12m = 3, shortness_of_breath = 1))$score, 3)
  expect_equal(leicester(child(age_years = 1, parents_wheeze_asthma_bronchitis = 3))$score, 2)
  expect_error(leicester(child(activity_disturbance = 3)), "0, 1, 2")
})

test_that("Isle of Wight score counts absent nasal symptoms and needs early wheeze", {
  x <- child(wheeze_before_4 = TRUE, family_asthma = TRUE, spt_positive_4y = TRUE,
             nasal_symptoms_1y = FALSE)
  expect_equal(isle_of_wight(x)$score, 3)
  expect_true(isle_of_wight(x)$positive)
  expect_equal(isle_of_wight(transform(x, wheeze_before_4 = FALSE))$score, 0)
  expect_false(isle_of_wight(transform(x, wheeze_before_4 = FALSE))$positive)
  expect_true(is.na(isle_of_wight(transform(x, wheeze_before_4 = NA))$positive))
})

test_that("PARS weights sum to 14 and cut-off 6", {
  top <- child(parental_asthma = TRUE, eczema_before_3 = TRUE, wheeze_apart_from_colds = TRUE,
               wheeze_early = TRUE, polysensitization = TRUE, african_ancestry = TRUE)
  expect_equal(pars(top)$score, 14)
  expect_true(pars(child(wheeze_early = TRUE, wheeze_apart_from_colds = TRUE))$positive) # 6
  expect_false(pars(child(wheeze_early = TRUE, parental_asthma = TRUE))$positive)         # 5
})

test_that("wrapper: all indices, rename, cut-offs and input checks", {
  res <- asthma_indices(preschool_sim)
  expect_equal(sum(grepl("_(score|pos)$", names(res))), 16)
  expect_equal(nrow(res), 1000)
  d <- preschool_sim
  names(d)[names(d) == "parental_asthma"] <- "pasma"
  r2 <- asthma_indices(d, "PARS", rename = c(parental_asthma = "pasma"))
  expect_equal(r2$PARS_score, res$PARS_score)
  r3 <- asthma_indices(preschool_sim, "Leicester", cutoffs = list(Leicester = 10))
  expect_lte(mean(r3$Leicester_pos, na.rm = TRUE), mean(res$Leicester_pos, na.rm = TRUE))
  expect_error(asthma_indices(preschool_sim, "XYZ"), "unknown")
  expect_error(asthma_indices(preschool_sim, "PARS", cutoffs = list(PIAMA = 1)), "not requested")
  expect_error(pars(child(parental_asthma = "yes")), "logical or 0/1")
  expect_error(pars(child()[, names(child()) != "parental_asthma"]), "required")
  expect_equal(nrow(index_items()), 8)
})
