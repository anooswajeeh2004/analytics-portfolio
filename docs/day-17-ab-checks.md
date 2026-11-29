# Day 17 — The Experiment That Was Broken

## Part 0 — The Plan's Two Rules, and Your Guess

The experiment had two important rules:

1. Each user must belong to one group only and count once.
2. Control users must see the old page, while treatment users must see the new page.

These rules could break if users appear multiple times or if they see a page that does not match their assigned group.

**Initial Data Check:**

- Total rows: 294,478
- Unique users: 290,584
- Difference: 3,894 rows

**Exercise 0.a:**

There are 3,894 users with two rows, and no users with three or more rows.

**Business Answer:**

I have not fully checked the experiment data yet. The difference between the total rows and unique users shows that some users appear more than once. I need to investigate these records before trusting the results.

## Part 1 — Checking Group and Landing Page Consistency

I checked whether each user's assigned group matched the landing page they received.

- **290,585 rows** matched the expected group and landing page.
- **3,893 rows** had a mismatch.
- All 3,893 users with mismatched rows also had at least one matching row.

### Exercise 1.a — Mismatches by Day

I grouped the mismatched records by date and counted them.

The mismatches appeared throughout the experiment, from January 2 to January 24, 2017, rather than occurring on a single day.

### Exercise 1.b — Inspecting User 630320

User `630320` had two records:

- On January 7, the user was assigned to the control group and received `old_page`, which is correct.
- On January 12, the user was assigned to the treatment group but received `old_page`, which is incorrect.

This confirms that the user had one correctly assigned page and one mismatched page.

### Part 1 Conclusion

The dataset contains users who received a landing page that did not match their assigned experiment group. These inconsistencies need to be investigated before trusting the experiment results.

## Part 2 — One Row Per User

I created a cleaned dataset by keeping only records that matched the experiment rules. I sorted the records by timestamp and kept the earliest matching record for each user.

The cleaned dataset contains 290,584 rows and 290,584 unique users, confirming that each user appears only once.

In Exercise 2.a, I inspected user 773192 and found two matching records. Both belonged to the treatment group, showed the new page, and had the same conversion value. The records had different timestamps, so the cleaning process kept the earlier record.

**Business question:** Each user is now counted only once in the cleaned dataset. This makes the analysis more reliable by preventing duplicate records from giving some users extra weight.

## Part 3 — Day 16's Result, on the Cleaned Table

I reran the OLS regression using the cleaned dataset (`ab_clean`) to check whether removing mismatched and duplicate records changed the Day 16 results.

The results were:

| Metric                  |  Day 16: All rows | Day 17: Cleaned data |
| ----------------------- | ----------------: | -------------------: |
| Gap, in points          |             -0.15 |                -0.16 |
| 95% Confidence Interval |    -0.38 to +0.09 |       -0.39 to +0.08 |
| p-value                 |              0.22 |                 0.19 |
| Decision                | Keep the old page |    Keep the old page |

The results changed only slightly because the cleaning process removed approximately 1.3% of the original records.

**Exercise 3.a — Records Removed**

| Group     | Original records | Cleaned records | Removed records |
| --------- | ---------------: | --------------: | --------------: |
| Treatment |          147,276 |         145,310 |           1,966 |
| Control   |          147,202 |         145,274 |           1,928 |

The number of removed records was similar between both groups, with a difference of only 38 records.

**Business question:** The product team should still keep the old page. After cleaning the data, the confidence interval remained below the target improvement of 0.5 percentage points, so the new page did not demonstrate the required improvement.

## Part 4 — Did the Split Lose Users?

The experiment was planned with a 50/50 split between the control and treatment groups. If users leave one group more often than the other, the comparison may become unfair. This issue is called Sample Ratio Mismatch (SRM).

**Hypothetical example:** A split of 50,000 control users and 47,000 treatment users produced a very small p-value, indicating a mismatch.

**Real experiment results:**

| Group     |   Users |
| --------- | ------: |
| Treatment | 145,310 |
| Control   | 145,274 |

The Chi-Square test produced a p-value of 0.95. Since this is above the 0.001 threshold, the real experiment passed the SRM check.

**Exercise 4.a — Simulated 3% Treatment Loss**

After reducing the treatment group to 140,951 users, the test produced a p-value below 0.001. This indicated a sample ratio mismatch.

**Business question:** The real experiment did not show evidence of an uneven group split. However, the simulated 3% treatment loss created a clear mismatch, showing why checking group sizes is important before trusting experiment results.

## Part 5 — The Peeking Experiment

This part demonstrated why checking experiment results every day and stopping at the first p-value below 0.05 can lead to incorrect decisions.

An A/A test was simulated using two identical groups, each with a true conversion rate of 12% and 6,400 users per day.

**One simulation:** The p-value dropped to 0.03 on day 4, but increased to 0.36 by day 14. This showed that an early positive result could disappear as more data was collected.

**1,000 simulations over 14 days:**

| Checking method         | False positive rate |
| ----------------------- | ------------------: |
| Checking only on day 14 |                5.7% |
| Checking every day      |               22.4% |

**Exercise 5.a — Extending the Test to 28 Days**

The 28-day simulation produced 264 false positives out of 1,000 tests (26.4%). This was higher than the 224 false positives (22.4%) in the 14-day simulation.

**Business question:** Checking results every morning and stopping at the first p-value below 0.05 is not a reliable approach. The team should define the experiment duration and analysis plan in advance instead of making decisions based on repeated daily checks.
