# Agreement between indices and children missed by all of them

`index_agreement()` returns the matrix of pairwise Cohen's kappa between
the positivity of the indices (pairwise complete cases).
`missed_by_all()` flags the children with the outcome who are negative
on every index (children with any index missing are `NA`).

## Usage

``` r
index_agreement(data, indices = present_indices(data))

missed_by_all(data, outcome, indices = present_indices(data))
```

## Arguments

- data:

  Output of
  [`asthma_indices()`](https://andrea-perri.github.io/asthmaindices/reference/asthma_indices.md).

- indices:

  Indices to evaluate; default all those present in `data`.

- outcome:

  Logical (or 0/1) outcome, one per row, e.g. physician-diagnosed
  asthma.

## Value

`index_agreement()`: a square matrix. `missed_by_all()`: a logical
vector with attribute `share`, the proportion of cases missed by all.

## Examples

``` r
res <- asthma_indices(preschool_sim)
round(index_agreement(res), 2)
#>           sAPI lAPI mAPI ucAPI PIAMA Leicester  IoW PARS
#> sAPI      1.00 0.36 0.96  0.46  0.34      0.31 0.26 0.33
#> lAPI      0.36 1.00 0.34  0.70  0.63      0.51 0.31 0.63
#> mAPI      0.96 0.34 1.00  0.50  0.32      0.33 0.31 0.33
#> ucAPI     0.46 0.70 0.50  1.00  0.51      0.44 0.31 0.46
#> PIAMA     0.34 0.63 0.32  0.51  1.00      0.45 0.25 0.60
#> Leicester 0.31 0.51 0.33  0.44  0.45      1.00 0.22 0.40
#> IoW       0.26 0.31 0.31  0.31  0.25      0.22 1.00 0.26
#> PARS      0.33 0.63 0.33  0.46  0.60      0.40 0.26 1.00
attr(missed_by_all(res, preschool_sim$asthma), "share")
#> [1] 0.2186589
```
