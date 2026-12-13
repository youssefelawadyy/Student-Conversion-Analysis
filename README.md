# Student Conversion Analysis | SQL

An education-platform analytics project that examines how students progress from registration to their first course engagement and first recorded purchase. The project uses MySQL to build a reusable student-level dataset and measure watch-to-purchase conversion and time-to-conversion.

## Business objective

Understand how effectively students who engage with learning content become paying customers, how long key journey stages take, and where further investigation could improve onboarding and subscription conversion.

## Key results

Calculated from the supplied `365_student_conversion_dataset.csv` export of the student-level dataset:

| Metric | Result |
| --- | ---: |
| Eligible students with first-watch records | 20,255 |
| Students with a recorded purchase | 2,286 |
| Students without a recorded purchase | 17,969 |
| Watch-to-purchase conversion rate | 11.29% |
| Average registration-to-first-watch time | 3.42 days |
| Average first-watch-to-first-purchase time | 26.25 days |
| Median first-watch-to-first-purchase time | 1 day |
| Students who first watched on registration day | 85.02% |
| Purchasing students who purchased within 7 calendar days of first watch | 76.55% |

The average purchase delay is calculated only for students with a recorded purchase. The conversion rate is for the eligible first-watch cohort, not all registered students.

## Data sources

Database: `db_course_conversions` (MySQL).

| Source table | Fields used | Purpose |
| --- | --- | --- |
| `student_info` | `student_id`, `date_registered` | Student registration records |
| `student_engagement` | `student_id`, `date_watched` | Course engagement events |
| `student_purchases` | `student_id`, `date_purchased` | Recorded purchases |

The final view, `student_conversion_dataset`, contains one row per student in the supplied export, with six fields: `student_id`, `date_registered`, `first_date_watched`, `first_date_purchased`, `date_diff_reg_watch`, and `date_diff_watch_purch`.

Export date coverage: registration and first-watch dates run from 2021-12-01 to 2022-10-30; recorded first purchases run from 2021-12-01 to 2023-08-22. These are observed ranges, not a controlled observation window.

## Analytical workflow

1. **Explore the data:** preview the three source tables with `LIMIT`.
2. **Profile data quality:** compare row counts and distinct student counts in registration and engagement; check missing student IDs and watch dates in engagement.
3. **Identify milestones:** use `MIN()` and `GROUP BY` to obtain the first watch and first purchase for each student.
4. **Build the dataset:** combine the milestones using CTEs, an `INNER JOIN` to restrict the cohort to students with engagement records, and a `LEFT JOIN` to retain students without purchases.
5. **Apply a chronological rule:** keep students without a purchase or with a first watch on or before their first purchase.
6. **Calculate elapsed time:** use `DATEDIFF()` for registration-to-watch and watch-to-purchase intervals.
7. **Create a reusable SQL view:** calculate conversion and average journey durations from `student_conversion_dataset`.
8. **Validate and interpret:** independently profile the supplied CSV export and examine the alternative `CASE`-based KPI query in the original script.

## KPI definitions

| KPI | Calculation |
| --- | --- |
| Eligible students | `COUNT(*)` in the view |
| Purchasing students | `COUNT(first_date_purchased)` |
| Watch-to-purchase conversion | Purchasing students / eligible students × 100 |
| Average activation time | `AVG(date_diff_reg_watch)` |
| Average purchase time | `AVG(date_diff_watch_purch)` (NULL values ignored) |

### Important cohort distinction

The original script also includes an alternative CTE query using `CASE WHEN first_date_purchased >= first_date_watched THEN DATEDIFF(...) END`. Unlike the view, it retains students whose first purchase precedes their first watch in the denominator while giving them a NULL purchase interval. The two approaches can therefore produce different KPIs. All reported results above use the supplied export consistent with the view's chronological rule. The alternative query cannot be independently reproduced without the raw source tables.

## Insights and recommendations

- **Conversion opportunity:** 88.71% of eligible learners had no recorded purchase. Investigate barriers after first engagement, including content discovery, plan messaging, and checkout friction.
- **Early activation:** 85.02% first watched on their registration date. Preserve the low-friction entry experience and investigate the needs of slower starters.
- **Early purchase window:** 76.55% of purchasing students converted within seven calendar days; test timely, relevant follow-up after first watch.
- **Long-tail behavior:** the purchase delay averages 26.25 days but has a median of one day. Segment fast and delayed purchasers rather than relying on the average alone.

Recommendations are hypotheses for further testing; the dataset does not establish causal effects or quantify revenue uplift.

## Tools and SQL concepts

MySQL 8.0+, SQL, CTEs, Views, JOINs, GROUP BY, MIN, COUNT, DISTINCT, AVG, ROUND, DATEDIFF, CASE, NULL handling, data profiling and KPI reporting.

## Suggested repository structure

```text
student-conversion-analysis/
├── README.md
├── CASE_STUDY.md
├── sql/
│   └── student_conversion_analysis.sql
└── data/
    └── 365_student_conversion_dataset.csv
```

Only publish the CSV or source data if the course provider's terms permit redistribution; otherwise keep the data private and document how authorized users can obtain it.

## Reproduce the analysis

1. Obtain and import the authorized source database `db_course_conversions` into MySQL 8.0+.
2. Open `sql/student_conversion_analysis.sql` in MySQL Workbench and run the statements in sequence. The original uploaded script is named `sql project.sql`; the suggested repository filename is a rename only.
3. Review source profiling results, create the view, and execute the KPI queries.
4. To export a consistent cohort, run `SELECT * FROM student_conversion_dataset ORDER BY student_id;` and export the result as CSV.
5. Compare the export against the KPI definitions above.

The script assumes the database and tables already exist. It does not contain database creation or source-table import statements. Access to the raw database and permission to create a view are required for full reproduction.

## Validation and limitations

The supplied CSV contains 20,255 unique student IDs, no duplicate rows, no missing registration/first-watch dates, and no negative elapsed-day values. Both interval fields reconcile with the corresponding dates; all 17,969 missing purchase dates have a missing purchase interval. Validation was performed on the export, not on a live MySQL instance. Source-table row counts, purchase status, revenue, and purchase observation cutoff were not supplied. A recorded purchase is used as a proxy for conversion; its paid status or value was not independently verified. Students without engagement records are excluded, and later purchases after an earlier pre-watch purchase are not captured by the first-purchase rule. Unequal follow-up duration can bias conversion comparisons.

## Author

**Youssef Ahmed Elawady** · Data Analyst

[Portfolio](https://data-analyst-portfolio-ten-kohl.vercel.app/) | [LinkedIn](https://www.linkedin.com/in/youssef-ahmed-36119924b)
