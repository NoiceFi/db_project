CREATE INDEX idx_units_market_price
ON dev_projects.units(market_price, status);

CREATE INDEX idx_clients_phone
ON dev_projects.clients(phone);

CREATE INDEX idx_units_available_only 
ON dev_projects.units (market_price) 
WHERE status = 'В продаже';
