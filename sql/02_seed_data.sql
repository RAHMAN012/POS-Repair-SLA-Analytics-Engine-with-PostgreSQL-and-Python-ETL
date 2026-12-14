-- 1. Insert your team of 8 technicians (using safe codes)
INSERT INTO technicians (tech_code, specialization) VALUES
('TECH_01', 'Diagnosis & Triage'),
('TECH_02', 'Board & IC Repair'),
('TECH_03', 'Screen & Keypad Repair'),
('TECH_04', 'Tamper & Key Injection'),
('TECH_05', 'Firmware & Network Config'),
('TECH_06', 'Board & Battery Repair'),
('TECH_07', 'Quality Assurance (QA)'),
('TECH_08', 'Quality Assurance (QA)');

-- 2. Insert sample POS terminals (synthetic serial numbers & bank aliases)
INSERT INTO terminals (serial_number, terminal_model, partner_bank, current_firmware) VALUES
('SN-PAX-9001', 'PAX A920', 'Bank_Alpha', 'v4.2.1'),
('SN-PAX-9002', 'PAX A920', 'Bank_Alpha', 'v4.1.0'),
('SN-NEX-5001', 'Nexgo N5', 'Fintech_Beta', 'v3.8.5'),
('SN-NEX-5002', 'Nexgo N5', 'Bank_Gamma', 'v3.8.5'),
('SN-TEL-3001', 'Telpo TPS900', 'Fintech_Delta', 'v2.9.0'),
('SN-PAX-9003', 'PAX A920 Pro', 'Bank_Alpha', 'v5.0.1'),
('SN-NEX-5003', 'Nexgo N5', 'Fintech_Beta', 'v3.7.2'),
('SN-TEL-3002', 'Telpo TPS900', 'Bank_Gamma', 'v2.9.0');

-- 3. Insert spare parts inventory (Starting stock = 20 each)
INSERT INTO spare_parts (part_code, part_name, unit_cost, stock_quantity, reorder_threshold) VALUES
('PRT-BAT-01', 'Lithium Battery Pack', 8500.00, 20, 10),
('PRT-LCD-02', 'Touch LCD Display Screen', 18000.00, 20, 8),
('PRT-PRT-03', 'Thermal Printer Module', 12000.00, 20, 10),
('PRT-CHG-04', 'Type-C Charging Port IC', 4500.00, 20, 12),
('PRT-KPD-05', 'Secure Keypad Assembly', 9500.00, 20, 10);

-- 4. Insert realistic repair tickets across multiple dates & locations
-- Watch how tickets with a part_used_id automatically trigger stock deductions!
INSERT INTO repair_tickets (
    serial_number, location, fault, tamper_cleared, firmware_upgraded,
    repaired_by, qa_by, part_used_id, repair_cost, repair_status, date_received, date_repaired
) VALUES
-- Ticket 1: Uses 1 Lithium Battery (part_id = 1)
('SN-PAX-9001', 'Ikeja, Lagos', 'Dead Battery & Tamper Alert', TRUE, TRUE, 1, 7, 1, 10500.00, 'QA_Passed', '2026-10-12', '2026-10-13'),

-- Ticket 2: Uses 1 LCD Screen (part_id = 2)
('SN-PAX-9002', 'Victoria Island, Lagos', 'Cracked Display Screen', FALSE, TRUE, 3, 8, 2, 20000.00, 'Dispatched', '2026-11-04', '2026-11-05'),

-- Ticket 3: Software/Tamper fix only (No spare part used -> part_used_id = NULL)
('SN-NEX-5001', 'Abuja', 'Tamper Code Error & APN Drop', TRUE, TRUE, 4, 7, NULL, 3000.00, 'QA_Passed', '2026-11-18', '2026-11-18'),

-- Ticket 4: Uses 1 Thermal Printer (part_id = 3)
('SN-NEX-5002', 'Port Harcourt', 'Paper Feed / Printer Failure', FALSE, FALSE, 2, 8, 3, 14000.00, 'Repaired', '2026-12-02', '2026-12-04'),

-- Ticket 5: Uses 1 Charging IC (part_id = 4)
('SN-TEL-3001', 'Ikeja, Lagos', 'Not Charging / Loose Port', FALSE, TRUE, 6, 7, 4, 6500.00, 'QA_Passed', '2026-12-08', '2026-12-09'),

-- Ticket 6: Uses another Lithium Battery (part_id = 1)
('SN-PAX-9003', 'Lekki, Lagos', 'Swollen Battery & Firmware Outdated', FALSE, TRUE, 6, 8, 1, 10500.00, 'Dispatched', '2026-12-10', '2026-12-11'),

-- Ticket 7: Still in progress (date_repaired is NULL)
('SN-NEX-5003', 'Surulere, Lagos', 'Board Short Circuit', TRUE, FALSE, 2, NULL, NULL, 0.00, 'Diagnosing', '2026-12-14', NULL),

-- Ticket 8: Uses 1 Secure Keypad (part_id = 5)
('SN-TEL-3002', 'Kano', 'Unresponsive PIN Pad Keys', TRUE, TRUE, 3, 7, 5, 11500.00, 'QA_Passed', '2026-12-14', '2026-12-14');
