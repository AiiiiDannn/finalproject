# BST 260 Final Project Proposal

**To the BST260 Teaching Team, Fall 2026**

In 2014, four U.S. states let adults carry a concealed handgun in public
without a permit. By the end of 2024, 29 states did. This change is
called permitless carry. In the same years, many states that kept their
permit rules added other gun restrictions. A first count of the RAND law
records shows about eight restrictive law changes per state from 2014 to
2024 among states that kept permits. States that adopted permitless
carry made about one each. My project asks whether firearm death rates
in these two groups of states also changed differently.

Earlier studies of looser concealed-carry laws disagree. A study of 1991
to 2015 found that states where officials must grant permits to
qualified applicants (shall issue) had 8.6% higher firearm homicide
rates than states where officials decide (may issue) ([Siegel et al.
2017](#ref-Siegel2017)). A study of 1986 to 2015 found no significant
association ([Hamill et al. 2019](#ref-Hamill2019)). Neither estimated
the effect of permitless carry itself. The first left it out because
only four states had it, and called for follow-up of states that adopted
it later ([Siegel et al. 2017](#ref-Siegel2017)). My project does that
follow-up for the 25 states that adopted it from 2015 through 2024. It
measures all firearm deaths, not only homicides.

The project has two vignettes, and the second builds on the first.

- **Vignette 1** uses the RAND State Firearm Law Database to describe
  how each state’s gun laws changed.
- **Vignette 2** uses CDC mortality data to compare how firearm death
  rates changed in the two groups of states.

## Research question and design

**Research question.** Did states that adopted permitless carry see a
larger change in their firearm death rate than states that kept permits
over the same years?

**Key terms.** *Permitless carry* means no permit is needed to carry a
concealed handgun. Before it, states issued permits under *may issue*
(officials decide) or *shall issue* (officials must grant a permit to
anyone who qualifies). *Adopting states* are the 25 states that adopted
permitless carry from 2015 through 2024. *Permit states* are the 22
jurisdictions (21 states and the District of Columbia) that still
required permits at the end of 2024. Four *early adopters* (Vermont,
Alaska, Arizona, Wyoming) adopted before 2014 and are left out of the
death-rate comparisons.

**Unit and population.** One state in one year, for the 50 states and
the District of Columbia. Law records cover 1979 to 2024. The CDC tables
cover 2005 and 2014 to 2024.

**Exposure and missing data.** A state’s adoption date is the effective
date of its first law that RAND classifies as “shall issue (permit not
required).” A state-year counts as exposed from the year after adoption.
The adoption year itself is only partly exposed, so it is left out of
before-and-after comparisons. All carry records have complete dates.
Three pre-2014 histories (Missouri, Virginia, Nebraska) have overlapping
or missing records, which I will check against the law text.

**Outcomes.** The main outcome is the age-adjusted firearm death rate
per 100,000 residents (`cdcfiremort`), a continuous rate with no missing
values. It combines suicides, homicides, and unintentional deaths. The
second outcome is the age-adjusted homicide rate from any method
(`cdcmurd`). CDC did not publish it for 28 state-years in six small
states. I will report these gaps and not fill them in.

**Confounders**, chosen before looking at death rates:

1.  **National trends,** such as the rise in firearm deaths in 2020
    and 2021. I compare groups over the same calendar years.
2.  **Lasting state differences.** I compare each state with its own
    earlier rates.
3.  **Region,** by the four Census regions.
4.  **Other gun-law changes,** counted in Vignette 1.
5.  **Changes in permit states’ own rules** after the 2022 *Bruen*
    decision (seven jurisdictions in RAND).

The package data do not show changes in poverty, urbanization, gun
ownership, or drug overdoses. I treat these as limitations.

## Vignette 1. How did permitless carry spread, and what did the permit states do instead?

This vignette uses `gunleg`, RAND’s records of state gun laws with
dates, citations, law text, and classifications. The `finalproject`
package includes a copy.

``` r

data("gunleg", package = "finalproject")
```

### Part 1. When did each state adopt permitless carry, and what rule did it have before?

I will turn each law’s start and end dates into the rule in force in
each state and year from 1979 to 2024. I will also record each law’s
conditions, such as age limits.

**Key methods:**

- **Rule-in-force function (`make_date()`,
  [`sapply()`](https://rdrr.io/r/base/lapply.html)).** Returns each
  state’s rule for any year.
- **Timeline plot and map (`ggplotly()`, `geom_polygon()`).** Shows each
  state’s rule by year and adoption year by state.

### Part 2. Did permit states change their other gun laws more than adopting states did?

RAND labels each law change as permissive or restrictive. I will compare
the counts from 2014 to 2024 between the two groups.

**Key methods:**

- **Chi-squared test and Poisson regression
  ([`chisq.test()`](https://rdrr.io/r/stats/chisq.test.html),
  [`glm()`](https://rdrr.io/r/stats/glm.html)).** Compare the mix and
  the rate of changes between groups.
- **Event-time view.** Counts years from adoption (-1 is the year
  before) to see if adopting states changed other laws near adoption.

### Part 3. Do the two groups of states look like two separate groups?

A group average can hide a few very active states. I will describe each
state by its law changes and check whether the groups separate.

**Key methods:**

- **Principal components (`pivot_wider()`,
  [`dist()`](https://rdrr.io/r/stats/dist.html),
  [`prcomp()`](https://rdrr.io/r/stats/prcomp.html)).** Plots states by
  their law-change profiles.
- **k-nearest neighbors with leave-one-out cross-validation (`knn()`).**
  Predicts each state’s group from the other states.

I will have Vignette 1 pass three things to Vignette 2: each state’s
adoption year and cohort (states that adopted in the same year), the
permit states’ own rule changes, and the count of other law changes.

## Vignette 2. How did firearm death rates change after states adopted permitless carry?

This vignette uses `cdcfiremort` and `cdcmurd`, annual age-adjusted
death rates by state from the CDC’s National Center for Health
Statistics. The `finalproject` package includes both.

``` r

data("cdcfiremort", package = "finalproject")
data("cdcmurd", package = "finalproject")
```

### Part 1. Were adopting states already different before they adopted?

If they were, a later difference says little about the law. I will
compare the two groups’ death rates in 2005 and 2014 and their change
between these years.

**Key methods:**

- **Table join (`left_join()`).** Adds the Vignette 1 results to the
  death-rate tables.
- **Baseline comparison (`geom_beeswarm()`,
  [`lm()`](https://rdrr.io/r/stats/lm.html)).** Compares the groups
  before any adoption.

### Part 2. After lining up adoption years, did death rates change more in adopting states?

States adopted in different years (Kansas in 2015, Texas in 2021), so a
yearly average mixes them. I will line up each cohort by its own
adoption year and compare it with the permit states over the same
calendar years, up to three years before and after. Twenty-three
adopting states in seven cohorts have years on both sides.

**Key methods:**

- **Group-by-period interaction
  ([`lm()`](https://rdrr.io/r/stats/lm.html)).** Estimates the extra
  change in adopting states, with 95% confidence intervals.
- **Permutation test (Monte Carlo simulation).** Reassigns adoption at
  random to see how easily chance gives a difference this large.

### Part 3. Does the answer hold up?

I will repeat the estimate under other choices and look at homicide
rates.

**Key methods:**

- **Sensitivity checks.** Drop 2020 and 2021, drop permit states changed
  by *Bruen*, and weight states by population.
- **Placebo test.** Gives cohorts false adoption years three or four
  years early. A difference would point to something other than the law.
- **Homicide comparison (`cdcmurd`).** If firearm death rates change but
  homicide rates do not, the change may come from suicides or
  unintentional deaths.

## What the project will report

Each vignette will document its data sources, give descriptive
statistics, state its objectives, and report findings and limitations.
The comparisons are observational and cohorts are small, and the results
will describe associations between law changes and death rates, not show
that a law caused a change.

## AI Use Disclosure

- AI tool: ChatGPT
- How I Used AI
  - I first used ChatGPT to organize the datasets that appeared in the
    course lecture and assignments (as well as those listed in
    finalproject instruction), to brainstorm as many topics where two
    datasets could be combined. I then compared them based on criterias
    like correlation strength, analysis difficulty. I selected the
    “gunleg” and “cdcfiremort” datasets, and then asked it to help
    assess whether these data were sufficient and whether additional
    data was needed. After determining the topic and the exact research
    questions for the two vignettes myself, I asked the AI to remind of
    me which methods to apply. After listing the methods I planned to
    use, I asked it to check whether each method could address the
    research questions for each vignette.
  - To revise the proposal, I proposed the directions for expanding it
    and asked an AI assistant to add to them and to judge which
    direction would work best. This included checking that my design can
    be carried out with the package data and whether more data are
    needed. After I finished a draft, I asked it for suggestions to make
    the text shorter and clearer.
  - To find motivating references, I asked an AI assistant for search
    keywords and for papers to read. After reading the papers, I asked
    it to check whether my understanding of each one was correct.

Prompts Used (Summary)

- Which datasets covered in the course can be combined for analysis? How
  do the various combinations compare in terms of relevance, analytical
  complexity, and novelty?
- I selected “gunleg” and “cdcfiremort.” Is the existing data sufficient
  to compare changes in mortality rates before and after the policy took
  effect? Do I need to supplement it with additional data?
- For these two vignettes, what methods can be applied? Can each method
  I listed address the corresponding research question?
- I want to revise and expand the proposal in this direction. Is the
  idea feasible? Consider how many methods from the course it covers,
  whether more data are needed, and whether the question is easy to
  understand.
- Does this plan repeat the content of the course assignments?
- I have finished the proposal draft. Please suggest how to make the
  text shorter and clearer.
- Give me keywords for finding papers that motivate a study of
  permitless carry and firearm deaths, and find some papers, so that I
  can accelerate the literature search.
- I read the Siegel paper and the Hamill paper. My understanding: Siegel
  says shall-issue states had higher firearm homicide, and they dropped
  the permitless carry states because only 4 states had it. Hamill says
  no significant association, and their data also stop in 2015. So I
  think neither paper really studied permitless carry. Is my
  understanding right?

## References

Hamill, Mark E., Matthew C. Hernandez, Kent R. Bailey, Martin D.
Zielinski, Miguel A. Matos, and Henry J. Schiller. 2019. “State Level
Firearm Concealed-Carry Legislation and Rates of Homicide and Other
Violent Crime.” *Journal of the American College of Surgeons* (United
States) 228 (1): 1–8.
<https://doi.org/10.1016/j.jamcollsurg.2018.08.694>.

Siegel, Michael, Ziming Xuan, Craig S. Ross, et al. 2017. “Easiness of
Legal Access to Concealed Firearm Permits and Homicide Rates in the
United States.” *American Journal of Public Health* (United States) 107
(12): 1923–29. <https://doi.org/10.2105/AJPH.2017.304057>.
