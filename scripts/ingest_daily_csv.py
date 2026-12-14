import csv
import glob
import os
import shutil
import psycopg2

def load_env(filepath):
    env_vars = {}
    with open(filepath, "r", encoding="utf-8") as f:
        for line in f:
            line = line.strip()
            if line and not line.startswith("#") and "=" in line:
                key, val = line.split("=", 1)
                env_vars[key.strip()] = val.strip()
    return env_vars

BASE_DIR = os.path.expanduser("~/pos-repair-engine")
ENV = load_env(os.path.join(BASE_DIR, ".env"))

DB_CONFIG = {
    "dbname": ENV["DB_NAME"],
    "user": ENV["DB_USER"],
    "password": ENV["DB_PASSWORD"],
    "host": ENV["DB_HOST"],
    "port": ENV["DB_PORT"]
}

INCOMING_DIR = os.path.join(BASE_DIR, "incoming")
ARCHIVE_DIR = os.path.join(BASE_DIR, "archive")

def process_csv_files():
    csv_files = glob.glob(os.path.join(INCOMING_DIR, "*.csv"))
    if not csv_files:
        print("No new CSV files found in incoming/.")
        return

    conn = psycopg2.connect(**DB_CONFIG)
    cur = conn.cursor()

    try:
        for file_path in csv_files:
            filename = os.path.basename(file_path)
            print(f"Processing {filename}...")
            rows_inserted = 0

            with open(file_path, mode="r", encoding="utf-8") as f:
                reader = csv.DictReader(f)
                for row in reader:
                    cur.execute("""
                        INSERT INTO terminals (serial_number, terminal_model, partner_bank, current_firmware)
                        VALUES (%s, %s, %s, %s)
                        ON CONFLICT (serial_number) DO UPDATE
                        SET current_firmware = EXCLUDED.current_firmware;
                    """, (
                        row["serial_number"].strip(),
                        row["terminal_model"].strip(),
                        row["partner_bank"].strip(),
                        row["current_firmware"].strip()
                    ))

                    cur.execute("SELECT tech_id FROM technicians WHERE tech_code = %s;", (row["tech_code"].strip(),))
                    tech_res = cur.fetchone()
                    repaired_by_id = tech_res[0] if tech_res else None

                    qa_by_id = None
                    if row["qa_code"].strip():
                        cur.execute("SELECT tech_id FROM technicians WHERE tech_code = %s;", (row["qa_code"].strip(),))
                        qa_res = cur.fetchone()
                        qa_by_id = qa_res[0] if qa_res else None

                    part_used_id = None
                    if row["part_code"].strip():
                        cur.execute("SELECT part_id FROM spare_parts WHERE part_code = %s;", (row["part_code"].strip(),))
                        part_res = cur.fetchone()
                        part_used_id = part_res[0] if part_res else None

                    date_repaired = row["date_repaired"].strip() if row["date_repaired"].strip() else None
                    cur.execute("""
                        INSERT INTO repair_tickets (
                            serial_number, location, fault, tamper_cleared, firmware_upgraded,
                            repaired_by, qa_by, part_used_id, repair_cost, repair_status,
                            date_received, date_repaired
                        ) VALUES (%s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s, %s);
                    """, (
                        row["serial_number"].strip(),
                        row["location"].strip(),
                        row["fault"].strip(),
                        row["tamper_cleared"].strip().upper() == "TRUE",
                        row["firmware_upgraded"].strip().upper() == "TRUE",
                        repaired_by_id,
                        qa_by_id,
                        part_used_id,
                        float(row["repair_cost"] or 0),
                        row["repair_status"].strip(),
                        row["date_received"].strip(),
                        date_repaired
                    ))
                    rows_inserted += 1

            conn.commit()
            shutil.move(file_path, os.path.join(ARCHIVE_DIR, filename))
            print(f"Success: Imported {rows_inserted} rows and archived {filename}.")

    except Exception as e:
        conn.rollback()
        print(f"Error processing files (rolled back): {e}")
    finally:
        cur.close()
        conn.close()

if __name__ == "__main__":
    process_csv_files()
