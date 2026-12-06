package com.supplytrace.core.controller;

import com.supplytrace.core.domain.RecallCase;
import com.supplytrace.core.dto.RecallReport;
import com.supplytrace.core.repository.RecallRepository;
import org.springframework.http.ResponseEntity;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.web.bind.annotation.*;

import java.util.List;
import java.util.Map;
import java.util.UUID;

@RestController
@RequestMapping("/api/recalls")
public class RecallController {

    private final RecallRepository recallRepository;
    private final JdbcTemplate jdbcTemplate;

    public RecallController(RecallRepository recallRepository, JdbcTemplate jdbcTemplate) {
        this.recallRepository = recallRepository;
        this.jdbcTemplate = jdbcTemplate;
    }

    @PostMapping
    public ResponseEntity<?> createRecall(@RequestParam UUID materialBatchId, @RequestParam String reason) {
        RecallCase recall = new RecallCase();
        recall.setMaterialBatchId(materialBatchId);
        recall.setReason(reason);
        recall.setStatus("ACTIVE");
        return ResponseEntity.ok(recallRepository.save(recall));
    }

    @GetMapping("/{id}/report")
    public ResponseEntity<?> getRecallReport(@PathVariable UUID id) {
        RecallCase recall = recallRepository.findById(id).orElse(null);
        if (recall == null) return ResponseEntity.notFound().build();

        // 1. Find affected Production Batches
        String pbQuery = "SELECT COUNT(DISTINCT production_batch_id) FROM material_consumption WHERE material_batch_id = ?";
        Integer affectedPBs = jdbcTemplate.queryForObject(pbQuery, Integer.class, recall.getMaterialBatchId());

        // 2. Find affected Finished Products
        String fpQuery = "SELECT COUNT(DISTINCT fp.id) FROM finished_products fp " +
                         "JOIN material_consumption mc ON fp.production_batch_id = mc.production_batch_id " +
                         "WHERE mc.material_batch_id = ?";
        Integer affectedFPs = jdbcTemplate.queryForObject(fpQuery, Integer.class, recall.getMaterialBatchId());

        // 3. Find affected Shipments
        String shipQuery = "SELECT DISTINCT s.tracking_number FROM shipments s " +
                           "JOIN shipment_items si ON s.id = si.shipment_id " +
                           "JOIN finished_products fp ON si.finished_product_id = fp.id " +
                           "JOIN material_consumption mc ON fp.production_batch_id = mc.production_batch_id " +
                           "WHERE mc.material_batch_id = ?";
        List<String> affectedShipments = jdbcTemplate.queryForList(shipQuery, String.class, recall.getMaterialBatchId());

        RecallReport report = new RecallReport(
            recall.getId(),
            recall.getMaterialBatchId(),
            recall.getReason(),
            affectedPBs != null ? affectedPBs : 0,
            affectedFPs != null ? affectedFPs : 0,
            affectedShipments,
            recall.getStatus()
        );

        return ResponseEntity.ok(report);
    }
}