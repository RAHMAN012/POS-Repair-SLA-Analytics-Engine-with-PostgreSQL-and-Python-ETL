-- 1. Technicians (Your team of 8)
CREATE TABLE technicians (
    tech_id SERIAL PRIMARY KEY,
    tech_code VARCHAR(20) UNIQUE NOT NULL, -- e.g., TECH_01
    specialization VARCHAR(50) NOT NULL,   -- e.g., Diagnosis, Board Repair, QA
    is_active BOOLEAN DEFAULT TRUE
);

-- 2. Terminals (Master registry of devices)
CREATE TABLE terminals (
    serial_number VARCHAR(50) PRIMARY KEY, -- e.g., SN-PAX-1001
    terminal_model VARCHAR(50) NOT NULL,   -- e.g., PAX A920, Nexgo N5
    partner_bank VARCHAR(100) NOT NULL,    -- e.g., Bank_Alpha, Fintech_Beta
    current_firmware VARCHAR(30),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

-- 3. Spare Parts Inventory (Includes unit cost for financial tracking)
CREATE TABLE spare_parts (
    part_id SERIAL PRIMARY KEY,
    part_code VARCHAR(30) UNIQUE NOT NULL, -- e.g., PRT-BAT-A920
    part_name VARCHAR(100) NOT NULL,       -- e.g., A920 Lithium Battery
    unit_cost NUMERIC(10, 2) NOT NULL DEFAULT 0.00,
    stock_quantity INT NOT NULL CHECK (stock_quantity >= 0),
    reorder_threshold INT NOT NULL DEFAULT 10
);

-- 4. Daily Repair & QA Tickets (Tailored to your exact daily sheet)
CREATE TABLE repair_tickets (
    ticket_id SERIAL PRIMARY KEY,
    serial_number VARCHAR(50) NOT NULL REFERENCES terminals(serial_number),
    location VARCHAR(100) NOT NULL,        -- e.g., Ikeja, VI, Abuja, Port Harcourt
    fault VARCHAR(150) NOT NULL,           -- e.g., Tamper Alert, Charging Port, Screen Crack
    tamper_cleared BOOLEAN DEFAULT FALSE,
    firmware_upgraded BOOLEAN DEFAULT FALSE,
    repaired_by INT REFERENCES technicians(tech_id),
    qa_by INT REFERENCES technicians(tech_id),
    part_used_id INT REFERENCES spare_parts(part_id),
    repair_cost NUMERIC(10, 2) NOT NULL DEFAULT 0.00, -- Total repair/part cost in Naira
    repair_status VARCHAR(30) NOT NULL DEFAULT 'Received', -- Received, Diagnosing, Repaired, QA_Passed, Dispatched
    date_received DATE NOT NULL DEFAULT CURRENT_DATE,
    date_repaired DATE
);

-- 5. Automation: Trigger Function to Auto-Deduct Spare Parts
CREATE OR REPLACE FUNCTION deduct_spare_part_stock()
RETURNS TRIGGER AS $$
BEGIN
    IF NEW.part_used_id IS NOT NULL THEN
        UPDATE spare_parts
        SET stock_quantity = stock_quantity - 1
        WHERE part_id = NEW.part_used_id;
    END IF;
    RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Attach the trigger to repair_tickets
CREATE TRIGGER trg_deduct_part_on_repair
AFTER INSERT ON repair_tickets
FOR EACH ROW
EXECUTE FUNCTION deduct_spare_part_stock();
