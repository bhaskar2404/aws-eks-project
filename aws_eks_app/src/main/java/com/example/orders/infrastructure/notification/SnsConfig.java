package com.example.orders.infrastructure.notification;

import java.net.URI;
import java.time.Duration;
import org.springframework.beans.factory.annotation.Value;
import org.springframework.context.annotation.Bean;
import org.springframework.context.annotation.Configuration;
import software.amazon.awssdk.regions.Region;
import software.amazon.awssdk.services.sns.SnsClient;

@Configuration
public class SnsConfig {
    @Bean
    SnsClient snsClient(@Value("${app.aws.region}") String region,
                        @Value("${app.aws.endpoint:}") String endpoint) {
        var builder = SnsClient.builder()
                .region(Region.of(region))
                .overrideConfiguration(c -> c.apiCallTimeout(Duration.ofSeconds(5)));
        if (!endpoint.isBlank()) {
            builder.endpointOverride(URI.create(endpoint)); // Floci
        }
        return builder.build(); // Credentials: Pod Identity on EKS, env variables locally
    }
}
