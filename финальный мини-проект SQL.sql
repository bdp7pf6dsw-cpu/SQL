
1.список клиентов с непрерывной историей за год, то есть каждый месяц на регулярной основе без пропусков за
 указанный годовой период, средний чек за период с 01.06.2015 по 01.06.2016, средняя сумма покупок за месяц, 
 количество всех операций по клиенту за период;  
 
WITH t AS (
    SELECT
        ID_client,
        DATE_FORMAT(date_new, '%Y-%m-01') AS month,
        Sum_payment,
        Id_check
    FROM transactions
    WHERE date_new >= '2015-06-01'
      AND date_new < '2016-06-01'
)

SELECT
    ID_client,
    AVG(Sum_payment) AS avg_check,
    COUNT(Id_check) AS total_operations,
    SUM(Sum_payment) / 12 AS avg_monthly_spending
FROM t
GROUP BY ID_client
HAVING COUNT(DISTINCT month) = 12;
 

2. информацию в разрезе месяцев:
a)средняя сумма чека в месяц;
SELECT
    DATE_FORMAT(date_new, '%Y-%m') AS month,
    AVG(Sum_payment) AS avg_check
FROM transactions
GROUP BY month;
b)среднее количество операций в месяц;

SELECT
    AVG(month_ops) AS avg_operations_per_month
FROM (
    SELECT
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        COUNT(*) AS month_ops
    FROM transactions
    GROUP BY month) t;
c)среднее количество клиентов, которые совершали операции;

SELECT
    AVG(month_clients) AS avg_clients_per_month
FROM (
    SELECT
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        COUNT(DISTINCT ID_client) AS month_clients
    FROM transactions
    GROUP BY month) t;

d)долю от общего количества операций за год и долю в месяц от общей суммы операций;
SELECT
    month,
    month_ops,
    month_ops / total.total_ops AS ops_share
FROM (
    SELECT
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        COUNT(*) AS month_ops
    FROM transactions
    GROUP BY month) m
CROSS JOIN (
    SELECT COUNT(*) AS total_ops FROM transactions) total;
#доля суммы в месяц от года 
SELECT
    month,
    month_sum,
    month_sum / total.total_sum AS sum_share
FROM (
    SELECT
        DATE_FORMAT(date_new, '%Y-%m') AS month,
        SUM(Sum_payment) AS month_sum
    FROM transactions
    GROUP BY month
) m
CROSS JOIN (
    SELECT SUM(Sum_payment) AS total_sum FROM transactions
) total;


e)вывести % соотношение M/F/NA в каждом месяце с их долей затрат;
SELECT
    DATE_FORMAT(t.date_new, '%Y-%m') AS month,
    c.Gender,
    SUM(t.Sum_payment) AS spend
FROM transactions t
JOIN customers c ON t.ID_client = c.Id_client
GROUP BY month, c.Gender;

SELECT
    month,
    Gender,
    spend,
    spend / SUM(spend) OVER (PARTITION BY month) AS share_of_month_spend
FROM (
    SELECT
        DATE_FORMAT(t.date_new, '%Y-%m') AS month,
        c.Gender,
        SUM(t.Sum_payment) AS spend
    FROM transactions t
    JOIN customers c ON t.ID_client = c.Id_client
    GROUP BY month, c.Gender) x;

3.возрастные группы клиентов с шагом 10 лет и отдельно клиентов, у которых нет данной информации,
с параметрами сумма и количество операций за весь период, и поквартально - средние показатели и %.
SELECT
    age_group,
    quarter,

    SUM(sum_payment) AS total_sum,
    COUNT(*) AS total_ops,

    AVG(sum_payment) AS avg_check,

    COUNT(*) / SUM(COUNT(*)) OVER (PARTITION BY quarter) AS ops_share,
    SUM(sum_payment) / SUM(SUM(sum_payment)) OVER (PARTITION BY quarter) AS sum_share

FROM (
    SELECT
        t.Sum_payment,
        t.date_new,

        CONCAT(YEAR(t.date_new), '-Q', QUARTER(t.date_new)) AS quarter,

        CASE
            WHEN c.Age IS NULL THEN 'Unknown'
            WHEN c.Age < 10 THEN '0-9'
            WHEN c.Age < 20 THEN '10-19'
            WHEN c.Age < 30 THEN '20-29'
            WHEN c.Age < 40 THEN '30-39'
            WHEN c.Age < 50 THEN '40-49'
            WHEN c.Age < 60 THEN '50-59'
            ELSE '60+'
        END AS age_group

    FROM transactions t
    JOIN customers c
        ON t.ID_client = c.Id_client) x

GROUP BY age_group, quarter;




















