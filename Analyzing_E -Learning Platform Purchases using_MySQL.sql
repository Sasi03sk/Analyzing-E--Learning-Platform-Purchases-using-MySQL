DROP DATABASE IF EXISTS elearning_db;
CREATE DATABASE elearning_db;
USE elearning_db;

CREATE TABLE learners (
    learner_id INT PRIMARY KEY AUTO_INCREMENT,
    full_name  VARCHAR(100) NOT NULL,
    country    VARCHAR(50)  NOT NULL
);

CREATE TABLE courses (
    course_id   INT PRIMARY KEY AUTO_INCREMENT,
    course_name VARCHAR(100)   NOT NULL,
    category    VARCHAR(50)    NOT NULL,
    unit_price  DECIMAL(10,2)  NOT NULL CHECK (unit_price > 0)
);

CREATE TABLE purchases (
    purchase_id   INT PRIMARY KEY AUTO_INCREMENT,
    learner_id    INT  NOT NULL,
    course_id     INT  NOT NULL,
    quantity      INT  NOT NULL CHECK (quantity > 0),
    purchase_date DATE NOT NULL,
    CONSTRAINT fk_purchase_learner FOREIGN KEY (learner_id) REFERENCES learners(learner_id),
    CONSTRAINT fk_purchase_course  FOREIGN KEY (course_id)  REFERENCES courses(course_id)
);


INSERT INTO learners (learner_id, full_name, country) VALUES
(1, 'Arjun Kumar', 'India'),
(2, 'Meera Nair',  'India'),
(3, 'John Smith',  'USA'),
(4, 'Sara Khan',   'UAE'),
(5, 'Liam Brown',  'USA');

INSERT INTO courses (course_id, course_name, category, unit_price) VALUES
(1, 'SQL Fundamentals',        'Beginner',           2500.00),
(2, 'Python for Data Analysis','Programming',        4500.00),
(3, 'Machine Learning A-Z',    'Data Science',       9000.00),
(4, 'Power BI Mastery',        'Business Analytics', 6000.00),
(5, 'Cloud Data Engineering',  'Cloud',             12000.00);

INSERT INTO purchases (purchase_id, learner_id, course_id, quantity, purchase_date) VALUES
(1, 1, 1, 2, '2025-01-10'),
(2, 1, 3, 1, '2025-02-15'),
(3, 2, 2, 1, '2025-01-20'),
(4, 2, 4, 1, '2025-03-05'),
(5, 3, 3, 2, '2025-03-18'),
(6, 3, 1, 1, '2025-04-02'),
(7, 4, 2, 3, '2025-04-12'),
(8, 5, 1, 1, '2025-05-01');


SELECT * FROM learners;
SELECT * FROM courses;
SELECT * FROM purchases;


SELECT l.full_name AS learner_name, c.course_name AS course_name, c.category AS category,
       p.quantity AS quantity, FORMAT(p.quantity * c.unit_price, 2) AS total_amount,
       p.purchase_date AS purchase_date
FROM learners l
INNER JOIN purchases p ON l.learner_id = p.learner_id
INNER JOIN courses   c ON p.course_id  = c.course_id
ORDER BY (p.quantity * c.unit_price) DESC;

SELECT l.full_name AS learner_name, c.course_name AS course_name, c.category AS category,
       p.quantity AS quantity,
       FORMAT(IFNULL(p.quantity * c.unit_price, 0), 2) AS total_amount,
       p.purchase_date AS purchase_date
FROM learners l
LEFT JOIN purchases p ON l.learner_id = p.learner_id
LEFT JOIN courses   c ON p.course_id  = c.course_id
ORDER BY IFNULL(p.quantity * c.unit_price, 0) DESC;



SELECT l.full_name AS learner_name, c.course_name AS course_name, c.category AS category,
       p.quantity AS quantity,
       FORMAT(IFNULL(p.quantity * c.unit_price, 0), 2) AS total_amount,
       p.purchase_date AS purchase_date
FROM learners l
INNER JOIN purchases p ON l.learner_id = p.learner_id
RIGHT JOIN courses   c ON p.course_id  = c.course_id
ORDER BY IFNULL(p.quantity * c.unit_price, 0) DESC;

SELECT c.course_name AS course_name, SUM(p.quantity) AS total_quantity
FROM purchases p
INNER JOIN courses c ON p.course_id = c.course_id
GROUP BY c.course_id, c.course_name
ORDER BY total_quantity DESC
LIMIT 3;

SELECT c.category AS category,
       FORMAT(SUM(p.quantity * c.unit_price), 2) AS total_revenue,
       COUNT(DISTINCT p.learner_id) AS unique_learners
FROM courses c
INNER JOIN purchases p ON c.course_id = p.course_id
GROUP BY c.category
ORDER BY SUM(p.quantity * c.unit_price) DESC;

SELECT l.full_name AS learner_name, COUNT(DISTINCT c.category) AS categories_purchased
FROM learners l
INNER JOIN purchases p ON l.learner_id = p.learner_id
INNER JOIN courses   c ON p.course_id  = c.course_id
GROUP BY l.learner_id, l.full_name
HAVING COUNT(DISTINCT c.category) > 1;

SELECT c.course_id AS course_id, c.course_name AS course_name, c.category AS category
FROM courses c
LEFT JOIN purchases p ON c.course_id = p.course_id
WHERE p.purchase_id IS NULL;

SELECT l.full_name AS learner_name,
       FORMAT(SUM(p.quantity * c.unit_price), 2) AS total_spending
FROM learners l
INNER JOIN purchases p ON l.learner_id = p.learner_id
INNER JOIN courses   c ON p.course_id  = c.course_id
GROUP BY l.learner_id, l.full_name
HAVING SUM(p.quantity * c.unit_price) > (
    SELECT AVG(learner_total)
    FROM (
        SELECT SUM(p2.quantity * c2.unit_price) AS learner_total
        FROM purchases p2
        INNER JOIN courses c2 ON p2.course_id = c2.course_id
        GROUP BY p2.learner_id
    ) AS spend_per_learner
)
ORDER BY SUM(p.quantity * c.unit_price) DESC;

SELECT course_name AS course_name, category AS category, FORMAT(unit_price, 2) AS unit_price
FROM courses
WHERE unit_price > ALL (SELECT unit_price FROM courses WHERE category = 'Beginner')
ORDER BY courses.unit_price DESC;


WITH learner_spend AS (
    SELECT l.learner_id, l.full_name, l.country,
           SUM(p.quantity * c.unit_price) AS total_spending
    FROM learners l
    INNER JOIN purchases p ON l.learner_id = p.learner_id
    INNER JOIN courses   c ON p.course_id  = c.course_id
    GROUP BY l.learner_id, l.full_name, l.country
)
SELECT ls.full_name AS learner_name, ls.country AS country,
       FORMAT(ls.total_spending, 2) AS total_spending
FROM learner_spend ls
WHERE ls.total_spending > (
    SELECT AVG(ls2.total_spending) FROM learner_spend ls2 WHERE ls2.country = ls.country
);



WITH learner_total AS (
    SELECT l.learner_id, l.full_name, SUM(p.quantity * c.unit_price) AS total_spending
    FROM learners l
    INNER JOIN purchases p ON l.learner_id = p.learner_id
    INNER JOIN courses   c ON p.course_id  = c.course_id
    GROUP BY l.learner_id, l.full_name
)
SELECT full_name AS learner_name, FORMAT(total_spending, 2) AS total_spending
FROM learner_total
WHERE total_spending > 10000
ORDER BY learner_total.total_spending DESC;


SELECT l.full_name AS learner_name,
       FORMAT(IFNULL(SUM(p.quantity * c.unit_price), 0), 2) AS total_spending,
       CASE
           WHEN IFNULL(SUM(p.quantity * c.unit_price), 0) > 15000 THEN 'High Value'
           WHEN IFNULL(SUM(p.quantity * c.unit_price), 0) >= 8000 THEN 'Medium Value'
           ELSE 'Low Value'
       END AS customer_segment
FROM learners l
LEFT JOIN purchases p ON l.learner_id = p.learner_id
LEFT JOIN courses   c ON p.course_id  = c.course_id
GROUP BY l.learner_id, l.full_name
ORDER BY SUM(p.quantity * c.unit_price) DESC;


SELECT c.course_name AS course_name, c.category AS category,
       COALESCE(SUM(p.quantity), 0) AS purchase_count
FROM courses c
LEFT JOIN purchases p ON c.course_id = p.course_id
GROUP BY c.course_id, c.course_name, c.category
ORDER BY purchase_count DESC;


CREATE OR REPLACE VIEW category_performance_view AS
SELECT c.category AS category,
       SUM(p.quantity * c.unit_price) AS total_revenue,
       COUNT(p.purchase_id) AS number_of_purchases,
       ROUND(SUM(p.quantity * c.unit_price) / COUNT(p.purchase_id), 2) AS avg_revenue_per_purchase
FROM courses c
INNER JOIN purchases p ON c.course_id = p.course_id
GROUP BY c.category;


SELECT * FROM category_performance_view ORDER BY total_revenue DESC;