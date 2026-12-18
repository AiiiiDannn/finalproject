# Glossary

Below are the terms in this project that I had to look up or got wrong
at first. I’ve noted them here as a guide to anything that may be
unclear in the vignettes.

## Gun law words

**Concealed carry.** Carrying a handgun in public, out of sight (for
example under your clothes or in a bag).

**Permit.** Authorization from the state to carry a concealed handgun.

There are four types of carry rules, listed here from strictest to
loosest. Initially I thought that “shall issue” was a strict rule, but
it is in fact the looser of the two permit rules. “Shall” refers to what
the officials must do: they *shall* (have to) give you the permit.

- **Prohibited.** No one can carry a concealed handgun.
- **May issue.** You require a permit. Officials can refuse to give you
  one even if you meet all the requirements.
- **Shall issue.** You require a permit. Officials must give one to
  anyone who meets the requirements (such as age and no criminal
  history).
- **Permitless carry.** You don’t need a permit. Adults who are allowed
  to own guns can carry a handgun concealed. RAND’s term for this is
  “shall issue (permit not required)”. This is long and easily confused
  with “shall issue”, so I use my own term.

**Adoption date.** The day a state’s permitless carry law came into
force.

**Adopting states.** The 25 states which adopted permitless carry
between 2015 and 2024.

**Permit states.** The 22 places (21 states and D.C.) which still
required a permit at the end of 2024.

**Early adopters.** Vermont, Alaska, Arizona and Wyoming. They adopted
permitless carry before 2014, so they already had it when my study
period began. I exclude these states.

**Cohort.** A group of states that adopted in the same year, such as the
6 states which adopted in 2021. I use this word in Vignette 2.

**Type of law.** RAND sorts gun laws by topic (for instance background
checks, waiting periods and age limits). They call these topics law
classes. There are 20 of them, and concealed carry is one.

**Loosening and tightening.** Whether a law change makes it easier
(loosening) or harder (tightening) to buy, carry or use guns. RAND’s
terms for these are permissive and restrictive.

**Two rules or no rule.** Years when RAND lists two different carry
rules for the same state at the same time, or no rule at all. This only
happens for 4 states: Missouri, Nebraska, Louisiana and Virginia.

## Statistics words

**Dispersion.** Checks whether the data are as spread out as the Poisson
model expects. Values around 1 are fine. Values well above 1 mean that
the states differ more than the model expects, so the model’s confidence
interval is too narrow. Interestingly, the model gave a clear answer,
and it was only by checking the dispersion that I realized it was too
confident.

**Permutation test.** Randomly reassign states to the groups,
recalculate the result, and repeat this many times. If the real result
is bigger than nearly all of the reassigned ones, it is unlikely to be
chance. I particularly like this method because it doesn’t need any
assumption about how the data are spread, so it avoids the dispersion
problem.
