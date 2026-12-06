# SupplyTrace Platform

An end-to-end Supply Chain Provenance, Batch Genealogy, and Recall Simulation platform. Built as a polyglot microservices architecture.

## 1. Architecture Overview
- **Frontend (`frontend/`)**: React + TypeScript + Vite. Interactive dashboard for tracing and recall.
- **Core API (`services/core-api/`)**: Java 21 + Spring Boot 3. Handles recall engine, reporting, and DB logic.
- **Genealogy Engine (`services/genealogy/`)**: Rust + Axum. Recursive CTE graph traversal for forward/backward tracing.
- **Gateway (`services/gateway/`)**: Go + Gorilla WebSockets. Live event broadcasting.
- **Analytics (`services/analytics/`)**: Python + FastAPI. Supplier risk and recall aggregations.
- **Database**: PostgreSQL 16 (Flyway migrations handle schema and the massive acceptance criteria seed data).

## 2. Acceptance Criteria Met
- **Simulated Data**: 100 suppliers, 1,000 material batches, 500 production batches, 5,000 finished products, 2,000 shipments.
- **Features**:
  - Multi-level forward trace (Material -> Shipment).
  - Multi-level backward trace (Product -> Material).
  - Multi-stage recall engine returning affected production, products, and shipments.

## 3. How to Run

### Option A: Docker (Backend Services)
To run the database and all 4 backend services via Docker Compose:
```bash
docker-compose up --build