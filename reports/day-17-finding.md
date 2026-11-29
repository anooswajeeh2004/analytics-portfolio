# Day 17 — The Experiment That Was Broken

## 1. The Question

Was Day 16's A/B test broken, and does its decision still hold after checking the data quality?

## 2. The Answer

The original dataset contained mismatched page assignments and duplicate user records. After cleaning the data and keeping one valid record per user, the regression results changed only slightly. The original decision to keep the old page still holds.

The experiment also passed the Sample Ratio Mismatch (SRM) check, but the peeking simulation showed that checking results every day can increase the chance of false positives.

![Peeking](figures/day-17-peeking.png)

## 3. What I Believed on Day 16, What Was True, and Why

I believed that the experiment results could be trusted once the conversion rates and regression results were calculated.

In fact, some users had mismatched page assignments, and some users appeared more than once in the dataset. These records needed to be checked before relying on the results.

The analysis also showed that repeatedly checking p-values during an experiment can increase the chance of a false positive. This is why data quality checks and a predefined testing plan are important.

## 4. What I Check First Now

Before interpreting A/B test results, I check the following:

1. **User uniqueness:** Each user should be counted only once.
2. **Group assignment:** Each user should belong to the correct experiment group.
3. **Page consistency:** Control users should receive the old page, and treatment users should receive the new page.
4. **Sample Ratio Mismatch (SRM):** The actual group sizes should match the planned split.
5. **Experiment duration:** The testing period and analysis plan should be defined before checking results.
6. **Statistical results:** I review the conversion rates, p-value, and confidence interval before making a decision.

**Final conclusion:** The Day 16 decision to keep the old page remained unchanged after cleaning the data. However, this analysis showed that checking data quality and following a predefined testing plan are necessary before trusting A/B test results.
