package com.example.orders;

import static org.mockito.Mockito.mock;
import static org.mockito.Mockito.never;
import static org.mockito.Mockito.verify;
import static org.mockito.Mockito.when;

import com.example.orders.application.NotificationService;
import com.example.orders.application.Notifier;
import com.example.orders.application.OrderCreatedEvent;
import com.example.orders.infrastructure.persistence.ProcessedEventRepository;
import java.math.BigDecimal;
import java.util.UUID;
import org.junit.jupiter.api.Test;

class NotificationServiceTest {
    private final ProcessedEventRepository processed = mock(ProcessedEventRepository.class);
    private final Notifier notifier = mock(Notifier.class);
    private final NotificationService service = new NotificationService(processed, notifier);
    private final OrderCreatedEvent event =
            new OrderCreatedEvent(UUID.randomUUID(), UUID.randomUUID(), "c1", BigDecimal.TEN);

    @Test
    void sendsNewEvent() {
        service.handle(event);
        verify(notifier).orderCreated(event);
    }

    @Test
    void skipsDuplicate() {
        when(processed.existsById(event.eventId())).thenReturn(true);
        service.handle(event);
        verify(notifier, never()).orderCreated(event);
    }
}
