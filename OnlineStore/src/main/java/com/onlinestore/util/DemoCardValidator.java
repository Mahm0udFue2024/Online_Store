package com.onlinestore.util;

import java.time.YearMonth;

public final class DemoCardValidator {

    private DemoCardValidator() {
    }

    public static void validate(
            String cardHolder,
            String cardNumber,
            String expiryMonth,
            String expiryYear,
            String cvv
    ) {

        // Test 1: Cardholder name must not be empty
        if (cardHolder == null || cardHolder.trim().isEmpty()) {

            throw new IllegalArgumentException(
                    "Cardholder name is required."
            );
        }

        // Test 2: Card number must contain exactly 16 digits
        if (cardNumber == null ||
                !cardNumber.matches("[0-9]{16}")) {

            throw new IllegalArgumentException(
                    "Card number must contain exactly 16 digits."
            );
        }

        // Test 3: Validate expiry date format
        if (expiryMonth == null ||
                expiryYear == null ||
                !expiryMonth.matches("[0-9]{1,2}") ||
                !expiryYear.matches("[0-9]{4}")) {

            throw new IllegalArgumentException(
                    "Enter a valid expiry date."
            );
        }

        int month = Integer.parseInt(expiryMonth);
        int year = Integer.parseInt(expiryYear);

        if (month < 1 || month > 12 || year < 1) {

            throw new IllegalArgumentException(
                    "Invalid expiry date."
            );
        }

        YearMonth expiry = YearMonth.of(year, month);
        YearMonth current = YearMonth.now();

        // Test 4: Card must not be expired
        if (expiry.isBefore(current)) {

            throw new IllegalArgumentException(
                    "Card has expired."
            );
        }

        // Test 5: CVV must contain exactly 3 digits
        if (cvv == null || !cvv.matches("[0-9]{3}")) {

            throw new IllegalArgumentException(
                    "CVV must contain exactly 3 digits."
            );
        }
    }
}