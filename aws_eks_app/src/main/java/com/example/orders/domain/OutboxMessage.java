package com.example.orders.domain;

import jakarta.persistence.Entity;
import jakarta.persistence.Id;
import jakarta.persistence.Table;
import java.time.Instant;
import java.util.UUID;

@Entity
@Table(name = "outbox")
public class OutboxMessage {
    @Id
    private UUID id;
    private UUID aggregateId;
    private String payload;
    private Instant createdAt;
    private Instant sentAt;

    protected OutboxMessage() {
    }

    public OutboxMessage(UUID id, UUID aggregateId, String payload) {
        this.id = id;
        this.aggregateId = aggregateId;
        this.payload = payload;
        this.createdAt = Instant.now();
    }

    public void markSent() { this.sentAt = Instant.now(); }
    public UUID getAggregateId() { return aggregateId; }
    public String getPayload() { return payload; }
}
