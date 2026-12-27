package com.example.orders.application;

public interface Notifier {
    void orderCreated(OrderCreatedEvent event);
}
