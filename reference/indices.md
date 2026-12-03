# Asthma prediction indices

Each function computes one published index for every row of `data` and
returns a data frame with `score` and `positive`. For the rule-based
indices (the API family) `score` is the positivity as 0/1. Input columns
are listed by
[`index_items()`](https://andrea-perri.github.io/asthmaindices/reference/index_items.md);
flags are logical or 0/1.

## Usage

``` r
api_stringent(data, missing = c("na", "absent"))

api_loose(data, missing = c("na", "absent"))

api_modified(data, missing = c("na", "absent"))

api_cincinnati(data, missing = c("na", "absent"))

piama(data, missing = c("na", "absent"), cutoff = 20)

leicester(data, missing = c("na", "absent"), cutoff = 5)

isle_of_wight(data, missing = c("na", "absent"), cutoff = 3)

pars(data, missing = c("na", "absent"), cutoff = 6)
```

## Arguments

- data:

  A data frame, one row per child.

- missing:

  `"na"` or `"absent"`.

- cutoff:

  Score at or above which the index is positive.

## Value

A data frame with columns `score` and `positive`, one row per child.

## Details

**Missing items.** With `missing = "na"` (default) a missing item does
not count as absent. A rule is still decided when the known items settle
it, for example no frequent wheeze makes the stringent API negative
whatever else is missing, and so is a point score whose known points
already reach the cut-off. Otherwise the result is `NA`. With
`missing = "absent"` every missing item counts as absent, the usual
clinical convention.

## Functions

- `api_stringent()`: Stringent Asthma Predictive Index (Castro-Rodriguez
  et al. 2000): early frequent wheeze plus 1 major (parental asthma,
  eczema) or 2 minor criteria (allergic rhinitis, wheeze apart from
  colds, blood eosinophils at least 4%). The original definition of
  frequent wheeze is a parental rating of 3 or more on a 1-5 scale in
  the first 3 years; many studies use at least 4 episodes in a year.
  Supply it as `wheeze_frequent`.

- `api_loose()`: Loose Asthma Predictive Index: any wheeze in the first
  3 years (`wheeze_early`) plus the same major/minor criteria.

- `api_modified()`: Modified API (Guilbert et al. 2004): at least 4
  wheezing episodes in a year plus 1 major (parental asthma, eczema,
  sensitisation to at least 1 aeroallergen) or 2 minor criteria
  (sensitisation to milk, egg or peanut, wheeze apart from colds,
  eosinophils at least 4%).

- `api_cincinnati()`: University of Cincinnati API (Amin et al. 2014):
  at least 2 wheezing episodes in the previous 12 months plus 1 major
  (parental asthma, aeroallergen sensitisation, eczema) or 2 minor
  criteria (wheeze apart from colds, allergic rhinitis, sensitisation to
  milk or egg).

- `piama()`: PIAMA risk score (Caudri et al. 2009, range 0-55): male
  4.6, post-term delivery 7.3, medium/low education of at least one
  parent 4.2, inhaled medication of at least one parent 7.7, wheeze 1-3
  times/yr 4.2 or at least 4 times/yr 9.1, wheeze/dyspnoea apart from
  colds 7.1, serious infections 1-2 times/yr 4.6 or at least 3 times/yr
  6.9, eczema 8.2. Default cut-off 20 (sensitivity 60%, specificity 76%
  in the development cohort).

- `leicester()`: Leicester asthma prediction tool (Pescatore et al.
  2014, simplified score 0-15) for children aged 1-3 years: male 1; age
  2 or 3 completed years 1; wheeze without colds 1; more than 3 wheeze
  attacks in the past year 2; activity disturbance any 1, "a lot" 2;
  shortness of breath sometimes 2, always 3; exercise-related
  wheeze/cough 1; aeroallergen-related wheeze/cough 1; eczema 1;
  parental wheeze, asthma or bronchitis 1 per parent.
  `activity_disturbance` is coded 0 (none), 1 (some), 2 (a lot);
  `shortness_of_breath` 0 (never), 1 (sometimes), 2 (always). Default
  cut-off 5 (sensitivity 72%, specificity 71%); 10 is the
  high-specificity cut-off.

- `isle_of_wight()`: Isle of Wight score (Kurukulaaratchy et al. 2003)
  for persistence of early-life wheeze, one point each: family history
  of asthma (parents or siblings), recurrent chest infections at 2
  years, positive skin prick test at 4 years, and absence of recurrent
  nasal symptoms at 1 year. Defined for early-life wheezers (wheeze in
  the first 4 years, `wheeze_before_4`); other children score 0. Default
  cut-off 3.

- `pars()`: Pediatric Asthma Risk Score (Biagini Myers et al. 2019,
  range 0-14): parental asthma 2, eczema before age 3 years 2, wheeze
  apart from colds 3, wheeze before age 3 years 3, sensitisation to at
  least 2 aero- or food allergens 2, African ancestry 2. Default cut-off
  6, the threshold used by the authors for the original score.

## Examples

``` r
head(api_stringent(preschool_sim))
#>   score positive
#> 1     0    FALSE
#> 2     0    FALSE
#> 3     0    FALSE
#> 4     0    FALSE
#> 5     0    FALSE
#> 6     0    FALSE
head(piama(preschool_sim))
#>   score positive
#> 1  25.3     TRUE
#> 2   4.2    FALSE
#> 3  21.2     TRUE
#> 4   8.8    FALSE
#> 5   4.6    FALSE
#> 6  16.6    FALSE
```
