# Discrimination and accuracy of each index

For each index: AUC of the score with DeLong 95% confidence interval,
and sensitivity, specificity, predictive values and likelihood ratios of
the positivity rule. For rule-based indices the score is the 0/1 result,
so the AUC equals (sensitivity + specificity) / 2. Children with a
missing value are dropped index by index. A point score can be missing
while its positivity is known (see
[indices](https://andrea-perri.github.io/asthmaindices/reference/indices.md)),
so accuracy uses `n` children and the AUC `n_auc`.

## Usage

``` r
validate_indices(data, outcome, indices = present_indices(data))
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

A data frame, one row per index.

## Examples

``` r
res <- asthma_indices(preschool_sim)
validate_indices(res, preschool_sim$asthma)
#>       index    n cases n_auc       auc auc_lower auc_upper positive_pct
#> 1      sAPI  985   336   985 0.5713025 0.5485248 0.5940801     9.949239
#> 2      lAPI  942   313   942 0.6706802 0.6386664 0.7026939    34.394904
#> 3      mAPI  991   341   991 0.5764133 0.5531092 0.5997173    10.797175
#> 4     ucAPI  998   345   998 0.6485052 0.6185808 0.6784297    26.653307
#> 5     PIAMA  994   342   970 0.7065766 0.6720045 0.7411487    30.784708
#> 6 Leicester  989   345   940 0.7363412 0.7024242 0.7702582    38.422649
#> 7       IoW 1000   346  1000 0.6836011 0.6503739 0.7168283    12.400000
#> 8      PARS  980   337   940 0.7167273 0.6823968 0.7510577    24.285714
#>   sensitivity specificity       ppv       npv   lr_pos    lr_neg
#> 1   0.1934524   0.9491525 0.6632653 0.6944758 3.804563 0.8497555
#> 2   0.5718850   0.7694754 0.5524691 0.7831715 2.480798 0.5563726
#> 3   0.2082111   0.9446154 0.6635514 0.6945701 3.759368 0.8382130
#> 4   0.4608696   0.8361409 0.5977444 0.7459016 2.812597 0.6447842
#> 5   0.5000000   0.7929448 0.5588235 0.7514535 2.414815 0.6305609
#> 6   0.6318841   0.7484472 0.5736842 0.7914614 2.511934 0.4918396
#> 7   0.2196532   0.9266055 0.6129032 0.6917808 2.992775 0.8421565
#> 8   0.4480712   0.8646967 0.6344538 0.7493261 3.311607 0.6382917
```
