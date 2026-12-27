package com.example.orders.application;

import com.example.orders.domain.Order;
import com.example.orders.domain.OutboxMessage;
import com.example.orders.infrastructure.persistence.OrderRepository;
import com.example.orders.infrastructure.persistence.OutboxRepository;
import java.math.BigDecimal;
import java.util.UUID;
import org.springframework.dao.OptimisticLockingFailureException;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.json.JsonMapper;

@Service
public class OrderService {
    private final OrderRepository orders;
    private final OutboxRepository outbox;
    private final JsonMapper json;

    public OrderService(OrderRepository orders, OutboxRepository outbox, JsonMapper json) {
        this.orders = orders;
        this.outbox = outbox;
        this.json = json;
    }

    /** The order and its event are saved in one transaction (outbox pattern). */
    @Transactional
    public Order create(String customerId, String product, int quantity, BigDecimal amount) {
        Order order = orders.save(new Order(customerId, product, quantity, amount));
        var event = new OrderCreatedEvent(UUID.randomUUID(), order.getId(), customerId, amount);
        outbox.save(new OutboxMessage(event.eventId(), order.getId(), json.writeValueAsString(event)));
        return order;
    }

    @Transactional(readOnly = true)
    public Order get(UUID id) {
        return orders.findById(id).orElseThrow(() -> new OrderNotFoundException(id));
    }

    @Transactional
    public Order update(UUID id, long version, String product, int quantity, BigDecimal amount) {
        Order order = orders.findById(id).orElseThrow(() -> new OrderNotFoundException(id));
        if (order.getVersion() != version) {
            throw new OptimisticLockingFailureException("Order was changed by someone else");
        }
        order.change(product, quantity, amount);
        return orders.saveAndFlush(order);
    }
}
