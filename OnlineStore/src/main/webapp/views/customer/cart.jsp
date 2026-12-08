<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Shopping Cart | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* SHOPPING CART - AIRBNB INSPIRED DESIGN */

        .cart-page {
            max-width: 1280px;
            margin: 0 auto;
            padding: 48px 40px;
            min-height: 65vh;
        }

        /* PAGE HEADER */

        .cart-back-link {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            color: #222222;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 28px;
            text-decoration: none;
        }

        .cart-back-link:hover {
            color: #222222;
            text-decoration: underline;
        }

        .cart-heading {
            margin-bottom: 40px;
        }

        .cart-heading h1 {
            font-size: 32px;
            font-weight: 600;
            color: #222222;
            letter-spacing: -1px;
            margin-bottom: 12px;
        }

        .cart-heading p {
            font-size: 15px;
            color: #6a6a6a;
            margin: 0;
        }

        /* MAIN LAYOUT */

        .cart-layout {
            display: grid;
            grid-template-columns: minmax(0, 1.6fr) minmax(0, 1fr);
            gap: 64px;
            align-items: start;
        }

        .cart-section-title {
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        /* CART ITEMS */

        .cart-product {
            display: flex;
            align-items: flex-start;
            gap: 20px;
            padding: 28px 0;
            border-bottom: 1px solid #dddddd;
        }

        .cart-product:first-of-type {
            border-top: 1px solid #dddddd;
        }

        .cart-product-icon {
            width: 100px;
            height: 100px;
            flex-shrink: 0;
            display: grid;
            place-items: center;
            background: #f7f7f7;
            border-radius: 14px;
            color: #6a6a6a;
        }

        .cart-product-icon svg {
            width: 38px;
            height: 38px;
        }

        .cart-product-content {
            flex: 1;
            min-width: 0;
        }

        .cart-product-top {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 16px;
            margin-bottom: 16px;
        }

        .cart-product-name {
            color: #222222;
            font-size: 17px;
            font-weight: 600;
            margin-bottom: 8px;
            overflow-wrap: anywhere;
        }

        .cart-product-name a {
            color: #222222;
        }

        .cart-product-name a:hover {
            text-decoration: underline;
        }

        .cart-product-id {
            color: #6a6a6a;
            font-size: 12px;
            margin-bottom: 8px;
        }

        .cart-unit-price {
            color: #6a6a6a;
            font-size: 13px;
        }

        .cart-subtotal {
            color: #222222;
            font-size: 20px;
            font-weight: 700;
            text-align: right;
            white-space: nowrap;
        }

        /* QUANTITY CONTROLS */

        .cart-product-actions {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
        }

        .cart-quantity-form {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            margin: 0;
        }

        .cart-quantity-control {
            display: flex;
            align-items: center;
            gap: 8px;
            border: 1px solid #dddddd;
            border-radius: 999px;
            padding: 5px;
        }

        .cart-quantity-button {
            width: 32px;
            height: 32px;
            display: grid;
            place-items: center;
            border: 1px solid #b0b0b0;
            border-radius: 50%;
            background: #ffffff;
            color: #222222;
            font-size: 18px;
            cursor: pointer;
        }

        .cart-quantity-button:hover {
            border-color: #222222;
            background: #f7f7f7;
        }

        .cart-quantity-input {
            width: 42px;
            height: 32px;
            border: none;
            text-align: center;
            font-size: 14px;
            font-weight: 600;
            background: transparent;
            appearance: textfield;
        }

        .cart-quantity-input::-webkit-inner-spin-button,
        .cart-quantity-input::-webkit-outer-spin-button {
            -webkit-appearance: none;
            margin: 0;
        }

        .cart-update-button {
            background: transparent;
            border: none;
            color: #222222;
            font-size: 13px;
            font-weight: 600;
            text-decoration: underline;
            padding: 8px;
            cursor: pointer;
        }

        .cart-remove-button {
            background: transparent;
            border: none;
            color: #6a6a6a;
            font-size: 13px;
            text-decoration: underline;
            padding: 8px 0;
            cursor: pointer;
        }

        .cart-remove-button:hover {
            color: #c13515;
        }

        /* ORDER SUMMARY */

        .cart-summary {
            position: sticky;
            top: 108px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            padding: 28px;
            box-shadow: 0 2px 6px rgba(0,0,0,.04),
                        0 4px 8px rgba(0,0,0,.10);
        }

        .cart-summary h2 {
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 28px;
        }

        .cart-summary-row {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            color: #6a6a6a;
            font-size: 15px;
            margin-bottom: 18px;
        }

        .cart-summary-row strong {
            color: #222222;
            font-weight: 600;
        }

        .cart-summary-total {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            border-top: 1px solid #dddddd;
            padding-top: 24px;
            margin-top: 24px;
            margin-bottom: 28px;
            font-size: 18px;
            font-weight: 700;
            color: #222222;
        }

        .cart-total-price {
            font-size: 26px;
            letter-spacing: -0.5px;
            white-space: nowrap;
        }

        /* CHECKOUT BUTTON */

        .cart-checkout-button {
            display: flex;
            align-items: center;
            justify-content: center;
            gap: 12px;
            width: 100%;
            min-height: 54px;
            padding: 14px 20px;
            border-radius: 8px;
            background: #e00b41;
            color: #ffffff;
            font-size: 15px;
            font-weight: 600;
            text-decoration: none;
        }

        .cart-checkout-button:hover {
            color: #ffffff;
            background: #c9143b;
        }

        .cart-continue-button {
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 48px;
            width: 100%;
            border: 1px solid #222222;
            border-radius: 8px;
            color: #222222;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
            margin-top: 12px;
        }

        .cart-continue-button:hover {
            color: #222222;
            background: #f7f7f7;
        }

        .cart-summary-note {
            color: #6a6a6a;
            font-size: 13px;
            text-align: center;
            line-height: 1.6;
            margin-top: 20px;
        }

        /* EMPTY CART */

        .cart-empty {
            max-width: 600px;
            margin: 48px auto;
            padding: 48px 24px;
            text-align: center;
        }

        .cart-empty-icon {
            display: grid;
            place-items: center;
            width: 100px;
            height: 100px;
            background: #fff0f3;
            color: #ff385c;
            border-radius: 50%;
            margin: 0 auto 28px;
        }

        .cart-empty-icon svg {
            width: 44px;
            height: 44px;
        }

        .cart-empty h2 {
            font-size: 28px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .cart-empty p {
            color: #6a6a6a;
            font-size: 15px;
            margin-bottom: 28px;
        }

        .cart-empty-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 48px;
            padding: 14px 28px;
            border-radius: 8px;
            background: #e00b41;
            color: #ffffff;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
        }

        .cart-empty-button:hover {
            color: #ffffff;
            background: #c9143b;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 991px) {

            .cart-page {
                padding: 32px 24px;
            }

            .cart-layout {
                gap: 32px;
                grid-template-columns: 1fr;
            }

            .cart-summary {
                position: static;
            }
        }

        @media (max-width: 576px) {

            .cart-page {
                padding: 24px 16px;
            }

            .cart-heading h1 {
                font-size: 28px;
            }

            .cart-heading {
                margin-bottom: 28px;
            }

            .cart-product {
                gap: 12px;
            }

            .cart-product-icon {
                width: 60px;
                height: 60px;
                border-radius: 10px;
            }

            .cart-product-icon svg {
                width: 28px;
                height: 28px;
            }

            .cart-product-top {
                flex-direction: column;
                gap: 10px;
            }

            .cart-product-name {
                font-size: 16px;
            }

            .cart-subtotal {
                font-size: 18px;
                text-align: left;
            }

            .cart-summary {
                padding: 24px;
            }
        }

    
        .cart-quantity-button:disabled {
            opacity: 0.4;
            cursor: not-allowed;
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="cart-page">


    <%-- BACK TO PRODUCTS --%>

    <a href="${pageContext.request.contextPath}/products"
       class="cart-back-link">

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

        Continue shopping

    </a>


    <%-- PAGE HEADING --%>

    <section class="cart-heading">

        <h1>Your shopping cart</h1>

        <p>
            Review your selected products before checkout.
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

            <section class="cart-empty">

                <div class="cart-empty-icon">

                    <svg viewBox="0 0 24 24"
                         fill="none"
                         stroke="currentColor"
                         stroke-width="1.5"
                         stroke-linecap="round"
                         stroke-linejoin="round"
                         aria-hidden="true">

                        <path d="M3 3h2l3 12h11l3-9H6"/>

                        <circle cx="9" cy="20" r="1"/>

                        <circle cx="19" cy="20" r="1"/>

                    </svg>

                </div>

                <h2>Your cart is empty</h2>

                <p>

                    You haven't added any products yet.
                    Explore our store and find something you'll love.

                </p>

                <a href="${pageContext.request.contextPath}/products"
                   class="cart-empty-button">

                    Explore Products

                </a>

            </section>

        </c:when>


        <%-- CART CONTENT --%>

        <c:otherwise>

            <div class="cart-layout">


                <%-- LEFT SIDE - PRODUCTS --%>

                <section class="cart-products">

                    <h2 class="cart-section-title">

                        Your items
                        (<c:out value="${cartItems.size()}" />)

                    </h2>


                    <c:forEach var="item" items="${cartItems}">

                        <article class="cart-product">


                            <%-- PRODUCT ICON --%>

                            <a href="${pageContext.request.contextPath}/products/${item.productId}"
                               class="cart-product-icon"
                               aria-label="View product details">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.5"
                                     stroke-linecap="round"
                                     stroke-linejoin="round"
                                     aria-hidden="true">

                                    <path d="M4 7h16l1 14H3L4 7Z"/>

                                    <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                                </svg>

                            </a>


                            <%-- PRODUCT INFORMATION --%>

                            <div class="cart-product-content">

                                <div class="cart-product-top">

                                    <div>

                                        <h3 class="cart-product-name">

                                            <a href="${pageContext.request.contextPath}/products/${item.productId}">

                                                <c:out value="${productNames[item.productId]}"
                                                       default="Unknown Product" />

                                            </a>

                                        </h3>


                                        <div class="cart-product-id">

                                            Product ID:
                                            <c:out value="${item.productId}" />

                                        </div>


                                        <div class="cart-unit-price">

                                            <fmt:formatNumber
                                                value="${productPrices[item.productId]}"
                                                minFractionDigits="2"
                                                maxFractionDigits="2" />

                                            per item

                                        </div>

                                    </div>


                                    <%-- SUBTOTAL --%>

                                    <div class="cart-subtotal">

                                        <fmt:formatNumber
                                            value="${productPrices[item.productId] * item.quantity}"
                                            minFractionDigits="2"
                                            maxFractionDigits="2" />

                                    </div>

                                </div>


                                <%-- PRODUCT ACTIONS --%>

                                <div class="cart-product-actions">


                                    <%-- UPDATE QUANTITY --%>

                                    <form action="${pageContext.request.contextPath}/cart"
                                          method="post"
                                          class="cart-quantity-form">

                                        <input type="hidden"
                                               name="action"
                                               value="update">

                                        <input type="hidden"
                                               name="productId"
                                               value="${item.productId}">


                                        <div class="cart-quantity-control">

                                            <button type="button"
                                                    class="cart-quantity-button"
                                                    onclick="adjustCartQuantity(this, -1)"
                                                    ${item.quantity le 1 ? 'disabled' : ''}
                                                    aria-label="Decrease quantity">

                                                &minus;

                                            </button>

                                            <input type="number"
                                                   name="quantity"
                                                   class="cart-quantity-input"
                                                   min="1"
                                                   step="1"
                                                   value="${item.quantity}"
                                                   max="${productStocks[item.productId]}"
                                                   data-stock="${productStocks[item.productId]}"
                                                   
                                                   aria-label="Product quantity"
                                                   required>

                                            <button type="button"
                                                    class="cart-quantity-button"
                                                    onclick="adjustCartQuantity(this, 1)"
                                                    ${item.quantity ge productStocks[item.productId] ? 'disabled' : ''}
                                                    aria-label="Increase quantity">

                                                +

                                            </button>

                                        </div>


                                        <small style="color: #6a6a6a; font-size: 12px;">
                                            <c:choose>
                                                <c:when test="${productStocks[item.productId] eq 0}">
                                                    Out of stock
                                                </c:when>
                                                <c:otherwise>
                                                    ${productStocks[item.productId]} items available
                                                </c:otherwise>
                                            </c:choose>
                                        </small>

                                        <button type="submit"
                                                class="cart-update-button">

                                            Update

                                        </button>

                                    </form>


                                    <%-- REMOVE PRODUCT --%>

                                    <form action="${pageContext.request.contextPath}/cart"
                                          method="post"
                                          class="m-0">

                                        <input type="hidden"
                                               name="action"
                                               value="remove">

                                        <input type="hidden"
                                               name="productId"
                                               value="${item.productId}">

                                        <button type="submit"
                                                class="cart-remove-button">

                                            Remove

                                        </button>

                                    </form>

                                </div>

                            </div>

                        </article>

                    </c:forEach>

                </section>


                <%-- RIGHT SIDE - ORDER SUMMARY --%>

                <aside class="cart-summary">

                    <h2>Order summary</h2>


                    <div class="cart-summary-row">

                        <span>Product types</span>

                        <strong>

                            <c:out value="${cartItems.size()}" />

                        </strong>

                    </div>


                    <c:set var="totalQuantity" value="${0}" />

                    <c:forEach var="item" items="${cartItems}">

                        <c:set var="totalQuantity"
                               value="${totalQuantity + item.quantity}" />

                    </c:forEach>


                    <div class="cart-summary-row">

                        <span>Total quantity</span>

                        <strong>

                            <c:out value="${totalQuantity}" />

                        </strong>

                    </div>


                    <div class="cart-summary-row">

                        <span>Subtotal</span>

                        <strong>

                            <fmt:formatNumber
                                value="${cartTotal}"
                                minFractionDigits="2"
                                maxFractionDigits="2" />

                        </strong>

                    </div>


                    <div class="cart-summary-total">

                        <span>Cart total</span>

                        <span class="cart-total-price">

                            <fmt:formatNumber
                                value="${cartTotal}"
                                minFractionDigits="2"
                                maxFractionDigits="2" />

                        </span>

                    </div>


                    <%-- CHECKOUT --%>

                    <a href="${pageContext.request.contextPath}/checkout"
                       class="cart-checkout-button">

                        Proceed to Checkout

                        <svg width="18"
                             height="18"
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

                    </a>


                    <a href="${pageContext.request.contextPath}/products"
                       class="cart-continue-button">

                        Continue Shopping

                    </a>


                    <p class="cart-summary-note">

                        Review your quantities before proceeding
                        to checkout.

                    </p>

                </aside>

            </div>

        </c:otherwise>

    </c:choose>

</main>


<jsp:include page="/views/common/footer.jsp" />



<script>

    let cartUpdating = false;

    function adjustCartQuantity(button, amount) {

        if (cartUpdating) {
            return;
        }

        const form = button.closest(".cart-quantity-form");
        const input = form.querySelector(".cart-quantity-input");

        const current = Number(input.value);
        const stock = Number(input.dataset.stock);
        const quantity = current + amount;

        if (quantity < 1 || quantity > stock) {
            return;
        }

        input.value = quantity;

        updateCartQuantity(form);
    }

    async function updateCartQuantity(form) {

        if (cartUpdating) {
            return;
        }

        const input = form.querySelector(".cart-quantity-input");

        const previousQuantity = input.defaultValue;
        const quantity = Number(input.value);
        const stock = Number(input.dataset.stock);

        if (!Number.isInteger(quantity)
                || quantity < 1
                || quantity > stock) {

            input.value = previousQuantity;

            showCartMessage(
                "Requested quantity exceeds available stock.",
                false
            );

            return;
        }

        cartUpdating = true;

        const controls = document.querySelectorAll(
            ".cart-quantity-form button, .cart-quantity-input"
        );

        const previousStates = Array.from(controls).map(
            control => control.disabled
        );

        const data = new URLSearchParams(new FormData(form));

        controls.forEach(control => {
            control.disabled = true;
        });

        let saved = false;

        try {

            const url = form.getAttribute("action");

            const response = await fetch(url, {
                method: "POST",
                credentials: "same-origin",
                headers: {
                    "X-Requested-With": "XMLHttpRequest"
                },
                body: data
            });

            if (response.redirected
                    || response.headers.get("X-Cart-Result") !== "1") {

                throw new Error(
                    "Unable to confirm cart update. Check your session."
                );
            }

            const message = await response.text();

            if (!response.ok) {
                throw new Error(message);
            }

            saved = true;

            const updatedResponse = await fetch(url, {
                credentials: "same-origin",
                cache: "no-store"
            });

            if (!updatedResponse.ok || updatedResponse.redirected) {
                throw new Error("Unable to retrieve updated cart.");
            }

            const html = await updatedResponse.text();

            const parser = new DOMParser();

            const updatedDocument = parser.parseFromString(
                html,
                "text/html"
            );

            const newCart = updatedDocument.querySelector("main");
            const currentCart = document.querySelector("main");

            if (!newCart || !currentCart
                    || !newCart.querySelector(".cart-quantity-form")) {
                throw new Error("Unable to retrieve updated cart.");
            }

            currentCart.replaceWith(newCart);

        } catch (error) {

            if (!saved) {
                input.value = previousQuantity;
            }

            showCartMessage(
                saved
                    ? "Quantity saved, but totals could not be refreshed. Reopen your cart."
                    : error.message,
                false
            );

        } finally {

            controls.forEach((control, index) => {
                control.disabled = previousStates[index];
            });

            if (saved && form.isConnected) {
                form.querySelectorAll("button, input").forEach(
                    control => control.disabled = true
                );
            }

            cartUpdating = false;
        }
    }

    function showCartMessage(message, success) {

        let alert = document.getElementById("cartAjaxMessage");

        if (!alert) {

            alert = document.createElement("div");
            alert.id = "cartAjaxMessage";
            alert.setAttribute("role", "alert");

            document.querySelector("main").prepend(alert);
        }

        alert.className = success
            ? "alert alert-success"
            : "alert alert-danger";

        alert.textContent = message;
    }

    document.addEventListener("submit", function (event) {

        if (event.target.matches(".cart-quantity-form")) {

            event.preventDefault();

            updateCartQuantity(event.target);
        }
    });

    document.addEventListener("change", function (event) {

        if (event.target.matches(".cart-quantity-input")) {

            updateCartQuantity(event.target.form);
        }
    });

</script>


</body>
</html>