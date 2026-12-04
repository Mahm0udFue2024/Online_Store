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

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>
        .os-delivery-form {
            min-width: 190px;
            max-width: 250px;
        }

        .os-delivery-form .form-select {
            font-size: 12px;
        }

        .os-delivery-info {
            font-size: 12px;
            margin-top: 8px;
            color: #6c757d;
        }

        .os-actions {
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            gap: 10px;
        }

        .os-actions form {
            margin-bottom: 0;
        }

        .os-status-form {
            min-width: 150px;
        }

        .os-shipment-badge {
            display: inline-block;
            margin-bottom: 5px;
        }
    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="os-dashboard">

    <div class="container">

        <%-- PAGE HEADER --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Order Management
                </h1>

                <p class="os-dashboard-subtitle">
                    Monitor orders, payments, delivery assignments
                    and shipping progress.
                </p>

            </div>

            <span class="badge bg-dark">
                ORDER MANAGEMENT
            </span>

        </div>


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


        <%-- ORDER STATISTICS --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Order Overview
            </h2>

            <div class="row g-4">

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


        <%-- SEARCH AND FILTER --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Find Orders
            </h2>

            <div class="os-form-card">

                <form action="${pageContext.request.contextPath}/admin/orders"
                      method="get">

                    <div class="row g-3 align-items-end">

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


        <%-- ORDERS TABLE --%>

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
                            <th>Delivery Person</th>
                            <th>Actions</th>
                        </tr>

                        </thead>

                        <tbody>

                        <c:choose>

                            <%-- NO ORDERS --%>

                            <c:when test="${empty orders}">

                                <tr>

                                    <td colspan="9"
                                        class="text-center py-4">

                                        No orders found.

                                    </td>

                                </tr>

                            </c:when>


                            <%-- ORDERS FOUND --%>

                            <c:otherwise>

                                <c:forEach var="order"
                                           items="${orders}">

                                    <%-- CURRENT SHIPMENT --%>

                                    <c:set var="shipment"
                                           value="${orderShipments[order.id]}" />

                                    <%-- DETERMINE DELIVERY ELIGIBILITY --%>

                                    <c:set var="paidCardOrder"
                                           value="${order.status eq 'PAID'
                                           and paymentMethods[order.id] eq 'CARD'
                                           and paymentStatuses[order.id] eq 'PAID'}" />

                                    <c:set var="pendingCashOrder"
                                           value="${order.status eq 'PENDING'
                                           and paymentMethods[order.id] eq 'CASH_ON_DELIVERY'
                                           and paymentStatuses[order.id] eq 'PENDING'}" />

                                    <c:set var="canAssignDelivery"
                                           value="${(paidCardOrder or pendingCashOrder)
                                           and (empty shipment or shipment.status eq 'PREPARING')}" />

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


                                        <%-- ORDER DATE --%>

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


                                        <%-- ORDER STATUS --%>

                                        <td>

                                            <c:choose>

                                                <c:when test="${order.status eq 'PENDING'}">

                                                    <span class="badge bg-warning text-dark">
                                                        PENDING
                                                    </span>

                                                </c:when>

                                                <c:when test="${order.status eq 'PAID'}">

                                                    <span class="badge bg-info text-dark">
                                                        PAID
                                                    </span>

                                                </c:when>

                                                <c:when test="${order.status eq 'SHIPPED'}">

                                                    <span class="badge bg-primary">
                                                        SHIPPED
                                                    </span>

                                                </c:when>

                                                <c:when test="${order.status eq 'DELIVERED'}">

                                                    <span class="badge bg-success">
                                                        DELIVERED
                                                    </span>

                                                </c:when>

                                                <c:when test="${order.status eq 'CANCELLED'}">

                                                    <span class="badge bg-danger">
                                                        CANCELLED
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

                                            <div class="small text-muted mt-1">

                                                <c:out value="${paymentMethods[order.id]}"
                                                       default="" />

                                            </div>

                                        </td>


                                        <%-- SHIPMENT STATUS --%>

                                        <td>

                                            <c:choose>

                                                <c:when test="${empty shipment}">

                                                    <span class="badge bg-secondary">
                                                        Not Created
                                                    </span>

                                                </c:when>

                                                <c:when test="${shipment.status eq 'PREPARING'}">

                                                    <span class="badge bg-warning text-dark">
                                                        PREPARING
                                                    </span>

                                                </c:when>

                                                <c:when test="${shipment.status eq 'IN_TRANSIT'}">

                                                    <span class="badge bg-primary">
                                                        IN TRANSIT
                                                    </span>

                                                </c:when>

                                                <c:when test="${shipment.status eq 'DELIVERED'}">

                                                    <span class="badge bg-success">
                                                        DELIVERED
                                                    </span>

                                                </c:when>

                                                <c:otherwise>

                                                    <span class="badge bg-secondary">

                                                        <c:out value="${shipment.status}" />

                                                    </span>

                                                </c:otherwise>

                                            </c:choose>

                                            <c:if test="${not empty shipment}">

                                                <div class="os-delivery-info">

                                                    Shipment #<c:out value="${shipment.id}" />

                                                </div>

                                            </c:if>

                                        </td>


                                        <%-- ASSIGNED DELIVERY PERSON --%>

                                        <td>

                                            <c:choose>

                                                <c:when test="${empty shipment
                                                    or empty shipment.deliveryUserId}">

                                                    <span class="text-muted">
                                                        Not Assigned
                                                    </span>

                                                </c:when>

                                                <c:otherwise>

                                                    <c:set var="deliveryNameFound"
                                                           value="false" />

                                                    <c:forEach var="deliveryPerson"
                                                               items="${deliveryPeople}">

                                                        <c:if test="${deliveryPerson.id eq shipment.deliveryUserId}">

                                                            <strong>

                                                                <c:out value="${deliveryPerson.username}" />

                                                            </strong>

                                                            <c:set var="deliveryNameFound"
                                                                   value="true" />

                                                        </c:if>

                                                    </c:forEach>

                                                    <c:if test="${not deliveryNameFound}">

                                                        <span class="text-muted">

                                                            Delivery User
                                                            #<c:out value="${shipment.deliveryUserId}" />

                                                        </span>

                                                    </c:if>

                                                </c:otherwise>

                                            </c:choose>

                                        </td>


                                        <%-- ACTIONS --%>

                                        <td>

                                            <div class="os-actions">

                                                <%-- VIEW DETAILS --%>

                                                <a href="${pageContext.request.contextPath}/admin/orders?action=view&id=${order.id}"
                                                   class="btn btn-outline-primary btn-sm">

                                                    View Details

                                                </a>


                                                <%-- UPDATE ORDER STATUS --%>

                                                <c:if test="${order.status ne 'DELIVERED'
                                                    and order.status ne 'CANCELLED'}">

                                                    <form action="${pageContext.request.contextPath}/admin/orders"
                                                          method="post"
                                                          class="os-status-form">

                                                        <input type="hidden"
                                                               name="action"
                                                               value="updateStatus">

                                                        <input type="hidden"
                                                               name="orderId"
                                                               value="${order.id}">

                                                        <select name="status"
                                                                class="form-select form-select-sm"
                                                                aria-label="Order status">

                                                            <option value="${order.status}"
                                                                    selected>

                                                                <c:out value="${order.status}" />

                                                            </option>

                                                            <c:if test="${order.status eq 'PENDING'}">

                                                                <option value="CANCELLED">
                                                                    Cancelled
                                                                </option>

                                                            </c:if>

                                                            <c:if test="${(order.status eq 'PAID'
                                                                or (order.status eq 'PENDING'
                                                                and paymentMethods[order.id] eq 'CASH_ON_DELIVERY'))
                                                                and shipment.status eq 'IN_TRANSIT'}">

                                                                <option value="SHIPPED">
                                                                    Shipped
                                                                </option>

                                                            </c:if>

                                                        </select>

                                                        <button type="submit"
                                                                class="btn btn-outline-dark btn-sm mt-2">

                                                            Update

                                                        </button>

                                                    </form>

                                                </c:if>


                                                <%-- ASSIGN DELIVERY PERSON --%>

                                                <c:if test="${canAssignDelivery}">

                                                    <form action="${pageContext.request.contextPath}/admin/orders"
                                                          method="post"
                                                          class="os-delivery-form">

                                                        <input type="hidden"
                                                               name="action"
                                                               value="assignDelivery">

                                                        <input type="hidden"
                                                               name="orderId"
                                                               value="${order.id}">

                                                        <label class="form-label small fw-bold mb-1">

                                                            Assign Delivery Person

                                                        </label>

                                                        <select name="deliveryUserId"
                                                                class="form-select form-select-sm"
                                                                required>

                                                            <option value=""
                                                                    selected
                                                                    disabled>

                                                                Select Delivery Person

                                                            </option>

                                                            <c:forEach var="person"
                                                                       items="${deliveryPeople}">

                                                                <option value="${person.id}">

                                                                    <c:out value="${person.username}" />

                                                                </option>

                                                            </c:forEach>

                                                        </select>


                                                        <c:choose>

                                                            <c:when test="${empty deliveryPeople}">

                                                                <small class="text-danger d-block mt-2">

                                                                    No active delivery employees available.

                                                                </small>

                                                                <button type="button"
                                                                        class="btn btn-secondary btn-sm mt-2 w-100"
                                                                        disabled>

                                                                    Assign Delivery

                                                                </button>

                                                            </c:when>

                                                            <c:otherwise>

                                                                <button type="submit"
                                                                        class="btn btn-dark btn-sm mt-2 w-100">

                                                                    <c:choose>

                                                                        <c:when test="${empty shipment}">

                                                                            Assign Delivery

                                                                        </c:when>

                                                                        <c:otherwise>

                                                                            Change Delivery Person

                                                                        </c:otherwise>

                                                                    </c:choose>

                                                                </button>

                                                            </c:otherwise>

                                                        </c:choose>

                                                    </form>

                                                </c:if>


                                                <%-- DELIVERY ALREADY STARTED --%>

                                                <c:if test="${not empty shipment
                                                    and (shipment.status eq 'IN_TRANSIT'
                                                    or shipment.status eq 'DELIVERED')}">

                                                    <span class="small text-muted">

                                                        Delivery assignment locked.

                                                    </span>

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


        <%-- SELECTED ORDER DETAILS --%>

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


                    <%-- SHIPMENT INFORMATION --%>

                    <h4 class="mb-3">
                        Delivery Information
                    </h4>

                    <div class="alert alert-light border mb-4">

                        <c:choose>

                            <c:when test="${empty selectedShipment}">

                                <p class="mb-0">

                                    No shipment has been created
                                    for this order yet.

                                </p>

                            </c:when>

                            <c:otherwise>

                                <div class="row g-3">

                                    <div class="col-12 col-md-6">

                                        <strong>Shipment ID:</strong>

                                        #<c:out value="${selectedShipment.id}" />

                                    </div>


                                    <div class="col-12 col-md-6">

                                        <strong>Shipment Status:</strong>

                                        <c:out value="${selectedShipment.status}" />

                                    </div>


                                    <div class="col-12 col-md-6">

                                        <strong>Delivery User ID:</strong>

                                        <c:out value="${selectedShipment.deliveryUserId}"
                                               default="Not Assigned" />

                                    </div>


                                    <div class="col-12 col-md-6">

                                        <strong>Tracking Number:</strong>

                                        <c:out value="${selectedShipment.trackingNumber}"
                                               default="Not Available" />

                                    </div>


                                    <div class="col-12 col-md-6">

                                        <strong>Carrier:</strong>

                                        <c:out value="${selectedShipment.carrier}"
                                               default="Not Available" />

                                    </div>

                                </div>

                            </c:otherwise>

                        </c:choose>

                    </div>


                    <%-- ORDER ITEMS --%>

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


                    <%-- BACK BUTTON --%>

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

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>