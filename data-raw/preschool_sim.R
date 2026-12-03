# Simulated preschool cohort used in examples and tests. Not real children.
# Run from the package root: Rscript data-raw/preschool_sim.R
set.seed(2026)
n <- 1000
risk <- rnorm(n) # latent asthma liability
p <- function(b0, b1 = 1) stats::plogis(b0 + b1 * risk)
flag <- function(b0, b1 = 1) stats::rbinom(n, 1, p(b0, b1)) == 1
age_years <- round(runif(n, 1, 6.9), 1)
male <- runif(n) < 0.52
wheeze_early <- flag(0.2, 1.2)
wheeze_episodes_12m <- ifelse(wheeze_early, rpois(n, exp(0.6 + 0.5 * risk)), rpois(n, 0.2))
wheeze_frequent <- wheeze_episodes_12m >= 4
parental_asthma <- flag(-1, 0.8)
eczema <- flag(-1.2, 0.7)
eczema_before_3 <- eczema & runif(n) < 0.8
aeroallergen_sensitization <- flag(-1.3, 0.9)
food_sensitization <- flag(-2.2, 0.6)
sim <- data.frame(
  id = sprintf("C%04d", seq_len(n)), age_years, male, wheeze_early, wheeze_frequent,
  wheeze_episodes_12m, wheeze_before_4 = wheeze_early | flag(-2, 0.5),
  wheeze_apart_from_colds = wheeze_early & flag(-1.2, 1),
  parental_asthma, parental_inhaled_medication = parental_asthma & runif(n) < 0.7,
  parents_wheeze_asthma_bronchitis = parental_asthma + (runif(n) < 0.15),
  family_asthma = parental_asthma | flag(-2.5, 0.5),
  eczema, eczema_before_3, allergic_rhinitis = flag(-1.5, 0.6),
  eosinophilia_4 = ifelse(runif(n) < 0.6, NA, flag(-1.5, 0.6)), # often not measured
  aeroallergen_sensitization, food_sensitization,
  milk_egg_sensitization = food_sensitization & runif(n) < 0.8,
  polysensitization = aeroallergen_sensitization & flag(-0.5, 0.5),
  spt_positive_4y = aeroallergen_sensitization | food_sensitization,
  african_ancestry = runif(n) < 0.05,
  post_term = runif(n) < 0.05, parental_education_low_medium = runif(n) < 0.55,
  serious_infections_12m = rpois(n, exp(-0.8 + 0.4 * risk)),
  recurrent_chest_infections_2y = flag(-1.8, 0.6), nasal_symptoms_1y = flag(-1, -0.4),
  activity_disturbance = pmin(rpois(n, exp(-1 + 0.7 * risk)), 2),
  shortness_of_breath = pmin(rpois(n, exp(-1 + 0.7 * risk)), 2),
  exercise_wheeze_cough = flag(-1.2, 0.8), aeroallergen_wheeze_cough = flag(-1.6, 0.8),
  asthma = flag(-1, 1.6)
)
# a few missing answers, as in real questionnaires
for (v in c("wheeze_apart_from_colds", "eczema_before_3", "activity_disturbance")) {
  sim[[v]][sample(n, 30)] <- NA
}
preschool_sim <- sim
save(preschool_sim, file = "data/preschool_sim.rda", compress = "xz")
