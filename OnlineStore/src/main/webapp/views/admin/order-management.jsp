<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>
<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">
    <title>Order Management | OnlineStore</title>
    <link rel="stylesheet" href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">
    <link rel="stylesheet" href="${pageContext.request.contextPath}/css/style.css">
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600;700&amp;display=swap">
    <style>
      .om { --ink:#172033; --muted:#5d687c; --line:#dde2ea; --ground:#f3f5f8; --accent:#0f6e66; --warn:#9a5b00; --bad:#b3261e;
            background:var(--ground); color:var(--ink); padding:32px 0 72px; font-family:'IBM Plex Sans',system-ui,sans-serif; font-size:15px; line-height:1.5; }
      /* Neutralise Lux uppercase and letter spacing inside this page */
      .om h1,.om h2,.om h3,.om .btn,.om label,.om th,.om .form-control,.om .form-select,.om .badge { font-family:inherit; text-transform:none; letter-spacing:normal; }
      .om h1,.om h2,.om h3 { color:var(--ink); margin:0; font-weight:700; }
      .om h1 { font-size:1.75rem; } .om h2 { font-size:1.15rem; } .om h3 { font-size:1rem; margin:24px 0 10px; }
      .om .muted { color:var(--muted); font-size:.85rem; }
      .om .btn { border-radius:8px; font-size:.85rem; font-weight:600; padding:8px 14px; }
      .om .btn-main { background:var(--accent); border:1px solid var(--accent); color:#fff; }
      .om .btn-main:hover { background:#0a554f; color:#fff; }
      .om .btn-main:disabled { opacity:.45; }
      .om .btn-line { background:#fff; border:1px solid #c5ccd8; color:var(--ink); }
      .om .btn-line:hover { border-color:var(--ink); background:#fff; color:var(--ink); }
      .om .form-control,.om .form-select { border:1px solid #c5ccd8; border-radius:8px; font-size:.88rem; padding-top:7px; padding-bottom:7px; background-color:#fff; color:var(--ink); }
      .om a:focus-visible,.om button:focus-visible,.om input:focus-visible,.om select:focus-visible { outline:3px solid #5fb3aa; outline-offset:2px; }

      .om-top { display:flex; justify-content:space-between; align-items:flex-end; flex-wrap:wrap; gap:20px; margin-bottom:20px; }
      .om-stats { display:flex; gap:28px; margin:0; }
      .om-stats div { display:flex; flex-direction:column-reverse; }
      .om-stats dt { color:var(--muted); font-size:.82rem; font-weight:400; }
      .om-stats dd { margin:0; font-size:1.6rem; font-weight:700; font-variant-numeric:tabular-nums; }

      .om-filter { display:grid; grid-template-columns:minmax(0,1fr) 220px auto auto; gap:10px; margin-bottom:20px; }
      .om-list { background:#fff; border:1px solid var(--line); border-radius:12px; overflow:hidden; }
      .om-row { display:grid; grid-template-columns:1.2fr .9fr 1.7fr 1.5fr; gap:22px; padding:20px 22px; border-bottom:1px solid var(--line); }
      .om-row:last-child { border-bottom:0; }
      .om-row > div { min-width:0; overflow-wrap:anywhere; }
      .om-id { font-size:1.1rem; font-weight:700; color:var(--ink); text-decoration:none; }
      .om-id:hover { color:var(--accent); text-decoration:underline; }
      .om-strong { font-weight:600; }
      .om-money { font-size:1.15rem; font-weight:700; font-variant-numeric:tabular-nums; }

      .om-status { display:inline-block; padding:2px 10px; border-radius:99px; font-size:.75rem; font-weight:600; background:#e9ecf1; color:#3d475a; }
      .om-status.PENDING { background:#fdf0d5; color:var(--warn); }
      .om-status.PAID { background:#e0ecfb; color:#1d56a5; }
      .om-status.SHIPPED { background:#ebe5fb; color:#5636a8; }
      .om-status.DELIVERED { background:#dcf1e6; color:#17663f; }
      .om-status.CANCELLED { background:#fbe3e1; color:var(--bad); }

      /* Delivery track */
      .om-track { display:grid; grid-template-columns:repeat(4,1fr); list-style:none; padding:0; margin:4px 0 10px; }
      .om-track li { position:relative; padding-top:18px; font-size:.72rem; color:var(--muted); }
      .om-track li::before { content:''; position:absolute; top:4px; left:0; right:0; height:3px; background:var(--line); }
      .om-track li:last-child::before { right:calc(100% - 11px); }
      .om-track li::after { content:''; position:absolute; top:0; left:0; width:11px; height:11px; border-radius:50%; background:#fff; border:2px solid #b9c1ce; }
      .om-track li.on { color:var(--ink); font-weight:600; }
      .om-track li.on::after { background:var(--accent); border-color:var(--accent); }
      .om-track li.past::before { background:var(--accent); }

      .om-actions form { display:flex; gap:8px; margin:0 0 10px; }
      .om-actions .form-select { flex:1; min-width:0; }
      .om-empty { padding:56px 20px; text-align:center; }

      /* Details drawer */
      .om-shade { position:fixed; inset:0; background:rgba(23,32,51,.45); z-index:1040; }
      .om-drawer { position:fixed; top:0; right:0; bottom:0; width:min(540px,100%); overflow-y:auto; background:#fff; padding:26px; z-index:1050; box-shadow:-12px 0 32px rgba(23,32,51,.18); }
      .om-drawer-head { display:flex; justify-content:space-between; align-items:center; gap:12px; margin-bottom:18px; }
      .om-facts { display:grid; grid-template-columns:140px minmax(0,1fr); gap:8px 14px; margin:0; }
      .om-facts dt { color:var(--muted); font-weight:400; }
      .om-facts dd { margin:0; overflow-wrap:anywhere; }
      .om-drawer table { font-size:.88rem; }
      .om-drawer .num { text-align:right; font-variant-numeric:tabular-nums; }

      @media(max-width:991px) { .om-row { grid-template-columns:1fr 1fr; } }
      @media(max-width:600px) {
        .om-row,.om-filter { grid-template-columns:minmax(0,1fr); }
        .om-row { gap:14px; padding:18px; }
        .om-drawer { padding:18px; }
      }
    </style>
</head>
<body>
<jsp:include page="/views/common/header.jsp" />
<main class="om">
<div class="container">

  <header class="om-top">
    <div>
      <h1>Orders</h1>
      <div class="muted">Manage customer orders, payments and delivery assignments.</div>
    </div>
    <dl class="om-stats">
      <div><dt>Total</dt><dd><c:out value="${totalOrders}" default="0" /></dd></div>
      <div><dt>Pending</dt><dd><c:out value="${pendingOrders}" default="0" /></dd></div>
      <div><dt>Delivered</dt><dd><c:out value="${deliveredOrders}" default="0" /></dd></div>
    </dl>
  </header>

  <c:if test="${not empty param.message}"><div class="alert alert-success" role="status"><c:out value="${param.message}" /></div></c:if>
  <c:if test="${not empty param.error}"><div class="alert alert-danger" role="alert"><c:out value="${param.error}" /></div></c:if>

  <form class="om-filter" action="${pageContext.request.contextPath}/admin/orders" method="get">
    <input type="number" min="1" step="1" class="form-control" name="search" aria-label="Order number" placeholder="Search by order number" value="<c:out value='${param.search}' />">
    <select class="form-select" name="status" aria-label="Order status">
      <option value="">All statuses</option>
      <option value="PENDING" ${param.status eq 'PENDING' ? 'selected' : ''}>Pending</option>
      <option value="PAID" ${param.status eq 'PAID' ? 'selected' : ''}>Paid</option>
      <option value="SHIPPED" ${param.status eq 'SHIPPED' ? 'selected' : ''}>Shipped</option>
      <option value="DELIVERED" ${param.status eq 'DELIVERED' ? 'selected' : ''}>Delivered</option>
      <option value="CANCELLED" ${param.status eq 'CANCELLED' ? 'selected' : ''}>Cancelled</option>
    </select>
    <button class="btn btn-main" type="submit">Search</button>
    <a class="btn btn-line" href="${pageContext.request.contextPath}/admin/orders">Clear</a>
  </form>

  <div class="om-list">
    <c:if test="${empty orders}">
      <div class="om-empty"><h2>No orders found</h2><div class="muted">Try a different order number or status.</div></div>
    </c:if>
    <c:forEach var="order" items="${orders}">
      <c:set var="shipment" value="${orderShipments[order.id]}" />
      <c:set var="paidCardOrder" value="${order.status eq 'PAID' and paymentMethods[order.id] eq 'CARD' and paymentStatuses[order.id] eq 'PAID'}" />
      <c:set var="pendingCashOrder" value="${order.status eq 'PENDING' and paymentMethods[order.id] eq 'CASH_ON_DELIVERY' and paymentStatuses[order.id] eq 'PENDING'}" />
      <c:set var="canAssignDelivery" value="${(paidCardOrder or pendingCashOrder) and (empty shipment or shipment.status eq 'PREPARING')}" />

      <%-- Track step: 1 ordered, 2 preparing, 3 in transit, 4 delivered --%>
      <c:set var="step" value="1" />
      <c:if test="${shipment.status eq 'PREPARING'}"><c:set var="step" value="2" /></c:if>
      <c:if test="${shipment.status eq 'IN_TRANSIT' or order.status eq 'SHIPPED'}"><c:set var="step" value="3" /></c:if>
      <c:if test="${shipment.status eq 'DELIVERED' or order.status eq 'DELIVERED'}"><c:set var="step" value="4" /></c:if>

      <article class="om-row">
        <div>
          <a class="om-id" href="${pageContext.request.contextPath}/admin/orders?action=view&amp;id=${order.id}">Order #<c:out value="${order.id}" /></a>
          <span class="om-status ${order.status}"><c:out value="${order.status}" /></span>
          <div class="om-strong"><c:out value="${customerNames[order.userId]}" default="Unknown Customer" /></div>
          <div class="muted"><c:out value="${order.orderDate}" /></div>
        </div>

        <div>
          <div class="om-money"><fmt:formatNumber value="${order.totalAmount}" minFractionDigits="2" maxFractionDigits="2" /></div>
          <div class="muted">Payment: <c:out value="${paymentStatuses[order.id]}" default="Not Available" /></div>
          <div class="muted"><c:out value="${paymentMethods[order.id]}" default="Method unavailable" /></div>
        </div>

        <div>
          <c:choose>
            <c:when test="${order.status eq 'CANCELLED'}"><div class="muted">Order cancelled.</div></c:when>
            <c:otherwise>
              <ol class="om-track" aria-label="Delivery progress">
                <li class="${step ge 1 ? 'on' : ''} ${step gt 1 ? 'past' : ''}">Ordered</li>
                <li class="${step ge 2 ? 'on' : ''} ${step gt 2 ? 'past' : ''}">Preparing</li>
                <li class="${step ge 3 ? 'on' : ''} ${step gt 3 ? 'past' : ''}">In transit</li>
                <li class="${step ge 4 ? 'on' : ''}">Delivered</li>
              </ol>
            </c:otherwise>
          </c:choose>
          <div class="muted">
            <c:choose>
              <c:when test="${empty shipment}">Shipment not created</c:when>
              <c:otherwise>Shipment #<c:out value="${shipment.id}" />: <c:out value="${shipment.status}" /></c:otherwise>
            </c:choose>
          </div>
          <div class="muted">Delivery person:
            <c:choose>
              <c:when test="${empty shipment or empty shipment.deliveryUserId}">Not Assigned</c:when>
              <c:otherwise>
                <c:set var="deliveryNameFound" value="false" />
                <c:forEach var="deliveryPerson" items="${deliveryPeople}">
                  <c:if test="${deliveryPerson.id eq shipment.deliveryUserId}"><span class="om-strong"><c:out value="${deliveryPerson.username}" /></span><c:set var="deliveryNameFound" value="true" /></c:if>
                </c:forEach>
                <c:if test="${not deliveryNameFound}">Delivery User #<c:out value="${shipment.deliveryUserId}" /></c:if>
              </c:otherwise>
            </c:choose>
          </div>
        </div>

        <div class="om-actions">
          <c:choose>
            <c:when test="${order.status eq 'DELIVERED' or order.status eq 'CANCELLED'}"><div class="muted">This order is finalized.</div></c:when>
            <c:otherwise>
              <form action="${pageContext.request.contextPath}/admin/orders" method="post">
                <input type="hidden" name="action" value="updateStatus">
                <input type="hidden" name="orderId" value="${order.id}">
                <select class="form-select" name="status" aria-label="Update order status">
                  <option value="${order.status}" selected><c:out value="${order.status}" /></option>
                  <c:if test="${order.status eq 'PENDING'}"><option value="CANCELLED">CANCELLED</option></c:if>
                  <c:if test="${(order.status eq 'PAID' or (order.status eq 'PENDING' and paymentMethods[order.id] eq 'CASH_ON_DELIVERY')) and not empty shipment and shipment.status eq 'IN_TRANSIT'}"><option value="SHIPPED">SHIPPED</option></c:if>
                </select>
                <button type="submit" class="btn btn-line">Update</button>
              </form>
              <c:choose>
                <c:when test="${canAssignDelivery}">
                  <form action="${pageContext.request.contextPath}/admin/orders" method="post">
                    <input type="hidden" name="action" value="assignDelivery">
                    <input type="hidden" name="orderId" value="${order.id}">
                    <select name="deliveryUserId" class="form-select" aria-label="Select delivery person" required>
                      <option value="" selected disabled>Delivery person</option>
                      <c:forEach var="person" items="${deliveryPeople}"><option value="${person.id}"><c:out value="${person.username}" /></option></c:forEach>
                    </select>
                    <button class="btn btn-main" type="submit" ${empty deliveryPeople ? 'disabled' : ''}>
                      <c:choose><c:when test="${empty shipment}">Assign</c:when><c:otherwise>Change</c:otherwise></c:choose>
                    </button>
                  </form>
                  <c:if test="${empty deliveryPeople}"><div class="small text-danger">No active delivery employees available.</div></c:if>
                </c:when>
                <c:when test="${not empty shipment and (shipment.status eq 'IN_TRANSIT' or shipment.status eq 'DELIVERED')}"><div class="muted">Delivery assignment locked: shipment already started.</div></c:when>
                <c:otherwise><div class="muted">Assignment unavailable for this order's current payment/status.</div></c:otherwise>
              </c:choose>
            </c:otherwise>
          </c:choose>
        </div>
      </article>
    </c:forEach>
  </div>
</div>

<c:if test="${not empty selectedOrder}">
  <a class="om-shade" href="${pageContext.request.contextPath}/admin/orders" aria-label="Close order details"></a>
  <aside class="om-drawer" id="orderDetails" aria-labelledby="orderDetailsTitle">
    <div class="om-drawer-head">
      <h2 id="orderDetailsTitle">Order #<c:out value="${selectedOrder.id}" /></h2>
      <a class="btn btn-line" href="${pageContext.request.contextPath}/admin/orders">Close</a>
    </div>
    <dl class="om-facts">
      <dt>Customer</dt><dd><c:out value="${customerNames[selectedOrder.userId]}" default="Unknown Customer" /></dd>
      <dt>Date</dt><dd><c:out value="${selectedOrder.orderDate}" /></dd>
      <dt>Order status</dt><dd><span class="om-status ${selectedOrder.status}"><c:out value="${selectedOrder.status}" /></span></dd>
      <dt>Total</dt><dd class="om-strong"><fmt:formatNumber value="${selectedOrder.totalAmount}" minFractionDigits="2" maxFractionDigits="2" /></dd>
      <dt>Shipping address</dt><dd><c:out value="${selectedOrder.shippingAddress}" default="Not Available" /></dd>
    </dl>

    <h3>Delivery information</h3>
    <c:choose>
      <c:when test="${empty selectedShipment}"><div class="muted">No shipment has been created for this order yet.</div></c:when>
      <c:otherwise>
        <dl class="om-facts">
          <dt>Shipment ID</dt><dd>#<c:out value="${selectedShipment.id}" /></dd>
          <dt>Shipment status</dt><dd><c:out value="${selectedShipment.status}" /></dd>
          <dt>Delivery user ID</dt><dd><c:out value="${selectedShipment.deliveryUserId}" default="Not Assigned" /></dd>
          <dt>Tracking number</dt><dd><c:out value="${selectedShipment.trackingNumber}" default="Not Available" /></dd>
          <dt>Carrier</dt><dd><c:out value="${selectedShipment.carrier}" default="Not Available" /></dd>
        </dl>
      </c:otherwise>
    </c:choose>

    <h3>Order items</h3>
    <div class="table-responsive">
      <table class="table align-middle">
        <thead><tr><th>Product</th><th class="num">Qty</th><th class="num">Unit price</th><th class="num">Subtotal</th></tr></thead>
        <tbody>
          <c:if test="${empty selectedOrderItems}"><tr><td colspan="4" class="text-center py-4">No items found for this order.</td></tr></c:if>
          <c:forEach var="item" items="${selectedOrderItems}">
            <tr>
              <td><c:out value="${item.productName}" /></td>
              <td class="num"><c:out value="${item.quantity}" /></td>
              <td class="num"><fmt:formatNumber value="${item.price}" minFractionDigits="2" maxFractionDigits="2" /></td>
              <td class="num"><fmt:formatNumber value="${item.price * item.quantity}" minFractionDigits="2" maxFractionDigits="2" /></td>
            </tr>
          </c:forEach>
        </tbody>
      </table>
    </div>
  </aside>
</c:if>
</main>
<jsp:include page="/views/common/footer.jsp" />
</body>
</html>
