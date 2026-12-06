-- Q1: Monthly Bookings
-- Calculate the total number of bookings for each month.

SELECT
    YEAR(booked_at) AS booking_year,
    MONTH(booked_at) AS booking_month,
    COUNT(*) AS total_bookings
FROM dbo.bookings
GROUP BY
    YEAR(booked_at),
    MONTH(booked_at)
ORDER BY
    booking_year,
    booking_month;

-- Q2: Top 10 Services by Revenue
-- Find the top 10 services with the highest revenue.

SELECT TOP 10
    s.service_name,
    SUM(p.amount_pkr) AS total_revenue
FROM dbo.bookings AS b
INNER JOIN dbo.payments AS p
    ON b.booking_id = p.booking_id
INNER JOIN dbo.services AS s
    ON b.service_id = s.service_id
GROUP BY
    s.service_name
ORDER BY
    total_revenue DESC;

-- Q3: Bookings by Status
-- Count total bookings for each status.

SELECT
    status,
    COUNT(*) AS total_bookings
FROM dbo.bookings
GROUP BY
    status
ORDER BY
    total_bookings DESC;

-- Q4: Customers and Revenue per Area

WITH CustomerCounts AS (
    SELECT
        area,
        COUNT(*) AS total_customers
    FROM dbo.customers
    GROUP BY area
),
AreaRevenue AS (
    SELECT
        c.area,
        SUM(p.amount_pkr) AS total_revenue
    FROM dbo.customers AS c
    INNER JOIN dbo.bookings AS b
        ON c.customer_id = b.customer_id
    INNER JOIN dbo.payments AS p
        ON b.booking_id = p.booking_id
    GROUP BY c.area
)
SELECT
    cc.area,
    cc.total_customers,
    COALESCE(ar.total_revenue, 0) AS total_revenue
FROM CustomerCounts AS cc
LEFT JOIN AreaRevenue AS ar
    ON cc.area = ar.area
ORDER BY total_revenue DESC;

-- Q5: Average Rating per Category
-- Calculate average rating for categories with at least 50 reviews.

SELECT
    p.category,
    AVG(CAST(r.rating AS DECIMAL(10,2))) AS average_rating,
    COUNT(r.review_id) AS total_reviews
FROM dbo.reviews AS r
INNER JOIN dbo.bookings AS b
    ON r.booking_id = b.booking_id
INNER JOIN dbo.providers AS p
    ON b.provider_id = p.provider_id
GROUP BY
    p.category
HAVING
    COUNT(r.review_id) >= 50
ORDER BY
    average_rating DESC;        

-- Q6: Payment Method Share with Average Amount
-- Calculate payment method share and average payment amount.

SELECT
    method,
    COUNT(*) AS total_payments,
    CAST(
        COUNT(*) * 100.0 / SUM(COUNT(*)) OVER ()
        AS DECIMAL(10,2)
    ) AS payment_share_percent,
    AVG(CAST(amount_pkr AS DECIMAL(10,2))) AS average_amount
FROM dbo.payments
GROUP BY
    method
ORDER BY
    payment_share_percent DESC;   

-- Q7: Average Days from Booking to Scheduled Date per Area
-- Calculate average days between booking and scheduled date for each area.

SELECT
    area,
    AVG(CAST(DATEDIFF(DAY, booked_at, scheduled_for) AS DECIMAL(10,2)))
        AS average_days
FROM dbo.bookings
GROUP BY
    area
ORDER BY
    average_days DESC;

-- Q8: Top 10 Providers by Revenue with Average Rating

WITH ProviderRevenue AS (
    SELECT
        b.provider_id,
        SUM(p.amount_pkr) AS total_revenue
    FROM dbo.bookings AS b
    INNER JOIN dbo.payments AS p
        ON b.booking_id = p.booking_id
    GROUP BY
        b.provider_id
),
ProviderRatings AS (
    SELECT
        b.provider_id,
        AVG(CAST(r.rating AS DECIMAL(10,2))) AS average_rating
    FROM dbo.bookings AS b
    INNER JOIN dbo.reviews AS r
        ON b.booking_id = r.booking_id
    GROUP BY
        b.provider_id
)
SELECT TOP 10
    pr.provider_name,
    rev.total_revenue,
    rat.average_rating
FROM ProviderRevenue AS rev
INNER JOIN dbo.providers AS pr
    ON rev.provider_id = pr.provider_id
LEFT JOIN ProviderRatings AS rat
    ON rev.provider_id = rat.provider_id
ORDER BY
    rev.total_revenue DESC;

-- Q9: Monthly Revenue with Month-over-Month Growth %

WITH MonthlyRevenue AS (
    SELECT
        YEAR(paid_at) AS revenue_year,
        MONTH(paid_at) AS revenue_month,
        SUM(amount_pkr) AS total_revenue
    FROM dbo.payments
    GROUP BY
        YEAR(paid_at),
        MONTH(paid_at)
)
SELECT
    revenue_year,
    revenue_month,
    total_revenue,
    LAG(total_revenue) OVER (
        ORDER BY revenue_year, revenue_month
    ) AS previous_month_revenue,
    CAST(
        (total_revenue - LAG(total_revenue) OVER (
            ORDER BY revenue_year, revenue_month
        )) * 100.0 /
        NULLIF(LAG(total_revenue) OVER (
            ORDER BY revenue_year, revenue_month
        ), 0)
        AS DECIMAL(10,2)
    ) AS growth_percent
FROM MonthlyRevenue
ORDER BY
    revenue_year,
    revenue_month;

-- Q10: Top 3 Services by Revenue Within Each Area

WITH ServiceRevenue AS (
    SELECT
        b.area,
        s.service_name,
        SUM(p.amount_pkr) AS total_revenue
    FROM dbo.bookings AS b
    INNER JOIN dbo.payments AS p
        ON b.booking_id = p.booking_id
    INNER JOIN dbo.services AS s
        ON b.service_id = s.service_id
    GROUP BY
        b.area,
        s.service_name
),
RankedServices AS (
    SELECT
        area,
        service_name,
        total_revenue,
        ROW_NUMBER() OVER (
            PARTITION BY area
            ORDER BY total_revenue DESC
        ) AS service_rank
    FROM ServiceRevenue
)
SELECT
    area,
    service_name,
    total_revenue,
    service_rank
FROM RankedServices
WHERE service_rank <= 3
ORDER BY
    area,
    service_rank;    

-- Q11: Average Quoted Price per Category

SELECT
    s.category,
    AVG(CAST(b.quoted_price_pkr AS DECIMAL(10,2))) AS average_quoted_price
FROM dbo.bookings AS b
INNER JOIN dbo.services AS s
    ON b.service_id = s.service_id
GROUP BY
    s.category
ORDER BY
    average_quoted_price DESC;

-- Q12: Customers with More Than 10 Bookings

SELECT
    c.customer_id,
    c.full_name,
    COUNT(b.booking_id) AS total_bookings
FROM dbo.customers AS c
INNER JOIN dbo.bookings AS b
    ON c.customer_id = b.customer_id
GROUP BY
    c.customer_id,
    c.full_name
HAVING
    COUNT(b.booking_id) > 10
ORDER BY
    total_bookings DESC;                     