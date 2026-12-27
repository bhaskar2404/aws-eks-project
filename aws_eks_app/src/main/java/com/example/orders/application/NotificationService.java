package com.example.orders.application;

import com.example.orders.domain.ProcessedEvent;
import com.example.orders.infrastructure.persistence.ProcessedEventRepository;
import org.springframework.stereotype.Service;

@Service
public class NotificationService {
    private final ProcessedEventRepository processed;
    private final Notifier notifier;

    public NotificationService(ProcessedEventRepository processed, Notifier notifier) {
        this.processed = processed;
        this.notifier = notifier;
    }

    /** At least once: a crash between publish and save can repeat a notification. */
    public void handle(OrderCreatedEvent event) {
        if (processed.existsById(event.eventId())) {
            return;
        }
        notifier.orderCreated(event);
        processed.save(new ProcessedEvent(event.eventId()));
    }
}
