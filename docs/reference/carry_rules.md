# Concealed-carry rules from the RAND law records

Keeps the RAND records on carrying a concealed weapon and turns their
effective and supersession dates into dates.

## Usage

``` r
carry_rules(laws)
```

## Arguments

- laws:

  The `gunleg` data frame from this package.

## Value

A data frame with one row per law record and columns `state`, `abbr`,
`rule`, `start` and `end`. `end` is `NA` while the law is still in
force.

## Examples

``` r
data("gunleg", package = "finalproject")
head(carry_rules(gunleg))
#>      state abbr                              rule      start        end
#> 1   Alaska   AK                        prohibited 1978-01-01 1994-10-01
#> 2   Alaska   AK                       shall issue 1994-10-01 2003-09-09
#> 3   Alaska   AK shall issue (permit not required) 2003-09-09       <NA>
#> 4  Alabama   AL                       shall issue 1975-01-01 2023-01-01
#> 5  Alabama   AL shall issue (permit not required) 2023-01-01       <NA>
#> 6 Arkansas   AR                        prohibited 1837-01-01 1995-02-23
```
