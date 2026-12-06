-- V2 Seed Data for SupplyTrace Acceptance Criteria
TRUNCATE TABLE suppliers, materials, material_batches, purchase_orders, receiving_inspections, production_batches, material_consumption, finished_products, product_genealogy, warehouses, inventory_movements, shipments, shipment_items, recall_cases CASCADE;

DO $$
DECLARE
    v_supplier_id UUID;
    v_material_id UUID;
    v_material_batch_id UUID;
    v_production_batch_id UUID;
    v_finished_product_id UUID;
    v_shipment_id UUID;
    v_warehouse_id_1 UUID := gen_random_uuid();
    v_warehouse_id_2 UUID := gen_random_uuid();
    i INTEGER;
    j INTEGER;
    k INTEGER;
BEGIN
    -- Warehouses
    INSERT INTO warehouses (id, name, location) VALUES 
    (v_warehouse_id_1, 'Main DC', 'Building A'),
    (v_warehouse_id_2, 'East DC', 'Building B');

    -- 1. 100 Suppliers & 100 Materials
    FOR i IN 1..100 LOOP
        v_supplier_id := gen_random_uuid();
        INSERT INTO suppliers (id, name, contact_email) 
        VALUES (v_supplier_id, 'Supplier ' || i, 'contact' || i || '@supplier.com');

        v_material_id := gen_random_uuid();
        INSERT INTO materials (id, supplier_id, name, sku) 
        VALUES (v_material_id, v_supplier_id, 'Material ' || i, 'SKU-' || i);

        -- 2. 1,000 Material Batches (10 per material)
        FOR j IN 1..10 LOOP
            INSERT INTO material_batches (id, material_id, batch_code, quantity_received) 
            VALUES (gen_random_uuid(), v_material_id, 'MB-' || i || '-' || j, 1000);
        END LOOP;
    END LOOP;

    -- 3. 500 Production Batches
    FOR i IN 1..500 LOOP
        v_production_batch_id := gen_random_uuid();
        INSERT INTO production_batches (id, batch_code, status) 
        VALUES (v_production_batch_id, 'PB-' || i, 'COMPLETED');

        -- Consume 2 random material batches per production batch
        FOR j IN 1..2 LOOP
            SELECT id INTO v_material_batch_id FROM material_batches ORDER BY random() LIMIT 1;
            
            INSERT INTO material_consumption (id, production_batch_id, material_batch_id, quantity_used) 
            VALUES (gen_random_uuid(), v_production_batch_id, v_material_batch_id, 50);
            
            INSERT INTO product_genealogy (id, parent_id, parent_type, child_id, child_type)
            VALUES (gen_random_uuid(), v_material_batch_id, 'MATERIAL_BATCH', v_production_batch_id, 'PRODUCTION_BATCH');
        END LOOP;

        -- 4. 5,000 Finished Products (10 per production batch)
        FOR k IN 1..10 LOOP
            v_finished_product_id := gen_random_uuid();
            INSERT INTO finished_products (id, production_batch_id, serial_number, status) 
            VALUES (v_finished_product_id, v_production_batch_id, 'SN-' || i || '-' || k, 'MANUFACTURED');

            INSERT INTO product_genealogy (id, parent_id, parent_type, child_id, child_type)
            VALUES (gen_random_uuid(), v_production_batch_id, 'PRODUCTION_BATCH', v_finished_product_id, 'FINISHED_PRODUCT');
            
            IF k <= 5 THEN
                INSERT INTO inventory_movements (id, finished_product_id, warehouse_id, movement_type)
                VALUES (gen_random_uuid(), v_finished_product_id, v_warehouse_id_1, 'RECEIPT');
            ELSE
                INSERT INTO inventory_movements (id, finished_product_id, warehouse_id, movement_type)
                VALUES (gen_random_uuid(), v_finished_product_id, v_warehouse_id_2, 'RECEIPT');
            END IF;
        END LOOP;
    END LOOP;

    -- 5. 2,000 Shipments
    FOR i IN 1..2000 LOOP
        v_shipment_id := gen_random_uuid();
        INSERT INTO shipments (id, tracking_number, status, dispatched_at) 
        VALUES (v_shipment_id, 'TRK-' || i, 'DISPATCHED', now() - (i || ' hours')::interval);

        FOR j IN 1..2 LOOP
            SELECT id INTO v_finished_product_id FROM finished_products ORDER BY random() LIMIT 1;
            
            INSERT INTO shipment_items (id, shipment_id, finished_product_id) 
            VALUES (gen_random_uuid(), v_shipment_id, v_finished_product_id);

            INSERT INTO product_genealogy (id, parent_id, parent_type, child_id, child_type)
            VALUES (gen_random_uuid(), v_finished_product_id, 'FINISHED_PRODUCT', v_shipment_id, 'SHIPMENT');
        END LOOP;
    END LOOP;
END $$;