package com.example.orders.infrastructure.messaging;

import com.example.orders.application.NotificationService;
import com.example.orders.application.OrderCreatedEvent;
import org.slf4j.Logger;
import org.slf4j.LoggerFactory;
import org.springframework.kafka.annotation.BackOff;
import org.springframework.kafka.annotation.DltHandler;
import org.springframework.kafka.annotation.KafkaListener;
import org.springframework.kafka.annotation.RetryableTopic;
import org.springframework.stereotype.Component;
import tools.jackson.core.JacksonException;
import tools.jackson.databind.json.JsonMapper;

@Component
public class OrderCreatedListener {
    private static final Logger log = LoggerFactory.getLogger(OrderCreatedListener.class);
    private final NotificationService notifications;
    private final JsonMapper json;

    public OrderCreatedListener(NotificationService notifications, JsonMapper json) {
        this.notifications = notifications;
        this.json = json;
    }

    // A payload that cannot be parsed goes straight to the dead-letter topic.
    @RetryableTopic(
            attempts = "4",
            backOff = @BackOff(delay = 2000, multiplier = 3),
            exclude = JacksonException.class,
            numPartitions = "3",
            replicationFactor = "-1",
            dltTopicSuffix = ".DLT")
    @KafkaListener(topics = Topics.ORDER_CREATED, groupId = "orders-notifications")
    public void on(String payload) {
        notifications.handle(json.readValue(payload, OrderCreatedEvent.class));
    }

    @DltHandler
    public void deadLetter(String payload) {
        log.error("Event moved to dead-letter topic: {}", payload);
    }
}
