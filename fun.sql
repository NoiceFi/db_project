CREATE OR REPLACE PROCEDURE dev_projects.price_indexation(
    p_project_id INTEGER, 
    p_percent_change NUMERIC
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE dev_projects.units
    SET market_price = ROUND(market_price * (1 + p_percent_change / 100), 0)
    WHERE project_id = p_project_id 
      AND status IN ('В продаже', 'Бронь');
END;
$$;

CREATE OR REPLACE PROCEDURE dev_projects.update_agent_clients(
    p_old_agent_id INTEGER,
    p_new_agent_id INTEGER
)
LANGUAGE plpgsql
AS $$
BEGIN
    UPDATE dev_projects.contracts
    SET agent_id = p_new_agent_id
    WHERE agent_id = p_old_agent_id;
END;
$$;

CREATE OR REPLACE FUNCTION dev_projects.calculate_installment_plan(
    p_unit_id INTEGER,
    p_down_payment_percent NUMERIC,
    p_months INTEGER DEFAULT 12
)
RETURNS NUMERIC
LANGUAGE plpgsql
STABLE
AS $$
DECLARE
    v_total_price NUMERIC;
    v_remaining_sum NUMERIC;
BEGIN
    SELECT market_price INTO v_total_price FROM dev_projects.units WHERE unit_id = p_unit_id;
    v_remaining_sum := v_total_price * (1 - p_down_payment_percent / 100);
    RETURN ROUND(v_remaining_sum / p_months, 2);
END;
$$;