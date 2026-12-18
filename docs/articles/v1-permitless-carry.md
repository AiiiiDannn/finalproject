# Vignette 1. How did permitless carry spread, and what did the permit states do instead?

## Abstract

Since 2015, 25 states have permitted adults to carry a concealed
(hidden) handgun without needing to obtain a permit. Vignette 2
investigates whether this affected gun-related deaths. Here I prepare
for this analysis by identifying when each state introduced permitless
carry. I also identify changes to the other gun laws of those states
which continued to require a permit during the same period. Using data
provided by RAND on state gun laws, I found that the 25 states
introduced permitless carry at different times between 2015 and 2024;
the most in one year (6) did so in 2021. Right before introducing
permitless carry, all of these states issued a permit to anyone who met
the criteria. During the same period, permit states made their other gun
laws stricter around 6 times as often as adopting states, a difference
which is very unlikely to be chance. However, there is some overlap
between the two sets of states: some permit states made similarly few
changes to their laws as the adopting states did.

Code

``` r

library(finalproject)
library(dplyr)
library(tidyr)
library(ggplot2)
library(plotly)
library(class)

data("gunleg", package = "finalproject")

# years used in this project
first_year <- 2014
last_year <- 2024
years <- 1979:last_year

rules <- carry_rules(gunleg)
adopt <- adoption_table(gunleg, first_year, last_year)

n_adopt <- sum(adopt$group == "adopting")
n_permit <- sum(adopt$group == "permit")
```

Output

``` r

head(adopt)
```

        state abbr adopt_date adopt_year         group rule_before
    1 Vermont   VT 1903-06-30       1903 early adopter        <NA>
    2  Alaska   AK 2003-09-09       2003 early adopter shall issue
    3 Arizona   AZ 2010-07-29       2010 early adopter shall issue
    4 Wyoming   WY 2011-07-01       2011 early adopter shall issue
    5  Kansas   KS 2015-07-01       2015      adopting shall issue
    6   Maine   ME 2015-10-15       2015      adopting shall issue

## Background

Each state sets its own policies on allowing adults to carry concealed
handguns. Policies fall into four categories (from most to least
restrictive):

| Policy | Required to carry a concealed handgun |
|----|----|
| prohibited | Not allowed. |
| may issue | Permit (issued at the discretion of officials). |
| shall issue | Permit (officials must issue a permit to those meeting specific criteria, such as age and no criminal history). |
| shall issue (permit not required) | No permit. Adults can carry concealed handguns if they meet legal requirements. |

RAND uses a longer title for the last policy. I refer to it here as
**permitless carry**. A state *adopts* permitless carry on the day that
its permitless carry law comes into force. I divided states into three
categories:

- **Adopting states**: the 25 states which introduced permitless carry
  between 2015 and 2024.
- **Permit states**: the 22 places (21 states plus D.C.) which still
  required people to obtain a permit at the end of 2024.
- **Early adopters**: 4 states which introduced permitless carry prior
  to 2014 (Vermont, Alaska, Arizona and Wyoming). These states already
  had permitless carry in place at the start of the period analyzed
  here, so I excluded them from the comparisons.

For uncertain terms see the
[Glossary](https://AiiiiDannn.github.io/finalproject/articles/glossary.md).

## Data

Data was obtained from RAND’s State Firearm Law Database ([RAND
TLA243-2-v4](https://www.rand.org/pubs/tools/TLA243-2-v4.html)),
included in this package as `gunleg`. Each data row describes a change
(introduction, amendment or repeal) to a state’s gun law. For each law
change RAND provides the state, the type of law (`Law.Class`), the
specific policy (`Law.Class.Subtype`), the date that the law came into
force and the date on which it was superseded by another law. They also
specify whether the change made the law looser (`Permissive`) or
stricter (`Restrictive`).

Code

``` r

state_records <- table(gunleg$State)
ccw_loose <- sum(gunleg$Law.Class == "carrying a concealed weapon (ccw)" &
                   gunleg$Effect == "Permissive")
```

There are 1902 data rows for 51 locations (50 states and D.C.). Each
state has between 19 and 81 data rows (median 32). No effective date is
missing.

Code

``` r

gunleg |>
  count(Law.Class, Effect) |>
  pivot_wider(names_from = Effect, values_from = n, values_fill = 0) |>
  arrange(desc(Permissive + Restrictive)) |>
  knitr::kable()
```

| Law.Class                                     | Permissive | Restrictive |
|:----------------------------------------------|-----------:|------------:|
| minimum age                                   |         21 |         357 |
| background checks                             |         15 |         250 |
| prohibited possessor                          |          1 |         242 |
| firearm sales restrictions                    |          4 |         155 |
| carrying a concealed weapon (ccw)             |        117 |          25 |
| castle doctrine                               |        123 |           0 |
| waiting period                                |         34 |          77 |
| firearms in college/university                |         11 |          70 |
| local laws preempted by state                 |         62 |           2 |
| permit to purchase                            |          7 |          39 |
| open carry                                    |         24 |          18 |
| dealer license                                |          8 |          33 |
| child access laws                             |          0 |          39 |
| firearm removal at scene of domestic violence |          0 |          36 |
| required reporting of lost or stolen firearms |          0 |          34 |
| untraceable firearms                          |          0 |          26 |
| registration                                  |          2 |          21 |
| gun trafficking                               |          0 |          22 |
| safety training required                      |          0 |          16 |
| firearms in K-12 educational settings         |         11 |           0 |

The majority of law changes resulted in stricter policies (77% of all
data rows). By contrast, for concealed carry laws, 117 of 142 data rows
are permissive. Part 1 uses just the concealed carry data. Parts 2 and 3
use data from all the other types of law. Part 2 revisits this table.

## Objectives

Using the data I aim to answer the following questions:

1.  When did each state introduce permitless carry, and what policy was
    in force before this?
2.  Did permit states alter their other gun laws more than adopting
    states?
3.  Are the two sets of states genuinely distinct?

Part 1 also provides Vignette 2 with the dates on which states
introduced permitless carry.

## Part 1. When did each state adopt permitless carry, and what rule did it have before?

As Vignette 2 compares pre- and post-adoption death rates, each state
must have one adoption date. I obtain these from
[`adoption_table()`](https://AiiiiDannn.github.io/finalproject/reference/adoption_table.md),
which finds the first permitless carry law in each state. Below is a
list of states divided by the year they adopted:

Code

``` r

adopt |>
  filter(group == "adopting") |>
  summarize(n = n(), states = paste(state, collapse = ", "), .by = adopt_year) |>
  knitr::kable()
```

| adopt_year |   n | states                                          |
|-----------:|----:|:------------------------------------------------|
|       2015 |   2 | Kansas, Maine                                   |
|       2016 |   3 | Mississippi, West Virginia, Idaho               |
|       2017 |   3 | Missouri, New Hampshire, North Dakota           |
|       2019 |   3 | Kentucky, South Dakota, Oklahoma                |
|       2021 |   6 | Montana, Utah, Iowa, Tennessee, Arkansas, Texas |
|       2022 |   3 | Georgia, Ohio, Indiana                          |
|       2023 |   3 | Alabama, Florida, Nebraska                      |
|       2024 |   2 | South Carolina, Louisiana                       |

Between 2015 and 2024, 25 states adopted permitless carry. In most years
only a small number of states adopted. However, 6 states adopted in
2021, the most of any year.

[`adoption_table()`](https://AiiiiDannn.github.io/finalproject/reference/adoption_table.md)
also records the rule in force in each state the day before it adopted.
All of these were shall issue. Hence all states adopted permitless carry
from shall issue, never directly from may issue or prohibited.

However, this only relates to the day before the state adopted. I wanted
to investigate further and find out how long each state had been
operating under shall issue, and what rules were in force prior to this.
I therefore used
[`rule_in_force()`](https://AiiiiDannn.github.io/finalproject/reference/rule_in_force.md)
to find what rule was in force in each state on December 31 of each year
between 1979 and 2024, and plotted this in one graph. To see the rule
for a particular state and year, simply hover over the relevant cell.

Code

``` r

rule_colors <- c("prohibited" = "#84b9f3",
                 "may issue" = "#338ced",
                 "shall issue" = "#1b64be",
                 "shall issue (permit not required)" = "#0e3d7e",
                 "Overlapping records" = "#f47230",
                 "No record" = "#e3e3e3")

# one color per cell: no record, permitless, other overlap, or the rule itself
simplify_rule <- function(rule) {
  if (is.na(rule)) return("No record")
  if (grepl("permit not required", rule)) {
    return("shall issue (permit not required)")
  }
  if (grepl(" / ", rule)) return("Overlapping records")
  rule
}

timeline <- expand.grid(state = unique(rules$state), year = years,
                        stringsAsFactors = FALSE)
timeline$rule <- NA_character_

for (i in 1:nrow(timeline)) {
  state <- timeline$state[i]
  date <- paste0(timeline$year[i], "-12-31")
  timeline$rule[i] <- rule_in_force(rules, state, date)
}

timeline$plot_rule <- factor(sapply(timeline$rule, simplify_rule),
                             levels = names(rule_colors))

# earliest adopters at the top
timeline$state <- factor(timeline$state, levels = rev(adopt$state))


myp <- ggplot(timeline, aes(year, state, fill = plot_rule,
                            text = paste0(state, ", ", year, ": ", rule))) +
  geom_tile(color = "white", linewidth = 0.1) +
  scale_fill_manual(values = rule_colors, drop = FALSE) +
  labs(x = "Year (rule on December 31)", y = NULL, fill = "Rule",
       title = paste0("Concealed carry rule by state, ", min(years), "-", max(years))) +
  theme_minimal(base_size = 9) +
  theme(panel.grid = element_blank())

ggplotly(myp, tooltip = "text", height = 900)
```

Each row represents a state. Most of the adopting states (top section)
had already moved from either prohibited or may issue to shall issue
well before their adoption year. They then adopted permitless carry.
Permit states (lower section) typically remain on may issue or shall
issue. But after 2021, a small number of these move from may issue to
shall issue.

There are some orange and gray cells. For these states and years, RAND
lists two rules at once, or no rule at all. If one of the two rules is
permitless carry then I classify the cell as permitless carry, as no
permit is required. Below is a list of all such state-years:

Code

``` r

problems <- timeline |>
  filter(is.na(rule) | grepl(" / ", rule)) |>
  mutate(rule = ifelse(is.na(rule), "no record", rule)) |>
  summarize(years = ifelse(min(year) == max(year), as.character(min(year)),
                           paste(min(year), max(year), sep = "-")),
            n_years = n(), .by = c(state, rule))
knitr::kable(problems)
```

| state     | rule                                            | years     | n_years |
|:----------|:------------------------------------------------|:----------|--------:|
| Virginia  | no record                                       | 1979-1994 |      16 |
| Missouri  | prohibited / shall issue                        | 1981-2003 |      23 |
| Nebraska  | may issue / prohibited                          | 2006      |       1 |
| Louisiana | shall issue / shall issue (permit not required) | 2024      |       1 |

I checked these records against the law text. For example, Missouri
seems to have two rules from 1981, but one of them is about a permit to
buy a handgun, not to carry one. Only Virginia is still unclear, because
RAND has no record of its rule between 1975 and 1995. None of these
affect adoption dates, so Vignette 2 is unaffected.

While the table and timeline show when states adopted permitless carry,
they do not show where the states are. This is shown in the map below:

Code

``` r

period_colors <- c("Before 2014" = "#0e3d7e",
                   "2015-2018" = "#1b64be",
                   "2019-2021" = "#338ced",
                   "2022-2024" = "#84b9f3",
                   "Still needs a permit" = "#e3e3e3")

adopt <- adopt |>
  mutate(period = case_when(
    group == "permit" ~ "Still needs a permit",
    adopt_year < first_year ~ "Before 2014",
    adopt_year <= 2018 ~ "2015-2018",
    adopt_year <= 2021 ~ "2019-2021",
    TRUE ~ "2022-2024"
  ))
adopt$period <- factor(adopt$period, levels = names(period_colors))

us <- map_data("state") |>
  left_join(adopt |> mutate(region = tolower(state)) |> select(region, period),
            by = "region")

ggplot(us, aes(long, lat, group = group, fill = period)) +
  geom_polygon(color = "white", linewidth = 0.3) +
  coord_quickmap() +
  scale_fill_manual(values = period_colors, drop = FALSE) +
  labs(fill = "Adopted permitless carry",
       title = "When each state adopted permitless carry") +
  theme_void()
```

![](v1-permitless-carry_files/figure-html/map-1.png)

Alaska and Hawaii do not appear in `map_data("state")`, so they are
missing here (Alaska is an early adopter and Hawaii is a permit state).
Generally, adopting states are located in the South and the Midwest.
Permit states tend to be more spread out. States within the same area
may also have other things in common which can influence death rates, so
Vignette 2 also looks at region.

To summarize Part 1: each adopting state has one adoption date. Adoption
took place between 2015 and 2024, with the largest number of states
adopting in 2021. All states adopted permitless carry from shall issue.
Vignette 2 gets the same adoption dates and groups by calling
[`adoption_table()`](https://AiiiiDannn.github.io/finalproject/reference/adoption_table.md)
again.

## Part 2. Did permit states change their other gun laws more than adopting states did?

Apart from carry rules, states also alter various other gun laws, for
example background checks and age limits. Each change is either a
relaxation (RAND defines this as permissive) or a further restriction
(restrictive). Below I count how many changes of each type were made by
permit and adopting states between 2014 and 2024. Note that adopting
permitless carry is itself a relaxation, hence carry laws are excluded
from this count.

Code

``` r

ccw <- "carrying a concealed weapon (ccw)"

study_states <- adopt |>
  filter(group != "early adopter") |>
  select(state, group)

others <- gunleg |>
  filter(Law.Class != ccw,
         between(Effective.Date.Year, first_year, last_year)) |>
  inner_join(study_states, by = c("State" = "state"))

counts <- others |>
  count(State, Effect) |>
  pivot_wider(names_from = Effect, values_from = n)

per_state <- study_states |>
  left_join(counts, by = c("state" = "State"))

per_state$Permissive[is.na(per_state$Permissive)] <- 0
per_state$Restrictive[is.na(per_state$Restrictive)] <- 0

per_state$group <- factor(per_state$group,
                          levels = c("adopting", "permit"))
```

Output

``` r

head(per_state)
```

              state    group Permissive Restrictive
    1        Kansas adopting          1           1
    2         Maine adopting          0           5
    3   Mississippi adopting          2           0
    4 West Virginia adopting          0           0
    5         Idaho adopting          3           0
    6      Missouri adopting          2           1

I then sum across the states within each group:

Code

``` r

grp <- per_state |>
  summarize(states = n(), loosening = sum(Permissive),
            tightening = sum(Restrictive),
            tightening_per_state = round(mean(Restrictive), 1), .by = group)
knitr::kable(grp, col.names = c("Group", "States", "Loosening changes",
                                "Tightening changes", "Tightening changes per state"))
```

| Group | States | Loosening changes | Tightening changes | Tightening changes per state |
|:---|---:|---:|---:|---:|
| adopting | 25 | 28 | 33 | 1.3 |
| permit | 22 | 11 | 174 | 7.9 |

On average, a permit state made around 7.9 restrictive changes, and an
adopting state around 1.3.

Does such a big difference represent a genuine effect, or could it just
be due to random variation? A popular statistical tool for counts like
these is Poisson regression.

Code

``` r

fit <- glm(Restrictive ~ group, family = "poisson", data = per_state)

estimates <- exp(coef(fit))
ci <- exp(confint.default(fit))

rate_ratio <- round(estimates[2], 1)
lower <- round(ci[2, 1], 1)
upper <- round(ci[2, 2], 1)
```

Output

``` r

estimates    # adopting average, and permit / adopting ratio
```

    (Intercept) grouppermit
       1.320000    5.991736 

``` r

ci    # 95% confidence intervals
```

                    2.5 %   97.5 %
    (Intercept) 0.9384233 1.856731
    grouppermit 4.1298668 8.692991

Permit states made around 6 times as many restrictive changes as
adopting states. According to the 95% confidence interval, the actual
ratio most probably lies between 4.1 and 8.7. A ratio of 1 would
indicate no difference between permit and adopting states, but the whole
of this interval is well above 1. Therefore, there is a genuine
difference.

However, the Poisson model assumes that states within each group made
similar numbers of law changes. In fact, this was not the case: among
the permit states, Washington made 21 changes and California 18, while
some made none. We can check whether this assumption is reasonable using
a measure called dispersion, which should be around 1.

Code

``` r

dispersion <- sum(residuals(fit, type = "pearson")^2) / fit$df.residual
```

Output

``` r

dispersion
```

    [1] 3.572507

Instead it is 3.6. As the states varied so widely, the model is
over-confident, and the real range should be wider than given above.

To check the result without this assumption, I performed a permutation
test. This involved randomly reassigning which states count as permit
states (always keeping 22 permit and 25 adopting states), recalculating
the ratio, and repeating this process 10,000 times. If being a permit
state made no difference, ratios as large as the real one would occur
reasonably frequently.

Code

``` r

set.seed(6657)

ratio <- function(group) {

  changes <- per_state$Restrictive

  permit_mean <- mean(changes[group == "permit"])
  adopt_mean <- mean(changes[group == "adopting"])

  permit_mean / adopt_mean
}

obs_ratio <- ratio(per_state$group)

shuffled <- replicate(10000, ratio(sample(per_state$group)))
```

Output

``` r

obs_ratio
```

    [1] 5.991736

``` r

summary(shuffled)
```

       Min. 1st Qu.  Median    Mean 3rd Qu.    Max.
     0.2078  0.7761  0.9828  1.0477  1.2639  3.3872 

The highest ratio from the 10,000 permutations was 3.4, so none of them
reached the real ratio of 6. This confirms that the difference is very
unlikely to be random variation, even without relying on the Poisson
model.

Finally, returning to Vignette 2: if states changed other gun laws in
the same year they adopted permitless carry, then changes in their death
rates following adoption could come from these other laws. Therefore I
counted how many other law changes each adopting state made in its year
of adoption.

Code

``` r

adopting_states <- adopt |>
  filter(group == "adopting") |>
  select(state, adopt_year)

same_year <- others |>
  inner_join(adopting_states, by = c("State" = "state")) |>
  filter(Effective.Date.Year == adopt_year)
```

Output

``` r

same_year |> select(State, adopt_year, Law.Class, Effect)
```

         State adopt_year       Law.Class      Effect
    1 Arkansas       2021 castle doctrine  Permissive
    2     Iowa       2021  waiting period Restrictive
    3 Missouri       2017 gun trafficking Restrictive

Just 3 such changes were made by the 25 adopting states collectively.
Hence, permitless carry was generally not introduced alongside other new
gun laws.

In summary, permit states tightened their other gun laws far more than
adopting states. This should be kept in mind when reading Vignette 2.
Adopting states made almost no other gun law changes in the year they
adopted. Thus changes in death rates right after adoption are unlikely
to come from other new gun laws in those states.

## Part 3. Do the two groups of states really look like two separate groups?

Part 2 looked at group averages, and an average can be misleading. A
small number of permit states which altered lots of gun laws could raise
the average for the whole group, even if the majority of permit states
behaved similarly to adopting states. So in Part 3 I look at each state
individually.

As in Part 2, I counted each state’s changes to its gun laws between
2014 and 2024, again excluding carry laws. There are 19 kinds of gun
law, so each state has 19 counts. States with similar counts altered
their gun laws in a similar manner.

Code

``` r

by_law <- others |>
  count(State, Law.Class) |>
  pivot_wider(names_from = Law.Class,
              values_from = n,
              values_fill = 0)

profile <- study_states |>
  left_join(by_law, by = c("state" = "State"))

law_counts <- as.matrix(select(profile, -state, -group))

law_counts[is.na(law_counts)] <- 0
```

Output

``` r

dim(law_counts)    # states x kinds of law
```

    [1] 47 19

As there are 19 counts for each state, it is hard to show this visually.
Principal component analysis (PCA) condenses them down to 2 new values
(PC1 and PC2). These are chosen so that states with very different
counts still end up far away from each other, and states with similar
counts end up close together.

Code

``` r

pc <- prcomp(law_counts)
```

Output

``` r

summary(pc)$importance[, 1:2]    # how much of the differences PC1 and PC2 keep
```

                                PC1      PC2
    Standard deviation     1.941825 1.026065
    Proportion of Variance 0.482490 0.134720
    Cumulative Proportion  0.482490 0.617210

Together, PC1 and PC2 explain around 62% of the variation between
states. This is sufficiently high to see the general pattern. Hover over
a point to reveal which state it represents.

Code

``` r

pca_df <- data.frame(state = profile$state, group = profile$group,
                     PC1 = pc$x[, 1], PC2 = pc$x[, 2])

myp2 <- ggplot(pca_df, aes(PC1, PC2, color = group, text = state)) +
  geom_point(size = 2) +
  scale_color_manual(values = c("adopting" = "#257de0", "permit" = "#f47230")) +
  labs(title = "States by their law-change profiles, 2014-2024", color = NULL) +
  theme_minimal()

ggplotly(myp2, tooltip = "text")
```

Overall, states are spread out from left to right. PC1 is highly
correlated with the total number of changes that a state made (0.94).
Therefore, states towards the left made fewer changes and those towards
the right made more. Adopting states are mainly on the left. Several of
them did not change any gun laws, so they all fall directly on top of
each other at the far left. Permit states are generally further to the
right. However, some of them are mixed in with the adopting states.

Therefore, the groups are mostly separate. To measure this, I attempted
to predict which group each state belongs to based solely on its 19
counts. The k-nearest neighbors method (kNN) does this by identifying
the 5 states with the counts most similar to a given state. It then
predicts that the given state belongs to the group which the majority of
these 5 states are in. A state cannot be among its own 5 nearest
neighbors, so it is not used to predict its own group (known as
leave-one-out cross-validation).

Code

``` r

set.seed(6657)    # knn breaks ties at random
guess <- knn.cv(law_counts, profile$group, k = 5)

accuracy <- round(100 * mean(guess == profile$group))
baseline <- round(100 * n_adopt / nrow(profile))

wrong <- profile |> filter(guess != group)

wrong_adopt <- wrong |> filter(group == "adopting")
wrong_permit <- wrong |> filter(group == "permit")

adopt_names <- paste(wrong_adopt$state, collapse = " and ")
permit_names <- paste(wrong_permit$state, collapse = ", ")
```

Output

``` r

table(truth = profile$group, guess = guess)
```

              guess
    truth      adopting permit
      adopting       23      2
      permit          5     17

``` r

mean(guess == profile$group)
```

    [1] 0.8510638

kNN predicted the group correctly for 85% of the states. Merely saying
that all states are in the larger adopting group would be correct for
only 53%. The incorrect predictions are logical. Alabama and Florida are
adopting states which made more changes than the majority of adopting
states. Consequently, the majority of their 5 nearest neighbors were
permit states. Conversely, Maryland, Michigan, North Carolina,
Pennsylvania, Wisconsin are permit states which made fewer changes than
most permit states. Thus, most of their 5 nearest neighbors were
adopting states.

So the two groups really are different. Based only on their gun law
changes, most states were correctly allocated to their group. Yet the
boundary between the groups is not perfectly clear-cut. Some permit
states changed their gun laws about as little as adopting states.

Vignette 2 compares the adopting states with all of the permit states.
Hence the comparison group is varied: it includes both very active and
fairly quiet states.

## Findings and limitations

**Part 1** asked when each state adopted permitless carry, and what rule
it had before. All 25 adopting states have a specific date of adoption,
between 2015 and 2024. Right before this date, they all issued permits
to anyone who met the criteria. Therefore, in every instance, the
transition was from “a permit for anyone who qualifies” to “no permit
needed”.

**Part 2** asked whether permit states changed their other gun laws more
than adopting states. The results show that permit states tightened
these laws approximately 6 times as often. Thus, if gun deaths changed
differently in the two groups, these other laws may play a role.
Nevertheless, adopting states almost never introduced other gun laws in
the same year that they removed the permit requirement.

**Part 3** asked whether there are truly two distinct groups of states.
The results show that the groups are mostly distinct: based purely on
states’ gun law changes, 85% were correctly allocated to their group.
However, some permit states changed their gun laws about as little as
adopting states.

There are two limitations to this vignette. Firstly, RAND does not show
how big each change is. Consequently, I was only able to count changes,
so minor amendments were treated identically to major new laws.
Secondly, I departed from my proposal in two ways. Rather than using a
chi-squared test on all law changes, Part 3 looks at states
individually, so a minority of highly active states cannot dominate the
result. And rather than plotting law changes around adoption, Part 2
checks the adoption year itself, because almost no other gun laws were
changed around this time.

## AI Use Disclosure

- AI tools: ChatGPT
- How I Used AI
  - ChatGPT suggested the file structure for the project (shared
    functions in `R/carry.R`, one `.qmd` file per vignette). I
    implemented the three functions. Then the AI assistant added the
    roxygen documentation to the functions in `R/carry.R`.
  - I asked the assistant how to keep the numbers in the text up to date
    without editing them by hand in the `.qmd`. It suggested inline R
    code, so the numbers are computed each time the page is built.
    During the following interactions, I provided AI with my code and
    explanation, then asked it to convert plain text to text with
    variable `` `r script` `` such that I don’t need to update the
    number that much.
  - The AI assistant helped me analyze the Poisson regression results
    and pointed out that the counts were overdispersed. I then wrote the
    code for the dispersion check, and following its suggestion I used a
    permutation test to deal with the overdispersion.
  - I asked the AI assistant how to show the important output of each
    code chunk while keeping it out of the way, since `code-fold` only
    folds the code. It suggested putting the printing code in a separate
    chunk inside an HTML `<details>` tag, with `'code-fold'=FALSE`, so
    the code and its output show together under an “Output” arrow.

Prompts Used (Summary)

- My project has two vignettes that use the same data. How should I
  organize the code and files?
- Add roxygen documentation to the three functions in `R/carry.R`.
- How can I keep the numbers in my text up to date without editing them
  by hand in the `.qmd`?
- Here is my code and the paragraph that explains it. Replace the
  computed numbers in the text with inline R code.
- Here is my Poisson regression output. Can I trust these results?
- The dispersion is much larger than 1. How can I check the result
  without relying on the Poisson model?
- `code-fold` only folds the code. How can I display (but hide) key
  outputs relating to each code section?
