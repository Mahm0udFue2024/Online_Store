<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Delivery Dashboard | OnlineStore</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <style>
        /* Scoped styles: avoids the old wide-table/overflow problem. */
        .delivery-page { padding-bottom: 60px; }
        .delivery-grid { display: grid; grid-template-columns: repeat(auto-fit, minmax(min(100%, 320px), 1fr)); gap: 20px; }
        .delivery-card { min-width: 0; background: #fff; border: 1px solid #dfe3e8; border-radius: 14px; padding: 24px; box-shadow: 0 8px 24px rgba(0,0,0,.04); overflow-wrap: anywhere; }
        .delivery-card-header { display: flex; justify-content: space-between; align-items: start; gap: 12px; margin-bottom: 16px; }
        .delivery-meta { display: grid; grid-template-columns: 125px minmax(0, 1fr); gap: 11px 10px; font-size: .91rem; }
        .delivery-meta dt { margin: 0; color: #677284; font-weight: 500; }
        .delivery-meta dd { margin: 0; font-weight: 600; overflow-wrap: anywhere; }
        .delivery-actions { margin-top: 22px; display: grid; gap: 10px; }
        .delivery-actions form { margin: 0; }
        .delivery-actions .btn { width: 100%; }
        .delivery-debug { font-size: .9rem; }
        .delivery-empty { background: #fff; border: 1px dashed #cbd5e1; border-radius: 14px; padding: 40px 18px; text-align: center; }
        @media (max-width: 450px) { .delivery-card { padding: 18px; } .delivery-meta { grid-template-columns: 100px minmax(0, 1fr); } }
    </style>
</head>
<body>
<jsp:include page="/views/common/header.jsp" />

<main class="os-dashboard delivery-page">
    <div class="container">
        <div class="os-dashboard-header">
            <div>
                <h1 class="os-dashboard-title">Delivery Dashboard</h1>
                <p class="os-dashboard-subtitle">
                    Welcome back, <strong><c:out value="${sessionScope.loggedInUser.username}" /></strong>.
                    Manage your assigned deliveries.
                </p>
            </div>
            <span class="badge bg-dark">DELIVERY</span>
        </div>

        <c:if test="${not empty param.message}">
            <div class="alert alert-success"><c:out value="${param.message}" /></div>
        </c:if>
        <c:if test="${not empty param.error}">
            <div class="alert alert-danger"><c:out value="${param.error}" /></div>
        </c:if>

        <section class="os-section">
            <h2 class="os-section-title">Delivery Overview</h2>
            <div class="row g-4">
                <div class="col-12 col-md-4">
                    <div class="os-stat-card">
                        <div class="os-stat-label">Assigned Shipments</div>
                        <div class="os-stat-value"><c:out value="${totalAssignedShipments}" default="0" /></div>
                        <div class="os-stat-footer">Shipments assigned to you</div>
                    </div>
                </div>
                <div class="col-12 col-md-4">
                    <div class="os-stat-card">
                        <div class="os-stat-label">In Transit</div>
                        <div class="os-stat-value"><c:out value="${inTransitCount}" default="0" /></div>
                        <div class="os-stat-footer">Currently out for delivery</div>
                    </div>
                </div>
                <div class="col-12 col-md-4">
                    <div class="os-stat-card">
                        <div class="os-stat-label">Delivered</div>
                        <div class="os-stat-value"><c:out value="${deliveredCount}" default="0" /></div>
                        <div class="os-stat-footer">Successfully completed</div>
                    </div>
                </div>
            </div>
        </section>

        <section class="os-section" id="assigned-shipments">
            <h2 class="os-section-title">My Assigned Shipments</h2>

            <%-- Diagnostic information to distinguish missing data from CSS display issues. --%>
            <div class="alert alert-light border delivery-debug">
                Shipments reported by controller:
                <strong><c:out value="${totalAssignedShipments}" default="0" /></strong>
                &nbsp;|&nbsp; Shipments in JSP collection:
                <strong><c:out value="${shipments.size()}" default="0" /></strong>
            </div>

            <c:choose>
                <c:when test="${empty shipments}">
                    <div class="delivery-empty">
                        <h4>No Assigned Shipments</h4>
                        <p class="text-muted mb-0">There are no shipments assigned to this delivery account.</p>
                    </div>
                </c:when>
                <c:otherwise>
                    <div class="delivery-grid">
                        <c:forEach var="shipment" items="${shipments}">
                            <article class="delivery-card">
                                <div class="delivery-card-header">
                                    <div>
                                        <div class="small text-muted">Shipment</div>
                                        <h4 class="mb-1">#<c:out value="${shipment.id}" /></h4>
                                        <div class="small">Order #<c:out value="${shipment.orderId}" /></div>
                                    </div>
                                    <c:choose>
                                        <c:when test="${shipment.status eq 'DELIVERED'}">
                                            <span class="badge bg-success">DELIVERED</span>
                                        </c:when>
                                        <c:when test="${shipment.status eq 'IN_TRANSIT'}">
                                            <span class="badge bg-primary">IN TRANSIT</span>
                                        </c:when>
                                        <c:when test="${shipment.status eq 'PREPARING'}">
                                            <span class="badge bg-warning text-dark">PREPARING</span>
                                        </c:when>
                                        <c:otherwise>
                                            <span class="badge bg-secondary"><c:out value="${shipment.status}" /></span>
                                        </c:otherwise>
                                    </c:choose>
                                </div>

                                <dl class="delivery-meta">
                                    <dt>Order</dt>
                                    <dd>#<c:out value="${shipment.orderId}" /></dd>
                                    <dt>Tracking</dt>
                                    <dd><c:out value="${shipment.trackingNumber}" default="Not Available" /></dd>
                                    <dt>Carrier</dt>
                                    <dd><c:out value="${shipment.carrier}" default="Not Assigned" /></dd>
                                    <dt>Address</dt>
                                    <dd><c:out value="${shippingAddresses[shipment.orderId]}" default="Not Available" /></dd>
                                    <dt>Est. Delivery</dt>
                                    <dd><c:out value="${shipment.estimatedDelivery}" default="Not Set" /></dd>
                                </dl>

                                <div class="delivery-actions">
                                    <a class="btn btn-outline-dark btn-sm"
                                       href="${pageContext.request.contextPath}/delivery/dashboard?action=view&amp;shipmentId=${shipment.id}">
                                        View Details
                                    </a>
                                    <c:choose>
                                        <c:when test="${shipment.status eq 'PREPARING'}">
                                            <form method="post" action="${pageContext.request.contextPath}/delivery/dashboard">
                                                <input type="hidden" name="action" value="updateStatus">
                                                <input type="hidden" name="shipmentId" value="${shipment.id}">
                                                <input type="hidden" name="status" value="IN_TRANSIT">
                                                <button type="submit" class="btn btn-dark btn-sm">Start Delivery</button>
                                            </form>
                                        </c:when>
                                        <c:when test="${shipment.status eq 'IN_TRANSIT'}">
                                            <form method="post" action="${pageContext.request.contextPath}/delivery/dashboard">
                                                <input type="hidden" name="action" value="updateStatus">
                                                <input type="hidden" name="shipmentId" value="${shipment.id}">
                                                <input type="hidden" name="status" value="DELIVERED">
                                                <button type="submit" class="btn btn-success btn-sm"
                                                        onclick="return confirm('Confirm that the order has been delivered and any Cash on Delivery payment collected?');">
                                                    Mark as Delivered
                                                </button>
                                            </form>
                                        </c:when>
                                        <c:when test="${shipment.status eq 'DELIVERED'}">
                                            <div class="alert alert-success py-2 mb-0">Delivery completed.</div>
                                        </c:when>
                                        <c:otherwise>
                                            <div class="small text-muted">No available action for this shipment status.</div>
                                        </c:otherwise>
                                    </c:choose>
                                </div>
                            </article>
                        </c:forEach>
                    </div>
                </c:otherwise>
            </c:choose>
        </section>

        <c:if test="${not empty selectedShipment}">
            <section class="os-section" id="shipment-details">
                <h2 class="os-section-title">Shipment Details #<c:out value="${selectedShipment.id}" /></h2>
                <div class="os-form-card">
                    <dl class="row mb-0">
                        <dt class="col-sm-4">Order ID</dt>
                        <dd class="col-sm-8">#<c:out value="${selectedShipment.orderId}" /></dd>
                        <dt class="col-sm-4">Tracking Number</dt>
                        <dd class="col-sm-8"><c:out value="${selectedShipment.trackingNumber}" default="Not Available" /></dd>
                        <dt class="col-sm-4">Carrier</dt>
                        <dd class="col-sm-8"><c:out value="${selectedShipment.carrier}" default="Not Available" /></dd>
                        <dt class="col-sm-4">Status</dt>
                        <dd class="col-sm-8"><c:out value="${selectedShipment.status}" /></dd>
                        <dt class="col-sm-4">Shipped Date</dt>
                        <dd class="col-sm-8"><c:out value="${selectedShipment.shippedDate}" default="Not Available" /></dd>
                        <dt class="col-sm-4">Estimated Delivery</dt>
                        <dd class="col-sm-8"><c:out value="${selectedShipment.estimatedDelivery}" default="Not Set" /></dd>
                        <dt class="col-sm-4">Shipping Address</dt>
                        <dd class="col-sm-8"><c:out value="${selectedShippingAddress}" default="Not Available" /></dd>
                    </dl>
                    <a href="${pageContext.request.contextPath}/delivery/dashboard" class="btn btn-outline-secondary mt-3">Back to Shipments</a>
                </div>
            </section>
        </c:if>
    </div>
</main>

<jsp:include page="/views/common/footer.jsp" />
</body>
</html>
