package com.onlinestore.model;

import org.junit.jupiter.api.Test;
import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class OrderItemTest {

    // Test 1: Calculate subtotal with normal price and quantity
    @Test // BigDecimal calculateSubtotal()
    void testNormalSubtotal() {

        OrderItem item = new OrderItem();

        item.setPrice(new BigDecimal("100"));
        item.setQuantity(3);

        BigDecimal expected = new BigDecimal("300");
        BigDecimal actual = item.calculateSubtotal();

        assertEquals(expected, actual);
        System.out.println("PASSED: normal price and quantity");
    }

    // Test 2: Calculate subtotal with a decimal price
    @Test // BigDecimal calculateSubtotal()
    void testDecimalPrice() {

        OrderItem item = new OrderItem();

        item.setPrice(new BigDecimal("120.50"));
        item.setQuantity(4);

        BigDecimal expected = new BigDecimal("482.00");
        BigDecimal actual = item.calculateSubtotal();

        assertEquals(expected, actual);
        System.out.println("PASSED: decimal price");
    }
    }

