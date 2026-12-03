# Pairwise comparison of AUCs (paired DeLong test)

Each pair is compared on the children with both scores and the outcome
observed. p-values are Holm-adjusted across pairs.

## Usage

``` r
compare_auc(data, outcome, indices = present_indices(data))
```

## Arguments

- data:

  Output of
  [`asthma_indices()`](https://andrea-perri.github.io/asthmaindices/reference/asthma_indices.md).

- outcome:

  Logical (or 0/1) outcome, one per row, e.g. physician-diagnosed
  asthma.

- indices:

  Indices to evaluate; default all those present in `data`.

## Value

A data frame, one row per pair.

## Examples

``` r
res <- asthma_indices(preschool_sim)
compare_auc(res, preschool_sim$asthma, c("mAPI", "PIAMA", "PARS"))
#>   index_1 index_2   n     auc_1     auc_2          z            p       p_holm
#> 1    mAPI   PIAMA 962 0.5712459 0.7045619 -7.8285798 4.934116e-15 9.868232e-15
#> 2    mAPI    PARS 932 0.5684910 0.7152658 -8.3903529 4.846852e-17 1.454055e-16
#> 3   PIAMA    PARS 940 0.7108346 0.7167273 -0.4208618 6.738560e-01 6.738560e-01
```
