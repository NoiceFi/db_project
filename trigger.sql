CREATE OR REPLACE FUNCTION dev_projects.prevent_double_contract()
RETURNS trigger
LANGUAGE plpgsql
AS $$
DECLARE
    v_current_status TEXT;
BEGIN
    SELECT status INTO v_current_status
    FROM dev_projects.units
    WHERE unit_id = NEW.unit_id;
    IF v_current_status = 'Продано' THEN
        RAISE EXCEPTION 'Лот с ID % уже имеет статус "%".', NEW.unit_id, v_current_status;
    END IF;
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_before_contract_insert_check
BEFORE INSERT ON dev_projects.contracts
FOR EACH ROW
EXECUTE FUNCTION dev_projects.prevent_double_contract();

CREATE TABLE IF NOT EXISTS dev_projects.unit_price_history (
    history_id SERIAL PRIMARY KEY,
    unit_id INTEGER,
    old_price NUMERIC,
    new_price NUMERIC,
    change_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE OR REPLACE FUNCTION dev_projects.log_unit_price_change()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
    INSERT INTO dev_projects.unit_price_history (unit_id, old_price, new_price)
    VALUES (OLD.unit_id, OLD.market_price, NEW.market_price);
    RETURN NEW;
END;
$$;

CREATE TRIGGER trg_unit_price_audit
AFTER UPDATE OF market_price ON dev_projects.units
FOR EACH ROW
EXECUTE FUNCTION dev_projects.log_unit_price_change();