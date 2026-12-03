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

    <title>Order Management | OnlineStore</title>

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

<main class="os-dashboard">

    <div class="container">

        <%-- ========================================== --%>
        <%-- PAGE HEADER --%>
        <%-- ========================================== --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Order Management
                </h1>

                <p class="os-dashboard-subtitle">
                    Monitor orders, payments and delivery progress.
                </p>

            </div>

            <span class="badge bg-dark">
                ORDER MANAGEMENT
            </span>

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
        <%-- ORDER STATISTICS --%>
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
                            All customer orders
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
                            Orders awaiting payment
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
        <%-- SEARCH & FILTER --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Find Orders
            </h2>

            <div class="os-form-card">

                <form action="${pageContext.request.contextPath}/admin/orders"
                      method="get">

                    <div class="row g-3 align-items-end">

                        <%-- ORDER ID --%>

                        <div class="col-12 col-md-5">

                            <label for="search" class="form-label">
                                Order ID
                            </label>

                            <input type="number"
                                   class="form-control"
                                   id="search"
                                   name="search"
                                   min="1"
                                   step="1"
                                   value="<c:out value='${param.search}' />"
                                   placeholder="Enter order ID">

                        </div>

                        <%-- STATUS --%>

                        <div class="col-12 col-md-5">

                            <label for="status" class="form-label">
                                Order Status
                            </label>

                            <select class="form-select"
                                    id="status"
                                    name="status">

                                <option value="">
                                    All Statuses
                                </option>

                                <option value="PENDING"
                                    ${param.status eq 'PENDING' ? 'selected' : ''}>
                                    Pending
                                </option>

                                <option value="PAID"
                                    ${param.status eq 'PAID' ? 'selected' : ''}>
                                    Paid
                                </option>

                                <option value="SHIPPED"
                                    ${param.status eq 'SHIPPED' ? 'selected' : ''}>
                                    Shipped
                                </option>

                                <option value="DELIVERED"
                                    ${param.status eq 'DELIVERED' ? 'selected' : ''}>
                                    Delivered
                                </option>

                                <option value="CANCELLED"
                                    ${param.status eq 'CANCELLED' ? 'selected' : ''}>
                                    Cancelled
                                </option>

                            </select>

                        </div>

                        <%-- SEARCH BUTTON --%>

                        <div class="col-12 col-md-2">

                            <button type="submit"
                                    class="btn btn-dark w-100">
                                Search
                            </button>

                        </div>

                    </div>

                </form>

            </div>

        </section>


        <%-- ========================================== --%>
        <%-- ORDERS TABLE --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Customer Orders
            </h2>

            <div class="os-table-card">

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>
                            <tr>
                                <th>Order ID</th>
                                <th>Customer</th>
                                <th>Order Date</th>
                                <th>Total</th>
                                <th>Order Status</th>
                                <th>Payment</th>
                                <th>Shipment</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>

                        <c:choose>

                            <c:when test="${empty orders}">

                                <tr>
                                    <td colspan="8"
                                        class="text-center py-4">
                                        No orders found.
                                    </td>
                                </tr>

                            </c:when>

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

                                        <%-- CUSTOMER --%>

                                        <td>
                                            <c:out value="${customerNames[order.userId]}"
                                                   default="Unknown Customer" />
                                        </td>

                                        <%-- DATE --%>

                                        <td>
                                            <c:out value="${order.orderDate}" />
                                        </td>

                                        <%-- TOTAL --%>

                                        <td>
                                            <fmt:formatNumber
                                                value="${order.totalAmount}"
                                                minFractionDigits="2"
                                                maxFractionDigits="2" />
                                        </td>

                                        <%-- STATUS --%>

                                        <td>
                                            <span class="badge bg-secondary">
                                                <c:out value="${order.status}" />
                                            </span>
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

                                                <a href="${pageContext.request.contextPath}/admin/orders?action=view&id=${order.id}"
                                                   class="btn btn-outline-primary btn-sm">
                                                    View
                                                </a>

                                                <%-- UPDATE STATUS --%>

                                                <form action="${pageContext.request.contextPath}/admin/orders"
                                                      method="post">

                                                    <input type="hidden"
                                                           name="action"
                                                           value="updateStatus">

                                                    <input type="hidden"
                                                           name="orderId"
                                                           value="${order.id}">

                                                    <select name="status"
                                                            class="form-select form-select-sm"
                                                            aria-label="Order status">

                                                        <option value="PENDING"
                                                            ${order.status eq 'PENDING' ? 'selected' : ''}>
                                                            Pending
                                                        </option>

                                                        <option value="PAID"
                                                            ${order.status eq 'PAID' ? 'selected' : ''}>
                                                            Paid
                                                        </option>

                                                        <option value="SHIPPED"
                                                            ${order.status eq 'SHIPPED' ? 'selected' : ''}>
                                                            Shipped
                                                        </option>

                                                        <option value="DELIVERED"
                                                            ${order.status eq 'DELIVERED' ? 'selected' : ''}>
                                                            Delivered
                                                        </option>

                                                        <option value="CANCELLED"
                                                            ${order.status eq 'CANCELLED' ? 'selected' : ''}>
                                                            Cancelled
                                                        </option>

                                                    </select>

                                                    <button type="submit"
                                                            class="btn btn-outline-dark btn-sm mt-2">
                                                        Update
                                                    </button>

                                                </form>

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
                    Order Details #<c:out value="${selectedOrder.id}" />
                </h2>

                <div class="os-form-card">

                    <div class="row g-3 mb-4">

                        <div class="col-12 col-md-6">

                            <strong>Customer:</strong>

                            <c:out value="${customerNames[selectedOrder.userId]}"
                                   default="Unknown Customer" />

                        </div>

                        <div class="col-12 col-md-6">

                            <strong>Order Date:</strong>

                            <c:out value="${selectedOrder.orderDate}" />

                        </div>

                        <div class="col-12 col-md-6">

                            <strong>Order Status:</strong>

                            <c:out value="${selectedOrder.status}" />

                        </div>

                        <div class="col-12 col-md-6">

                            <strong>Total:</strong>

                            <fmt:formatNumber
                                value="${selectedOrder.totalAmount}"
                                minFractionDigits="2"
                                maxFractionDigits="2" />

                        </div>

                        <div class="col-12">

                            <strong>Shipping Address:</strong>

                            <c:out value="${selectedOrder.shippingAddress}"
                                   default="Not Available" />

                        </div>

                    </div>

                    <h4 class="mb-3">
                        Order Items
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

                                                <td>
                                                    <c:out value="${item.productName}" />
                                                </td>

                                                <td>
                                                    <c:out value="${item.quantity}" />
                                                </td>

                                                <td>
                                                    <fmt:formatNumber
                                                        value="${item.price}"
                                                        minFractionDigits="2"
                                                        maxFractionDigits="2" />
                                                </td>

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

                    <div class="mt-3">

                        <a href="${pageContext.request.contextPath}/admin/orders"
                           class="btn btn-outline-secondary">
                            Back to Orders
                        </a>

                    </div>

                </div>

            </section>

        </c:if>

    </div>

</main>

<%-- ========================================== --%>
<%-- SHARED FOOTER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>