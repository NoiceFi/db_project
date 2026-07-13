SET search_path TO dev_projects, public;

SELECT * 
FROM units
WHERE floor >= 5 AND status = 'Продано' AND market_price >= 10000000.00
ORDER BY market_price;

SELECT type, COUNT(*) AS total_count
FROM interactions
GROUP BY type;

SELECT lead_source, COUNT(*)
FROM clients
GROUP BY lead_source
HAVING COUNT(*) > 2;

SELECT cl.full_name, u.unit_code, p.name As project_name
FROM projects p
JOIN units u ON (p.project_id = u.project_id)
JOIN contracts con ON u.unit_id = con.unit_id
JOIN clients cl ON con.client_id = cl.client_id;

SELECT 
	p.name AS project_name, 
	COUNT(c.contract_id) AS sales_count,
	SUM(c.total_amount) AS total_revenue
FROM dev_projects.projects p
JOIN dev_projects.units u ON p.project_id = u.project_id
JOIN dev_projects.contracts c ON u.unit_id = c.unit_id
GROUP BY p.project_id, p.name;

SELECT 
    CASE 
        WHEN total_amount > 20000000 THEN 'Крупная'
        WHEN total_amount > 10000000 THEN 'Средняя'
        ELSE 'Малая'
    END AS deal_category,
    COUNT(*) AS count_deals,
    SUM(total_amount) AS subtotal_money
FROM dev_projects.contracts
GROUP BY deal_category;

SELECT 
    a.full_name AS agent_name, 
    COUNT(con.contract_id) AS deals_count,
    SUM(con.total_amount) AS total_money
FROM agent a
JOIN contracts con ON a.agent_id = con.agent_id
GROUP BY a.full_name
ORDER BY total_money DESC;

SELECT 
    p.name AS project_name,
    COUNT(u.unit_id) AS available_units,
    SUM(u.market_price) AS potential_revenue
FROM projects p
JOIN units u ON p.project_id = u.project_id
WHERE u.status = 'В продаже'
GROUP BY p.project_id, p.name;

SELECT 
    cl.full_name, 
    cl.phone, 
    cl.lead_source
FROM clients cl
LEFT JOIN contracts con ON cl.client_id = con.client_id
WHERE con.contract_id IS NULL;

SELECT 
    cl.lead_source, 
    COUNT(con.contract_id) AS closed_deals,
    SUM(con.total_amount) AS revenue
FROM clients cl
JOIN contracts con ON cl.client_id = con.client_id
GROUP BY cl.lead_source
ORDER BY revenue DESC;