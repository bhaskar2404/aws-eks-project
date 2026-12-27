package com.example.orders.api;

import com.example.orders.domain.Order;
import jakarta.validation.constraints.DecimalMin;
import jakarta.validation.constraints.Digits;
import jakarta.validation.constraints.Min;
import jakarta.validation.constraints.NotBlank;
import jakarta.validation.constraints.NotNull;
import jakarta.validation.constraints.Size;
import java.math.BigDecimal;
import java.time.Instant;
import java.util.UUID;

public final class OrderDtos {
    private OrderDtos() {
    }

    public record CreateOrder(
            @NotBlank @Size(max = 100) String customerId,
            @NotBlank @Size(max = 200) String product,
            @Min(1) int quantity,
            @NotNull @DecimalMin("0.01") @Digits(integer = 10, fraction = 2) BigDecimal amount) {
    }

    public record UpdateOrder(
            @NotNull Long version,
            @NotBlank @Size(max = 200) String product,
            @Min(1) int quantity,
            @NotNull @DecimalMin("0.01") @Digits(integer = 10, fraction = 2) BigDecimal amount) {
    }

    public record OrderResponse(UUID id, String customerId, String product, int quantity,
                                BigDecimal amount, long version, Instant createdAt, Instant updatedAt) {
        static OrderResponse from(Order o) {
            return new OrderResponse(o.getId(), o.getCustomerId(), o.getProduct(), o.getQuantity(),
                    o.getAmount(), o.getVersion(), o.getCreatedAt(), o.getUpdatedAt());
        }
    }
}
