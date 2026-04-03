CREATE SCHEMA dev_projects;

SET search_path TO dev_projects, public;

CREATE TABLE projects (
	project_id SMALLSERIAL PRIMARY KEY,
	name VARCHAR(100) NOT NULL,
	status VARCHAR(50) CHECK (status IN ('Проектирование', 'Строительство', 'Сдан')),
	start_date DATE,
	completion_date DATE CHECK (start_date < completion_date),
	total_budget NUMERIC(14,2) CHECK (total_budget > 0)
);

CREATE TABLE units (
    unit_id SERIAL PRIMARY KEY,
    project_id SMALLINT NOT NULL, 
    unit_code VARCHAR(50) NOT NULL,
    floor SMALLINT NOT NULL,
    area NUMERIC(14, 2) NOT NULL CHECK (area > 0),
    cost_price NUMERIC(14, 2) CHECK (cost_price >= 0),
    market_price NUMERIC(14, 2) NOT NULL CHECK (market_price >= 0),
    status VARCHAR(50) NOT NULL,
    CHECK (status IN ('В продаже', 'Бронь', 'Продано', 'Строительство')),
    CONSTRAINT fk_project
        FOREIGN KEY (project_id) 
        REFERENCES projects(project_id)
        ON DELETE CASCADE
);

CREATE TABLE agent (
    agent_id SERIAL PRIMARY KEY,
    full_name VARCHAR(150) NOT NULL
);

CREATE TABLE clients (
    client_id SERIAL PRIMARY KEY,
    agent_id INTEGER, 
    full_name VARCHAR(100) NOT NULL,
    phone VARCHAR(50) NOT NULL UNIQUE 
        CHECK (phone ~ '^(\+7|8)9[0-9]{9}$'),
    lead_source VARCHAR(100),
    loyalty_status VARCHAR(50) NOT NULL
        CHECK (loyalty_status IN ('Новый', 'Потенциальный', 'Собственник', 'VIP')),
    CONSTRAINT fk_agent_id
        FOREIGN KEY (agent_id) 
        REFERENCES dev_projects.agent(agent_id)
        ON DELETE SET NULL
);

CREATE TABLE interactions (
    client_id INTEGER NOT NULL,
    agent_id INTEGER NOT NULL,
    unit_id INTEGER,
    type VARCHAR(50) NOT NULL CHECK (type IN ('Звонок', 'Встреча', 'Показ')),
    interaction_date TIMESTAMP NOT NULL,
    result_notes TEXT,
    PRIMARY KEY (client_id, agent_id, interaction_date),
    CONSTRAINT fk_int_client FOREIGN KEY (client_id) REFERENCES clients(client_id),
    CONSTRAINT fk_int_agent FOREIGN KEY (agent_id) REFERENCES agent(agent_id),
    CONSTRAINT fk_int_unit FOREIGN KEY (unit_id) REFERENCES units(unit_id)
);

CREATE TABLE contracts (
    contract_id SERIAL PRIMARY KEY,
    unit_id INTEGER NOT NULL UNIQUE,
    client_id INTEGER NOT NULL,
    agent_id INTEGER NOT NULL,
    total_amount NUMERIC(14,2) NOT NULL CHECK (total_amount > 0),
    payment_plan VARCHAR(50) NOT NULL 
        CHECK (payment_plan IN ('Ипотека', 'Рассрочка', '100%')),
    contract_date DATE NOT NULL DEFAULT CURRENT_DATE,
    CONSTRAINT fk_con_unit FOREIGN KEY (unit_id) REFERENCES units(unit_id),
    CONSTRAINT fk_con_client FOREIGN KEY (client_id) REFERENCES clients(client_id),
    CONSTRAINT fk_con_agent FOREIGN KEY (agent_id) REFERENCES agent(agent_id)
);

