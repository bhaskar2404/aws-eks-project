package com.example.orders.infrastructure.notification;

import com.example.orders.application.Notifier;
import com.example.orders.application.OrderCreatedEvent;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.stereotype.Component;
import software.amazon.awssdk.services.sns.SnsClient;
import tools.jackson.databind.json.JsonMapper;

@Component
public class SnsNotifier implements Notifier {
    private final SnsClient sns;
    private final JsonMapper json;
    private final String topicArn;

    public SnsNotifier(SnsClient sns, JsonMapper json, @Value("${app.sns.topic-arn}") String topicArn) {
        this.sns = sns;
        this.json = json;
        this.topicArn = topicArn;
    }

    @Override
    public void orderCreated(OrderCreatedEvent event) {
        sns.publish(request -> request.topicArn(topicArn).message(json.writeValueAsString(event)));
    }
}
