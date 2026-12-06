package com.supplytrace.core.repository;

import com.supplytrace.core.domain.RecallCase;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.stereotype.Repository;
import java.util.UUID;

@Repository
public interface RecallRepository extends JpaRepository<RecallCase, UUID> {
}