# Order Drop Checklist

## 1. Check the data

- Check for missing, incomplete, or invalid records.
- Tools used: SQL queries to check the newest dates in each table, order statuses, review dates, and daily order counts.

## 2. Check the calendar

- Compare equivalent periods before assuming a real decline.
- Tools used: Orders per day, weekday averages, weekly comparisons, and holiday data from `clean.holidays`.

## 3. Check the segments

- Determine whether the decline affects one group or multiple groups.
- Tools used: `pd.crosstab()` to compare orders by state, category, and customer type, plus seller counts.

## 4. Check the mix or the rate

- Determine whether the segment distribution changed or the rates within segments changed.
- Tools used: `pivot_table()`, `pd.crosstab(normalize="columns")`, and a weighted-average calculation.

## 5. Check a business reason

- Investigate possible business explanations only after checking the data and comparisons.
- Tools used: News research and comparisons of seller, carrier, and promised delivery times.
