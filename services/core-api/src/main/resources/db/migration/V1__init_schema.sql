-- SupplyTrace Database Schema

CREATE TABLE suppliers (
    id UUID PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    contact_email VARCHAR(100),
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE materials (
    id UUID PRIMARY KEY,
    supplier_id UUID REFERENCES suppliers(id) ON DELETE CASCADE,
    name VARCHAR(100) NOT NULL,
    sku VARCHAR(50) UNIQUE NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE material_batches (
    id UUID PRIMARY KEY,
    material_id UUID REFERENCES materials(id) ON DELETE CASCADE,
    batch_code VARCHAR(50) UNIQUE NOT NULL,
    quantity_received INTEGER NOT NULL,
    received_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE purchase_orders (
    id UUID PRIMARY KEY,
    supplier_id UUID REFERENCES suppliers(id) ON DELETE CASCADE,
    po_number VARCHAR(50) UNIQUE NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE receiving_inspections (
    id UUID PRIMARY KEY,
    material_batch_id UUID REFERENCES material_batches(id) ON DELETE CASCADE,
    inspector_name VARCHAR(100) NOT NULL,
    passed BOOLEAN NOT NULL,
    inspected_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE production_batches (
    id UUID PRIMARY KEY,
    batch_code VARCHAR(50) UNIQUE NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE material_consumption (
    id UUID PRIMARY KEY,
    production_batch_id UUID REFERENCES production_batches(id) ON DELETE CASCADE,
    material_batch_id UUID REFERENCES material_batches(id) ON DELETE CASCADE,
    quantity_used INTEGER NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE finished_products (
    id UUID PRIMARY KEY,
    production_batch_id UUID REFERENCES production_batches(id) ON DELETE CASCADE,
    serial_number VARCHAR(100) UNIQUE NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- The Graph Table
CREATE TABLE product_genealogy (
    id UUID PRIMARY KEY,
    parent_id UUID NOT NULL,
    parent_type VARCHAR(50) NOT NULL,
    child_id UUID NOT NULL,
    child_type VARCHAR(50) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE warehouses (
    id UUID PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    location VARCHAR(100) NOT NULL
);

CREATE TABLE inventory_movements (
    id UUID PRIMARY KEY,
    finished_product_id UUID REFERENCES finished_products(id) ON DELETE CASCADE,
    warehouse_id UUID REFERENCES warehouses(id) ON DELETE CASCADE,
    movement_type VARCHAR(20) NOT NULL,
    occurred_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE shipments (
    id UUID PRIMARY KEY,
    tracking_number VARCHAR(100) UNIQUE NOT NULL,
    status VARCHAR(20) NOT NULL,
    dispatched_at TIMESTAMP WITH TIME ZONE
);

CREATE TABLE shipment_items (
    id UUID PRIMARY KEY,
    shipment_id UUID REFERENCES shipments(id) ON DELETE CASCADE,
    finished_product_id UUID REFERENCES finished_products(id) ON DELETE CASCADE
);

CREATE TABLE recall_cases (
    id UUID PRIMARY KEY,
    material_batch_id UUID REFERENCES material_batches(id) ON DELETE CASCADE,
    reason VARCHAR(255) NOT NULL,
    status VARCHAR(20) NOT NULL,
    created_at TIMESTAMP WITH TIME ZONE DEFAULT CURRENT_TIMESTAMP
);

-- Performance Indices for Graph Traversal and Tracing
CREATE INDEX idx_genealogy_parent ON product_genealogy(parent_id);
CREATE INDEX idx_genealogy_child ON product_genealogy(child_id);
CREATE INDEX idx_consumption_material_batch ON material_consumption(material_batch_id);
CREATE INDEX idx_consumption_production_batch ON material_consumption(production_batch_id);
CREATE INDEX idx_finished_products_batch ON finished_products(production_batch_id);