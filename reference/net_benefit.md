# Decision curve: net benefit of acting on a positive index

Net benefit at threshold probability `pt` is TP/n - FP/n \* pt / (1 -
pt) (Vickers & Elkin 2006), compared with acting on every child
(`"treat all"`) and on none (net benefit 0). Computed on the children
with all requested indices and the outcome observed, so every curve uses
the same children.

## Usage

``` r
net_benefit(
  data,
  outcome,
  indices = present_indices(data),
  thresholds = seq(0.05, 0.6, by = 0.05)
)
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

- thresholds:

  Threshold probabilities.

## Value

A long data frame: `strategy`, `threshold`, `net_benefit`.

## Examples

``` r
res <- asthma_indices(preschool_sim)
nb <- net_benefit(res, preschool_sim$asthma)
head(nb)
#>   strategy threshold net_benefit
#> 1     sAPI      0.05  0.06583252
#> 2     sAPI      0.10  0.06385557
#> 3     sAPI      0.15  0.06164603
#> 4     sAPI      0.20  0.05916031
#> 5     sAPI      0.25  0.05634315
#> 6     sAPI      0.30  0.05312354
```
