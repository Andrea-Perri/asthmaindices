# Compute several indices at once

Compute several indices at once

## Usage

``` r
asthma_indices(
  data,
  indices = names(INDEX_FUNS),
  missing = c("na", "absent"),
  cutoffs = list(),
  rename = NULL
)
```

## Arguments

- data:

  A data frame, one row per child, with the columns listed by
  [`index_items()`](https://andrea-perri.github.io/asthmaindices/reference/index_items.md)
  for the indices requested.

- indices:

  Index names (see
  [`index_items()`](https://andrea-perri.github.io/asthmaindices/reference/index_items.md));
  default all.

- missing:

  `"na"` or `"absent"`, see
  [indices](https://andrea-perri.github.io/asthmaindices/reference/indices.md).

- cutoffs:

  Named list of cut-offs replacing the defaults, e.g.
  `list(Leicester = 10)`.

- rename:

  Named character vector mapping package names to your column names,
  e.g. `c(parental_asthma = "pasma")`.

## Value

`data` with two columns per index: `<index>_score` and `<index>_pos`.

## Examples

``` r
res <- asthma_indices(preschool_sim)
colMeans(res[grep("_pos$", names(res))], na.rm = TRUE)
#>      sAPI_pos      lAPI_pos      mAPI_pos     ucAPI_pos     PIAMA_pos 
#>    0.09949239    0.34394904    0.10797175    0.26653307    0.30784708 
#> Leicester_pos       IoW_pos      PARS_pos 
#>    0.38422649    0.12400000    0.24285714 
```
