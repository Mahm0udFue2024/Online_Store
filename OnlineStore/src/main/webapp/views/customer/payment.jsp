<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Payment | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* PAYMENT PAGE */

        .payment-page {
            max-width: 1200px;
            min-height: 65vh;
            margin: 0 auto;
            padding: 48px 40px;
        }

        .payment-back {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            color: #222222;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 28px;
            text-decoration: none;
        }

        .payment-back:hover {
            color: #222222;
            text-decoration: underline;
        }

        .payment-heading {
            margin-bottom: 40px;
        }

        .payment-heading h1 {
            color: #222222;
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            margin-bottom: 12px;
        }

        .payment-heading p {
            color: #6a6a6a;
            font-size: 15px;
        }

        /* MAIN LAYOUT */

        .payment-layout {
            display: grid;
            grid-template-columns: minmax(0, 1.4fr)
                                   minmax(0, 1fr);
            gap: 64px;
            align-items: start;
        }

        .payment-panel {
            min-width: 0;
        }

        .payment-panel h2 {
            font-size: 24px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        /* CARD PREVIEW */

        .payment-card-preview {
            position: relative;
            overflow: hidden;
            max-width: 440px;
            min-height: 235px;
            padding: 30px;
            margin-bottom: 32px;
            border-radius: 18px;
            background: #222222;
            color: #ffffff;
        }

        .payment-card-preview::before {
            content: "";
            position: absolute;
            width: 260px;
            height: 260px;
            border: 45px solid rgba(255,255,255,.06);
            border-radius: 50%;
            right: -90px;
            top: -70px;
            pointer-events: none;
        }

        .payment-card-top {
            position: relative;
            display: flex;
            justify-content: space-between;
            align-items: center;
        }

        .payment-card-brand {
            font-size: 19px;
            font-weight: 600;
            letter-spacing: -.5px;
        }

        .payment-card-demo {
            font-size: 11px;
            border: 1px solid rgba(255,255,255,.4);
            border-radius: 999px;
            padding: 6px 12px;
        }

        .payment-card-chip {
            width: 42px;
            height: 32px;
            background: #d6c6a1;
            border-radius: 6px;
            margin-top: 26px;
            border: 1px solid #b8a88a;
        }

        .payment-card-number {
            position: relative;
            font-family: monospace;
            font-size: clamp(17px, 2.3vw, 24px);
            letter-spacing: 2px;
            margin: 24px 0;
        }

        .payment-card-footer {
            position: relative;
            display: flex;
            justify-content: space-between;
            align-items: flex-end;
            gap: 20px;
        }

        .payment-card-label {
            display: block;
            font-size: 10px;
            color: rgba(255,255,255,.65);
            margin-bottom: 6px;
        }

        .payment-card-value {
            display: block;
            font-size: 13px;
            font-weight: 600;
            overflow-wrap: anywhere;
        }

        /* DEMO NOTICE */

        .payment-demo-note {
            background: #fff0f3;
            border: 1px solid #ffd1da;
            border-radius: 14px;
            padding: 20px;
            margin-bottom: 28px;
        }

        .payment-demo-note strong {
            display: block;
            color: #c9143b;
            font-size: 14px;
            margin-bottom: 10px;
        }

        .payment-demo-note p {
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.6;
        }

        .payment-test-number {
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 8px;
            padding: 10px 0;
            border-top: 1px solid #ffd1da;
            font-size: 13px;
        }

        .payment-test-number code {
            color: #222222;
            font-weight: 600;
        }

        /* PAYMENT FORM */

        .payment-field {
            margin-bottom: 20px;
        }

        .payment-field label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: #222222;
            margin-bottom: 8px;
        }

        .payment-field input,
        .payment-field select {
            width: 100%;
            min-height: 54px;
            padding: 14px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 14px;
        }

        .payment-field input:focus,
        .payment-field select:focus {
            outline: 1px solid #222222;
            border-color: #222222;
        }

        .payment-field input::placeholder {
            color: #929292;
        }

        .payment-field-hint {
            color: #6a6a6a;
            font-size: 12px;
            line-height: 1.6;
            margin-top: 8px;
        }

        .payment-fields-row {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 16px;
        }

        /* PRIMARY BUTTON */

        .payment-submit {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            width: 100%;
            min-height: 56px;
            padding: 16px 24px;
            border: none;
            border-radius: 8px;
            background: #e00b41;
            color: #ffffff;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
        }

        .payment-submit:hover {
            background: #c9143b;
        }

        .payment-submit:disabled {
            background: #ffd1da;
            color: #6a6a6a;
            cursor: not-allowed;
        }

        .payment-security-note {
            text-align: center;
            color: #6a6a6a;
            font-size: 12px;
            line-height: 1.6;
            margin-top: 16px;
        }

        /* ORDER SUMMARY */

        .payment-summary {
            position: sticky;
            top: 108px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            padding: 28px;
            box-shadow: 0 2px 6px rgba(0,0,0,.04),
                        0 4px 8px rgba(0,0,0,.10);
        }

        .payment-summary h2 {
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        .payment-order-heading {
            display: flex;
            align-items: center;
            gap: 16px;
            border-bottom: 1px solid #dddddd;
            padding-bottom: 24px;
            margin-bottom: 24px;
        }

        .payment-order-icon {
            width: 64px;
            height: 64px;
            border-radius: 12px;
            background: #f7f7f7;
            color: #222222;
            display: grid;
            place-items: center;
            flex-shrink: 0;
        }

        .payment-order-icon svg {
            width: 30px;
            height: 30px;
        }

        .payment-order-number {
            color: #222222;
            font-size: 18px;
            font-weight: 600;
        }

        .payment-order-caption {
            color: #6a6a6a;
            font-size: 13px;
            margin-top: 5px;
        }

        .payment-summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
            color: #6a6a6a;
            font-size: 14px;
            margin-bottom: 20px;
        }

        .payment-summary-row strong {
            color: #222222;
            font-weight: 600;
        }

        /* STATUS BADGES */

        .payment-status {
            display: inline-block;
            padding: 7px 14px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
        }

        .payment-status.neutral {
            background: #f2f2f2;
            color: #222222;
        }

        .payment-status.paid {
            background: #e8f5ee;
            color: #146c43;
        }

        .payment-status.pending {
            background: #fff3cd;
            color: #856404;
        }

        .payment-status.failed {
            background: #fff0f3;
            color: #c13515;
        }

        /* TOTAL AMOUNT */

        .payment-total {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            padding-top: 24px;
            margin-top: 24px;
            border-top: 1px solid #dddddd;
            font-size: 18px;
            font-weight: 600;
        }

        .payment-total-value {
            color: #222222;
            font-size: 28px;
            font-weight: 700;
            letter-spacing: -.5px;
        }

        .payment-summary-note {
            background: #f7f7f7;
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.6;
            border-radius: 8px;
            padding: 16px;
            margin-top: 24px;
        }

        /* PAYMENT RESULT STATES */

        .payment-result {
            padding: 48px 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            text-align: center;
        }

        .payment-result-icon {
            display: grid;
            place-items: center;
            width: 80px;
            height: 80px;
            border-radius: 50%;
            margin: 0 auto 24px;
            background: #f7f7f7;
            color: #222222;
            font-size: 32px;
        }

        .payment-result-icon.success {
            background: #e8f5ee;
            color: #198754;
        }

        .payment-result-icon.error {
            background: #fff0f3;
            color: #c13515;
        }

        .payment-result h2 {
            font-size: 25px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .payment-result p {
            color: #6a6a6a;
            font-size: 15px;
            line-height: 1.7;
            margin-bottom: 24px;
        }

        .payment-result-link {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 48px;
            padding: 14px 24px;
            border-radius: 8px;
            background: #e00b41;
            color: #ffffff;
            font-weight: 600;
            font-size: 14px;
            text-decoration: none;
        }

        .payment-result-link:hover {
            color: #ffffff;
            background: #c9143b;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 991px) {

            .payment-page {
                padding: 32px 24px;
            }

            .payment-layout {
                grid-template-columns: 1fr;
                gap: 32px;
            }

            .payment-summary {
                position: static;
            }

            .payment-card-preview {
                margin-inline: auto;
            }
        }

        @media (max-width: 576px) {

            .payment-page {
                padding: 24px 16px;
            }

            .payment-heading h1 {
                font-size: 28px;
            }

            .payment-card-preview {
                padding: 24px;
                min-height: 210px;
            }

            .payment-card-number {
                font-size: 18px;
                letter-spacing: 1px;
            }

            .payment-summary {
                padding: 20px;
            }

            .payment-fields-row {
                grid-template-columns: 1fr;
                gap: 0;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="payment-page">

    <%-- BACK LINK --%>

    <a href="${pageContext.request.contextPath}/orders"
       class="payment-back">

        <svg width="18"
             height="18"
             viewBox="0 0 24 24"
             fill="none"
             stroke="currentColor"
             stroke-width="1.8"
             stroke-linecap="round"
             stroke-linejoin="round"
             aria-hidden="true">

            <path d="m15 18-6-6 6-6"/>
            <path d="M9 12h12"/>

        </svg>

        Back to My Orders

    </a>


    <%-- PAGE HEADING --%>

    <section class="payment-heading">

        <h1>Complete your payment</h1>

        <p>
            Review your order and complete the demo payment.
        </p>

    </section>


    <%-- FEEDBACK MESSAGES --%>

    <c:if test="${not empty param.message}">

        <div class="alert alert-success" role="alert">

            <c:out value="${param.message}" />

        </div>

    </c:if>

    <c:if test="${not empty param.error}">

        <div class="alert alert-danger" role="alert">

            <c:out value="${param.error}" />

        </div>

    </c:if>


    <c:choose>

        <%-- ORDER NOT FOUND --%>

        <c:when test="${empty order}">

            <section class="payment-result">

                <div class="payment-result-icon error">
                    !
                </div>

                <h2>Order not found</h2>

                <p>
                    The requested order is unavailable
                    or does not belong to your account.
                </p>

                <a href="${pageContext.request.contextPath}/orders"
                   class="payment-result-link">

                    View My Orders

                </a>

            </section>

        </c:when>


        <c:otherwise>

            <div class="payment-layout">


                <%-- LEFT SIDE - PAYMENT FORM --%>

                <section class="payment-panel">

                    <c:choose>


                        <%-- ALREADY PAID --%>

                        <c:when test="${payment.status eq 'PAID'}">

                            <div class="payment-result">

                                <div class="payment-result-icon success">

                                    &#10003;

                                </div>

                                <h2>Payment completed</h2>

                                <p>
                                    This order has already been paid.
                                    No further payment is required.
                                </p>

                                <a href="${pageContext.request.contextPath}/orders"
                                   class="payment-result-link">

                                    View My Orders

                                </a>

                            </div>

                        </c:when>


                        <%-- CANCELLED ORDER --%>

                        <c:when test="${order.status eq 'CANCELLED'}">

                            <div class="payment-result">

                                <div class="payment-result-icon error">

                                    &times;

                                </div>

                                <h2>Order cancelled</h2>

                                <p>
                                    Payment is unavailable because
                                    this order has been cancelled.
                                </p>

                                <a href="${pageContext.request.contextPath}/orders"
                                   class="payment-result-link">

                                    Back to My Orders

                                </a>

                            </div>

                        </c:when>


                        <%-- CASH ON DELIVERY --%>

                        <c:when test="${payment.method eq 'CASH_ON_DELIVERY'}">

                            <div class="payment-result">

                                <div class="payment-result-icon">

                                    <svg width="36"
                                         height="36"
                                         viewBox="0 0 24 24"
                                         fill="none"
                                         stroke="currentColor"
                                         stroke-width="1.6"
                                         aria-hidden="true">

                                        <rect x="2" y="5"
                                              width="20"
                                              height="14"
                                              rx="2"/>

                                        <circle cx="12"
                                                cy="12"
                                                r="3"/>

                                    </svg>

                                </div>

                                <h2>Cash on delivery</h2>

                                <p>
                                    Your order has been placed.
                                    Please prepare the payment amount
                                    when your order is delivered.
                                </p>

                                <a href="${pageContext.request.contextPath}/orders"
                                   class="payment-result-link">

                                    Track My Order

                                </a>

                            </div>

                        </c:when>


                        <%-- CARD PAYMENT --%>

                        <c:when test="${payment.method eq 'CARD'
                            and order.status eq 'PENDING'
                            and payment.status eq 'PENDING'}">

                            <h2>Payment details</h2>


                            <%-- LIVE CARD PREVIEW --%>

                            <div class="payment-card-preview">

                                <div class="payment-card-top">

                                    <span class="payment-card-brand">

                                        onlinestore

                                    </span>

                                    <span class="payment-card-demo">

                                        DEMO CARD

                                    </span>

                                </div>


                                <div class="payment-card-chip"></div>


                                <div class="payment-card-number"
                                     id="previewNumber">

                                    **** **** **** ****

                                </div>


                                <div class="payment-card-footer">

                                    <div>

                                        <span class="payment-card-label">

                                            CARDHOLDER

                                        </span>

                                        <span class="payment-card-value"
                                              id="previewName">

                                            YOUR NAME

                                        </span>

                                    </div>

                                    <div>

                                        <span class="payment-card-label">

                                            EXPIRES

                                        </span>

                                        <span class="payment-card-value"
                                              id="previewExpiry">

                                            MM/YY

                                        </span>

                                    </div>

                                </div>

                            </div>


                            <%-- DEMO INFORMATION --%>

                            <div class="payment-demo-note">

                                <strong>
                                    Educational payment simulation
                                </strong>

                                <p>
                                    No real money will be charged.
                                    Use only the supported test cards.
                                    Never enter real payment card details.
                                </p>

                                <div class="payment-test-number">

                                    <span>Visa Test</span>

                                    <code>4242 4242 4242 4242</code>

                                </div>

                                <div class="payment-test-number">

                                    <span>Mastercard Test</span>

                                    <code>5555 5555 5555 4444</code>

                                </div>

                            </div>


                            <%-- PAYMENT FORM --%>

                            <form action="${pageContext.request.contextPath}/payment"
                                  method="post"
                                  id="demoPaymentForm"
                                  autocomplete="off">

                                <input type="hidden"
                                       name="action"
                                       value="pay">

                                <input type="hidden"
                                       name="orderId"
                                       value="${order.id}">


                                <%-- CARDHOLDER --%>

                                <div class="payment-field">

                                    <label for="cardHolder">

                                        Cardholder name

                                    </label>

                                    <input type="text"
                                           id="cardHolder"
                                           name="cardHolder"
                                           maxlength="80"
                                           minlength="3"
                                           pattern="[A-Za-z][A-Za-z .'\-]{1,79}"
                                           placeholder="Ahmed Mohamed"
                                           autocomplete="off"
                                           required>

                                </div>


                                <%-- CARD NUMBER --%>

                                <div class="payment-field">

                                    <label for="cardNumber">

                                        Demo card number

                                    </label>

                                    <input type="text"
                                           id="cardNumber"
                                           name="cardNumber"
                                           inputmode="numeric"
                                           maxlength="19"
                                           placeholder="4242 4242 4242 4242"
                                           autocomplete="off"
                                           spellcheck="false"
                                           required>

                                    <div class="payment-field-hint">

                                        Use one of the supported demo cards above.

                                    </div>

                                </div>


                                <%-- EXPIRY DATE --%>

                                <div class="payment-fields-row">

                                    <div class="payment-field">

                                        <label for="expiryMonth">

                                            Expiry month

                                        </label>

                                        <select id="expiryMonth"
                                                name="expiryMonth"
                                                required>

                                            <option value="">

                                                Select Month

                                            </option>

                                            <c:forEach begin="1"
                                                       end="12"
                                                       var="month">

                                                <option value="${month}">

                                                    <fmt:formatNumber
                                                        value="${month}"
                                                        minIntegerDigits="2" />

                                                </option>

                                            </c:forEach>

                                        </select>

                                    </div>


                                    <div class="payment-field">

                                        <label for="expiryYear">

                                            Expiry year

                                        </label>

                                        <input type="text"
                                               id="expiryYear"
                                               name="expiryYear"
                                               inputmode="numeric"
                                               minlength="4"
                                               maxlength="4"
                                               pattern="[0-9]{4}"
                                               placeholder="2030"
                                               autocomplete="off"
                                               required>

                                    </div>

                                </div>


                                <%-- CVV --%>

                                <div class="payment-field">

                                    <label for="cvv">

                                        Demo CVV

                                    </label>

                                    <input type="password"
                                           id="cvv"
                                           name="cvv"
                                           inputmode="numeric"
                                           minlength="3"
                                           maxlength="3"
                                           pattern="[0-9]{3}"
                                           placeholder="123"
                                           autocomplete="off"
                                           spellcheck="false"
                                           required>

                                    <div class="payment-field-hint">

                                        Use any 3-digit demo value.
                                        Never enter a real CVV.

                                    </div>

                                </div>


                                <%-- SUBMIT BUTTON --%>

                                <button type="submit"
                                        class="payment-submit"
                                        id="payButton">

                                    Confirm Demo Payment

                                </button>


                                <p class="payment-security-note">

                                    Demonstration only.
                                    No real payment processor is connected.

                                </p>

                            </form>

                        </c:when>


                        <%-- PAYMENT UNAVAILABLE --%>

                        <c:otherwise>

                            <div class="payment-result">

                                <div class="payment-result-icon error">

                                    !

                                </div>

                                <h2>Payment unavailable</h2>

                                <p>
                                    This order cannot be paid
                                    in its current state.
                                </p>

                                <a href="${pageContext.request.contextPath}/orders"
                                   class="payment-result-link">

                                    Back to My Orders

                                </a>

                            </div>

                        </c:otherwise>

                    </c:choose>

                </section>


                <%-- RIGHT SIDE - ORDER SUMMARY --%>

                <aside class="payment-summary">

                    <h2>Order summary</h2>


                    <div class="payment-order-heading">

                        <div class="payment-order-icon">

                            <svg viewBox="0 0 24 24"
                                 fill="none"
                                 stroke="currentColor"
                                 stroke-width="1.7"
                                 stroke-linecap="round"
                                 stroke-linejoin="round"
                                 aria-hidden="true">

                                <rect x="4" y="6"
                                      width="16" height="15"
                                      rx="2"/>

                                <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                            </svg>

                        </div>

                        <div>

                            <div class="payment-order-number">

                                Order #<c:out value="${order.id}" />

                            </div>

                            <div class="payment-order-caption">

                                OnlineStore purchase

                            </div>

                        </div>

                    </div>


                    <%-- ORDER STATUS --%>

                    <div class="payment-summary-row">

                        <span>Order status</span>

                        <span class="payment-status neutral">

                            <c:out value="${order.status}" />

                        </span>

                    </div>


                    <%-- PAYMENT METHOD --%>

                    <div class="payment-summary-row">

                        <span>Payment method</span>

                        <strong>

                            <c:choose>

                                <c:when test="${payment.method eq 'CARD'}">

                                    Card (Demo)

                                </c:when>

                                <c:when test="${payment.method eq 'CASH_ON_DELIVERY'}">

                                    Cash on Delivery

                                </c:when>

                                <c:otherwise>

                                    <c:out value="${payment.method}"
                                           default="Not Selected" />

                                </c:otherwise>

                            </c:choose>

                        </strong>

                    </div>


                    <%-- PAYMENT STATUS --%>

                    <div class="payment-summary-row">

                        <span>Payment status</span>

                        <c:choose>

                            <c:when test="${payment.status eq 'PAID'}">

                                <span class="payment-status paid">

                                    Paid

                                </span>

                            </c:when>

                            <c:when test="${payment.status eq 'FAILED'}">

                                <span class="payment-status failed">

                                    Failed

                                </span>

                            </c:when>

                            <c:otherwise>

                                <span class="payment-status pending">

                                    Pending

                                </span>

                            </c:otherwise>

                        </c:choose>

                    </div>


                    <%-- TOTAL AMOUNT --%>

                    <div class="payment-total">

                        <span>Total amount</span>

                        <span class="payment-total-value">

                            <fmt:formatNumber
                                value="${order.totalAmount}"
                                minFractionDigits="2"
                                maxFractionDigits="2" />

                        </span>

                    </div>


                    <div class="payment-summary-note">

                        You can review your payment status
                        and track your delivery progress
                        from the My Orders page.

                    </div>

                </aside>

            </div>

        </c:otherwise>

    </c:choose>

</main>


<jsp:include page="/views/common/footer.jsp" />


<script>

    (function () {

        "use strict";

        const form = document.getElementById("demoPaymentForm");

        if (!form) {
            return;
        }

        const cardHolder = document.getElementById("cardHolder");
        const cardNumber = document.getElementById("cardNumber");
        const expiryMonth = document.getElementById("expiryMonth");
        const expiryYear = document.getElementById("expiryYear");
        const cvv = document.getElementById("cvv");

        const previewNumber = document.getElementById("previewNumber");
        const previewName = document.getElementById("previewName");
        const previewExpiry = document.getElementById("previewExpiry");

        const payButton = document.getElementById("payButton");


        // FORMAT DEMO CARD NUMBER

        cardNumber.addEventListener("input", function () {

            const digits = cardNumber.value
                .replace(/\D/g, "")
                .slice(0, 16);

            const groups = digits.match(/.{1,4}/g);

            cardNumber.value = groups
                ? groups.join(" ")
                : "";

            const lastFour = digits.slice(-4);

            previewNumber.textContent = digits.length === 16
                ? "**** **** **** " + lastFour
                : "**** **** **** ****";

            cardNumber.setCustomValidity("");
        });


        // UPDATE CARDHOLDER PREVIEW

        cardHolder.addEventListener("input", function () {

            const name = cardHolder.value.trim();

            previewName.textContent = name
                ? name.toUpperCase()
                : "YOUR NAME";
        });


        // UPDATE EXPIRY PREVIEW

        function updateExpiryPreview() {

            const month = expiryMonth.value;
            const year = expiryYear.value;

            const formattedMonth = month
                ? month.padStart(2, "0")
                : "MM";

            const formattedYear = /^[0-9]{4}$/.test(year)
                ? year.slice(-2)
                : "YY";

            previewExpiry.textContent =
                formattedMonth + "/" + formattedYear;
        }


        expiryMonth.addEventListener(
            "change",
            updateExpiryPreview
        );


        expiryYear.addEventListener("input", function () {

            expiryYear.value = expiryYear.value
                .replace(/\D/g, "")
                .slice(0, 4);

            updateExpiryPreview();
        });


        // NUMERIC DEMO CVV

        cvv.addEventListener("input", function () {

            cvv.value = cvv.value
                .replace(/\D/g, "")
                .slice(0, 3);
        });


        // VALIDATE DEMO PAYMENT

        form.addEventListener("submit", function (event) {

            const number = cardNumber.value.replace(/\s/g, "");

            if (!/^\d{16}$/.test(number)) {

                event.preventDefault();

                cardNumber.setCustomValidity(
                    "Please enter a valid 16-digit demo card number."
                );

                cardNumber.reportValidity();

                return;
            }

            cardNumber.setCustomValidity("");

            if (!form.checkValidity()) {

                event.preventDefault();

                form.reportValidity();

                return;
            }

            payButton.disabled = true;

            payButton.textContent =
                "Processing Demo Payment...";
        });


        window.addEventListener("pageshow", function () {

            payButton.disabled = false;

            payButton.textContent =
                "Confirm Demo Payment";
        });

    })();

</script>

</body>
</html>