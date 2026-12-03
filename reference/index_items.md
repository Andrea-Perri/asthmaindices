# Items, cut-offs and references of each index

Items, cut-offs and references of each index

## Usage

``` r
index_items()
```

## Value

A data frame with one row per index: function, items (input columns),
default cut-off, population the index was built for, and reference.

## Examples

``` r
index_items()[, c("index", "items")]
#>       index
#> 1      sAPI
#> 2      lAPI
#> 3      mAPI
#> 4     ucAPI
#> 5     PIAMA
#> 6 Leicester
#> 7       IoW
#> 8      PARS
#>                                                                                                                                                                                                  items
#> 1                                                                                                 wheeze_frequent, parental_asthma, eczema, allergic_rhinitis, wheeze_apart_from_colds, eosinophilia_4
#> 2                                                                                                    wheeze_early, parental_asthma, eczema, allergic_rhinitis, wheeze_apart_from_colds, eosinophilia_4
#> 3                                                                wheeze_episodes_12m, parental_asthma, eczema, aeroallergen_sensitization, food_sensitization, wheeze_apart_from_colds, eosinophilia_4
#> 4                                                         wheeze_episodes_12m, parental_asthma, aeroallergen_sensitization, eczema, wheeze_apart_from_colds, allergic_rhinitis, milk_egg_sensitization
#> 5                                            male, post_term, parental_education_low_medium, parental_inhaled_medication, wheeze_episodes_12m, wheeze_apart_from_colds, serious_infections_12m, eczema
#> 6 male, age_years, wheeze_apart_from_colds, wheeze_episodes_12m, activity_disturbance, shortness_of_breath, exercise_wheeze_cough, aeroallergen_wheeze_cough, eczema, parents_wheeze_asthma_bronchitis
#> 7                                                                                                    wheeze_before_4, family_asthma, recurrent_chest_infections_2y, spt_positive_4y, nasal_symptoms_1y
#> 8                                                                                         parental_asthma, eczema_before_3, wheeze_apart_from_colds, wheeze_early, polysensitization, african_ancestry
```
