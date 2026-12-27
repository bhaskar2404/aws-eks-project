package com.example.orders.api;

import com.example.orders.api.OrderDtos.CreateOrder;
import com.example.orders.api.OrderDtos.OrderResponse;
import com.example.orders.api.OrderDtos.UpdateOrder;
import com.example.orders.application.OrderService;
import jakarta.validation.Valid;
import java.net.URI;
import java.util.UUID;
import org.springframework.http.ResponseEntity;
import org.springframework.web.bind.annotation.GetMapping;
import org.springframework.web.bind.annotation.PathVariable;
import org.springframework.web.bind.annotation.PostMapping;
import org.springframework.web.bind.annotation.PutMapping;
import org.springframework.web.bind.annotation.RequestBody;
import org.springframework.web.bind.annotation.RequestMapping;
import org.springframework.web.bind.annotation.RestController;

@RestController
@RequestMapping("/api/v1/orders")
public class OrderController {
    private final OrderService service;

    public OrderController(OrderService service) {
        this.service = service;
    }

    @PostMapping
    public ResponseEntity<OrderResponse> create(@Valid @RequestBody CreateOrder body) {
        var order = service.create(body.customerId(), body.product(), body.quantity(), body.amount());
        return ResponseEntity.created(URI.create("/api/v1/orders/" + order.getId()))
                .body(OrderResponse.from(order));
    }

    @GetMapping("/{id}")
    public OrderResponse get(@PathVariable("id") UUID id) {
        return OrderResponse.from(service.get(id));
    }

    @PutMapping("/{id}")
    public OrderResponse update(@PathVariable("id") UUID id, @Valid @RequestBody UpdateOrder body) {
        return OrderResponse.from(service.update(
                id, body.version(), body.product(), body.quantity(), body.amount()));
    }
}
