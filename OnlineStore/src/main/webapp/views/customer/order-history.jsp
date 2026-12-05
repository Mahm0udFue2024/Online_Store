<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>My Orders | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* ORDER HISTORY PAGE */

        .orders-page {
            max-width: 1280px;
            min-height: 65vh;
            margin: 0 auto;
            padding: 48px 40px;
        }

        /* PAGE HEADING */

        .orders-heading {
            margin-bottom: 40px;
        }

        .orders-eyebrow {
            display: inline-block;
            padding: 8px 16px;
            background: #fff0f3;
            color: #c9143b;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .orders-heading h1 {
            font-size: 34px;
            font-weight: 600;
            letter-spacing: -1px;
            color: #222222;
            margin-bottom: 12px;
        }

        .orders-heading p {
            color: #6a6a6a;
            font-size: 15px;
            margin: 0;
        }

        /* ORDER STATISTICS */

        .orders-stats {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 24px;
            margin-bottom: 48px;
        }

        .orders-stat-card {
            display: flex;
            align-items: flex-start;
            gap: 20px;
            padding: 24px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
        }

        .orders-stat-icon {
            width: 52px;
            height: 52px;
            display: grid;
            place-items: center;
            border-radius: 12px;
            background: #f7f7f7;
            color: #222222;
            flex-shrink: 0;
        }

        .orders-stat-icon svg {
            width: 25px;
            height: 25px;
        }

        .orders-stat-icon.pending {
            background: #fff3cd;
            color: #856404;
        }

        .orders-stat-icon.delivered {
            background: #e8f5ee;
            color: #146c43;
        }

        .orders-stat-label {
            color: #6a6a6a;
            font-size: 14px;
            margin-bottom: 8px;
        }

        .orders-stat-value {
            font-size: 32px;
            font-weight: 700;
            color: #222222;
            line-height: 1.2;
        }

        .orders-stat-description {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 8px;
        }

        /* SECTION TITLE */

        .orders-section-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 24px;
        }

        .orders-section-heading h2 {
            color: #222222;
            font-size: 24px;
            font-weight: 600;
            margin: 0;
        }

        .orders-count {
            color: #6a6a6a;
            font-size: 14px;
        }

        /* ORDER CARDS */

        .orders-list {
            display: grid;
            gap: 24px;
        }

        .orders-card {
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            overflow: hidden;
        }

        .orders-card-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
            padding: 24px;
            background: #f7f7f7;
            border-bottom: 1px solid #ebebeb;
        }

        .orders-card-identity {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .orders-card-icon {
            width: 48px;
            height: 48px;
            display: grid;
            place-items: center;
            border-radius: 10px;
            background: #ffffff;
            border: 1px solid #dddddd;
            flex-shrink: 0;
        }

        .orders-card-icon svg {
            width: 24px;
            height: 24px;
        }

        .orders-card-number {
            color: #222222;
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 5px;
        }

        .orders-card-date {
            color: #6a6a6a;
            font-size: 13px;
        }

        /* STATUS BADGES */

        .orders-status {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 14px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
        }

        .orders-status-dot {
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: currentColor;
        }

        .orders-status.pending {
            background: #fff3cd;
            color: #856404;
        }

        .orders-status.paid {
            background: #e8f5ee;
            color: #146c43;
        }

        .orders-status.shipped {
            background: #eaf2ff;
            color: #2457a7;
        }

        .orders-status.delivered {
            background: #e8f5ee;
            color: #146c43;
        }

        .orders-status.cancelled {
            background: #fff0f3;
            color: #c13515;
        }

        .orders-status.neutral {
            background: #eeeeee;
            color: #555555;
        }

        /* ORDER INFORMATION */

        .orders-card-body {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 24px;
            padding: 28px 24px;
        }

        .orders-info-label {
            font-size: 13px;
            color: #6a6a6a;
            margin-bottom: 10px;
        }

        .orders-info-value {
            color: #222222;
            font-size: 15px;
            font-weight: 600;
            overflow-wrap: anywhere;
        }

        .orders-amount {
            font-size: 24px;
            font-weight: 700;
            letter-spacing: -.5px;
        }

        /* CARD ACTIONS */

        .orders-card-footer {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            flex-wrap: wrap;
            gap: 12px;
            border-top: 1px solid #ebebeb;
            padding: 20px 24px;
        }

        .orders-button,
        .orders-button-primary {
            display: inline-flex;
            justify-content: center;
            align-items: center;
            gap: 10px;
            min-height: 44px;
            padding: 12px 22px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
        }

        .orders-button {
            color: #222222;
            background: #ffffff;
            border: 1px solid #222222;
        }

        .orders-button:hover {
            color: #222222;
            background: #f7f7f7;
        }

        .orders-button-primary {
            color: #ffffff;
            background: #e00b41;
            border: 1px solid #e00b41;
        }

        .orders-button-primary:hover {
            color: #ffffff;
            background: #c9143b;
            border-color: #c9143b;
        }

        /* SELECTED ORDER DETAILS */

        .orders-detail-panel {
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            padding: 32px;
            margin-bottom: 40px;
            scroll-margin-top: 110px;
            box-shadow: 0 2px 6px rgba(0,0,0,.04),
                        0 4px 8px rgba(0,0,0,.10);
        }

        .orders-detail-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 24px;
        }

        .orders-detail-heading h2 {
            font-size: 25px;
            font-weight: 600;
            margin: 0;
        }

        .orders-close-link {
            color: #222222;
            font-size: 14px;
            text-decoration: underline;
        }

        .orders-detail-grid {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 24px;
            margin-bottom: 32px;
        }

        .orders-detail-cell {
            padding: 20px;
            border-radius: 10px;
            background: #f7f7f7;
        }

        .orders-address-cell {
            grid-column: 1 / -1;
        }

        .orders-address-cell .orders-info-value {
            white-space: pre-line;
        }

        /* ORDERED PRODUCTS */

        .orders-items-heading {
            font-size: 21px;
            font-weight: 600;
            margin-bottom: 20px;
        }

        .orders-detail-item {
            display: flex;
            align-items: center;
            gap: 16px;
            padding: 20px 0;
            border-bottom: 1px solid #dddddd;
        }

        .orders-item-icon {
            width: 52px;
            height: 52px;
            display: grid;
            place-items: center;
            border-radius: 10px;
            background: #f7f7f7;
            flex-shrink: 0;
        }

        .orders-item-icon svg {
            width: 25px;
            height: 25px;
            color: #6a6a6a;
        }

        .orders-item-content {
            flex: 1;
            min-width: 0;
        }

        .orders-item-name {
            font-weight: 600;
            color: #222222;
            font-size: 15px;
            margin-bottom: 6px;
            overflow-wrap: anywhere;
        }

        .orders-item-meta {
            color: #6a6a6a;
            font-size: 13px;
        }

        .orders-item-total {
            font-size: 17px;
            font-weight: 600;
            color: #222222;
        }

        .orders-detail-total {
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            margin-top: 28px;
            font-size: 21px;
            font-weight: 700;
        }

        /* EMPTY STATE */

        .orders-empty {
            padding: 64px 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            text-align: center;
        }

        .orders-empty-icon {
            width: 90px;
            height: 90px;
            margin: 0 auto 24px;
            display: grid;
            place-items: center;
            background: #fff0f3;
            color: #ff385c;
            border-radius: 50%;
        }

        .orders-empty-icon svg {
            width: 40px;
            height: 40px;
        }

        .orders-empty h3 {
            font-size: 26px;
            font-weight: 600;
            margin-bottom: 14px;
        }

        .orders-empty p {
            color: #6a6a6a;
            font-size: 15px;
            margin-bottom: 24px;
        }

        /* CONTINUE SHOPPING */

        .orders-explore {
            margin-top: 48px;
            padding: 32px;
            border-radius: 14px;
            background: #f7f7f7;
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 24px;
        }

        .orders-explore h3 {
            font-size: 21px;
            font-weight: 600;
            margin-bottom: 10px;
        }

        .orders-explore p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 991px) {

            .orders-page {
                padding: 32px 24px;
            }

            .orders-stats {
                gap: 16px;
            }

            .orders-stat-card {
                flex-direction: column;
                gap: 16px;
                padding: 20px;
            }
        }

        @media (max-width: 743px) {

            .orders-page {
                padding: 24px 16px;
            }

            .orders-heading h1 {
                font-size: 28px;
            }

            .orders-stats {
                grid-template-columns: 1fr;
                margin-bottom: 32px;
            }

            .orders-stat-card {
                flex-direction: row;
            }

            .orders-card-body {
                grid-template-columns: 1fr;
                gap: 20px;
            }

            .orders-card-header,
            .orders-card-body,
            .orders-card-footer {
                padding: 20px;
            }

            .orders-card-footer a {
                flex: 1;
            }

            .orders-detail-grid {
                grid-template-columns: 1fr;
            }

            .orders-detail-panel {
                padding: 20px;
            }

            .orders-detail-item {
                flex-wrap: wrap;
            }

            .orders-explore {
                padding: 24px;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="orders-page">


    <%-- PAGE HEADING --%>

    <section class="orders-heading">

        <span class="orders-eyebrow">

            YOUR ACCOUNT

        </span>

        <h1>My orders</h1>

        <p>

            Manage your purchases, review payments
            and track your delivery status.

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


    <%-- ORDER STATISTICS --%>

    <section class="orders-stats">


        <%-- TOTAL ORDERS --%>

        <div class="orders-stat-card">

            <div class="orders-stat-icon">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <rect x="4" y="6"
                          width="16" height="15" rx="2"/>

                    <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                </svg>

            </div>

            <div>

                <div class="orders-stat-label">

                    Total orders

                </div>

                <div class="orders-stat-value">

                    <c:out value="${totalOrders}" default="0" />

                </div>

                <div class="orders-stat-description">

                    All your purchases

                </div>

            </div>

        </div>


        <%-- PENDING ORDERS --%>

        <div class="orders-stat-card">

            <div class="orders-stat-icon pending">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     aria-hidden="true">

                    <circle cx="12" cy="12" r="9"/>

                    <path d="M12 7v5l3 2"/>

                </svg>

            </div>

            <div>

                <div class="orders-stat-label">

                    Pending orders

                </div>

                <div class="orders-stat-value">

                    <c:out value="${pendingOrders}" default="0" />

                </div>

                <div class="orders-stat-description">

                    Awaiting processing

                </div>

            </div>

        </div>


        <%-- DELIVERED ORDERS --%>

        <div class="orders-stat-card">

            <div class="orders-stat-icon delivered">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <circle cx="12" cy="12" r="9"/>

                    <path d="m8 12 3 3 5-6"/>

                </svg>

            </div>

            <div>

                <div class="orders-stat-label">

                    Delivered orders

                </div>

                <div class="orders-stat-value">

                    <c:out value="${deliveredOrders}" default="0" />

                </div>

                <div class="orders-stat-description">

                    Successfully delivered

                </div>

            </div>

        </div>

    </section>


    <%-- SELECTED ORDER DETAILS --%>

    <c:if test="${not empty selectedOrder}">

        <section class="orders-detail-panel"
                 id="orderDetails">

            <div class="orders-detail-heading">

                <h2>

                    Order #<c:out value="${selectedOrder.id}" />

                </h2>

                <a href="${pageContext.request.contextPath}/orders"
                   class="orders-close-link">

                    Close details

                </a>

            </div>


            <%-- ORDER INFORMATION --%>

            <div class="orders-detail-grid">

                <div class="orders-detail-cell">

                    <div class="orders-info-label">

                        Order date

                    </div>

                    <div class="orders-info-value">

                        <c:out value="${selectedOrder.orderDate}" />

                    </div>

                </div>


                <div class="orders-detail-cell">

                    <div class="orders-info-label">

                        Order status

                    </div>

                    <div class="orders-info-value">

                        <c:out value="${selectedOrder.status}" />

                    </div>

                </div>


                <div class="orders-detail-cell orders-address-cell">

                    <div class="orders-info-label">

                        Shipping address

                    </div>

                    <div class="orders-info-value">

                        <c:out value="${selectedOrder.shippingAddress}"
                               default="Not Available" />

                    </div>

                </div>

            </div>


            <%-- ORDERED PRODUCTS --%>

            <h3 class="orders-items-heading">

                Ordered products

            </h3>

            <c:choose>

                <c:when test="${empty selectedOrderItems}">

                    <p class="text-muted">

                        No items found for this order.

                    </p>

                </c:when>

                <c:otherwise>

                    <c:forEach var="item"
                               items="${selectedOrderItems}">

                        <div class="orders-detail-item">

                            <div class="orders-item-icon">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.7"
                                     stroke-linecap="round"
                                     stroke-linejoin="round"
                                     aria-hidden="true">

                                    <path d="M4 7h16l1 14H3L4 7Z"/>

                                    <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                                </svg>

                            </div>


                            <div class="orders-item-content">

                                <div class="orders-item-name">

                                    <c:out value="${item.productName}" />

                                </div>

                                <div class="orders-item-meta">

                                    Quantity:

                                    <c:out value="${item.quantity}" />

                                    &middot;

                                    Unit price:

                                    <fmt:formatNumber
                                        value="${item.price}"
                                        minFractionDigits="2"
                                        maxFractionDigits="2" />

                                </div>

                            </div>


                            <div class="orders-item-total">

                                <fmt:formatNumber
                                    value="${item.price * item.quantity}"
                                    minFractionDigits="2"
                                    maxFractionDigits="2" />

                            </div>

                        </div>

                    </c:forEach>

                </c:otherwise>

            </c:choose>


            <%-- SELECTED ORDER TOTAL --%>

            <div class="orders-detail-total">

                <span>Total amount</span>

                <span>

                    <fmt:formatNumber
                        value="${selectedOrder.totalAmount}"
                        minFractionDigits="2"
                        maxFractionDigits="2" />

                </span>

            </div>

        </section>

    </c:if>


    <%-- ORDER HISTORY --%>

    <section>

        <div class="orders-section-heading">

            <h2>Order history</h2>

            <span class="orders-count">

                <c:out value="${totalOrders}" default="0" />

                orders

            </span>

        </div>


        <div class="orders-list">

            <c:choose>


                <%-- EMPTY ORDERS --%>

                <c:when test="${empty orders}">

                    <div class="orders-empty">

                        <div class="orders-empty-icon">

                            <svg viewBox="0 0 24 24"
                                 fill="none"
                                 stroke="currentColor"
                                 stroke-width="1.5"
                                 stroke-linecap="round"
                                 stroke-linejoin="round"
                                 aria-hidden="true">

                                <rect x="4" y="6"
                                      width="16" height="15" rx="2"/>

                                <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                            </svg>

                        </div>

                        <h3>No orders yet</h3>

                        <p>

                            Your purchases will appear here
                            once you place your first order.

                        </p>

                        <a href="${pageContext.request.contextPath}/products"
                           class="orders-button-primary">

                            Explore Products

                        </a>

                    </div>

                </c:when>


                <%-- ORDER CARDS --%>

                <c:otherwise>

                    <c:forEach var="order" items="${orders}">

                        <article class="orders-card">


                            <%-- ORDER HEADER --%>

                            <div class="orders-card-header">

                                <div class="orders-card-identity">

                                    <div class="orders-card-icon">

                                        <svg viewBox="0 0 24 24"
                                             fill="none"
                                             stroke="currentColor"
                                             stroke-width="1.7"
                                             stroke-linecap="round"
                                             stroke-linejoin="round"
                                             aria-hidden="true">

                                            <rect x="4" y="6"
                                                  width="16"
                                                  height="15" rx="2"/>

                                            <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                                        </svg>

                                    </div>


                                    <div>

                                        <div class="orders-card-number">

                                            Order #<c:out value="${order.id}" />

                                        </div>

                                        <div class="orders-card-date">

                                            <c:out value="${order.orderDate}" />

                                        </div>

                                    </div>

                                </div>


                                <%-- ORDER STATUS --%>

                                <c:choose>

                                    <c:when test="${order.status eq 'PENDING'}">

                                        <span class="orders-status pending">

                                            <span class="orders-status-dot"></span>

                                            Pending

                                        </span>

                                    </c:when>


                                    <c:when test="${order.status eq 'PAID'}">

                                        <span class="orders-status paid">

                                            <span class="orders-status-dot"></span>

                                            Paid

                                        </span>

                                    </c:when>


                                    <c:when test="${order.status eq 'SHIPPED'}">

                                        <span class="orders-status shipped">

                                            <span class="orders-status-dot"></span>

                                            Shipped

                                        </span>

                                    </c:when>


                                    <c:when test="${order.status eq 'DELIVERED'}">

                                        <span class="orders-status delivered">

                                            <span class="orders-status-dot"></span>

                                            Delivered

                                        </span>

                                    </c:when>


                                    <c:when test="${order.status eq 'CANCELLED'}">

                                        <span class="orders-status cancelled">

                                            <span class="orders-status-dot"></span>

                                            Cancelled

                                        </span>

                                    </c:when>


                                    <c:otherwise>

                                        <span class="orders-status neutral">

                                            <c:out value="${order.status}" />

                                        </span>

                                    </c:otherwise>

                                </c:choose>

                            </div>


                            <%-- ORDER INFORMATION --%>

                            <div class="orders-card-body">


                                <%-- TOTAL AMOUNT --%>

                                <div>

                                    <div class="orders-info-label">

                                        Total amount

                                    </div>

                                    <div class="orders-info-value orders-amount">

                                        <fmt:formatNumber
                                            value="${order.totalAmount}"
                                            minFractionDigits="2"
                                            maxFractionDigits="2" />

                                    </div>

                                </div>


                                <%-- PAYMENT STATUS --%>

                                <div>

                                    <div class="orders-info-label">

                                        Payment status

                                    </div>

                                    <div class="orders-info-value">

                                        <c:out value="${paymentStatuses[order.id]}"
                                               default="Not Available" />

                                    </div>

                                </div>


                                <%-- DELIVERY STATUS --%>

                                <div>

                                    <div class="orders-info-label">

                                        Shipment status

                                    </div>

                                    <div class="orders-info-value">

                                        <c:out value="${shipmentStatuses[order.id]}"
                                               default="Not Available" />

                                    </div>

                                </div>

                            </div>


                            <%-- ORDER ACTIONS --%>

                            <div class="orders-card-footer">

                                <a href="${pageContext.request.contextPath}/orders?action=view&id=${order.id}#orderDetails"
                                   class="orders-button">

                                    View Details

                                </a>


                                <c:if test="${order.status eq 'PENDING'
                                    and paymentMethods[order.id] eq 'CARD'
                                    and paymentStatuses[order.id] ne 'PAID'}">

                                    <a href="${pageContext.request.contextPath}/payment?orderId=${order.id}"
                                       class="orders-button-primary">

                                        Pay Now

                                    </a>

                                </c:if>

                            </div>

                        </article>

                    </c:forEach>

                </c:otherwise>

            </c:choose>

        </div>

    </section>


    <%-- CONTINUE SHOPPING --%>

    <section class="orders-explore">

        <div>

            <h3>Find your next favorite product.</h3>

            <p>

                Explore our collection and discover
                something you'll love.

            </p>

        </div>

        <a href="${pageContext.request.contextPath}/products"
           class="orders-button-primary">

            Continue Shopping

        </a>

    </section>

</main>


<jsp:include page="/views/common/footer.jsp" />

</body>
</html>