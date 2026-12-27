package com.example.orders.infrastructure.persistence;

import com.example.orders.domain.OutboxMessage;
import java.time.Instant;
import java.util.List;
import java.util.UUID;
import org.springframework.data.jpa.repository.JpaRepository;
import org.springframework.data.jpa.repository.Modifying;
import org.springframework.data.jpa.repository.Query;
import org.springframework.data.repository.query.Param;

public interface OutboxRepository extends JpaRepository<OutboxMessage, UUID> {

    // SKIP LOCKED lets several pods publish without sending the same row at once.
    @Query(value = "SELECT * FROM outbox WHERE sent_at IS NULL ORDER BY created_at "
            + "LIMIT 50 FOR UPDATE SKIP LOCKED", nativeQuery = true)
    List<OutboxMessage> lockNextBatch();

    @Modifying
    @Query("DELETE FROM OutboxMessage m WHERE m.sentAt < :before")
    int deleteSentBefore(@Param("before") Instant before);
}
