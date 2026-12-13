USE db_course_conversions;

SELECT * FROM student_info LIMIT 10;

SELECT * FROM student_engagement LIMIT 10;

SELECT * FROM student_purchases LIMIT 10;

/* data quality */
SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT student_id) AS unique_students
FROM student_engagement;

SELECT
    COUNT(*) AS total_rows,
    COUNT(DISTINCT student_id) AS unique_students
FROM student_info;

/* missing values */ 
SELECT
    SUM(student_id IS NULL) AS null_student_ids,
    SUM(date_watched IS NULL) AS null_dates
FROM student_engagement;

/* first date watched */
SELECT
    student_id,
    MIN(date_watched) AS first_date_watched
FROM student_engagement
GROUP BY student_id;

/* first date purchased */
SELECT
    student_id,
    MIN(date_purchased) AS first_date_purchased
FROM student_purchases
GROUP BY student_id;

/* the difference in days between the registration date and the date of first-time engagment ,
the difference in days between the date of first-time engagment and the date of first-time purchase */
CREATE OR REPLACE VIEW student_conversion_dataset AS
WITH first_watch AS (
    SELECT
        student_id,
        MIN(date_watched) AS first_date_watched
    FROM student_engagement
    GROUP BY student_id
),
first_purchase AS (
    SELECT
        student_id,
        MIN(date_purchased) AS first_date_purchased
    FROM student_purchases
    GROUP BY student_id
)
SELECT
    i.student_id,
    i.date_registered,
    w.first_date_watched,
    p.first_date_purchased,
    DATEDIFF(
        w.first_date_watched,
        i.date_registered
    ) AS date_diff_reg_watch,
    DATEDIFF(
        p.first_date_purchased,
        w.first_date_watched
    ) AS date_diff_watch_purch
FROM student_info AS i
INNER JOIN first_watch AS w
    ON i.student_id = w.student_id
LEFT JOIN first_purchase AS p
    ON i.student_id = p.student_id
WHERE
    p.first_date_purchased IS NULL
    OR w.first_date_watched <= p.first_date_purchased
ORDER BY i.student_id;

SELECT COUNT(*)
FROM student_conversion_dataset;

SELECT
    COUNT(*) AS total_students,
    COUNT(first_date_purchased) AS paid_students,
    ROUND(
        COUNT(first_date_purchased) * 100.0 / COUNT(*),
        2
    ) AS conversion_rate_pct,
    ROUND(AVG(date_diff_reg_watch), 2)
        AS avg_days_registration_to_watch,
    ROUND(AVG(date_diff_watch_purch), 2)
        AS avg_days_watch_to_purchase
FROM student_conversion_dataset;

SELECT
    ROUND(
        COUNT(first_date_purchased) * 100.0
        / COUNT(first_date_watched),
        2
    ) AS conversion_rate,
    ROUND(
        AVG(date_diff_reg_watch),
        2
    ) AS av_reg_watch,
    ROUND(
        AVG(date_diff_watch_purch),
        2
    ) AS av_watch_purch
FROM student_conversion_dataset;

WITH first_watch AS (
    SELECT
        student_id,
        MIN(date_watched) AS first_date_watched
    FROM student_engagement
    GROUP BY student_id
),
first_purchase AS (
    SELECT
        student_id,
        MIN(date_purchased) AS first_date_purchased
    FROM student_purchases
    GROUP BY student_id
),
student_journey AS (
    SELECT
        i.student_id,
        DATEDIFF(
            w.first_date_watched,
            i.date_registered
        ) AS date_diff_reg_watch,
        CASE
            WHEN p.first_date_purchased >= w.first_date_watched
            THEN DATEDIFF(
                p.first_date_purchased,
                w.first_date_watched
            )
        END AS date_diff_watch_purch
    FROM student_info AS i
    INNER JOIN first_watch AS w
        ON i.student_id = w.student_id
    LEFT JOIN first_purchase AS p
        ON i.student_id = p.student_id
)
SELECT
    ROUND(
        COUNT(date_diff_watch_purch) * 100.0 / COUNT(*),
        2
    ) AS conversion_rate,
    ROUND(
        AVG(date_diff_reg_watch),
        2
    ) AS av_reg_watch,
    ROUND(
        AVG(date_diff_watch_purch),
        2
    ) AS av_watch_purch
FROM student_journey;
