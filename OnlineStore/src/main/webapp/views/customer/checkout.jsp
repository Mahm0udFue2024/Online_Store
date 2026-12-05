<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Checkout | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* CHECKOUT PAGE */

        .checkout-page {
            max-width: 1280px;
            margin: 0 auto;
            padding: 48px 40px;
            min-height: 65vh;
        }

        /* BACK LINK */

        .checkout-back {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            color: #222222;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 28px;
            text-decoration: none;
        }

        .checkout-back:hover {
            color: #222222;
            text-decoration: underline;
        }

        /* PROGRESS STEPS */

        .checkout-progress {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 36px;
        }

        .checkout-step {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 13px;
            color: #6a6a6a;
            font-weight: 500;
        }

        .checkout-step-number {
            display: grid;
            place-items: center;
            width: 28px;
            height: 28px;
            border-radius: 50%;
            background: #f2f2f2;
            color: #6a6a6a;
            font-size: 12px;
            font-weight: 600;
        }

        .checkout-step.completed .checkout-step-number {
            background: #222222;
            color: #ffffff;
        }

        .checkout-step.active {
            color: #222222;
            font-weight: 600;
        }

        .checkout-step.active .checkout-step-number {
            background: #ff385c;
            color: #ffffff;
        }

        .checkout-step-divider {
            width: 32px;
            height: 1px;
            background: #dddddd;
        }

        /* PAGE HEADING */

        .checkout-heading {
            margin-bottom: 40px;
        }

        .checkout-heading h1 {
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            color: #222222;
            margin-bottom: 12px;
        }

        .checkout-heading p {
            color: #6a6a6a;
            font-size: 15px;
            margin: 0;
        }

        /* MAIN LAYOUT */

        .checkout-layout {
            display: grid;
            grid-template-columns: minmax(0, 1.5fr)
                                   minmax(0, 1fr);
            gap: 64px;
            align-items: start;
        }

        /* FORM SECTIONS */

        .checkout-section {
            padding-bottom: 32px;
            margin-bottom: 32px;
            border-bottom: 1px solid #dddddd;
        }

        .checkout-section-heading {
            display: flex;
            align-items: center;
            gap: 12px;
            margin-bottom: 24px;
        }

        .checkout-section-heading svg {
            width: 24px;
            height: 24px;
            color: #222222;
            flex-shrink: 0;
        }

        .checkout-section-heading h2 {
            font-size: 22px;
            font-weight: 600;
            margin: 0;
        }

        /* FORM FIELDS */

        .checkout-field {
            margin-bottom: 20px;
        }

        .checkout-field label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            color: #222222;
            margin-bottom: 8px;
        }

        .checkout-field input,
        .checkout-field textarea {
            width: 100%;
            min-height: 54px;
            padding: 14px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 14px;
        }

        .checkout-field input[readonly] {
            background: #f7f7f7;
            color: #6a6a6a;
        }

        .checkout-field textarea {
            resize: vertical;
            min-height: 120px;
        }

        .checkout-field textarea:focus,
        .checkout-field input:focus {
            outline: 1px solid #222222;
            border-color: #222222;
        }

        .checkout-field-hint {
            color: #6a6a6a;
            font-size: 12px;
            line-height: 1.6;
            margin-top: 10px;
        }

        /* PAYMENT OPTIONS */

        .checkout-payment-options {
            display: grid;
            gap: 14px;
        }

        .checkout-payment-option {
            display: flex;
            align-items: center;
            gap: 16px;
            padding: 20px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            cursor: pointer;
            transition: border-color .2s ease,
                        background .2s ease;
        }

        .checkout-payment-option:hover {
            border-color: #222222;
        }

        .checkout-payment-option:has(input:checked) {
            border-color: #222222;
            box-shadow: inset 0 0 0 1px #222222;
            background: #f7f7f7;
        }

        .checkout-payment-option input {
            width: 18px;
            height: 18px;
            flex-shrink: 0;
            accent-color: #ff385c;
        }

        .checkout-payment-icon {
            display: grid;
            place-items: center;
            width: 48px;
            height: 48px;
            background: #f2f2f2;
            border-radius: 10px;
            flex-shrink: 0;
        }

        .checkout-payment-icon svg {
            width: 26px;
            height: 26px;
            color: #222222;
        }

        .checkout-payment-title {
            color: #222222;
            font-size: 15px;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .checkout-payment-description {
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.5;
        }

        .checkout-demo-notice {
            background: #f7f7f7;
            border-radius: 8px;
            padding: 16px;
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.6;
            margin-top: 20px;
        }

        /* SUBMIT BUTTON */

        .checkout-submit {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            width: 100%;
            min-height: 56px;
            padding: 16px 24px;
            border: none;
            border-radius: 8px;
            background: #e00b41;
            color: #ffffff;
            font-size: 16px;
            font-weight: 600;
            cursor: pointer;
        }

        .checkout-submit:hover {
            background: #c9143b;
        }

        /* ORDER SUMMARY */

        .checkout-summary {
            position: sticky;
            top: 108px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            padding: 28px;
            box-shadow: 0 2px 6px rgba(0,0,0,.04),
                        0 4px 8px rgba(0,0,0,.10);
        }

        .checkout-summary h2 {
            color: #222222;
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        /* SUMMARY PRODUCTS */

        .checkout-summary-product {
            display: flex;
            align-items: flex-start;
            gap: 14px;
            padding: 18px 0;
            border-bottom: 1px solid #ebebeb;
        }

        .checkout-product-icon {
            width: 54px;
            height: 54px;
            display: grid;
            place-items: center;
            background: #f7f7f7;
            border-radius: 10px;
            flex-shrink: 0;
        }

        .checkout-product-icon svg {
            width: 26px;
            height: 26px;
            color: #6a6a6a;
        }

        .checkout-product-info {
            flex: 1;
            min-width: 0;
        }

        .checkout-product-name {
            color: #222222;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 6px;
            overflow-wrap: anywhere;
        }

        .checkout-product-quantity {
            color: #6a6a6a;
            font-size: 12px;
        }

        .checkout-product-price {
            color: #222222;
            font-size: 15px;
            font-weight: 600;
            white-space: nowrap;
        }

        /* PRICE BREAKDOWN */

        .checkout-breakdown {
            padding-top: 24px;
        }

        .checkout-summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            color: #6a6a6a;
            font-size: 14px;
            margin-bottom: 16px;
        }

        .checkout-summary-row strong {
            color: #222222;
            font-weight: 600;
        }

        .checkout-summary-total {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            border-top: 1px solid #dddddd;
            padding-top: 24px;
            margin-top: 24px;
            font-size: 18px;
            font-weight: 700;
        }

        .checkout-total-amount {
            font-size: 26px;
            letter-spacing: -.5px;
            color: #222222;
        }

        .checkout-summary-notice {
            margin-top: 28px;
            padding: 16px;
            border-radius: 8px;
            background: #f7f7f7;
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.6;
        }

        .checkout-summary-notice strong {
            display: block;
            color: #222222;
            margin-bottom: 6px;
        }

        /* EMPTY STATE */

        .checkout-empty {
            max-width: 600px;
            padding: 64px 24px;
            margin: 0 auto;
            text-align: center;
            border: 1px solid #dddddd;
            border-radius: 14px;
        }

        .checkout-empty h2 {
            font-size: 26px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .checkout-empty p {
            color: #6a6a6a;
            font-size: 15px;
            margin-bottom: 24px;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 991px) {

            .checkout-page {
                padding: 32px 24px;
            }

            .checkout-layout {
                grid-template-columns: 1fr;
                gap: 32px;
            }

            .checkout-summary {
                position: static;
            }
        }

        @media (max-width: 576px) {

            .checkout-page {
                padding: 24px 16px;
            }

            .checkout-heading h1 {
                font-size: 28px;
            }

            .checkout-progress {
                gap: 8px;
            }

            .checkout-step-divider {
                width: 14px;
            }

            .checkout-step {
                font-size: 11px;
            }

            .checkout-payment-option {
                padding: 14px;
                gap: 12px;
            }

            .checkout-payment-icon {
                width: 38px;
                height: 38px;
            }

            .checkout-summary {
                padding: 20px;
            }
        }

        @media (prefers-reduced-motion: reduce) {

            .checkout-payment-option {
                transition: none;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="checkout-page">


    <%-- BACK TO CART --%>

    <a href="${pageContext.request.contextPath}/cart"
       class="checkout-back">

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

        Back to shopping cart

    </a>


    <%-- PROGRESS STEPS --%>

    <div class="checkout-progress">

        <div class="checkout-step completed">

            <span class="checkout-step-number">

                &#10003;

            </span>

            Shopping Cart

        </div>

        <span class="checkout-step-divider"></span>

        <div class="checkout-step active"
             aria-current="step">

            <span class="checkout-step-number">2</span>

            Checkout

        </div>

        <span class="checkout-step-divider"></span>

        <div class="checkout-step">

            <span class="checkout-step-number">3</span>

            Confirmation

        </div>

    </div>


    <%-- PAGE HEADING --%>

    <section class="checkout-heading">

        <h1>Confirm your order</h1>

        <p>
            Complete your delivery and payment information.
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


        <%-- EMPTY CART --%>

        <c:when test="${empty cartItems}">

            <section class="checkout-empty">

                <h2>Your cart is empty</h2>

                <p>

                    Add products to your shopping cart
                    before proceeding to checkout.

                </p>

                <a href="${pageContext.request.contextPath}/products"
                   class="btn btn-dark">

                    Explore Products

                </a>

            </section>

        </c:when>


        <%-- CHECKOUT CONTENT --%>

        <c:otherwise>

            <div class="checkout-layout">


                <%-- LEFT SIDE --%>

                <section class="checkout-information">

                    <form action="${pageContext.request.contextPath}/checkout"
                          method="post"
                          id="checkoutForm">

                        <input type="hidden"
                               name="action"
                               value="placeOrder">


                        <%-- CUSTOMER INFORMATION --%>

                        <section class="checkout-section">

                            <div class="checkout-section-heading">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.7"
                                     stroke-linecap="round"
                                     aria-hidden="true">

                                    <circle cx="12" cy="8" r="4"/>

                                    <path d="M4 21v-2a8 8 0 0 1 16 0v2"/>

                                </svg>

                                <h2>Customer information</h2>

                            </div>


                            <div class="checkout-field">

                                <label for="checkoutUsername">
                                    Username
                                </label>

                                <input type="text"
                                       id="checkoutUsername"
                                       value="<c:out value='${sessionScope.loggedInUser.username}' />"
                                       readonly>

                            </div>


                            <div class="checkout-field">

                                <label for="checkoutEmail">
                                    Email address
                                </label>

                                <input type="email"
                                       id="checkoutEmail"
                                       value="<c:out value='${sessionScope.loggedInUser.email}' />"
                                       readonly>

                            </div>

                        </section>


                        <%-- DELIVERY ADDRESS --%>

                        <section class="checkout-section">

                            <div class="checkout-section-heading">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.7"
                                     stroke-linecap="round"
                                     stroke-linejoin="round"
                                     aria-hidden="true">

                                    <path d="M20 10c0 5-8 11-8 11S4 15 4 10a8 8 0 1 1 16 0Z"/>

                                    <circle cx="12" cy="10" r="3"/>

                                </svg>

                                <h2>Delivery address</h2>

                            </div>


                            <div class="checkout-field">

                                <label for="shippingAddress">
                                    Shipping address
                                </label>

                                <textarea id="shippingAddress"
                                          name="shippingAddress"
                                          rows="4"
                                          maxlength="500"
                                          placeholder="Enter your complete shipping address"
                                          required><c:out value="${not empty param.shippingAddress ? param.shippingAddress : sessionScope.loggedInUser.address}" /></textarea>

                                <div class="checkout-field-hint">

                                    Include your street, building,
                                    city and any delivery instructions.

                                </div>

                            </div>

                        </section>


                        <%-- PAYMENT METHOD --%>

                        <section class="checkout-section">

                            <div class="checkout-section-heading">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.7"
                                     stroke-linecap="round"
                                     stroke-linejoin="round"
                                     aria-hidden="true">

                                    <rect x="2" y="5"
                                          width="20" height="14"
                                          rx="3"/>

                                    <path d="M2 10h20M6 15h4"/>

                                </svg>

                                <h2>Payment method</h2>

                            </div>


                            <div class="checkout-payment-options"
                                 role="group"
                                 aria-label="Payment method">


                                <%-- CASH ON DELIVERY --%>

                                <label class="checkout-payment-option">

                                    <input type="radio"
                                           name="paymentMethod"
                                           value="CASH_ON_DELIVERY"
                                           ${param.paymentMethod eq 'CASH_ON_DELIVERY' ? 'checked' : ''}
                                           required>


                                    <span class="checkout-payment-icon">

                                        <svg viewBox="0 0 24 24"
                                             fill="none"
                                             stroke="currentColor"
                                             stroke-width="1.6"
                                             aria-hidden="true">

                                            <rect x="2" y="5"
                                                  width="20"
                                                  height="14"
                                                  rx="2"/>

                                            <circle cx="12" cy="12" r="3"/>

                                            <path d="M5 12h1M18 12h1"/>

                                        </svg>

                                    </span>


                                    <span>

                                        <span class="checkout-payment-title d-block">

                                            Cash on Delivery

                                        </span>

                                        <span class="checkout-payment-description">

                                            Pay when your order arrives.

                                        </span>

                                    </span>

                                </label>


                                <%-- CARD PAYMENT --%>

                                <label class="checkout-payment-option">

                                    <input type="radio"
                                           name="paymentMethod"
                                           value="CARD"
                                           ${param.paymentMethod eq 'CARD' ? 'checked' : ''}
                                           required>


                                    <span class="checkout-payment-icon">

                                        <svg viewBox="0 0 24 24"
                                             fill="none"
                                             stroke="currentColor"
                                             stroke-width="1.7"
                                             stroke-linecap="round"
                                             aria-hidden="true">

                                            <rect x="2" y="5"
                                                  width="20"
                                                  height="14"
                                                  rx="3"/>

                                            <path d="M2 10h20M6 15h5"/>

                                        </svg>

                                    </span>


                                    <span>

                                        <span class="checkout-payment-title d-block">

                                            Credit / Debit Card

                                        </span>

                                        <span class="checkout-payment-description">

                                            Simulated card payment (Demo).

                                        </span>

                                    </span>

                                </label>

                            </div>


                            <div class="checkout-demo-notice">

                                Card payments are simulated for
                                demonstration purposes.
                                No real payment information is required.

                            </div>

                        </section>


                        <%-- PLACE ORDER --%>

                        <button type="submit"
                                class="checkout-submit">

                            Place Order

                            <svg width="20"
                                 height="20"
                                 viewBox="0 0 24 24"
                                 fill="none"
                                 stroke="currentColor"
                                 stroke-width="2"
                                 stroke-linecap="round"
                                 stroke-linejoin="round"
                                 aria-hidden="true">

                                <path d="M5 12h14"/>

                                <path d="m12 5 7 7-7 7"/>

                            </svg>

                        </button>

                    </form>

                </section>


                <%-- RIGHT SIDE - ORDER SUMMARY --%>

                <aside class="checkout-summary">

                    <h2>Order summary</h2>


                    <%-- CART PRODUCTS --%>

                    <c:forEach var="item" items="${cartItems}">

                        <div class="checkout-summary-product">


                            <div class="checkout-product-icon">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.6"
                                     stroke-linecap="round"
                                     stroke-linejoin="round"
                                     aria-hidden="true">

                                    <path d="M4 7h16l1 14H3L4 7Z"/>

                                    <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                                </svg>

                            </div>


                            <div class="checkout-product-info">

                                <div class="checkout-product-name">

                                    <c:out value="${productNames[item.productId]}"
                                           default="Unknown Product" />

                                </div>

                                <div class="checkout-product-quantity">

                                    Quantity:
                                    <c:out value="${item.quantity}" />

                                </div>

                            </div>


                            <div class="checkout-product-price">

                                <fmt:formatNumber
                                    value="${productPrices[item.productId] * item.quantity}"
                                    minFractionDigits="2"
                                    maxFractionDigits="2" />

                            </div>

                        </div>

                    </c:forEach>


                    <%-- PRICE BREAKDOWN --%>

                    <div class="checkout-breakdown">

                        <c:set var="totalQuantity" value="${0}" />

                        <c:forEach var="item" items="${cartItems}">

                            <c:set var="totalQuantity"
                                   value="${totalQuantity + item.quantity}" />

                        </c:forEach>


                        <div class="checkout-summary-row">

                            <span>Product types</span>

                            <strong>

                                <c:out value="${cartItems.size()}" />

                            </strong>

                        </div>


                        <div class="checkout-summary-row">

                            <span>Total quantity</span>

                            <strong>

                                <c:out value="${totalQuantity}" />

                            </strong>

                        </div>


                        <div class="checkout-summary-row">

                            <span>Subtotal</span>

                            <strong>

                                <fmt:formatNumber
                                    value="${cartTotal}"
                                    minFractionDigits="2"
                                    maxFractionDigits="2" />

                            </strong>

                        </div>


                        <div class="checkout-summary-total">

                            <span>Total amount</span>

                            <span class="checkout-total-amount">

                                <fmt:formatNumber
                                    value="${cartTotal}"
                                    minFractionDigits="2"
                                    maxFractionDigits="2" />

                            </span>

                        </div>

                    </div>


                    <%-- ORDER INFORMATION --%>

                    <div class="checkout-summary-notice">

                        <strong>Order confirmation</strong>

                        Your order will be created after submitting
                        the checkout form. You can track payment
                        status and delivery progress from My Orders.

                    </div>

                </aside>

            </div>

        </c:otherwise>

    </c:choose>

</main>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>