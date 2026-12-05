package com.onlinestore.util;

import org.junit.jupiter.api.Test;

import java.time.YearMonth;

import static org.junit.jupiter.api.Assertions.*;

public class DemoCardValidatorTest {

    // ==========================================
    // HELPER: VALID CARD DETAILS
    // ==========================================

    private void validateCard(
            String cardHolder,
            String cardNumber,
            String expiryMonth,
            String expiryYear,
            String cvv
    ) {

        DemoCardValidator.validate(
                cardHolder,
                cardNumber,
                expiryMonth,
                expiryYear,
                cvv
        );
    }

    // ==========================================
    // TEST 1: VALID CARD DETAILS
    // ==========================================

    @Test
    void testValidCardDetails() {

        assertDoesNotThrow(() ->

                validateCard(
                        "Mahmoud Ahmed",
                        "1234567890123456",
                        "12",
                        "2099",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 2: EMPTY CARDHOLDER NAME
    // ==========================================

    @Test
    void testEmptyCardHolder() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "",
                        "1234567890123456",
                        "12",
                        "2099",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 3: NULL CARDHOLDER NAME
    // ==========================================

    @Test
    void testNullCardHolder() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        null,
                        "1234567890123456",
                        "12",
                        "2099",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 4: CARDHOLDER CONTAINS SPACES ONLY
    // ==========================================

    @Test
    void testCardHolderSpacesOnly() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "   ",
                        "1234567890123456",
                        "12",
                        "2099",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 5: CARD NUMBER TOO SHORT
    // ==========================================

    @Test
    void testInvalidCardNumber() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        "12345",
                        "12",
                        "2099",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 6: CARD NUMBER TOO LONG
    // ==========================================

    @Test
    void testLongCardNumber() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        "12345678901234567",
                        "12",
                        "2099",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 7: CARD NUMBER CONTAINS LETTERS
    // ==========================================

    @Test
    void testCardNumberContainsLetters() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        "12345678901234AB",
                        "12",
                        "2099",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 8: NULL CARD NUMBER
    // ==========================================

    @Test
    void testNullCardNumber() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        null,
                        "12",
                        "2099",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 9: INVALID EXPIRY MONTH
    // ==========================================

    @Test
    void testInvalidExpiryMonth() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        "1234567890123456",
                        "13",
                        "2099",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 10: INVALID EXPIRY YEAR FORMAT
    // ==========================================

    @Test
    void testInvalidExpiryYear() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        "1234567890123456",
                        "12",
                        "99",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 11: EXPIRED CARD
    // ==========================================

    @Test
    void testExpiredCard() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        "1234567890123456",
                        "01",
                        "2020",
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 12: CARD EXPIRES THIS MONTH
    // ==========================================

    @Test
    void testCardExpiresThisMonth() {

        YearMonth currentMonth = YearMonth.now();

        String month =
                String.valueOf(currentMonth.getMonthValue());

        String year =
                String.valueOf(currentMonth.getYear());

        assertDoesNotThrow(() ->

                validateCard(
                        "Mahmoud Ahmed",
                        "1234567890123456",
                        month,
                        year,
                        "123"
                )
        );
    }

    // ==========================================
    // TEST 13: CVV TOO SHORT
    // ==========================================

    @Test
    void testShortCVV() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        "1234567890123456",
                        "12",
                        "2099",
                        "12"
                )
        );
    }

    // ==========================================
    // TEST 14: CVV TOO LONG
    // ==========================================

    @Test
    void testLongCVV() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        "1234567890123456",
                        "12",
                        "2099",
                        "1234"
                )
        );
    }

    // ==========================================
    // TEST 15: CVV CONTAINS LETTERS
    // ==========================================

    @Test
    void testCVVContainsLetters() {

        assertThrows(
                IllegalArgumentException.class,
                () -> validateCard(
                        "Mahmoud Ahmed",
                        "1234567890123456",
                        "12",
                        "2099",
                        "12A"
                )
        );
    }
}
