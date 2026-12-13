# Student Conversion Analysis

**SQL Case Study | Education & Subscription Analytics**  
Youssef Ahmed Elawady — Data Analyst

## Executive summary

This project investigates the journey from student registration to course engagement and first recorded purchase on an online learning platform. Using MySQL, I transformed three relational source tables into a reusable student-level analytical view and calculated conversion and journey-time KPIs. The supplied export contains 20,255 eligible students, with 2,286 recorded purchasers (11.29%). While most students started learning on their registration day, the substantial share without a recorded purchase suggests an opportunity to investigate post-engagement conversion. The analysis also highlights the importance of separating rapid purchasers from long-delay purchasers.

## 1. Business context and problem

An online learning platform needs to understand whether learners progress from signing up to consuming content and eventually purchasing a subscription. Registration or engagement volume alone cannot show whether students convert. The analytical goal was to reconstruct the key milestones for each student and establish measurable indicators of activation, conversion and time-to-purchase.

**Business questions**

- What proportion of eligible students who started watching content made a recorded purchase?
- How long did students take to begin watching after registration?
- How long did purchasing students take to purchase after their first watch?
- What behavioral patterns in journey timing suggest opportunities for follow-up and further investigation?

## 2. Data understanding

The MySQL database `db_course_conversions` contains three source tables used by the analysis:

| Table | Role in the analysis |
| --- | --- |
| `student_info` | Student identifiers and registration dates |
| `student_engagement` | Watch events, from which first-watch dates are derived |
| `student_purchases` | Purchase records, from which first-purchase dates are derived |

The analytical grain is one student per row in the exported view. Multiple watch and purchase events are reduced to the earliest relevant date for each student. The raw source tables were not supplied for this documentation review; the SQL script and the exported dataset were available.

The export contains six fields and 20,255 student records. Observed registrations and first watches span December 1, 2021 to October 30, 2022; recorded purchases extend to August 22, 2023.

## 3. Methodology: from raw records to analytical insights

### Data exploration and quality profiling

The SQL script previews each table and compares total rows with distinct student IDs in `student_info` and `student_engagement`. It also checks for missing student IDs and watch dates in engagement records. These checks help establish the source-table grain and identify potential data-quality issues before joining tables. The original SQL contains the checks but not their execution results.

### Data transformation and modeling

Two Common Table Expressions (`first_watch` and `first_purchase`) use `MIN()` and `GROUP BY student_id` to identify the first event of each type. Aggregating before joining prevents repeated watch and purchase events from multiplying student rows.

An `INNER JOIN` links student registration records to their first watch, so the analytical cohort includes students with engagement records. A `LEFT JOIN` attaches the first purchase without removing students who have no purchase record. The view then excludes students whose first purchase occurred before their first watch.

```mermaid
flowchart LR
    A[Registration: student_info] --> D[Student conversion view]
    B[Engagement: first watch per student] --> D
    C[Purchases: first purchase per student] --> D
    D --> E[Conversion and journey-time KPIs]
```

### Feature engineering and KPI calculation

The SQL `DATEDIFF()` function calculates two calendar-day intervals: registration to first watch, and first watch to first purchase. A missing purchase remains NULL rather than being treated as zero days. The `student_conversion_dataset` view centralizes these transformations, allowing the KPI queries to reuse a consistent analytical dataset.

The original script also explores an alternative `CASE`-based calculation. That approach keeps pre-watch purchasers in the denominator but does not count them as valid watch-to-purchase conversions. The reported results below use the exported view cohort rather than combining the two definitions.

## 4. Results

| KPI | Result | Interpretation |
| --- | ---: | --- |
| Eligible students | 20,255 | Students in the exported watch cohort |
| Recorded purchasers | 2,286 | Students with a recorded first purchase |
| No recorded purchase | 17,969 | Eligible students without a recorded first purchase |
| Conversion rate | 11.29% | Recorded purchasers divided by eligible students |
| Average registration-to-watch time | 3.42 days | Time to first engagement |
| Average watch-to-purchase time | 26.25 days | Average among purchasing students only |
| Median watch-to-purchase time | 1 day | Typical central purchase delay among purchasers |

The counts, conversion rate and mean intervals correspond to the SQL view KPI definitions and were independently calculated from the supplied CSV. Median and timing distributions below are additional descriptive findings calculated from that export, not queries present in the original SQL.

## 5. Key insights and business implications

### Insight 1 — Engagement does not automatically translate into purchases

**17,969 of 20,255 eligible students (88.71%)** have no recorded purchase. The platform has a substantial pool of learners to investigate for conversion barriers. This is not evidence that every non-purchaser was lost or would respond to a sales campaign; some may still convert later or only need free content.

**Recommendation:** investigate the journey after the first watch, using pricing-page visits, course engagement, checkout events and subscription-plan data if available. Identify where users disengage and test interventions.

### Insight 2 — Most learners start watching quickly

**17,220 students (85.02%)** first watched on their registration date. The median activation delay is zero calendar days, while the mean is 3.42 days, indicating a smaller group of slower starters.

**Recommendation:** preserve the early learning experience and test targeted onboarding support for learners who do not start immediately. A full registration-to-watch conversion rate would require the full registered-student cohort, including students who never watched.

### Insight 3 — The early purchase window deserves attention

Of the 2,286 purchasing students, **1,128 (49.34%)** purchased on their first-watch date, and **1,750 (76.55%)** purchased within seven calendar days, including day zero.

**Recommendation:** test relevant messages, plan explanations or personalized course recommendations during the first week after engagement. Measure incremental conversion in a controlled experiment rather than assuming early messaging causes purchases.

### Insight 4 — Averages hide different purchasing behaviors

The mean watch-to-purchase delay is **26.25 days**, compared with a median of **1 day**. The longest observed delay is 573 days. A long right tail makes the average a poor standalone representation of a typical purchase journey.

**Recommendation:** segment purchasers into same-day, short-delay and longer-delay cohorts, then investigate differences in behavior and evaluate follow-up strategies separately. This segmentation is a suggested next step, not a completed causal analysis.

## 6. Data validation and analytical limitations

The exported CSV was independently checked for uniqueness, completeness, date consistency and chronological validity:

- 20,255 distinct student IDs across 20,255 rows; no exact duplicate rows.
- No missing student IDs, registration dates or first-watch dates.
- 17,969 missing purchase dates; the same rows have missing purchase intervals.
- No negative intervals; both elapsed-day fields match the corresponding date differences.

The raw database was not available for execution in this review, so source-table integrity and query results were not independently tested. The alternative CTE query may return different results because its denominator retains students excluded by the view. No revenue, payment status, refund information or explicit end-of-observation date was available. Recorded first purchase is the available conversion proxy; a paid subscription cannot be independently confirmed. The cohort excludes students who never watched, and the first-purchase rule does not capture subsequent qualifying purchases after a pre-watch purchase. Because students may have different follow-up periods, the observed conversion rate should not be interpreted as a fixed-window conversion rate or as a causal measure of course engagement.

## 7. Deliverables and business value

The project delivers a reusable SQL view, a student-level export and documented KPIs for a consistent engagement-to-purchase cohort. It demonstrates the ability to translate a business question into a relational analysis, design the appropriate grain, handle missing values and date sequences, validate results, and communicate evidence-based recommendations. The output can serve as a foundation for future conversion monitoring or a BI dashboard; no dashboard or implemented business intervention is claimed as part of this SQL project.

**Skills demonstrated:** MySQL, relational data analysis, CTEs, joins, aggregation, views, date functions, conditional logic, data validation, KPI definition, business interpretation and data storytelling.

## Portfolio summary

Analyzed the registration-to-purchase journey of 20,255 engaged students using MySQL, creating a reusable student-level view to measure conversion and journey durations. Identified an 11.29% recorded purchase conversion rate and found that 76.55% of purchasing students converted within seven calendar days of first engagement, informing recommendations for onboarding and targeted follow-up.

[Portfolio](https://data-analyst-portfolio-ten-kohl.vercel.app/) | [LinkedIn](https://www.linkedin.com/in/youssef-ahmed-36119924b)
