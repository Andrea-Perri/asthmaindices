# asthmaindices

[![R-CMD-check](https://github.com/Andrea-Perri/asthmaindices/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/Andrea-Perri/asthmaindices/actions/workflows/R-CMD-check.yaml)
![license](https://img.shields.io/badge/license-MIT-green)

Eight published childhood asthma prediction indices, computed for every
child in a cohort, and the tools to validate them against an observed
outcome.

| Index | Rule or score | Reference |
|----|----|----|
| `sAPI`, `lAPI` | Stringent / loose Asthma Predictive Index: (frequent) early wheeze + 1 major or 2 minor criteria | Castro-Rodriguez 2000 |
| `mAPI` | Modified API: ≥ 4 episodes/yr + 1 major (incl. aeroallergen sensitisation) or 2 minor | Guilbert 2004 |
| `ucAPI` | University of Cincinnati API: ≥ 2 episodes in 12 months + 1 major or 2 minor | Amin 2014 |
| `PIAMA` | Point score 0–55, positive ≥ 20 | Caudri 2009 |
| `Leicester` | Point score 0–15, positive ≥ 5 (≥ 10 high specificity) | Pescatore 2014 |
| `IoW` | Isle of Wight score 0–4 among early-life wheezers, positive ≥ 3 | Kurukulaaratchy 2003 |
| `PARS` | Pediatric Asthma Risk Score 0–14, positive ≥ 6 | Biagini Myers 2019 |

[`index_items()`](https://andrea-perri.github.io/asthmaindices/reference/index_items.md)
lists the input columns, default cut-off, original population and full
reference of each index. The PIAMA and Leicester points come from the
score charts of the original papers, and the tests reproduce the
published maxima (PIAMA 55, Leicester 15, PARS 14).

Online calculators work one child at a time. This package computes the
indices for a whole cohort and answers the questions of an external
validation: how well each index discriminates, whether the differences
are real, whether acting on it is worth it, and which children every
index misses.

## Install

``` r

# install.packages("remotes")
remotes::install_github("Andrea-Perri/asthmaindices")
```

## Usage

``` r

library(asthmaindices)

# your column names can differ: map them with `rename`
res <- asthma_indices(preschool_sim, missing = "na")

validate_indices(res, preschool_sim$asthma)
#>      index    n   auc auc_lower auc_upper sensitivity specificity   ppv   npv
#>       sAPI  985 0.571     0.549     0.594       0.193       0.949 0.663 0.694
#>       lAPI  942 0.671     0.639     0.703       0.572       0.769 0.552 0.783
#>       mAPI  991 0.576     0.553     0.600       0.208       0.945 0.664 0.695
#>      ucAPI  998 0.649     0.619     0.678       0.461       0.836 0.598 0.746
#>      PIAMA  994 0.707     0.672     0.741       0.500       0.793 0.559 0.751
#>  Leicester  989 0.736     0.702     0.770       0.632       0.748 0.574 0.791
#>        IoW 1000 0.684     0.650     0.717       0.220       0.927 0.613 0.692
#>       PARS  980 0.717     0.682     0.751       0.448       0.865 0.634 0.749
#> (columns cases, n_auc, positive_pct, lr_pos, lr_neg not shown)

compare_auc(res, preschool_sim$asthma, c("mAPI", "PIAMA", "PARS"))   # paired DeLong, Holm
net_benefit(res, preschool_sim$asthma)                               # decision curves
index_agreement(res)                                                 # pairwise kappa
attr(missed_by_all(res, preschool_sim$asthma), "share")              # cases negative on every index
#> [1] 0.219
```

`preschool_sim` is a simulated cohort of 1,000 children. The numbers
above show what the output looks like and say nothing about the indices.

## Missing data

Missing items are common in real cohorts: blood eosinophils are often
not measured, and questionnaires have gaps. With `missing = "na"`
(default) a missing item is not treated as absent:

- a **rule** is still decided when the known items settle it. A child
  without frequent wheeze is sAPI-negative whatever else is missing, and
  one with a known major criterion is positive;
- a **point score** is `NA`, but its positivity is still decided if the
  known points already reach the cut-off, or if the missing items could
  not bring the score up to it.

Otherwise the result is `NA`, and you can impute the items first
(e.g. with `mice`) and run
[`asthma_indices()`](https://andrea-perri.github.io/asthmaindices/reference/asthma_indices.md)
on each imputed data set. `missing = "absent"` applies the clinical
convention “not recorded = absent” and serves as a sensitivity analysis.

## Choices left to the user

- **“Frequent wheeze”** in the original API is a parental rating of 3 or
  more on a 1–5 scale; many studies use ≥ 4 episodes a year. It is a
  separate column (`wheeze_frequent`) so the definition stays visible.
- **Age range.** Each index was developed for a specific age and outcome
  ([`index_items()`](https://andrea-perri.github.io/asthmaindices/reference/index_items.md),
  column `population`). The functions do not filter by age; restrict the
  cohort as your question requires.
- **Proxies.** When a cohort lacks an item (e.g. parental inhaled
  medication for PIAMA), the substitute has to be stated in the paper;
  the package computes whatever you give it.

## Tests

The tests check every index against hand-computed cases: the boundary of
each rule, the role of each major and minor criterion, the published
maximum of each score, and every missing-data case. They also check the
validation functions against direct computations from the 2×2 table,
pROC and the net-benefit formula.

## Licence

MIT © 2026 Andrea Perri
