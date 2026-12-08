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

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* ORDER MANAGEMENT DESIGN */

        .om-page {
            max-width: 1440px;
            min-height: 75vh;
            margin: 0 auto;
            padding: 48px 40px;
            color: #222222;
        }

        .om-page h1,
        .om-page h2,
        .om-page h3,
        .om-page label,
        .om-page button,
        .om-page th,
        .om-page select,
        .om-page input {
            text-transform: none;
            letter-spacing: normal;
        }

        /* NAVIGATION */

        .om-back {
            display: inline-block;
            color: #222222;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 28px;
            text-decoration: none;
        }

        .om-back:hover {
            color: #222222;
            text-decoration: underline;
        }

        .om-navigation {
            display: flex;
            align-items: center;
            gap: 28px;
            border-bottom: 1px solid #dddddd;
            margin-bottom: 36px;
            overflow-x: auto;
        }

        .om-nav-link {
            padding: 14px 0;
            color: #6a6a6a;
            font-size: 14px;
            font-weight: 500;
            white-space: nowrap;
            text-decoration: none;
            border-bottom: 2px solid transparent;
        }

        .om-nav-link:hover {
            color: #222222;
        }

        .om-nav-link.active {
            color: #222222;
            font-weight: 600;
            border-bottom-color: #222222;
        }

        /* PAGE HEADING */

        .om-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 36px;
        }

        .om-eyebrow {
            display: inline-block;
            padding: 7px 14px;
            background: #fff0f3;
            color: #c9143b;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .om-heading h1 {
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            margin-bottom: 10px;
        }

        .om-heading p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        /* STATISTICS */

        .om-stats {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 24px;
            margin-bottom: 36px;
        }

        .om-stat-card {
            display: flex;
            align-items: flex-start;
            gap: 18px;
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
        }

        .om-stat-icon {
            width: 48px;
            height: 48px;
            display: grid;
            place-items: center;
            background: #fff0f3;
            color: #c9143b;
            border-radius: 10px;
            flex-shrink: 0;
        }

        .om-stat-icon.pending {
            background: #fff3cd;
            color: #856404;
        }

        .om-stat-icon.delivered {
            background: #e8f5ee;
            color: #146c43;
        }

        .om-stat-icon svg {
            width: 24px;
            height: 24px;
        }

        .om-stat-label {
            color: #6a6a6a;
            font-size: 13px;
            margin-bottom: 8px;
        }

        .om-stat-value {
            font-size: 32px;
            font-weight: 700;
            line-height: 1.2;
        }

        .om-stat-caption {
            font-size: 12px;
            color: #6a6a6a;
            margin-top: 8px;
        }

        /* SEARCH PANEL */

        .om-filter-panel {
            border: 1px solid #dddddd;
            border-radius: 14px;
            padding: 24px;
            background: #ffffff;
            margin-bottom: 32px;
        }

        .om-filter-panel h2 {
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 20px;
        }

        .om-filter-form {
            display: grid;
            grid-template-columns: minmax(0, 1fr) 220px auto auto;
            gap: 12px;
            align-items: center;
        }

        .om-search-wrapper {
            position: relative;
        }

        .om-search-wrapper svg {
            position: absolute;
            top: 50%;
            left: 15px;
            transform: translateY(-50%);
            width: 18px;
            height: 18px;
            color: #6a6a6a;
        }

        .om-search {
            width: 100%;
            min-height: 46px;
            padding: 12px 16px 12px 44px;
            border: 1px solid #dddddd;
            border-radius: 999px;
            background: #ffffff;
            color: #222222;
            font-size: 14px;
        }

        .om-select {
            width: 100%;
            min-height: 46px;
            padding: 10px 14px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 13px;
        }

        .om-search:focus,
        .om-select:focus {
            outline: 1px solid #222222;
            border-color: #222222;
        }

        /* BUTTONS */

        .om-primary-button,
        .om-secondary-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 8px;
            min-height: 44px;
            padding: 10px 18px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
            white-space: nowrap;
        }

        .om-primary-button {
            background: #e00b41;
            border: 1px solid #e00b41;
            color: #ffffff;
        }

        .om-primary-button:hover {
            background: #c9143b;
            border-color: #c9143b;
            color: #ffffff;
        }

        .om-primary-button:disabled {
            background: #eeeeee;
            border-color: #eeeeee;
            color: #929292;
            cursor: not-allowed;
        }

        .om-secondary-button {
            background: #ffffff;
            border: 1px solid #222222;
            color: #222222;
        }

        .om-secondary-button:hover {
            background: #f7f7f7;
            color: #222222;
        }

        /* ORDERS SECTION */

        .om-section-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 24px;
        }

        .om-section-heading h2 {
            font-size: 24px;
            font-weight: 600;
            margin: 0;
        }

        .om-section-count {
            color: #6a6a6a;
            font-size: 13px;
        }

        .om-list {
            display: grid;
            gap: 24px;
        }

        /* ORDER CARD */

        .om-card {
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            overflow: hidden;
        }

        .om-card-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
            padding: 22px 24px;
            background: #f7f7f7;
            border-bottom: 1px solid #ebebeb;
        }

        .om-card-identity {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .om-order-icon {
            width: 48px;
            height: 48px;
            display: grid;
            place-items: center;
            border: 1px solid #dddddd;
            border-radius: 10px;
            background: #ffffff;
            color: #222222;
            flex-shrink: 0;
        }

        .om-order-icon svg {
            width: 24px;
            height: 24px;
        }

        .om-order-id {
            display: inline-block;
            color: #222222;
            font-size: 18px;
            font-weight: 600;
            text-decoration: none;
            margin-bottom: 5px;
        }

        .om-order-id:hover {
            color: #c9143b;
            text-decoration: underline;
        }

        .om-order-date {
            color: #6a6a6a;
            font-size: 12px;
        }

        /* ORDER STATUS BADGES */

        .om-status {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 8px 14px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            background: #eeeeee;
            color: #555555;
        }

        .om-status::before {
            content: "";
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: currentColor;
        }

        .om-status.PENDING {
            background: #fff3cd;
            color: #856404;
        }

        .om-status.PAID {
            background: #e8f5ee;
            color: #146c43;
        }

        .om-status.SHIPPED {
            background: #eaf2ff;
            color: #2457a7;
        }

        .om-status.DELIVERED {
            background: #e8f5ee;
            color: #146c43;
        }

        .om-status.CANCELLED {
            background: #fff0f3;
            color: #c13515;
        }

        /* ORDER INFORMATION */

        .om-card-body {
            display: grid;
            grid-template-columns: minmax(0, 1fr)
                                   minmax(0, 1fr)
                                   minmax(0, 1.5fr);
            gap: 28px;
            padding: 28px 24px;
        }

        .om-info-block {
            min-width: 0;
            overflow-wrap: anywhere;
        }

        .om-info-label {
            color: #6a6a6a;
            font-size: 12px;
            margin-bottom: 10px;
        }

        .om-info-value {
            color: #222222;
            font-size: 15px;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .om-money {
            font-size: 26px;
            font-weight: 700;
            letter-spacing: -.5px;
            margin-bottom: 10px;
        }

        .om-muted {
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.6;
            margin-bottom: 5px;
        }

        /* DELIVERY TIMELINE */

        .om-track {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            list-style: none;
            padding: 0;
            margin: 14px 0 20px;
        }

        .om-track li {
            position: relative;
            padding-top: 24px;
            font-size: 11px;
            color: #929292;
        }

        .om-track li::before {
            content: "";
            position: absolute;
            top: 6px;
            left: 0;
            right: 0;
            height: 3px;
            background: #dddddd;
        }

        .om-track li:last-child::before {
            right: calc(100% - 14px);
        }

        .om-track li::after {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            width: 15px;
            height: 15px;
            border: 2px solid #b0b0b0;
            border-radius: 50%;
            background: #ffffff;
        }

        .om-track li.on {
            color: #222222;
            font-weight: 600;
        }

        .om-track li.on::after {
            background: #ff385c;
            border-color: #ff385c;
        }

        .om-track li.past::before {
            background: #ff385c;
        }

        .om-delivery-person {
            padding: 12px 14px;
            background: #f7f7f7;
            border-radius: 8px;
            font-size: 12px;
            color: #6a6a6a;
            margin-top: 14px;
        }

        .om-delivery-person strong {
            color: #222222;
        }

        /* ORDER ACTIONS */

        .om-card-footer {
            padding: 24px;
            border-top: 1px solid #ebebeb;
        }

        .om-actions-grid {
            display: grid;
            grid-template-columns: minmax(0, 1fr)
                                   minmax(0, 1fr)
                                   auto;
            gap: 20px;
            align-items: end;
        }

        .om-action-label {
            display: block;
            color: #6a6a6a;
            font-size: 12px;
            font-weight: 500;
            margin-bottom: 10px;
        }

        .om-action-form {
            display: flex;
            align-items: center;
            gap: 10px;
            margin: 0;
        }

        .om-action-form .om-select {
            min-width: 0;
            flex: 1;
        }

        .om-action-form button {
            flex-shrink: 0;
        }

        .om-finalized {
            padding: 14px 16px;
            background: #f7f7f7;
            color: #6a6a6a;
            border-radius: 8px;
            font-size: 13px;
        }

        .om-assignment-note {
            font-size: 12px;
            color: #6a6a6a;
            line-height: 1.6;
            margin-top: 10px;
        }

        .om-assignment-error {
            font-size: 12px;
            color: #c13515;
            margin-top: 10px;
        }

        /* EMPTY STATE */

        .om-empty {
            padding: 64px 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            text-align: center;
        }

        .om-empty-icon {
            display: grid;
            place-items: center;
            width: 80px;
            height: 80px;
            border-radius: 50%;
            margin: 0 auto 24px;
            background: #fff0f3;
            color: #ff385c;
        }

        .om-empty-icon svg {
            width: 36px;
            height: 36px;
        }

        .om-empty h3 {
            font-size: 24px;
            font-weight: 600;
            margin-bottom: 12px;
        }

        .om-empty p {
            font-size: 14px;
            color: #6a6a6a;
            margin-bottom: 20px;
        }

        /* ORDER DETAILS DRAWER */

        .om-shade {
            position: fixed;
            inset: 0;
            background: rgba(0, 0, 0, .45);
            z-index: 1040;
        }

        .om-drawer {
            position: fixed;
            top: 0;
            bottom: 0;
            right: 0;
            width: min(600px, 100%);
            overflow-y: auto;
            background: #ffffff;
            z-index: 1050;
            box-shadow: -12px 0 32px rgba(0,0,0,.12);
        }

        .om-drawer-header {
            position: sticky;
            top: 0;
            z-index: 2;
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            padding: 24px 28px;
            background: #ffffff;
            border-bottom: 1px solid #dddddd;
        }

        .om-drawer-header h2 {
            font-size: 24px;
            font-weight: 600;
            margin: 0;
        }

        .om-drawer-close {
            width: 38px;
            height: 38px;
            display: grid;
            place-items: center;
            border: 1px solid #dddddd;
            border-radius: 50%;
            color: #222222;
            font-size: 22px;
            text-decoration: none;
        }

        .om-drawer-close:hover {
            background: #f7f7f7;
            color: #222222;
        }

        .om-drawer-content {
            padding: 28px;
        }

        .om-drawer-section {
            padding-bottom: 28px;
            margin-bottom: 28px;
            border-bottom: 1px solid #dddddd;
        }

        .om-drawer-section h3 {
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 22px;
        }

        .om-facts {
            display: grid;
            grid-template-columns: 130px minmax(0, 1fr);
            align-items: start;
            gap: 18px 16px;
            font-size: 14px;
            margin: 0;
        }

        .om-facts dt {
            color: #6a6a6a;
            font-weight: 400;
        }

        .om-facts dd {
            color: #222222;
            font-weight: 500;
            margin: 0;
            overflow-wrap: anywhere;
        }

        .om-drawer-table {
            width: 100%;
            border-collapse: collapse;
            font-size: 13px;
        }

        .om-drawer-table th {
            padding: 12px;
            background: #f7f7f7;
            color: #6a6a6a;
            text-align: left;
            white-space: nowrap;
            font-weight: 600;
        }

        .om-drawer-table td {
            padding: 16px 12px;
            border-bottom: 1px solid #ebebeb;
        }

        .om-drawer-table .num {
            text-align: right;
            white-space: nowrap;
        }

        .om-drawer-total {
            display: flex;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            padding: 24px 0;
            font-size: 21px;
            font-weight: 700;
        }

        .om-page:has(.om-drawer) {
            isolation: auto;
        }

        body:has(.om-drawer) {
            overflow: hidden;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 1100px) {

            .om-card-body {
                grid-template-columns: 1fr 1fr;
            }

            .om-shipment-block {
                grid-column: 1 / -1;
            }

            .om-actions-grid {
                grid-template-columns: 1fr 1fr;
            }

            .om-details-action {
                grid-column: 1 / -1;
            }
        }

        @media (max-width: 991px) {

            .om-page {
                padding: 32px 24px;
            }

            .om-stats {
                gap: 16px;
            }

            .om-stat-card {
                flex-direction: column;
                padding: 20px;
                gap: 14px;
            }

            .om-filter-form {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 743px) {

            .om-page {
                padding: 24px 16px;
            }

            .om-heading h1 {
                font-size: 27px;
            }

            .om-stats {
                grid-template-columns: 1fr;
            }

            .om-stat-card {
                flex-direction: row;
            }

            .om-filter-form,
            .om-card-body,
            .om-actions-grid {
                grid-template-columns: 1fr;
            }

            .om-card-header,
            .om-card-body,
            .om-card-footer {
                padding: 20px;
            }

            .om-filter-panel {
                padding: 20px;
            }

            .om-details-action a {
                width: 100%;
            }

            .om-drawer-header,
            .om-drawer-content {
                padding: 20px;
            }

            .om-facts {
                grid-template-columns: 110px minmax(0, 1fr);
                gap: 14px;
                font-size: 13px;
            }

            .om-track li {
                font-size: 10px;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="om-page">


    <%-- BACK TO DASHBOARD --%>

    <a href="${pageContext.request.contextPath}/admin/dashboard"
       class="om-back">

        &larr; Back to Dashboard

    </a>


    <%-- MANAGEMENT NAVIGATION --%>

    <nav class="om-navigation"
         aria-label="Store management">

        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="om-nav-link">

            Overview

        </a>

        <a href="${pageContext.request.contextPath}/admin/products"
           class="om-nav-link">

            Products

        </a>

<a href="${pageContext.request.contextPath}/admin/categories"
           class="om-nav-link">

            Categories

        </a>

        <a href="${pageContext.request.contextPath}/admin/inventory"
           class="om-nav-link">

            Inventory

        </a>

        <a href="${pageContext.request.contextPath}/admin/orders"
           class="om-nav-link active"
           aria-current="page">

            Orders

        </a>

        <a href="${pageContext.request.contextPath}/admin/users"
           class="om-nav-link">

            Users

        </a>

    </nav>


    <%-- PAGE HEADING --%>

    <section class="om-heading">

        <div>

            <span class="om-eyebrow">

                STORE MANAGEMENT

            </span>

            <h1>Order management</h1>

            <p>

                Manage customer orders, payments
                and delivery assignments.

            </p>

        </div>

    </section>


    <%-- FEEDBACK MESSAGES --%>

    <c:if test="${not empty param.message}">

        <div class="alert alert-success" role="status">

            <c:out value="${param.message}" />

        </div>

    </c:if>

    <c:if test="${not empty param.error}">

        <div class="alert alert-danger" role="alert">

            <c:out value="${param.error}" />

        </div>

    </c:if>


    <%-- ORDER STATISTICS --%>

    <section class="om-stats">


        <%-- TOTAL ORDERS --%>

        <article class="om-stat-card">

            <div class="om-stat-icon">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <rect x="4" y="6"
                          width="16" height="15" rx="2"/>

                    <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                </svg>

            </div>

            <div>

                <div class="om-stat-label">
                    Total orders
                </div>

                <div class="om-stat-value">

                    <c:out value="${totalOrders}" default="0" />

                </div>

                <div class="om-stat-caption">
                    All customer orders
                </div>

            </div>

        </article>


        <%-- PENDING ORDERS --%>

        <article class="om-stat-card">

            <div class="om-stat-icon pending">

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

                <div class="om-stat-label">
                    Pending orders
                </div>

                <div class="om-stat-value">

                    <c:out value="${pendingOrders}" default="0" />

                </div>

                <div class="om-stat-caption">
                    Awaiting processing
                </div>

            </div>

        </article>


        <%-- DELIVERED ORDERS --%>

        <article class="om-stat-card">

            <div class="om-stat-icon delivered">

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

                <div class="om-stat-label">
                    Delivered orders
                </div>

                <div class="om-stat-value">

                    <c:out value="${deliveredOrders}" default="0" />

                </div>

                <div class="om-stat-caption">
                    Successfully delivered
                </div>

            </div>

        </article>

    </section>


    <%-- SEARCH AND FILTER --%>

    <section class="om-filter-panel">

        <h2>Find orders</h2>

        <form action="${pageContext.request.contextPath}/admin/orders"
              method="get"
              class="om-filter-form">

            <div class="om-search-wrapper">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     aria-hidden="true">

                    <circle cx="11" cy="11" r="7"/>

                    <path d="m16 16 4 4"/>

                </svg>

                <input type="number"
                       min="1"
                       step="1"
                       name="search"
                       class="om-search"
                       placeholder="Search by order number"
                       aria-label="Order number"
                       value="<c:out value='${param.search}' />">

            </div>


            <select name="status"
                    class="om-select"
                    aria-label="Filter order status">

                <option value="">All statuses</option>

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


            <button type="submit"
                    class="om-primary-button">

                Search

            </button>


            <a href="${pageContext.request.contextPath}/admin/orders"
               class="om-secondary-button">

                Clear

            </a>

        </form>

    </section>


    <%-- ORDERS LIST --%>

    <section>

        <div class="om-section-heading">

            <h2>Customer orders</h2>

            <span class="om-section-count">

                Showing

                <c:out value="${empty orders ? 0 : orders.size()}" />

                orders

            </span>

        </div>


        <div class="om-list">


            <%-- EMPTY STATE --%>

            <c:if test="${empty orders}">

                <div class="om-empty">

                    <div class="om-empty-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.6"
                             aria-hidden="true">

                            <rect x="4" y="6"
                                  width="16" height="15" rx="2"/>

                            <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                        </svg>

                    </div>

                    <h3>No orders found</h3>

                    <p>
                        Try a different order number or status.
                    </p>

                    <a href="${pageContext.request.contextPath}/admin/orders"
                       class="om-secondary-button">

                        View All Orders

                    </a>

                </div>

            </c:if>


            <%-- ORDER CARDS --%>

            <c:forEach var="order" items="${orders}">


                <%-- ORIGINAL DELIVERY CONDITIONS --%>

                <c:set var="shipment"
                       value="${orderShipments[order.id]}" />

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


                <%-- DELIVERY PROGRESS --%>

                <c:set var="step" value="1" />

                <c:if test="${shipment.status eq 'PREPARING'}">

                    <c:set var="step" value="2" />

                </c:if>

                <c:if test="${shipment.status eq 'IN_TRANSIT'
                    or order.status eq 'SHIPPED'}">

                    <c:set var="step" value="3" />

                </c:if>

                <c:if test="${shipment.status eq 'DELIVERED'
                    or order.status eq 'DELIVERED'}">

                    <c:set var="step" value="4" />

                </c:if>


                <article class="om-card">


                    <%-- ORDER HEADER --%>

                    <div class="om-card-header">

                        <div class="om-card-identity">

                            <div class="om-order-icon">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.7"
                                     aria-hidden="true">

                                    <rect x="4" y="6"
                                          width="16" height="15"
                                          rx="2"/>

                                    <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                                </svg>

                            </div>

                            <div>

                                <a class="om-order-id"
                                   href="${pageContext.request.contextPath}/admin/orders?action=view&amp;id=${order.id}">

                                    Order #<c:out value="${order.id}" />

                                </a>

                                <div class="om-order-date">

                                    <c:out value="${order.orderDate}" />

                                </div>

                            </div>

                        </div>


                        <span class="om-status <c:out value='${order.status}' />">

                            <c:out value="${order.status}" />

                        </span>

                    </div>


                    <%-- ORDER INFORMATION --%>

                    <div class="om-card-body">


                        <%-- CUSTOMER --%>

                        <div class="om-info-block">

                            <div class="om-info-label">

                                Customer

                            </div>

                            <div class="om-info-value">

                                <c:out value="${customerNames[order.userId]}"
                                       default="Unknown Customer" />

                            </div>

                            <div class="om-muted">

                                Customer ID:

                                <c:out value="${order.userId}" />

                            </div>

                        </div>


                        <%-- PAYMENT --%>

                        <div class="om-info-block">

                            <div class="om-info-label">

                                Total amount

                            </div>

                            <div class="om-money">

                                <fmt:formatNumber
                                    value="${order.totalAmount}"
                                    minFractionDigits="2"
                                    maxFractionDigits="2" />

                            </div>

                            <div class="om-muted">

                                Payment status:

                                <strong>

                                    <c:out value="${paymentStatuses[order.id]}"
                                           default="Not Available" />

                                </strong>

                            </div>

                            <div class="om-muted">

                                <c:choose>

                                    <c:when test="${paymentMethods[order.id] eq 'CARD'}">

                                        Card (Demo)

                                    </c:when>

                                    <c:when test="${paymentMethods[order.id] eq 'CASH_ON_DELIVERY'}">

                                        Cash on Delivery

                                    </c:when>

                                    <c:otherwise>

                                        <c:out value="${paymentMethods[order.id]}"
                                               default="Method unavailable" />

                                    </c:otherwise>

                                </c:choose>

                            </div>

                        </div>


                        <%-- SHIPMENT TRACKING --%>

                        <div class="om-info-block om-shipment-block">

                            <div class="om-info-label">

                                Delivery progress

                            </div>

                            <c:choose>

                                <c:when test="${order.status eq 'CANCELLED'}">

                                    <div class="om-muted">

                                        Order cancelled.

                                    </div>

                                </c:when>


                                <c:otherwise>

                                    <ol class="om-track"
                                        aria-label="Delivery progress">

                                        <li class="${step ge 1 ? 'on' : ''} ${step gt 1 ? 'past' : ''}">

                                            Ordered

                                        </li>

                                        <li class="${step ge 2 ? 'on' : ''} ${step gt 2 ? 'past' : ''}">

                                            Preparing

                                        </li>

                                        <li class="${step ge 3 ? 'on' : ''} ${step gt 3 ? 'past' : ''}">

                                            In transit

                                        </li>

                                        <li class="${step ge 4 ? 'on' : ''}">

                                            Delivered

                                        </li>

                                    </ol>

                                </c:otherwise>

                            </c:choose>


                            <%-- SHIPMENT STATUS --%>

                            <div class="om-muted">

                                <c:choose>

                                    <c:when test="${empty shipment}">

                                        Shipment not created

                                    </c:when>

                                    <c:otherwise>

                                        Shipment #

                                        <c:out value="${shipment.id}" />

                                        :

                                        <c:out value="${shipment.status}" />

                                    </c:otherwise>

                                </c:choose>

                            </div>


                            <%-- DELIVERY PERSON --%>

                            <div class="om-delivery-person">

                                Delivery person:

                                <c:choose>

                                    <c:when test="${empty shipment
                                        or empty shipment.deliveryUserId}">

                                        <strong>Not Assigned</strong>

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

                                            Delivery User #

                                            <c:out value="${shipment.deliveryUserId}" />

                                        </c:if>

                                    </c:otherwise>

                                </c:choose>

                            </div>

                        </div>

                    </div>


                    <%-- ORDER MANAGEMENT ACTIONS --%>

                    <div class="om-card-footer">

                        <c:choose>


                            <%-- FINALIZED ORDERS --%>

                            <c:when test="${order.status eq 'DELIVERED'
                                or order.status eq 'CANCELLED'}">

                                <div class="d-flex flex-wrap align-items-center
                                            justify-content-between gap-3">

                                    <div class="om-finalized">

                                        This order is finalized.

                                    </div>

                                    <a href="${pageContext.request.contextPath}/admin/orders?action=view&amp;id=${order.id}"
                                       class="om-secondary-button">

                                        View Details

                                    </a>

                                </div>

                            </c:when>


                            <%-- ACTIVE ORDERS --%>

                            <c:otherwise>

                                <div class="om-actions-grid">


                                    <%-- UPDATE ORDER STATUS --%>

                                    <div>

                                        <span class="om-action-label">

                                            Order status

                                        </span>

                                        <form action="${pageContext.request.contextPath}/admin/orders"
                                              method="post"
                                              class="om-action-form"
                                              onsubmit="return confirmOrderStatus(this);">

                                            <input type="hidden"
                                                   name="action"
                                                   value="updateStatus">

                                            <input type="hidden"
                                                   name="orderId"
                                                   value="${order.id}">


                                            <select name="status"
                                                    class="om-select"
                                                    aria-label="Update order status">

                                                <option value="${order.status}"
                                                        selected>

                                                    <c:out value="${order.status}" />

                                                </option>


                                                <c:if test="${order.status eq 'PENDING'}">

                                                    <option value="CANCELLED">

                                                        CANCELLED

                                                    </option>

                                                </c:if>


                                                <c:if test="${(order.status eq 'PAID'
                                                    or (order.status eq 'PENDING'
                                                    and paymentMethods[order.id] eq 'CASH_ON_DELIVERY'))
                                                    and not empty shipment
                                                    and shipment.status eq 'IN_TRANSIT'}">

                                                    <option value="SHIPPED">

                                                        SHIPPED

                                                    </option>

                                                </c:if>

                                            </select>


                                            <button type="submit"
                                                    class="om-secondary-button">

                                                Update

                                            </button>

                                        </form>

                                    </div>


                                    <%-- DELIVERY ASSIGNMENT --%>

                                    <div>

                                        <span class="om-action-label">

                                            Delivery assignment

                                        </span>

                                        <c:choose>


                                            <%-- ASSIGN DELIVERY --%>

                                            <c:when test="${canAssignDelivery}">

                                                <form action="${pageContext.request.contextPath}/admin/orders"
                                                      method="post"
                                                      class="om-action-form">

                                                    <input type="hidden"
                                                           name="action"
                                                           value="assignDelivery">

                                                    <input type="hidden"
                                                           name="orderId"
                                                           value="${order.id}">


                                                    <select name="deliveryUserId"
                                                            class="om-select"
                                                            aria-label="Select delivery person"
                                                            required>

                                                        <option value=""
                                                                selected
                                                                disabled>

                                                            Delivery person

                                                        </option>


                                                        <c:forEach var="person"
                                                                   items="${deliveryPeople}">

                                                            <option value="${person.id}">

                                                                <c:out value="${person.username}" />

                                                            </option>

                                                        </c:forEach>

                                                    </select>


                                                    <button type="submit"
                                                            class="om-primary-button"
                                                            ${empty deliveryPeople ? 'disabled' : ''}>

                                                        <c:choose>

                                                            <c:when test="${empty shipment}">

                                                                Assign

                                                            </c:when>

                                                            <c:otherwise>

                                                                Change

                                                            </c:otherwise>

                                                        </c:choose>

                                                    </button>

                                                </form>


                                                <c:if test="${empty deliveryPeople}">

                                                    <div class="om-assignment-error">

                                                        No active delivery employees available.

                                                    </div>

                                                </c:if>

                                            </c:when>


                                            <%-- LOCKED DELIVERY --%>

                                            <c:when test="${not empty shipment
                                                and (shipment.status eq 'IN_TRANSIT'
                                                or shipment.status eq 'DELIVERED')}">

                                                <div class="om-finalized">

                                                    Delivery assignment locked.
                                                    Shipment already started.

                                                </div>

                                            </c:when>


                                            <%-- ASSIGNMENT UNAVAILABLE --%>

                                            <c:otherwise>

                                                <div class="om-finalized">

                                                    Assignment unavailable for
                                                    this order's current payment
                                                    or status.

                                                </div>

                                            </c:otherwise>

                                        </c:choose>

                                    </div>


                                    <%-- VIEW DETAILS --%>

                                    <div class="om-details-action">

                                        <a href="${pageContext.request.contextPath}/admin/orders?action=view&amp;id=${order.id}"
                                           class="om-secondary-button">

                                            View Details &rarr;

                                        </a>

                                    </div>

                                </div>

                            </c:otherwise>

                        </c:choose>

                    </div>

                </article>

            </c:forEach>

        </div>

    </section>


    <%-- ORDER DETAILS DRAWER --%>

    <c:if test="${not empty selectedOrder}">


        <%-- BACKDROP --%>

        <a href="${pageContext.request.contextPath}/admin/orders"
           class="om-shade"
           aria-label="Close order details">

        </a>


        <aside class="om-drawer"
               id="orderDetails"
               aria-labelledby="orderDetailsTitle">


            <%-- DRAWER HEADER --%>

            <header class="om-drawer-header">

                <h2 id="orderDetailsTitle">

                    Order #<c:out value="${selectedOrder.id}" />

                </h2>

                <a href="${pageContext.request.contextPath}/admin/orders"
                   class="om-drawer-close"
                   id="closeOrderDetails"
                   aria-label="Close order details">

                    &times;

                </a>

            </header>


            <div class="om-drawer-content">


                <%-- CUSTOMER INFORMATION --%>

                <section class="om-drawer-section">

                    <h3>Order information</h3>

                    <dl class="om-facts">

                        <dt>Customer</dt>

                        <dd>

                            <c:out value="${customerNames[selectedOrder.userId]}"
                                   default="Unknown Customer" />

                        </dd>


                        <dt>Order date</dt>

                        <dd>

                            <c:out value="${selectedOrder.orderDate}" />

                        </dd>


                        <dt>Order status</dt>

                        <dd>

                            <span class="om-status <c:out value='${selectedOrder.status}' />">

                                <c:out value="${selectedOrder.status}" />

                            </span>

                        </dd>


                        <dt>Total amount</dt>

                        <dd>

                            <fmt:formatNumber
                                value="${selectedOrder.totalAmount}"
                                minFractionDigits="2"
                                maxFractionDigits="2" />

                        </dd>


                        <dt>Shipping address</dt>

                        <dd>

                            <c:out value="${selectedOrder.shippingAddress}"
                                   default="Not Available" />

                        </dd>

                    </dl>

                </section>


                <%-- DELIVERY INFORMATION --%>

                <section class="om-drawer-section">

                    <h3>Delivery information</h3>

                    <c:choose>

                        <c:when test="${empty selectedShipment}">

                            <div class="om-finalized">

                                No shipment has been created
                                for this order yet.

                            </div>

                        </c:when>


                        <c:otherwise>

                            <dl class="om-facts">

                                <dt>Shipment ID</dt>

                                <dd>

                                    #<c:out value="${selectedShipment.id}" />

                                </dd>


                                <dt>Shipment status</dt>

                                <dd>

                                    <c:out value="${selectedShipment.status}" />

                                </dd>


                                <dt>Delivery user ID</dt>

                                <dd>

                                    <c:out value="${selectedShipment.deliveryUserId}"
                                           default="Not Assigned" />

                                </dd>


                                <dt>Tracking number</dt>

                                <dd>

                                    <c:out value="${selectedShipment.trackingNumber}"
                                           default="Not Available" />

                                </dd>


                                <dt>Carrier</dt>

                                <dd>

                                    <c:out value="${selectedShipment.carrier}"
                                           default="Not Available" />

                                </dd>

                            </dl>

                        </c:otherwise>

                    </c:choose>

                </section>


                <%-- ORDERED PRODUCTS --%>

                <section class="om-drawer-section">

                    <h3>Ordered products</h3>

                    <div class="table-responsive">

                        <table class="om-drawer-table">

                            <thead>

                                <tr>

                                    <th scope="col">Product</th>

                                    <th scope="col" class="num">

                                        Qty

                                    </th>

                                    <th scope="col" class="num">

                                        Unit price

                                    </th>

                                    <th scope="col" class="num">

                                        Subtotal

                                    </th>

                                </tr>

                            </thead>


                            <tbody>


                                <%-- NO ITEMS --%>

                                <c:if test="${empty selectedOrderItems}">

                                    <tr>

                                        <td colspan="4"
                                            class="text-center py-4">

                                            No items found for this order.

                                        </td>

                                    </tr>

                                </c:if>


                                <%-- ORDER ITEMS --%>

                                <c:forEach var="item"
                                           items="${selectedOrderItems}">

                                    <tr>

                                        <td>

                                            <c:out value="${item.productName}" />

                                        </td>


                                        <td class="num">

                                            <c:out value="${item.quantity}" />

                                        </td>


                                        <td class="num">

                                            <fmt:formatNumber
                                                value="${item.price}"
                                                minFractionDigits="2"
                                                maxFractionDigits="2" />

                                        </td>


                                        <td class="num">

                                            <fmt:formatNumber
                                                value="${item.price * item.quantity}"
                                                minFractionDigits="2"
                                                maxFractionDigits="2" />

                                        </td>

                                    </tr>

                                </c:forEach>

                            </tbody>

                        </table>

                    </div>

                </section>


                <%-- ORDER TOTAL --%>

                <div class="om-drawer-total">

                    <span>Total amount</span>

                    <span>

                        <fmt:formatNumber
                            value="${selectedOrder.totalAmount}"
                            minFractionDigits="2"
                            maxFractionDigits="2" />

                    </span>

                </div>


                <a href="${pageContext.request.contextPath}/admin/orders"
                   class="om-primary-button w-100">

                    Back to Orders

                </a>

            </div>

        </aside>

    </c:if>

</main>


<jsp:include page="/views/common/footer.jsp" />


<script>

    // CONFIRM ORDER CANCELLATION

    function confirmOrderStatus(form) {

        const statusSelect = form.querySelector(
            'select[name="status"]'
        );

        if (!statusSelect) {
            return true;
        }

        if (statusSelect.value === "CANCELLED") {

            return confirm(
                "Are you sure you want to cancel this order?"
            );

        }

        return true;
    }


    // ORDER DETAILS DRAWER

    (function () {

        const drawer = document.getElementById(
            "orderDetails"
        );

        const closeButton = document.getElementById(
            "closeOrderDetails"
        );

        if (!drawer || !closeButton) {
            return;
        }

        closeButton.focus();


        document.addEventListener("keydown", function (event) {

            if (event.key === "Escape") {

                window.location.href = closeButton.href;

            }

        });

    })();

</script>

</body>
</html>