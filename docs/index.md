# Permitless carry and gun deaths in US states

Since 2015, 25 states in the USA no longer require people to obtain a
permit to carry a concealed handgun. This is known as permitless carry.
I want to find out whether gun deaths changed in these states after they
removed the permit, compared to the states that still require one. I do
this by analyzing both groups of states between 2014 and 2024.

There are two parts to my project. [Vignette
1](https://aiiiidannn.github.io/finalproject/articles/v1-permitless-carry.html)
identifies when each state removed the permit, and how the states that
kept permits changed their other gun laws in the same years. [Vignette
2](https://aiiiidannn.github.io/finalproject/articles/v2-death-rates.html)
analyzes how gun death rates changed after each state removed the
permit. You can also read my
[proposal](https://aiiiidannn.github.io/finalproject/articles/proposal.html),
and use the
[Glossary](https://aiiiidannn.github.io/finalproject/articles/glossary.html)
for any terms you are unsure about.

## Results

After states removed the permit, their gun death rates rose slightly
more than in the states that still require one. However, in the 15
states I could check, this was already happening before the permit was
removed. Therefore I cannot conclude that removing permits affected gun
deaths, but I also cannot rule it out.

![Line graph of average gun death rates in adopting and permit states,
from 3 years before to 3 years after
adoption](reference/figures/death-rates-around-adoption.png)

Line graph of average gun death rates in adopting and permit states,
from 3 years before to 3 years after adoption

*Average gun death rates before and after states removed the permit (0
is the year they removed it). The difference between the lines increases
slightly, but it was already increasing before.*

## Data

Data were obtained from the [RAND State Firearm Law
Database](https://www.rand.org/pubs/tools/TLA243-2-v4.html) and the
CDC’s yearly death rates by state for
[firearms](https://www.cdc.gov/nchs/state-stats/deaths/firearms.html)
and
[homicides](https://www.cdc.gov/nchs/state-stats/deaths/homicide.html).
