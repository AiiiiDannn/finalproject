# Permitless-carry adoption date and group for each state

A state's adoption date is the effective date of its first law that RAND
classifies as "shall issue (permit not required)".

## Usage

``` r
adoption_table(laws, first_year = 2014, last_year = 2024)
```

## Arguments

- laws:

  The `gunleg` data frame from this package.

- first_year, last_year:

  First and last study years. States that adopted before `first_year`
  are `"early adopter"`. States that adopted from `first_year` through
  `last_year` are `"adopting"`. All other states are `"permit"`.

## Value

A data frame with one row for each of the 50 states and D.C., and
columns `state`, `abbr`, `adopt_date`, `adopt_year`, `group` and
`rule_before` (the rule in force the day before adoption).

## Examples

``` r
data("gunleg", package = "finalproject")
adopt <- adoption_table(gunleg)
table(adopt$group)
#> 
#>      adopting early adopter        permit 
#>            25             4            22 
```
