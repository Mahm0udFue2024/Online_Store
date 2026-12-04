package com.onlinestore.model;

import org.junit.jupiter.api.Test;
import java.math.BigDecimal;

import static org.junit.jupiter.api.Assertions.assertEquals;

public class CartItemTest {

    // Test 1: Calculate subtotal with normal price and quantity
    
    @Test //  BigDecimal calculateSubtotal()
    void testNormalSubtotal() {

        CartItem item = new CartItem();

        item.setPrice(new BigDecimal("100"));
        item.setQuantity(3);

        BigDecimal expected = new BigDecimal("300");
        BigDecimal actual = item.calculateSubtotal();

        assertEquals(expected, actual);
    }

    // Test 2: Calculate subtotal when quantity is one
    @Test //  BigDecimal calculateSubtotal()
    void testSingleQuantity() {

        CartItem item = new CartItem();

        item.setPrice(new BigDecimal("50"));
        item.setQuantity(1);

        BigDecimal expected = new BigDecimal("50");
        BigDecimal actual = item.calculateSubtotal();

        assertEquals(expected, actual);
    }

    // Test 3: Calculate subtotal when quantity is zero
    @Test // BigDecimal calculateSubtotal()
    void testZeroQuantity() {

        CartItem item = new CartItem();

        item.setPrice(new BigDecimal("200"));
        item.setQuantity(0);

        BigDecimal expected = new BigDecimal("0");
        BigDecimal actual = item.calculateSubtotal();

        assertEquals(expected, actual);
    }

    // Test 4: Calculate subtotal with a decimal price
    @Test // BigDecimal calculateSubtotal()
    void testDecimalPrice() {

        CartItem item = new CartItem();

        item.setPrice(new BigDecimal("120.50"));
        item.setQuantity(4);

        BigDecimal expected = new BigDecimal("482.00");
        BigDecimal actual = item.calculateSubtotal();

        assertEquals(expected, actual);
    }
}