# Vignette 2. How did firearm death rates change after states adopted permitless carry?

## Abstract

Since 2015, 25 states have made it legal to carry a concealed handgun
without a permit. I analyzed whether states’ firearm death rates changed
after this. Using yearly death rates from the CDC and the adoption dates
from Vignette 1, I compared each state’s death rates before and after
adoption. I then compared these changes with those in the states that
continued to require a permit. Adopting states had higher firearm death
rates than permit states even before any of them adopted, and their
rates were also rising faster. After adoption, their rates rose by
approximately 0.6 deaths per 100,000 people more than in permit states.
This may be down to chance, but the difference is larger and less easily
explained by chance when states are weighted by population. In the 15
states with enough data from before adoption, a similar extra rise was
already there before the law. Homicide rates did not rise more in
adopting states. Therefore I cannot conclude that removing the permit
affected firearm death rates. However, this does not prove that there
was no effect.

Code

``` r

library(finalproject)
library(dplyr)
library(tidyr)
library(ggplot2)
library(ggbeeswarm)

data("gunleg", package = "finalproject")
data("cdcfiremort", package = "finalproject")
data("cdcmurd", package = "finalproject")

# same years and groups as Vignette 1
first_year <- 2014
last_year <- 2024
adopt <- adoption_table(gunleg, first_year, last_year)

group_colors <- c("adopting" = "#257de0", "permit" = "#f47230")
```

## Background

In [Vignette
1](https://AiiiiDannn.github.io/finalproject/articles/v1-permitless-carry.md)
I found when each of the 25 adopting states adopted permitless carry (no
permit is required to carry a concealed handgun). I also found that the
22 permit states tightened their other gun laws far more in the same
period. Throughout this project I am investigating whether states’
firearm death rates changed after they removed the permit. I use the
same groups as in Vignette 1, again from the
[`adoption_table()`](https://AiiiiDannn.github.io/finalproject/reference/adoption_table.md)
function, and exclude the 4 early adopters. Please refer to the
[Glossary](https://AiiiiDannn.github.io/finalproject/articles/glossary.md)
for the terms used.

## Data

Firearm and homicide death data are taken from the CDC’s National Center
for Health Statistics ([firearm
deaths](https://www.cdc.gov/nchs/state-stats/deaths/firearms.html),
[homicides](https://www.cdc.gov/nchs/state-stats/deaths/homicide.html)).
They are included in this package as `cdcfiremort` and `cdcmurd`. Each
row is one state in one year. `Death.Rate` shows how many deaths there
are per 100,000 people. It is age-adjusted, so that states with older or
younger populations can be compared. Firearm deaths include suicides,
homicides and accidental deaths. `cdcmurd` covers homicides by any
method, and I use it in Part 3.

Both tables contain data for 2005 and then 2014 to 2024, with no years
in between. I merge the firearm death rates with the groups identified
in Vignette 1:

Code

``` r

state_groups <- adopt |>
  select(state, group, adopt_year)

fire <- cdcfiremort |>
  select(state = Location, year = YEAR, rate = Death.Rate) |>
  left_join(state_groups, by = "state") |>
  filter(group != "early adopter")

fire$group <- factor(fire$group,
                     levels = c("permit", "adopting"))
```

Output

``` r

head(fire)
```

            state year rate    group adopt_year
    1     Alabama 2024 23.7 adopting       2023
    2    Arkansas 2024 20.6 adopting       2021
    3  California 2024  7.0   permit         NA
    4    Colorado 2024 15.3   permit         NA
    5 Connecticut 2024  5.8   permit         NA
    6    Delaware 2024 11.8   permit         NA

`cdcfiremort` has 612 rows, with 51 locations in each of 12 years. No
rate is missing.

## Objectives

I aim to answer the following questions using this data:

1.  Did adopting states already differ before they adopted?
2.  After lining up the adoption years, did firearm death rates change
    more in adopting states?
3.  Does the answer hold up?

## Part 1. Were the adopting states already different before they adopted?

If adopting and permit states already differed before adoption, then
later differences may simply be due to these pre-existing differences.
The first state adopted in 2015, so both 2005 and 2014 are pre-adoption
years. Below are the two groups in these years:

Code

``` r

before <- fire |>
  filter(year %in% c(2005, 2014)) |>
  pivot_wider(names_from = year, values_from = rate, names_prefix = "rate_") |>
  mutate(change = rate_2014 - rate_2005)

before |>
  summarize(states = n(), rate_2005 = round(mean(rate_2005), 1),
            rate_2014 = round(mean(rate_2014), 1),
            change = round(mean(change), 1), .by = group) |>
  knitr::kable(col.names = c("Group", "States", "2005", "2014", "Change"))
```

| Group    | States | 2005 | 2014 | Change |
|:---------|-------:|-----:|-----:|-------:|
| adopting |     25 | 12.0 | 13.2 |    1.2 |
| permit   |     22 |  9.5 |  8.8 |   -0.7 |

Adopting states had higher firearm death rates than permit states in
both years. And the difference increased: on average, the rate in
adopting states rose by 1.2 deaths per 100,000 people, whereas in permit
states it fell by 0.7. Below are the changes from 2005 to 2014 for
individual states:

Code

``` r

adopting <- before |> filter(group == "adopting")
permit <- before |> filter(group == "permit")

adopt_rise <- sum(adopting$change > 0)
permit_rise <- sum(permit$change > 0)

no_dc <- permit |> filter(state != "District of Columbia")
change_no_dc <- round(mean(no_dc$change), 1)


ggplot(before, aes(group, change, color = group)) +
  geom_hline(yintercept = 0, color = "gray60") +
  geom_beeswarm(size = 2) +
  scale_color_manual(values = group_colors) +
  labs(x = NULL, y = "Change in firearm death rate, 2005 to 2014",
       title = "Change before any state adopted") +
  theme_minimal() +
  theme(legend.position = "none")
```

![](v2-death-rates_files/figure-html/before-plot-1.png)

The rate rose in 21 of the 25 adopting states, but in only 9 of the 22
permit states. The point far below the rest is D.C., where the rate fell
by half, from 23.8 to 11.7. This drags down the average for permit
states, but even excluding D.C., permit states show almost no change
(-0.1 on average).

To assess whether this difference is greater than would be expected by
chance, I performed a linear regression
([`lm()`](https://rdrr.io/r/stats/lm.html)). Here it simply compares the
average change in the two groups and gives a 95% confidence interval for
the difference.

Code

``` r

fit0 <- lm(change ~ group, data = before)

before_diff <- round(coef(fit0)[2], 1)
before_ci <- round(confint(fit0)[2, ], 1)
```

Output

``` r

coef(fit0)
```

      (Intercept) groupadopting
       -0.6818182     1.8418182 

``` r

confint(fit0)
```

                       2.5 %    97.5 %
    (Intercept)   -1.5856696 0.2220332
    groupadopting  0.6025196 3.0811168

The rate in adopting states rose by 1.8 more than in permit states. The
95% confidence interval runs from 0.6 to 3.1. A difference of zero would
mean that both groups changed by the same amount. Since zero is not
within this interval, I conclude that firearm death rates were already
rising faster in adopting states before any of them adopted.

Region may also contribute to this, as neighboring states tend to have
similar characteristics (for example, how rural they are). I allocated
each state to one of the four Census regions (with D.C. allocated to the
South):

Code

``` r

adopt$region <- as.character(state.region[match(adopt$state, state.name)])
adopt$region[adopt$state == "District of Columbia"] <- "South"

adopt |>
  filter(group != "early adopter") |>
  count(region, group) |>
  pivot_wider(names_from = group, values_from = n) |>
  knitr::kable(col.names = c("Region", "Adopting states", "Permit states"))
```

| Region        | Adopting states | Permit states |
|:--------------|----------------:|--------------:|
| North Central |               8 |             4 |
| Northeast     |               2 |             6 |
| South         |              12 |             5 |
| West          |               3 |             7 |

Most adopting states are in the South or the North Central region (the
Midwest). Permit states are more evenly spread across the four regions.

Therefore, before any state adopted, adopting states not only had higher
firearm death rates than permit states, but their rates were also rising
faster. Most of them were also in the South and Midwest. Directly
comparing the rates of the two groups would mix all of these factors up
with the effect of the law. So Part 2 compares each state’s rate after
adoption with its own rate before. Part 3 investigates whether the
faster rise that was already there can account for the result.

## Part 2. After lining up the adoption years, did firearm death rates change more in adopting states?

For each adopting state I compare death rates for up to three years
before and after it adopted. Each state uses its own adoption year. For
example, Texas adopted in 2021, so its “before” and “after” periods are
2018–2020 and 2022–2024. I leave out the adoption year itself, as the
law usually came into force partway through it. Louisiana and South
Carolina adopted in 2024 and so do not have any “after” years, so they
are excluded. This leaves 23 adopting states. States adopting in the
same year belong to the same cohort, and there are 7 cohorts.

However, death rates can also rise and fall across the whole country.
For instance, they jumped in 2020. So an increase in Texas after 2021
may simply reflect a national trend. To remove this effect, I look at
the permit states over the same years. Any extra increase in Texas,
above that seen in permit states, may therefore be due to removing the
permit.

Code

``` r

eligible <- adopt |>
  filter(group == "adopting", adopt_year < last_year)

years <- eligible$adopt_year
cohorts <- sort(unique(years))

# All possible cohorts for each state
lined <- fire |>
  filter(year >= first_year,
         group == "permit" | adopt_year < last_year) |>
  cross_join(tibble(cohort = cohorts)) |>
  mutate(time = year - cohort) |>
  filter(time != 0, abs(time) <= 3)

# Match adopting states to their actual adoption years
matched <- lined |>
  filter(group == "permit" | adopt_year == cohort)
```

Below are the average death rates for the two groups (−1 is the year
before adoption and 1 is the year after):

Code

``` r

permit_avg <- matched |>
  filter(group == "permit") |>
  summarize(permit = mean(rate), .by = c(cohort, time))

averages <- matched |>
  filter(group == "adopting") |>
  left_join(permit_avg, by = c("cohort", "time")) |>
  summarize(adopting = mean(rate),
            permit = mean(permit),
            .by = time)

averages$gap <- averages$adopting - averages$permit

gap_before <- round(averages$gap[averages$time == -1], 1)
gap_after <- averages$gap[averages$time > 0]

gap_min <- round(min(gap_after), 1)
gap_max <- round(max(gap_after), 1)

by_time <- averages |>
  select(time, adopting, permit) |>
  pivot_longer(c(adopting, permit),
               names_to = "group",
               values_to = "rate")

ggplot(by_time, aes(time, rate, color = group)) +
  geom_vline(xintercept = 0, linetype = "dashed", color = "gray60") +
  geom_line() +
  geom_point(size = 2) +
  scale_x_continuous(breaks = -3:3) +
  scale_color_manual(values = group_colors) +
  labs(x = "Years from adoption",
       y = "Firearm deaths per 100,000",
       title = "Firearm death rates around adoption",
       color = NULL) +
  theme_minimal()
```

![](v2-death-rates_files/figure-html/by-time-1.png)

Both groups saw increases in death rates, reflecting the national trend.
The rate in adopting states was consistently around 5 higher than in
permit states. This difference increased slightly after adoption. It
went from around 4.9 the year before to between 5.2 and 5.6 after.
However, the difference was already increasing before adoption.

To put a number on this, for each state I calculate its average death
rate after adoption minus its average before. Using linear regression, I
compare this change between the two groups. I also include the cohort,
so that adopting states are only compared with permit states over the
same years.

Code

``` r

changes <- matched |>
  summarize(before_rate = mean(rate[time < 0]),
            after_rate = mean(rate[time > 0]),
            .by = c(state, group, cohort))

changes$change <- changes$after_rate - changes$before_rate

fit <- lm(change ~ group + factor(cohort), data = changes)

obs_diff <- coef(fit)["groupadopting"]
obs_ci <- confint(fit)["groupadopting", ]
```

Output

``` r

obs_diff
```

    groupadopting
        0.6370179 

``` r

obs_ci
```

         2.5 %     97.5 %
    0.06019441 1.21384144 

The rate in adopting states rose by 0.64 per 100,000 more than in permit
states (95% confidence interval 0.06 to 1.21). However, each permit
state is used 7 times (once per cohort).
[`lm()`](https://rdrr.io/r/stats/lm.html) treats these as 7 different
states and so believes it has more data than it actually does, which
makes the confidence interval too narrow.

As in Vignette 1, I therefore carried out a permutation test. I randomly
selected 23 of the 45 states, assigned them the real adoption years, and
carried out the same analysis. I repeated this 10,000 times. If the law
had no effect, differences as large as the real one should occur often.

Code

``` r

set.seed(6657)

states <- unique(lined$state)
n_permit <- length(states) - length(years)

assigned_years <- c(years, rep(NA, n_permit))

# Calculate each state's change for every possible cohort
all_changes <- lined |>
  summarize(change = mean(rate[time > 0]) -
                     mean(rate[time < 0]),
            .by = c(state, cohort))

# Give every state the same weight for now
all_changes$weight <- 1

shuffle_diff <- function(data) {

  fake <- tibble(state = sample(states),
                 fake_year = assigned_years)

  fake$group <- ifelse(is.na(fake$fake_year),
                       "permit", "adopting")

  fake$group <- factor(fake$group,
                       levels = c("permit", "adopting"))

  shuffled_data <- data |>
    left_join(fake, by = "state") |>
    filter(group == "permit" | fake_year == cohort)

  model <- lm(change ~ group + factor(cohort),
              data = shuffled_data, weights = weight)

  coef(model)["groupadopting"]
}

shuffled <- replicate(10000, shuffle_diff(all_changes))

p_value <- mean(abs(shuffled) >= abs(obs_diff))
one_in <- round(1 / p_value)
```

Output

``` r

summary(shuffled)
```

         Min.   1st Qu.    Median      Mean   3rd Qu.      Max.
    -1.299561 -0.234699 -0.007335 -0.003837  0.222553  1.371710 

``` r

p_value
```

    [1] 0.0681

About 1 in 15 of the shuffles produced a difference as large as the real
one, up or down. So chance alone could still produce a difference this
large, although not very often.

After adoption, firearm death rates did rise slightly more in adopting
states, by around 0.6 per 100,000. However, this may have occurred by
chance. Further, the difference was already increasing before adoption,
so even this small extra rise may not be due to the law. Part 3 looks
into this further.

## Part 3. Does the answer hold up?

After Part 2 I wondered whether the adopting states’ rates would have
risen faster than the permit states’ even without the law, since the gap
was already growing before adoption.

I can use a placebo test to investigate this. I pretend that each state
adopted 3 years earlier and then look at the data before and after. In
reality Texas adopted in 2021, so I pretend this happened in 2018 and
compare 2015–2017 with 2019–2020. Texas still required a permit in all
these years, so the law can’t be responsible for any changes.

Only the 15 states that adopted between 2019 and 2023 have enough
earlier years for this test. I analyzed these states with the pretend
year and then with the actual year.

Code

``` r

# line up the years like in Part 2, but keep all of them
line_up <- function(rates) {
  rates |>
    filter(year >= 2014, !is.na(rate)) |>
    cross_join(tibble(cohort = cohorts)) |>
    filter(group == "permit" | adopt_year == cohort) |>
    mutate(time = year - cohort)
}

# about how many people live in each state, used as weights later
people <- cdcfiremort |>
  filter(YEAR >= 2014) |>
  summarize(people = mean(Deaths. / Death.Rate * 100000), .by = Location)

# how much more the adopting states changed, from the before years to the after years
get_diff <- function(data, before = -3:-1,
                     after = 1:3, weighted = FALSE) {

  changes <- data |>
    summarize(before_rate = mean(rate[time %in% before]),
              after_rate = mean(rate[time %in% after]),
              .by = c(state, group, cohort))

  changes$change <- changes$after_rate - changes$before_rate

  if (weighted) {
    changes <- left_join(changes, people,
                         by = c("state" = "Location"))

    model <- lm(change ~ group + factor(cohort),
                data = changes, weights = people)
  } else {
    model <- lm(change ~ group + factor(cohort),
                data = changes)
  }

  coef(model)["groupadopting"]
}

aligned <- line_up(fire)

late <- aligned |> filter(cohort >= 2019)

pretend_diff <- get_diff(late, before = -6:-4, after = -2:-1)
real_diff <- get_diff(late)
```

Output

``` r

pretend_diff
```

    groupadopting
        0.3089025 

``` r

real_diff
```

    groupadopting
         0.288512 

The two numbers are very similar. Firearm death rates in adopting states
rose by 0.31 more than in permit states with the pretend year, and by
0.29 more with the actual year. So the adopting states were already
rising faster before they removed permits, and I cannot attribute this
to the law. Ideally I would also test the other 8 states, as most of the
difference in Part 2 comes from them. However, they adopted between 2015
and 2017 and my yearly data begin in 2014.

I would also like to know whether the 0.64 in Part 2 came from a small
number of unusual years or states. First I removed 2020 and 2021, when
firearm deaths jumped. Then I put these two years back and removed the 7
permit states that had to loosen their permit rules in 2022 because of a
Supreme Court decision (*Bruen*). Next I used all years and states
again, but weighted states by their population, as until now every state
has counted the same. Population was not in my data, so I estimated it
from the number of deaths and the death rate. Lastly I returned to
counting every state the same, but replaced firearm deaths with
homicides. The CDC did not publish 28 homicide rates, all in six small
states, so these were left out.

Code

``` r

permit_states <- adopt$state[adopt$group == "permit"]

bruen <- gunleg |>
  filter(Law.Class == "carrying a concealed weapon (ccw)",
         Effective.Date.Year == 2022,
         State %in% permit_states) |>
  distinct(State)

state_codes <- adopt |>
  select(abbr, state, group, adopt_year)

murder <- cdcmurd |>
  mutate(abbr = ifelse(Location == "District of Columbia",
                       "DC", Location)) |>
  select(abbr, year = YEAR, rate = Death.Rate) |>
  left_join(state_codes, by = "abbr") |>
  filter(group != "early adopter")

murder$group <- factor(murder$group,
                       levels = c("permit", "adopting"))

no_2020_21 <- aligned |>
  filter(!year %in% c(2020, 2021))

no_bruen <- aligned |>
  filter(!state %in% bruen$State)

homicides <- line_up(murder)

weighted_diff <- get_diff(aligned, weighted = TRUE)

results <- tibble(
  comparison = c("Part 2 result",
                 "Without 2020 and 2021",
                 "Without the 7 Bruen states",
                 "Weighted by population",
                 "Homicides"),

  difference = c(obs_diff,
                 get_diff(no_2020_21),
                 get_diff(no_bruen),
                 weighted_diff,
                 get_diff(homicides))
)

knitr::kable(results, digits = 2,
             col.names = c("Comparison",
                           "Extra change in adopting states (per 100,000)"))
```

| Comparison                 | Extra change in adopting states (per 100,000) |
|:---------------------------|----------------------------------------------:|
| Part 2 result              |                                          0.64 |
| Without 2020 and 2021      |                                          0.71 |
| Without the 7 Bruen states |                                          0.51 |
| Weighted by population     |                                          0.85 |
| Homicides                  |                                         -0.04 |

The first 3 numbers are similar, so those years and states aren’t
responsible for the difference. I was surprised by the homicide number.
I had expected homicides to rise more in adopting states too, but there
is effectively no difference. Most firearm deaths are either suicides or
homicides, so if there truly is an extra rise, it may be suicides.
Unfortunately my data do not separate the two, so I can’t tell.

Weighting by population gives a larger difference of 0.85. I carried out
both the permutation and placebo tests again, using the same weights:

Code

``` r

set.seed(6657)

weighted_changes <- all_changes |>
  left_join(people, by = c("state" = "Location")) |>
  mutate(weight = people)

shuffled_weighted <- replicate(10000, shuffle_diff(weighted_changes))

p_weighted <- mean(abs(shuffled_weighted) >= abs(weighted_diff))

one_in_weighted <- round(1 / p_weighted)

pretend_weighted <- get_diff(late, before = -6:-4,
                             after = -2:-1, weighted = TRUE)

real_weighted <- get_diff(late, weighted = TRUE)
```

Output

``` r

p_weighted
```

    [1] 0.0156

``` r

pretend_weighted
```

    groupadopting
        0.6449673 

``` r

real_weighted
```

    groupadopting
        0.5549538 

Only around 1 in 64 shuffles produced such a big difference, so it is
less likely to be chance. However, the placebo test leads to the same
conclusion as before. In the 15 states, the rate rose by 0.64 more than
in permit states with the pretend year, and by 0.55 more with the actual
year. Therefore, in these states there was already a bigger rise than in
permit states before the law.

Therefore I cannot conclude that removing permits affected firearm death
rates. Rates in adopting states did rise slightly more, but where I
could check, they were already doing so before the law. This doesn’t
prove that the law has no effect, only that I am unable to detect one
with my data.

## Findings and limitations

**Part 1** asked whether adopting states already differed before they
adopted. The results show that they did differ: their firearm death
rates were higher than in permit states in both 2005 and 2014. Between
these years the average rate also rose in adopting states, while it fell
in permit states. Simply comparing the two groups therefore does not
show the effect of the law.

**Part 2** asked whether firearm death rates changed more in adopting
states after adoption. The results show a slightly larger rise in
adopting states, by around 0.6 per 100,000 more than in permit states.
However, this might just be chance. Permit states also tightened their
other gun laws far more during these years (see Vignette 1). This may
have helped to keep their death rates lower, and may partly account for
the difference.

**Part 3** asked whether this answer holds up. The difference was still
there without 2020 and 2021, and without the 7 states that changed their
permit rules. Weighting states by population made it larger (0.85) and
less likely to be chance. However, in the 15 states I was able to check,
an extra rise of a similar size was already there before the law, both
with and without weighting. Homicide rates also did not rise more in
adopting states. Therefore I cannot conclude that removing the permit
changed firearm death rates.

The main limitation is that my data only cover gun laws and death rates.
Other factors that influence firearm deaths (for example poverty, gun
ownership and drug overdoses) may also have changed differently in
adopting and permit states, and I am unable to separate these from the
effect of the law.

## AI Use Disclosure

- AI tool: ChatGPT
- How I Used AI
  - After finishing Parts 1 to 3, I asked the AI assistant to check
    whether this vignette carried out everything my proposal planned for
    it. It found that I had not weighted states by population (as noted
    within part 3). I then included a weighted analysis into part 3.
    Using death data and death rates I estimated the populations for
    each state. The Abstract and Findings were also revised.

Prompts Used (Summary)

- Here are my proposal and Vignette 2. Does Vignette 2 carry out every
  method the proposal lists for it? If anything is missing, tell me what
  it is.
