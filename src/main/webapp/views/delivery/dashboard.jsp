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

    <title>Delivery Dashboard | OnlineStore</title>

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
<%-- DELIVERY DASHBOARD --%>
<%-- ========================================== --%>

<main class="os-dashboard">

    <div class="container">

        <%-- ========================================== --%>
        <%-- PAGE HEADER --%>
        <%-- ========================================== --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Delivery Dashboard
                </h1>

                <p class="os-dashboard-subtitle">

                    Welcome back,

                    <strong>
                        <c:out value="${sessionScope.loggedInUser.username}" />
                    </strong>

                    . Manage your assigned deliveries.

                </p>

            </div>

            <span class="badge bg-dark">
                DELIVERY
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
        <%-- DELIVERY STATISTICS --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Delivery Overview
            </h2>

            <div class="row g-4">

                <%-- TOTAL ASSIGNED SHIPMENTS --%>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Assigned Shipments
                        </div>

                        <div class="os-stat-value">

                            <c:out value="${totalAssignedShipments}"
                                   default="0" />

                        </div>

                        <div class="os-stat-footer">
                            Total shipments assigned to you
                        </div>

                    </div>

                </div>


                <%-- IN TRANSIT --%>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            In Transit
                        </div>

                        <div class="os-stat-value">

                            <c:out value="${inTransitCount}"
                                   default="0" />

                        </div>

                        <div class="os-stat-footer">
                            Shipments currently in transit
                        </div>

                    </div>

                </div>


                <%-- DELIVERED --%>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Delivered
                        </div>

                        <div class="os-stat-value">

                            <c:out value="${deliveredCount}"
                                   default="0" />

                        </div>

                        <div class="os-stat-footer">
                            Successfully delivered shipments
                        </div>

                    </div>

                </div>

            </div>

        </section>


        <%-- ========================================== --%>
        <%-- ASSIGNED SHIPMENTS --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                My Assigned Shipments
            </h2>

            <div class="os-table-card">

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>

                        <tr>
                            <th>Shipment ID</th>
                            <th>Order ID</th>
                            <th>Tracking Number</th>
                            <th>Carrier</th>
                            <th>Shipping Address</th>
                            <th>Status</th>
                            <th>Estimated Delivery</th>
                            <th>Actions</th>
                        </tr>

                        </thead>

                        <tbody>

                        <c:choose>

                            <%-- NO ASSIGNED SHIPMENTS --%>

                            <c:when test="${empty shipments}">

                                <tr>

                                    <td colspan="8"
                                        class="text-center py-4">

                                        <h5 class="mb-2">
                                            No Assigned Shipments
                                        </h5>

                                        <p class="text-muted mb-0">
                                            You do not have any shipments
                                            assigned to your account yet.
                                        </p>

                                    </td>

                                </tr>

                            </c:when>


                            <%-- ASSIGNED SHIPMENTS --%>

                            <c:otherwise>

                                <c:forEach var="shipment"
                                           items="${shipments}">

                                    <tr>

                                        <%-- SHIPMENT ID --%>

                                        <td>

                                            <strong>
                                                #<c:out value="${shipment.id}" />
                                            </strong>

                                        </td>


                                        <%-- ORDER ID --%>

                                        <td>

                                            #<c:out value="${shipment.orderId}" />

                                        </td>


                                        <%-- TRACKING NUMBER --%>

                                        <td>

                                            <c:out value="${shipment.trackingNumber}"
                                                   default="Not Available" />

                                        </td>


                                        <%-- CARRIER --%>

                                        <td>

                                            <c:out value="${shipment.carrier}"
                                                   default="Not Assigned" />

                                        </td>


                                        <%-- SHIPPING ADDRESS --%>

                                        <td>

                                            <c:out value="${shippingAddresses[shipment.orderId]}"
                                                   default="Not Available" />

                                        </td>


                                        <%-- SHIPMENT STATUS --%>

                                        <td>

                                            <c:choose>

                                                <c:when test="${shipment.status eq 'DELIVERED'}">

                                                    <span class="badge bg-success">
                                                        Delivered
                                                    </span>

                                                </c:when>

                                                <c:when test="${shipment.status eq 'IN_TRANSIT'}">

                                                    <span class="badge bg-primary">
                                                        In Transit
                                                    </span>

                                                </c:when>

                                                <c:otherwise>

                                                    <span class="badge bg-secondary">

                                                        <c:out value="${shipment.status}" />

                                                    </span>

                                                </c:otherwise>

                                            </c:choose>

                                        </td>


                                        <%-- ESTIMATED DELIVERY --%>

                                        <td>

                                            <c:out value="${shipment.estimatedDelivery}"
                                                   default="Not Available" />

                                        </td>


                                        <%-- ACTIONS --%>

                                        <td>

                                            <div class="d-flex flex-wrap gap-2">

                                                <%-- VIEW ORDER DETAILS --%>

                                                <a href="${pageContext.request.contextPath}/delivery/dashboard?action=view&shipmentId=${shipment.id}"
                                                   class="btn btn-outline-dark btn-sm">

                                                    View

                                                </a>


                                                <%-- UPDATE SHIPMENT STATUS --%>

                                                <c:if test="${shipment.status ne 'DELIVERED'
                                                            and shipment.status ne 'CANCELLED'}">

                                                    <form action="${pageContext.request.contextPath}/delivery/dashboard"
                                                          method="post">

                                                        <input type="hidden"
                                                               name="action"
                                                               value="updateStatus">

                                                        <input type="hidden"
                                                               name="shipmentId"
                                                               value="${shipment.id}">

                                                        <select name="status"
                                                                class="form-select form-select-sm"
                                                                aria-label="Shipment status">

                                                            <option value="${shipment.status}"
                                                                    selected>

                                                                <c:out value="${shipment.status}" />

                                                            </option>

                                                            <c:if test="${shipment.status ne 'IN_TRANSIT'}">

                                                                <option value="IN_TRANSIT">
                                                                    In Transit
                                                                </option>

                                                            </c:if>

                                                            <option value="DELIVERED">
                                                                Delivered
                                                            </option>

                                                        </select>

                                                        <button type="submit"
                                                                class="btn btn-outline-primary btn-sm mt-2">

                                                            Update

                                                        </button>

                                                    </form>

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
        <%-- SELECTED SHIPMENT DETAILS --%>
        <%-- ========================================== --%>

        <c:if test="${not empty selectedShipment}">

            <section class="os-section">

                <h2 class="os-section-title">

                    Shipment Details
                    #<c:out value="${selectedShipment.id}" />

                </h2>

                <div class="os-form-card">

                    <div class="row g-3">

                        <%-- ORDER ID --%>

                        <div class="col-12 col-md-6">

                            <strong>
                                Order ID:
                            </strong>

                            #<c:out value="${selectedShipment.orderId}" />

                        </div>


                        <%-- TRACKING NUMBER --%>

                        <div class="col-12 col-md-6">

                            <strong>
                                Tracking Number:
                            </strong>

                            <c:out value="${selectedShipment.trackingNumber}"
                                   default="Not Available" />

                        </div>


                        <%-- CARRIER --%>

                        <div class="col-12 col-md-6">

                            <strong>
                                Carrier:
                            </strong>

                            <c:out value="${selectedShipment.carrier}"
                                   default="Not Assigned" />

                        </div>


                        <%-- STATUS --%>

                        <div class="col-12 col-md-6">

                            <strong>
                                Shipment Status:
                            </strong>

                            <c:out value="${selectedShipment.status}" />

                        </div>


                        <%-- SHIPPED DATE --%>

                        <div class="col-12 col-md-6">

                            <strong>
                                Shipped Date:
                            </strong>

                            <c:out value="${selectedShipment.shippedDate}"
                                   default="Not Available" />

                        </div>


                        <%-- ESTIMATED DELIVERY --%>

                        <div class="col-12 col-md-6">

                            <strong>
                                Estimated Delivery:
                            </strong>

                            <c:out value="${selectedShipment.estimatedDelivery}"
                                   default="Not Available" />

                        </div>


                        <%-- SHIPPING ADDRESS --%>

                        <div class="col-12">

                            <strong>
                                Shipping Address:
                            </strong>

                            <c:out value="${selectedShippingAddress}"
                                   default="Not Available" />

                        </div>


                    </div>


                    <%-- BACK BUTTON --%>

                    <div class="mt-4">

                        <a href="${pageContext.request.contextPath}/delivery/dashboard"
                           class="btn btn-outline-secondary">

                            Back to Shipments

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