package com.onlinestore.model;

import org.junit.jupiter.api.Test;
import static org.junit.jupiter.api.Assertions.assertEquals;

import java.math.BigDecimal;
import java.util.Arrays;

public class CartTest {

    // Test 1: Empty Cart
    @Test // BigDecimal calculateTotal()
    void testEmptyCart() {

        Cart cart = new Cart();

        BigDecimal expected = BigDecimal.ZERO;
        BigDecimal actual = cart.calculateTotal();

        assertEquals(expected, actual);

        System.out.println("PASSED: Empty Cart Test");
    }

    // Test 2: Single Item
    @Test // BigDecimal calculateTotal()
    void testSingleItem() {

        Cart cart = new Cart();

        CartItem item = new CartItem();
        item.setPrice(new BigDecimal("100.00"));
        item.setQuantity(2);

        cart.setItems(Arrays.asList(item));

        BigDecimal expected = new BigDecimal("200.00");
        BigDecimal actual = cart.calculateTotal();

        assertEquals(expected, actual);

        System.out.println("PASSED: Single Item Test");
    }

    // Test 3: Multiple Items
    @Test // BigDecimal calculateTotal()
    void testMultipleItems() {

        Cart cart = new Cart();

        CartItem item1 = new CartItem();
        item1.setPrice(new BigDecimal("100.00"));
        item1.setQuantity(2);

        CartItem item2 = new CartItem();
        item2.setPrice(new BigDecimal("50.00"));
        item2.setQuantity(3);

        cart.setItems(Arrays.asList(item1, item2));

        BigDecimal expected = new BigDecimal("350.00");
        BigDecimal actual = cart.calculateTotal();

        assertEquals(expected, actual);

        System.out.println("PASSED: Multiple Items Test");
    }
}
