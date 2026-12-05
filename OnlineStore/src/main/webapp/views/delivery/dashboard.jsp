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
    <link rel="stylesheet" href="https://fonts.googleapis.com/css2?family=IBM+Plex+Sans:wght@400;500;600;700&amp;display=swap">
    <style>
/* Shared style for dashboard pages. Wrap page content in <main class="om">. */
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
.om [hidden] { display:none !important; }
.om-status.IN_TRANSIT { background:#ebe5fb; color:#5636a8; }
.om-status.PREPARING { background:#fdf0d5; color:var(--warn); }
.om-address { font-weight:600; }
</style>
</head>
<body>
<jsp:include page="/views/common/header.jsp" />
<main class="om">
<div class="container">

  <header class="om-top">
    <div>
      <h1>My deliveries</h1>
      <div class="muted">Welcome back, <c:out value="${sessionScope.loggedInUser.username}" /></div>
    </div>
    <dl class="om-stats">
      <div><dt>Assigned</dt><dd><c:out value="${totalAssignedShipments}" default="0" /></dd></div>
      <div><dt>In transit</dt><dd><c:out value="${inTransitCount}" default="0" /></dd></div>
      <div><dt>Delivered</dt><dd><c:out value="${deliveredCount}" default="0" /></dd></div>
    </dl>
  </header>

  <c:if test="${not empty param.message}"><div class="alert alert-success" role="status"><c:out value="${param.message}" /></div></c:if>
  <c:if test="${not empty param.error}"><div class="alert alert-danger" role="alert"><c:out value="${param.error}" /></div></c:if>

  <form class="om-filter" id="shipmentFilter">
    <input type="search" class="form-control" id="shipmentSearch" aria-label="Search shipments" placeholder="Search by order number, shipment number or address">
    <select class="form-select" id="shipmentStatus" aria-label="Shipment status">
      <option value="">All statuses</option>
      <option value="PREPARING">Preparing</option>
      <option value="IN_TRANSIT">In transit</option>
      <option value="DELIVERED">Delivered</option>
    </select>
    <button class="btn btn-main" type="submit">Search</button>
    <button class="btn btn-line" type="reset">Clear</button>
  </form>

  <div class="om-list" id="assigned-shipments">
    <c:if test="${empty shipments}">
      <div class="om-empty"><h2>No assigned shipments</h2><div class="muted">There are no shipments assigned to this delivery account.</div></div>
    </c:if>
    <c:forEach var="shipment" items="${shipments}">
      <c:set var="step" value="${shipment.status eq 'DELIVERED' ? 4 : (shipment.status eq 'IN_TRANSIT' ? 3 : (shipment.status eq 'PREPARING' ? 2 : 1))}" />
      <article class="om-row" data-order="${shipment.orderId}" data-shipment="${shipment.id}" data-status="<c:out value='${shipment.status}' />">
        <div>
          <a class="om-id" href="${pageContext.request.contextPath}/delivery/dashboard?action=view&amp;shipmentId=${shipment.id}">Order #<c:out value="${shipment.orderId}" /></a>
          <span class="om-status ${shipment.status}"><c:out value="${shipment.status}" /></span>
          <div class="muted">Shipment #<c:out value="${shipment.id}" /></div>
        </div>
        <div>
          <div class="om-address" dir="auto"><c:out value="${shippingAddresses[shipment.orderId]}" default="Address not available" /></div>
          <div class="muted">Est. delivery: <c:out value="${shipment.estimatedDelivery}" default="Not Set" /></div>
        </div>
        <div>
          <ol class="om-track" aria-label="Delivery progress">
            <li class="${step ge 1 ? 'on' : ''} ${step gt 1 ? 'past' : ''}">Ordered</li>
            <li class="${step ge 2 ? 'on' : ''} ${step gt 2 ? 'past' : ''}">Preparing</li>
            <li class="${step ge 3 ? 'on' : ''} ${step gt 3 ? 'past' : ''}">In transit</li>
            <li class="${step ge 4 ? 'on' : ''}">Delivered</li>
          </ol>
          <div class="muted">Tracking: <c:out value="${shipment.trackingNumber}" default="Not Available" /></div>
          <div class="muted">Carrier: <c:out value="${shipment.carrier}" default="Not Assigned" /></div>
        </div>
        <div class="om-actions">
          <c:choose>
            <c:when test="${shipment.status eq 'PREPARING'}">
              <form method="post" action="${pageContext.request.contextPath}/delivery/dashboard">
                <input type="hidden" name="action" value="updateStatus">
                <input type="hidden" name="shipmentId" value="${shipment.id}">
                <input type="hidden" name="status" value="IN_TRANSIT">
                <button type="submit" class="btn btn-main">Start delivery</button>
              </form>
            </c:when>
            <c:when test="${shipment.status eq 'IN_TRANSIT'}">
              <form method="post" action="${pageContext.request.contextPath}/delivery/dashboard">
                <input type="hidden" name="action" value="updateStatus">
                <input type="hidden" name="shipmentId" value="${shipment.id}">
                <input type="hidden" name="status" value="DELIVERED">
                <button type="submit" class="btn btn-main" onclick="return confirm('Confirm that the order has been delivered and any Cash on Delivery payment collected?');">Mark as delivered</button>
              </form>
            </c:when>
            <c:when test="${shipment.status eq 'DELIVERED'}"><div class="muted">Delivery completed</div></c:when>
            <c:otherwise><div class="muted">No available action for this shipment status.</div></c:otherwise>
          </c:choose>
        </div>
      </article>
    </c:forEach>
    <div class="om-empty" id="noMatch" hidden><h2>No matching shipments</h2><div class="muted">Try a different search or status.</div></div>
  </div>
</div>

<c:if test="${not empty selectedShipment}">
  <a class="om-shade" href="${pageContext.request.contextPath}/delivery/dashboard" aria-label="Close shipment details"></a>
  <aside class="om-drawer" id="shipment-details">
    <div class="om-drawer-head">
      <h2>Shipment #<c:out value="${selectedShipment.id}" /></h2>
      <a class="btn btn-line" href="${pageContext.request.contextPath}/delivery/dashboard">Close</a>
    </div>
    <dl class="om-facts">
      <dt>Order</dt><dd>#<c:out value="${selectedShipment.orderId}" /></dd>
      <dt>Status</dt><dd><c:out value="${selectedShipment.status}" /></dd>
      <dt>Tracking number</dt><dd><c:out value="${selectedShipment.trackingNumber}" default="Not Available" /></dd>
      <dt>Carrier</dt><dd><c:out value="${selectedShipment.carrier}" default="Not Available" /></dd>
      <dt>Shipped date</dt><dd><c:out value="${selectedShipment.shippedDate}" default="Not Available" /></dd>
      <dt>Est. delivery</dt><dd><c:out value="${selectedShipment.estimatedDelivery}" default="Not Set" /></dd>
      <dt>Shipping address</dt><dd dir="auto"><c:out value="${selectedShippingAddress}" default="Not Available" /></dd>
    </dl>
  </aside>
</c:if>
</main>
<script>
(function () {
  var form = document.getElementById('shipmentFilter');
  var search = document.getElementById('shipmentSearch');
  var status = document.getElementById('shipmentStatus');
  var rows = document.querySelectorAll('#assigned-shipments .om-row');
  function apply() {
    var q = search.value.trim().toLowerCase().replace(/^#/, '');
    var shown = 0;
    rows.forEach(function (row) {
      var text = [row.dataset.order, row.dataset.shipment, row.querySelector('.om-address').textContent].join(' ').toLowerCase();
      var match = text.indexOf(q) !== -1 && (!status.value || row.dataset.status === status.value);
      row.hidden = !match;
      if (match) shown++;
    });
    document.getElementById('noMatch').hidden = shown > 0 || rows.length === 0;
  }
  form.addEventListener('submit', function (e) { e.preventDefault(); apply(); });
  form.addEventListener('reset', function () { setTimeout(apply, 0); });
  search.addEventListener('input', apply);
  status.addEventListener('change', apply);
})();
</script>
<jsp:include page="/views/common/footer.jsp" />
</body>
</html>
