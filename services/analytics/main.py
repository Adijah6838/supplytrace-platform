from fastapi import FastAPI
import psycopg
from psycopg.rows import dict_row

app = FastAPI(title="supplytrace-analytics", version="0.1.0")
DB_CONN = "postgresql://postgres:SupplyTrace_dev_2026@localhost:5432/supplytrace_dev"

def get_db():
    return psycopg.connect(DB_CONN, row_factory=dict_row)

@app.get("/health")
def health():
    return {"status": "UP", "service": "analytics"}

@app.get("/api/analytics/supplier-risk")
def supplier_risk():
    with get_db() as conn:
        with conn.cursor() as cur:
            cur.execute("""
                SELECT s.name AS supplier_name, COUNT(rc.id) AS recall_count
                FROM suppliers s
                JOIN materials m ON s.id = m.supplier_id
                JOIN material_batches mb ON m.id = mb.material_id
                JOIN recall_cases rc ON mb.id = rc.material_batch_id
                GROUP BY s.name
                ORDER BY recall_count DESC
                LIMIT 5
            """)
            return {"top_risky_suppliers": cur.fetchall()}