# POS Repair, Inventory & SLA Analytics Engine

An automated operational data pipeline built on **Ubuntu Linux**, **PostgreSQL**, and **Python** to eliminate manual daily/quarterly reporting and track spare part inventory for a POS hardware repair unit.

## Architecture & Workflow
1. **Relational Data Layer (`sql/01_schema.sql`):** Normalized PostgreSQL schema tracking technicians, POS terminals, spare parts, and repair tickets with foreign-key enforcement.
2. **Event-Driven Inventory Control:** A PostgreSQL `AFTER INSERT` trigger (`trg_deduct_part_on_repair`) automatically deducts spare part stock in real time whenever a repair ticket logs a component replacement, blocking negative inventory via `CHECK` constraints.
3. **Automated Reporting Views (`sql/03_reporting_views.sql`):** Pre-built SQL views (`vw_sla_periodic_report`, `vw_technician_performance`, `vw_location_fault_analysis`, `vw_inventory_reorder_alerts`) generating instant daily, weekly, monthly, and quarterly SLA metrics.
4. **Linux ETL Pipeline (`scripts/ingest_daily_csv.py`):** Scheduled via `cron` to ingest daily CSV repair logs, auto-register new terminal serial numbers (`ON CONFLICT`), map human-readable codes to relational IDs, and archive processed files.

## Data Privacy & Security
* Uses `.env` with `chmod 600` permissions for database credentials.
* Contains only synthetic/anonymized hardware metadata—zero cardholder data (PAN), cryptographic keys, or production merchant records.
