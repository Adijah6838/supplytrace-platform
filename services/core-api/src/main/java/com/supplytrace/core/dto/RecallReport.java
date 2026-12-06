package com.supplytrace.core.dto;

import java.util.List;
import java.util.UUID;

public record RecallReport(
    UUID recallId,
    UUID materialBatchId,
    String reason,
    int affectedProductionBatches,
    int affectedFinishedProducts,
    List<String> affectedShipmentTrackingNumbers,
    String status
) {}