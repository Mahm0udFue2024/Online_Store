package com.onlinestore.model;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

import java.math.BigDecimal;
import java.util.Arrays;

public class OrderTest {

    // Test 1: Empty Order
    @Test // BigDecimal calculateTotal()
    void testEmptyOrder() {

        Order order = new Order();

        BigDecimal expected = BigDecimal.ZERO;
        BigDecimal actual = order.calculateTotal();

        assertEquals(expected, actual);

        System.out.println("PASSED: Empty Order Test");
    }

    // Test 2: Single Item
    @Test // BigDecimal calculateTotal()
    void testSingleItem() {

        Order order = new Order();

        OrderItem item = new OrderItem();
        item.setPrice(new BigDecimal("100.00"));
        item.setQuantity(2);

        order.setItems(Arrays.asList(item));

        BigDecimal expected = new BigDecimal("200.00");
        BigDecimal actual = order.calculateTotal();

        assertEquals(expected, actual);

        System.out.println("PASSED: Single Item Test");
    }

    // Test 3: Multiple Items
    @Test // BigDecimal calculateTotal()
    void testMultipleItems() {

        Order order = new Order();

        OrderItem item1 = new OrderItem();
        item1.setPrice(new BigDecimal("100.00"));
        item1.setQuantity(2);

        OrderItem item2 = new OrderItem();
        item2.setPrice(new BigDecimal("50.00"));
        item2.setQuantity(3);

        OrderItem item3 = new OrderItem();
        item3.setPrice(new BigDecimal("25.00"));
        item3.setQuantity(4);

        order.setItems(Arrays.asList(item1, item2, item3));

        BigDecimal expected = new BigDecimal("450.00");
        BigDecimal actual = order.calculateTotal();

        assertEquals(expected, actual);

        System.out.println("PASSED: Multiple Items Test");
    }
}