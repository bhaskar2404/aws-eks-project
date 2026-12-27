package com.example.orders.infrastructure.messaging;

import com.example.orders.domain.OutboxMessage;
import com.example.orders.infrastructure.persistence.OutboxRepository;
import java.time.Duration;
import java.time.Instant;
import java.util.concurrent.ExecutionException;
import java.util.concurrent.TimeUnit;
import java.util.concurrent.TimeoutException;
import org.springframework.kafka.core.KafkaTemplate;
import org.springframework.scheduling.annotation.Scheduled;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;

@Component
public class OutboxPublisher {
    private final OutboxRepository outbox;
    private final KafkaTemplate<String, String> kafka;

    public OutboxPublisher(OutboxRepository outbox, KafkaTemplate<String, String> kafka) {
        this.outbox = outbox;
        this.kafka = kafka;
    }

    @Scheduled(fixedDelayString = "${app.outbox.delay-ms:1000}")
    @Transactional
    public void publish() throws InterruptedException, ExecutionException, TimeoutException {
        for (OutboxMessage message : outbox.lockNextBatch()) {
            // Wait for Kafka to confirm. On failure the transaction rolls back and we retry.
            kafka.send(Topics.ORDER_CREATED, message.getAggregateId().toString(), message.getPayload())
                    .get(10, TimeUnit.SECONDS);
            message.markSent();
        }
    }

    @Scheduled(cron = "0 0 3 * * *")
    @Transactional
    public void cleanUp() {
        outbox.deleteSentBefore(Instant.now().minus(Duration.ofDays(7)));
    }
}
