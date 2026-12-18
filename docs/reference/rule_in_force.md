# Concealed-carry rule in force in a state on a date

Concealed-carry rule in force in a state on a date

## Usage

``` r
rule_in_force(rules, state, date)
```

## Arguments

- rules:

  Output of
  [`carry_rules()`](https://AiiiiDannn.github.io/finalproject/reference/carry_rules.md).

- state:

  Full state name, such as `"Texas"`.

- date:

  A date, or a string such as `"2021-09-01"`.

## Value

The rule as a string. If two records overlap, both rules are returned,
joined by `" / "`. `NA` if no record covers the date.

## Examples

``` r
data("gunleg", package = "finalproject")
rules <- carry_rules(gunleg)
rule_in_force(rules, "Texas", "2021-08-31")
#> [1] "shall issue"
rule_in_force(rules, "Texas", "2021-09-01")
#> [1] "shall issue (permit not required)"
```
