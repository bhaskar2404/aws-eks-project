package com.example.orders.application;

import java.math.BigDecimal;
import java.util.UUID;

public record OrderCreatedEvent(UUID eventId, UUID orderId, String customerId, BigDecimal amount) {
}
