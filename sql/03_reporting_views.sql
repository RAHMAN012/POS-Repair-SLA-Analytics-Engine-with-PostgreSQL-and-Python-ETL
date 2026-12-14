-- 1. MASTER TIMELINE VIEW (Daily, Weekly, Monthly & Quarterly SLA + Cost Summary)
CREATE OR REPLACE VIEW vw_sla_periodic_report AS
SELECT 
    r.date_received AS report_day,
    DATE_TRUNC('week', r.date_received)::DATE AS report_week,
    TO_CHAR(r.date_received, 'YYYY-MM') AS report_month,
    TO_CHAR(r.date_received, 'YYYY-"Q"Q') AS report_quarter,
    t.partner_bank,
    COUNT(r.ticket_id) AS total_received,
    COUNT(CASE WHEN r.repair_status IN ('Repaired', 'QA_Passed', 'Dispatched') THEN 1 END) AS total_fixed,
    COUNT(CASE WHEN r.tamper_cleared = TRUE THEN 1 END) AS tampers_cleared,
    COUNT(CASE WHEN r.firmware_upgraded = TRUE THEN 1 END) AS firmwares_upgraded,
    ROUND(AVG(r.date_repaired - r.date_received), 1) AS avg_turnaround_days,
    SUM(r.repair_cost) AS total_repair_cost_ngn
FROM repair_tickets r
JOIN terminals t ON r.serial_number = t.serial_number
GROUP BY 1, 2, 3, 4, 5
ORDER BY report_day DESC, partner_bank;

-- 2. TECHNICIAN KPI & PRODUCTIVITY VIEW (Track your team of 8)
CREATE OR REPLACE VIEW vw_technician_performance AS
SELECT 
    tech.tech_code,
    tech.specialization,
    COUNT(r.ticket_id) AS total_repairs_handled,
    COUNT(CASE WHEN r.repair_status IN ('QA_Passed', 'Dispatched') THEN 1 END) AS qa_passed_count,
    COUNT(CASE WHEN r.tamper_cleared = TRUE THEN 1 END) AS tampers_resolved,
    ROUND(AVG(r.date_repaired - r.date_received), 1) AS avg_days_to_fix
FROM technicians tech
LEFT JOIN repair_tickets r ON tech.tech_id = r.repaired_by
GROUP BY tech.tech_id, tech.tech_code, tech.specialization
ORDER BY total_repairs_handled DESC;

-- 3. REGIONAL & FAULT HOTSPOT VIEW (See which locations & faults happen most)
CREATE OR REPLACE VIEW vw_location_fault_analysis AS
SELECT 
    r.location,
    t.terminal_model,
    r.fault,
    COUNT(r.ticket_id) AS incident_count,
    SUM(r.repair_cost) AS total_cost_ngn
FROM repair_tickets r
JOIN terminals t ON r.serial_number = t.serial_number
GROUP BY r.location, t.terminal_model, r.fault
ORDER BY incident_count DESC, total_cost_ngn DESC;

-- 4. SPARE PARTS REORDER ALERT VIEW (Flags parts running low)
CREATE OR REPLACE VIEW vw_inventory_reorder_alerts AS
SELECT 
    part_code,
    part_name,
    stock_quantity,
    reorder_threshold,
    unit_cost AS unit_cost_ngn,
    CASE 
        WHEN stock_quantity <= reorder_threshold THEN 'REORDER NOW'
        ELSE 'HEALTHY'
    END AS stock_status
FROM spare_parts
ORDER BY stock_quantity ASC;

