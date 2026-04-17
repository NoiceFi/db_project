CREATE OR REPLACE VIEW dev_projects.available_units_info AS
SELECT 
    p.name AS project_name,
    u.floor,
    u.area,
    u.market_price
FROM dev_projects.units u
JOIN dev_projects.projects p ON u.project_id = p.project_id
WHERE u.status = 'В продаже';

SELECT * FROM dev_projects.available_units_info

CREATE MATERIALIZED VIEW dev_projects.mv_project_sales_analytics AS
SELECT 
    p.name AS project_name,
    COUNT(u.unit_id) AS total_units,
	COUNT(CASE WHEN u.status = 'Продано' THEN u.unit_id END) AS sold_units,
    SUM(CASE WHEN u.status = 'Продано' THEN u.market_price ELSE 0 END) AS total_revenue,
	p.total_budget
FROM dev_projects.projects p
LEFT JOIN dev_projects.units u ON p.project_id = u.project_id
GROUP BY p.project_id;

SELECT * FROM dev_projects.mv_project_sales_analytics