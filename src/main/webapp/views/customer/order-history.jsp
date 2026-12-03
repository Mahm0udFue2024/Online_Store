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

    <title>My Orders | OnlineStore</title>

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
<%-- ORDER HISTORY --%>
<%-- ========================================== --%>

<main class="os-dashboard">

    <div class="container">

        <%-- ========================================== --%>
        <%-- PAGE HEADER --%>
        <%-- ========================================== --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    My Orders
                </h1>

                <p class="os-dashboard-subtitle">
                    View your order history, payments and delivery status.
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
        <%-- ORDER OVERVIEW --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Order Overview
            </h2>

            <div class="row g-4">

                <%-- TOTAL ORDERS --%>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Orders
                        </div>

                        <div class="os-stat-value">

                            <c:out value="${totalOrders}" default="0" />

                        </div>

                        <div class="os-stat-footer">
                            All orders placed by you
                        </div>

                    </div>

                </div>


                <%-- PENDING ORDERS --%>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Pending Orders
                        </div>

                        <div class="os-stat-value">

                            <c:out value="${pendingOrders}" default="0" />

                        </div>

                        <div class="os-stat-footer">
                            Orders awaiting processing
                        </div>

                    </div>

                </div>


                <%-- DELIVERED ORDERS --%>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Delivered Orders
                        </div>

                        <div class="os-stat-value">

                            <c:out value="${deliveredOrders}" default="0" />

                        </div>

                        <div class="os-stat-footer">
                            Successfully delivered orders
                        </div>

                    </div>

                </div>

            </div>

        </section>


        <%-- ========================================== --%>
        <%-- ORDERS LIST --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Order History
            </h2>

            <div class="os-table-card">

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>

                        <tr>

                            <th>Order ID</th>
                            <th>Order Date</th>
                            <th>Total Amount</th>
                            <th>Order Status</th>
                            <th>Payment</th>
                            <th>Shipment</th>
                            <th>Actions</th>

                        </tr>

                        </thead>

                        <tbody>

                        <c:choose>

                            <%-- NO ORDERS --%>

                            <c:when test="${empty orders}">

                                <tr>

                                    <td colspan="7"
                                        class="text-center py-4">

                                        <h5 class="mb-2">
                                            No Orders Yet
                                        </h5>

                                        <p class="text-muted mb-0">

                                            You haven't placed any orders yet.

                                        </p>

                                    </td>

                                </tr>

                            </c:when>


                            <%-- ORDERS FOUND --%>

                            <c:otherwise>

                                <c:forEach var="order"
                                           items="${orders}">

                                    <tr>

                                        <%-- ORDER ID --%>

                                        <td>

                                            <strong>

                                                #<c:out value="${order.id}" />

                                            </strong>

                                        </td>


                                        <%-- ORDER DATE --%>

                                        <td>

                                            <c:out value="${order.orderDate}" />

                                        </td>


                                        <%-- TOTAL AMOUNT --%>

                                        <td>

                                            <fmt:formatNumber
                                                value="${order.totalAmount}"
                                                minFractionDigits="2"
                                                maxFractionDigits="2" />

                                        </td>


                                        <%-- ORDER STATUS --%>

                                        <td>

                                            <c:choose>

                                                <c:when test="${order.status eq 'PENDING'}">

                                                    <span class="badge bg-warning text-dark">
                                                        Pending
                                                    </span>

                                                </c:when>

                                                <c:when test="${order.status eq 'PAID'}">

                                                    <span class="badge bg-info text-dark">
                                                        Paid
                                                    </span>

                                                </c:when>

                                                <c:when test="${order.status eq 'SHIPPED'}">

                                                    <span class="badge bg-primary">
                                                        Shipped
                                                    </span>

                                                </c:when>

                                                <c:when test="${order.status eq 'DELIVERED'}">

                                                    <span class="badge bg-success">
                                                        Delivered
                                                    </span>

                                                </c:when>

                                                <c:when test="${order.status eq 'CANCELLED'}">

                                                    <span class="badge bg-danger">
                                                        Cancelled
                                                    </span>

                                                </c:when>

                                                <c:otherwise>

                                                    <span class="badge bg-secondary">

                                                        <c:out value="${order.status}" />

                                                    </span>

                                                </c:otherwise>

                                            </c:choose>

                                        </td>


                                        <%-- PAYMENT STATUS --%>

                                        <td>

                                            <c:out value="${paymentStatuses[order.id]}"
                                                   default="Not Available" />

                                        </td>


                                        <%-- SHIPMENT STATUS --%>

                                        <td>

                                            <c:out value="${shipmentStatuses[order.id]}"
                                                   default="Not Available" />

                                        </td>


                                        <%-- ACTIONS --%>

                                        <td>

                                            <div class="d-flex flex-wrap gap-2">

                                                <%-- VIEW DETAILS --%>

                                                <a href="${pageContext.request.contextPath}/orders?action=view&id=${order.id}"
                                                   class="btn btn-outline-dark btn-sm">

                                                    View Details

                                                </a>


                                                <%-- COMPLETE PAYMENT --%>

                                                <c:if test="${order.status eq 'PENDING'
                                                    and paymentMethods[order.id] eq 'CARD'
                                                    and paymentStatuses[order.id] ne 'PAID'}">

                                                    <a href="${pageContext.request.contextPath}/payment?orderId=${order.id}"
                                                       class="btn btn-dark btn-sm">

                                                        Pay Now

                                                    </a>

                                                </c:if>

                                            </div>

                                        </td>

                                    </tr>

                                </c:forEach>

                            </c:otherwise>

                        </c:choose>

                        </tbody>

                    </table>

                </div>

            </div>

        </section>


        <%-- ========================================== --%>
        <%-- SELECTED ORDER DETAILS --%>
        <%-- ========================================== --%>

        <c:if test="${not empty selectedOrder}">

            <section class="os-section">

                <h2 class="os-section-title">

                    Order Details
                    #<c:out value="${selectedOrder.id}" />

                </h2>

                <div class="os-form-card">

                    <%-- ORDER INFORMATION --%>

                    <div class="row g-3 mb-4">

                        <div class="col-12 col-md-6">

                            <strong>
                                Order Date:
                            </strong>

                            <c:out value="${selectedOrder.orderDate}" />

                        </div>


                        <div class="col-12 col-md-6">

                            <strong>
                                Order Status:
                            </strong>

                            <c:out value="${selectedOrder.status}" />

                        </div>


                        <div class="col-12 col-md-6">

                            <strong>
                                Total Amount:
                            </strong>

                            <fmt:formatNumber
                                value="${selectedOrder.totalAmount}"
                                minFractionDigits="2"
                                maxFractionDigits="2" />

                        </div>


                        <div class="col-12">

                            <strong>
                                Shipping Address:
                            </strong>

                            <c:out value="${selectedOrder.shippingAddress}"
                                   default="Not Available" />

                        </div>

                    </div>


                    <%-- ORDER ITEMS --%>

                    <h4 class="mb-3">
                        Ordered Products
                    </h4>

                    <div class="table-responsive">

                        <table class="table table-bordered align-middle">

                            <thead>

                            <tr>

                                <th>Product</th>
                                <th>Quantity</th>
                                <th>Unit Price</th>
                                <th>Subtotal</th>

                            </tr>

                            </thead>

                            <tbody>

                            <c:choose>

                                <c:when test="${empty selectedOrderItems}">

                                    <tr>

                                        <td colspan="4"
                                            class="text-center py-4">

                                            No items found for this order.

                                        </td>

                                    </tr>

                                </c:when>


                                <c:otherwise>

                                    <c:forEach var="item"
                                               items="${selectedOrderItems}">

                                        <tr>

                                            <%-- PRODUCT NAME --%>

                                            <td>

                                                <c:out value="${item.productName}" />

                                            </td>


                                            <%-- QUANTITY --%>

                                            <td>

                                                <c:out value="${item.quantity}" />

                                            </td>


                                            <%-- UNIT PRICE --%>

                                            <td>

                                                <fmt:formatNumber
                                                    value="${item.price}"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2" />

                                            </td>


                                            <%-- SUBTOTAL --%>

                                            <td>

                                                <fmt:formatNumber
                                                    value="${item.price * item.quantity}"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2" />

                                            </td>

                                        </tr>

                                    </c:forEach>

                                </c:otherwise>

                            </c:choose>

                            </tbody>

                        </table>

                    </div>


                    <%-- BACK BUTTON --%>

                    <div class="mt-4">

                        <a href="${pageContext.request.contextPath}/orders"
                           class="btn btn-outline-secondary">

                            Back to My Orders

                        </a>

                    </div>

                </div>

            </section>

        </c:if>


        <%-- ========================================== --%>
        <%-- CONTINUE SHOPPING --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <div class="os-form-card text-center">

                <h4 class="mb-3">
                    Looking for Something Else?
                </h4>

                <p class="text-muted mb-4">

                    Explore our product catalog and discover
                    more items for your next order.

                </p>

                <a href="${pageContext.request.contextPath}/products"
                   class="btn btn-dark">

                    Browse Products

                </a>

            </div>

        </section>

    </div>

</main>


<%-- ========================================== --%>
<%-- SHARED FOOTER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>