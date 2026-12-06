use axum::{extract::{Path, State}, routing::get, Json, Router};
use deadpool_postgres::{Config, Pool, Runtime};
use serde::Serialize;
use std::env;
use tokio_postgres::NoTls;
use uuid::Uuid;

#[derive(Serialize)]
struct TraceNode {
    id: Uuid,
    node_type: String,
}

#[derive(Serialize)]
struct TraceResponse {
    root_id: Uuid,
    trace_direction: String,
    nodes: Vec<TraceNode>,
}

async fn health() -> Json<serde_json::Value> {
    Json(serde_json::json!({ "status": "UP", "service": "genealogy" }))
}

async fn forward_trace(
    State(pool): State<Pool>,
    Path(id): Path<Uuid>,
) -> Result<Json<TraceResponse>, String> {
    let client = pool.get().await.map_err(|e| e.to_string())?;
    
    let query = "
        WITH RECURSIVE forward_trace AS (
            SELECT child_id AS id, child_type AS node_type FROM product_genealogy WHERE parent_id = $1
            UNION
            SELECT pg.child_id, pg.child_type
            FROM product_genealogy pg
            INNER JOIN forward_trace ft ON pg.parent_id = ft.id
        )
        SELECT id, node_type FROM forward_trace;
    ";
    
    let rows = client.query(query, &[&id]).await.map_err(|e| e.to_string())?;
    
    let nodes = rows.iter().map(|row| TraceNode {
        id: row.get("id"),
        node_type: row.get("node_type"),
    }).collect();

    Ok(Json(TraceResponse {
        root_id: id,
        trace_direction: "FORWARD".to_string(),
        nodes,
    }))
}

async fn backward_trace(
    State(pool): State<Pool>,
    Path(id): Path<Uuid>,
) -> Result<Json<TraceResponse>, String> {
    let client = pool.get().await.map_err(|e| e.to_string())?;
    
    let query = "
        WITH RECURSIVE backward_trace AS (
            SELECT parent_id AS id, parent_type AS node_type FROM product_genealogy WHERE child_id = $1
            UNION
            SELECT pg.parent_id, pg.parent_type
            FROM product_genealogy pg
            INNER JOIN backward_trace bt ON pg.child_id = bt.id
        )
        SELECT id, node_type FROM backward_trace;
    ";
    
    let rows = client.query(query, &[&id]).await.map_err(|e| e.to_string())?;
    
    let nodes = rows.iter().map(|row| TraceNode {
        id: row.get("id"),
        node_type: row.get("node_type"),
    }).collect();

    Ok(Json(TraceResponse {
        root_id: id,
        trace_direction: "BACKWARD".to_string(),
        nodes,
    }))
}

#[tokio::main]
async fn main() {
    tracing_subscriber::fmt::init();

    let mut cfg = Config::new();
    cfg.host = Some("localhost".to_string());
    cfg.user = Some("postgres".to_string());
    cfg.password = Some(env::var("DB_PASSWORD").unwrap_or_else(|_| "SupplyTrace_dev_2026".to_string()));
    cfg.dbname = Some("supplytrace_dev".to_string());
    
    let pool = cfg.create_pool(Some(Runtime::Tokio1), NoTls).unwrap();

    let app = Router::new()
        .route("/health", get(health))
        .route("/api/trace/material/:id/forward", get(forward_trace))
        .route("/api/trace/product/:id/backward", get(backward_trace))
        .with_state(pool);

    let addr = "0.0.0.0:8084"; // Use port 8084 for genealogy
    let listener = tokio::net::TcpListener::bind(addr).await.unwrap();
    tracing::info!("genealogy engine listening on {}", addr);
    axum::serve(listener, app).await.unwrap();
}