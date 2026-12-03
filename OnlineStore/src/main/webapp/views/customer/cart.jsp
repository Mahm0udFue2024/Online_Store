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

    <title>Shopping Cart | OnlineStore</title>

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
<%-- SHOPPING CART --%>
<%-- ========================================== --%>

<main class="os-dashboard">

    <div class="container">

        <%-- PAGE HEADER --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Shopping Cart
                </h1>

                <p class="os-dashboard-subtitle">
                    Review your selected products before checkout.
                </p>

            </div>

            <a href="${pageContext.request.contextPath}/products"
               class="btn btn-outline-dark">
                Continue Shopping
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
        <%-- CART CONTENT --%>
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
                            You haven't added any products to your cart yet.
                        </p>

                        <a href="${pageContext.request.contextPath}/products"
                           class="btn btn-dark">

                            Browse Products

                        </a>

                    </div>

                </section>

            </c:when>


            <%-- CART WITH PRODUCTS --%>

            <c:otherwise>

                <section class="os-section">

                    <h2 class="os-section-title">
                        Cart Items
                    </h2>

                    <div class="os-table-card">

                        <div class="table-responsive">

                            <table class="table table-hover align-middle">

                                <thead>

                                <tr>
                                    <th>Product</th>
                                    <th>Unit Price</th>
                                    <th>Quantity</th>
                                    <th>Subtotal</th>
                                    <th>Actions</th>
                                </tr>

                                </thead>

                                <tbody>

                                <c:forEach var="item"
                                           items="${cartItems}">

                                    <tr>

                                        <%-- PRODUCT --%>

                                        <td>

                                            <strong>
                                                <c:out value="${productNames[item.productId]}"
                                                       default="Unknown Product" />
                                            </strong>

                                            <div class="text-muted small">

                                                Product ID:
                                                <c:out value="${item.productId}" />

                                            </div>

                                        </td>


                                        <%-- UNIT PRICE --%>

                                        <td>

                                            <fmt:formatNumber
                                                value="${productPrices[item.productId]}"
                                                minFractionDigits="2"
                                                maxFractionDigits="2" />

                                        </td>


                                        <%-- QUANTITY --%>

                                        <td>

                                            <form action="${pageContext.request.contextPath}/cart"
                                                  method="post"
                                                  class="d-flex flex-wrap align-items-center gap-2">

                                                <input type="hidden"
                                                       name="action"
                                                       value="update">

                                                <input type="hidden"
                                                       name="productId"
                                                       value="${item.productId}">

                                                <input type="number"
                                                       name="quantity"
                                                       class="form-control form-control-sm"
                                                       min="1"
                                                       step="1"
                                                       value="${item.quantity}"
                                                       aria-label="Product quantity"
                                                       required>

                                                <button type="submit"
                                                        class="btn btn-outline-dark btn-sm">

                                                    Update

                                                </button>

                                            </form>

                                        </td>


                                        <%-- SUBTOTAL --%>

                                        <td>

                                            <strong>

                                                <fmt:formatNumber
                                                    value="${productPrices[item.productId] * item.quantity}"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2" />

                                            </strong>

                                        </td>


                                        <%-- REMOVE PRODUCT --%>

                                        <td>

                                            <form action="${pageContext.request.contextPath}/cart"
                                                  method="post">

                                                <input type="hidden"
                                                       name="action"
                                                       value="remove">

                                                <input type="hidden"
                                                       name="productId"
                                                       value="${item.productId}">

                                                <button type="submit"
                                                        class="btn btn-outline-danger btn-sm">

                                                    Remove

                                                </button>

                                            </form>

                                        </td>

                                    </tr>

                                </c:forEach>

                                </tbody>

                            </table>

                        </div>

                    </div>

                </section>


                <%-- ========================================== --%>
                <%-- ORDER SUMMARY --%>
                <%-- ========================================== --%>

                <section class="os-section">

                    <div class="row g-4">

                        <div class="col-12 col-lg-7">

                            <div class="os-form-card h-100">

                                <h4 class="mb-3">
                                    Ready to Checkout?
                                </h4>

                                <p class="text-muted mb-4">

                                    Review your products and quantities.
                                    You can update or remove items before
                                    placing your order.

                                </p>

                                <a href="${pageContext.request.contextPath}/products"
                                   class="btn btn-outline-dark">

                                    Continue Shopping

                                </a>

                            </div>

                        </div>


                        <div class="col-12 col-lg-5">

                            <div class="os-form-card h-100">

                                <h4 class="mb-4">
                                    Order Summary
                                </h4>

                                <div class="d-flex justify-content-between mb-3">

                                    <span>
                                        Cart Items
                                    </span>

                                    <strong>
                                        <c:out value="${cartItems.size()}" />
                                    </strong>

                                </div>

                                <hr>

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

                                <a href="${pageContext.request.contextPath}/checkout"
                                   class="btn btn-dark w-100">

                                    Proceed to Checkout

                                </a>

                            </div>

                        </div>

                    </div>

                </section>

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