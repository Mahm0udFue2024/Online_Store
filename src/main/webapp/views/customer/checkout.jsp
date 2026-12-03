<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Checkout | OnlineStore</title>

    <%-- Bootswatch Lux --%>
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <%-- Shared CSS --%>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

</head>

<body>

<%-- ========================================== --%>
<%-- SHARED HEADER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/header.jsp" />


<%-- ========================================== --%>
<%-- CHECKOUT PAGE --%>
<%-- ========================================== --%>

<main class="os-dashboard">

    <div class="container">

        <%-- ========================================== --%>
        <%-- PAGE HEADER --%>
        <%-- ========================================== --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Checkout
                </h1>

                <p class="os-dashboard-subtitle">
                    Review your order and provide shipping information.
                </p>

            </div>

            <a href="${pageContext.request.contextPath}/cart"
               class="btn btn-outline-dark">
                Back to Cart
            </a>

        </div>


        <%-- ========================================== --%>
        <%-- FEEDBACK MESSAGES --%>
        <%-- ========================================== --%>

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


        <%-- ========================================== --%>
        <%-- CHECK IF CART IS EMPTY --%>
        <%-- ========================================== --%>

        <c:choose>

            <%-- EMPTY CART --%>

            <c:when test="${empty cartItems}">

                <section class="os-section">

                    <div class="os-form-card text-center">

                        <h3 class="mb-3">
                            Your Cart Is Empty
                        </h3>

                        <p class="text-muted mb-4">
                            Add products to your cart before proceeding
                            to checkout.
                        </p>

                        <a href="${pageContext.request.contextPath}/products"
                           class="btn btn-dark">

                            Browse Products

                        </a>

                    </div>

                </section>

            </c:when>


            <%-- ========================================== --%>
            <%-- CHECKOUT CONTENT --%>
            <%-- ========================================== --%>

            <c:otherwise>

                <div class="row g-4">

                    <%-- ========================================== --%>
                    <%-- SHIPPING INFORMATION --%>
                    <%-- ========================================== --%>

                    <div class="col-12 col-lg-7">

                        <section class="os-section">

                            <h2 class="os-section-title">
                                Shipping Information
                            </h2>

                            <div class="os-form-card">

                                <form action="${pageContext.request.contextPath}/checkout"
                                      method="post"
                                      id="checkoutForm">

                                    <input type="hidden"
                                           name="action"
                                           value="placeOrder">


                                    <%-- CUSTOMER INFORMATION --%>

                                    <h4 class="mb-3">
                                        Customer Information
                                    </h4>

                                    <div class="mb-3">

                                        <label class="form-label">
                                            Username
                                        </label>

                                        <input type="text"
                                               class="form-control"
                                               value="<c:out value='${sessionScope.loggedInUser.username}' />"
                                               readonly>

                                    </div>


                                    <div class="mb-4">

                                        <label class="form-label">
                                            Email Address
                                        </label>

                                        <input type="email"
                                               class="form-control"
                                               value="<c:out value='${sessionScope.loggedInUser.email}' />"
                                               readonly>

                                    </div>


                                    <%-- SHIPPING ADDRESS --%>

                                    <h4 class="mb-3">
                                        Delivery Address
                                    </h4>

                                    <div class="mb-3">

                                        <label for="shippingAddress"
                                               class="form-label">

                                            Shipping Address

                                        </label>

                                        <textarea class="form-control"
                                                  id="shippingAddress"
                                                  name="shippingAddress"
                                                  rows="4"
                                                  maxlength="500"
                                                  placeholder="Enter your complete shipping address"
                                                  required><c:out value="${not empty param.shippingAddress ? param.shippingAddress : sessionScope.loggedInUser.address}" /></textarea>

                                        <small class="text-muted">

                                            Include street, building,
                                            city and any delivery instructions.

                                        </small>

                                    </div>


                                    <%-- PAYMENT METHOD --%>

                                    <h4 class="mb-3">
                                        Payment Method
                                    </h4>

                                    <div class="mb-4">

                                        <label for="paymentMethod"
                                               class="form-label">

                                            Select Payment Method

                                        </label>

                                        <select class="form-select"
                                                id="paymentMethod"
                                                name="paymentMethod"
                                                required>

                                            <option value="" selected disabled>
                                                Choose payment method
                                            </option>

                                            <option value="CASH_ON_DELIVERY"
                                                ${param.paymentMethod eq 'CASH_ON_DELIVERY' ? 'selected' : ''}>
                                                Cash on Delivery
                                            </option>

                                            <option value="CARD"
                                                ${param.paymentMethod eq 'CARD' ? 'selected' : ''}>
                                                Card (Demo)
                                            </option>

                                        </select>

                                        <small class="text-muted">

                                            Card payments are simulated.
                                            No real payment information is collected.

                                        </small>

                                    </div>


                                    <%-- PLACE ORDER --%>

                                    <button type="submit"
                                            class="btn btn-dark w-100">

                                        Place Order

                                    </button>

                                </form>

                            </div>

                        </section>

                    </div>


                    <%-- ========================================== --%>
                    <%-- ORDER SUMMARY --%>
                    <%-- ========================================== --%>

                    <div class="col-12 col-lg-5">

                        <section class="os-section">

                            <h2 class="os-section-title">
                                Order Summary
                            </h2>

                            <div class="os-form-card">

                                <%-- CART PRODUCTS --%>

                                <c:forEach var="item"
                                           items="${cartItems}">

                                    <div class="mb-3">

                                        <div class="d-flex justify-content-between">

                                            <div>

                                                <strong>
                                                    <c:out value="${productNames[item.productId]}"
                                                           default="Unknown Product" />
                                                </strong>

                                                <div class="text-muted small">

                                                    Quantity:
                                                    <c:out value="${item.quantity}" />

                                                </div>

                                            </div>

                                            <strong>

                                                <fmt:formatNumber
                                                    value="${productPrices[item.productId] * item.quantity}"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2" />

                                            </strong>

                                        </div>

                                    </div>

                                    <hr>

                                </c:forEach>


                                <%-- TOTAL QUANTITY --%>

                                <div class="d-flex justify-content-between mb-3">

                                    <span>
                                        Cart Items
                                    </span>

                                    <strong>
                                        <c:out value="${cartItems.size()}" />
                                    </strong>

                                </div>


                                <%-- TOTAL AMOUNT --%>

                                <div class="d-flex justify-content-between mb-4">

                                    <strong>
                                        Total Amount
                                    </strong>

                                    <h4 class="mb-0">

                                        <fmt:formatNumber
                                            value="${cartTotal}"
                                            minFractionDigits="2"
                                            maxFractionDigits="2" />

                                    </h4>

                                </div>


                                <%-- CHECKOUT INFORMATION --%>

                                <div class="alert alert-light border mb-0">

                                    <strong>
                                        Order Confirmation
                                    </strong>

                                    <p class="mb-0 mt-2">

                                        Your order will be created after
                                        submitting the checkout form.
                                        Payment status and delivery progress
                                        will be available in your order history.

                                    </p>

                                </div>

                            </div>

                        </section>

                    </div>

                </div>

            </c:otherwise>

        </c:choose>

    </div>

</main>


<%-- ========================================== --%>
<%-- SHARED FOOTER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>