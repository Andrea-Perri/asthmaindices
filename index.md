# asthmaindices

[![R-CMD-check](https://github.com/Andrea-Perri/asthmaindices/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/Andrea-Perri/asthmaindices/actions/workflows/R-CMD-check.yaml)
![license](https://img.shields.io/badge/license-MIT-green)

Computes eight published childhood asthma prediction indices for every
child in a cohort and validates them against the observed outcome.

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
gives, for each index, the input columns, the default cut-off, the
population it was built on and the full reference. PIAMA and Leicester
points are taken from the score charts in the original papers; the tests
check the published maxima (PIAMA 55, Leicester 15, PARS 14).

The online calculators take one child at a time. Here the whole cohort
goes in, and the validation functions cover what an external validation
has to report: discrimination of each index, whether the differences
between indices hold up, net benefit, and the children that no index
picks up.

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
above only show the format of the output; they say nothing about how
good the indices are.

## Missing data

Real cohorts have missing items: blood eosinophils are often not
measured and questionnaires have gaps. With `missing = "na"` (the
default) a missing item is not taken as absent.

- A rule is still decided when the known items are enough. A child
  without frequent wheeze is sAPI-negative whatever else is missing, and
  a child with a known major criterion is positive.
- A point score is `NA`, but whether it is positive can still be
  decided: the known points may already reach the cut-off, or the
  missing items may be unable to bring the score up to it.

In every other case the result is `NA`. You can impute the items first
(for example with `mice`) and run
[`asthma_indices()`](https://andrea-perri.github.io/asthmaindices/reference/asthma_indices.md)
on each imputed data set. `missing = "absent"` follows the clinical
habit of reading “not recorded” as “absent” and is useful as a
sensitivity analysis.

## Choices left to the user

- In the original API, “frequent wheeze” is a parental rating of 3 or
  more on a 1–5 scale; many studies use ≥ 4 episodes a year instead. It
  has its own column (`wheeze_frequent`) so that the definition you used
  is explicit.
- Each index was built for a given age and outcome
  ([`index_items()`](https://andrea-perri.github.io/asthmaindices/reference/index_items.md),
  column `population`). The functions don’t filter by age: select the
  children your question is about.
- If your cohort lacks an item (e.g. parental inhaled medication for
  PIAMA) and you use a substitute, say so in the paper. The package uses
  whatever column you give it.

## Tests

The tests compare every index with cases worked out by hand: the
boundary of each rule, each major and minor criterion, the published
maximum of each score and each missing-data case. The validation
functions are checked against the 2×2 table, pROC and the net-benefit
formula.

## Licence

MIT © 2026 Andrea Perri
