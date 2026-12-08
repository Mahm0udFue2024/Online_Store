<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Inventory Management | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* INVENTORY PAGE */

        .inv-page {
            max-width: 1440px;
            min-height: 75vh;
            margin: 0 auto;
            padding: 48px 40px;
        }

        /* NAVIGATION */

        .inv-back {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            color: #222222;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 28px;
            text-decoration: none;
        }

        .inv-back:hover {
            color: #222222;
            text-decoration: underline;
        }

        .inv-navigation {
            display: flex;
            align-items: center;
            gap: 28px;
            border-bottom: 1px solid #dddddd;
            margin-bottom: 36px;
            overflow-x: auto;
        }

        .inv-nav-link {
            display: block;
            padding: 14px 0;
            color: #6a6a6a;
            font-size: 14px;
            font-weight: 500;
            white-space: nowrap;
            text-decoration: none;
            border-bottom: 2px solid transparent;
        }

        .inv-nav-link:hover {
            color: #222222;
        }

        .inv-nav-link.active {
            color: #222222;
            font-weight: 600;
            border-bottom-color: #222222;
        }

        /* PAGE HEADING */

        .inv-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 36px;
        }

        .inv-eyebrow {
            display: inline-block;
            padding: 7px 14px;
            border-radius: 999px;
            background: #fff0f3;
            color: #c9143b;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .inv-heading h1 {
            color: #222222;
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            margin-bottom: 10px;
        }

        .inv-heading p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        .inv-product-link {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 46px;
            padding: 12px 22px;
            border: 1px solid #222222;
            border-radius: 8px;
            color: #222222;
            background: #ffffff;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
        }

        .inv-product-link:hover {
            color: #222222;
            background: #f7f7f7;
        }

        /* INVENTORY STATISTICS */

        .inv-stats {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 20px;
            margin-bottom: 36px;
        }

        .inv-stat-card {
            min-width: 0;
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
        }

        .inv-stat-icon {
            display: grid;
            place-items: center;
            width: 46px;
            height: 46px;
            border-radius: 10px;
            background: #f7f7f7;
            color: #222222;
            margin-bottom: 20px;
        }

        .inv-stat-icon svg {
            width: 24px;
            height: 24px;
        }

        .inv-stat-icon.available {
            background: #e8f5ee;
            color: #146c43;
        }

        .inv-stat-icon.low {
            background: #fff3cd;
            color: #856404;
        }

        .inv-stat-icon.out {
            background: #fff0f3;
            color: #c13515;
        }

        .inv-stat-label {
            color: #6a6a6a;
            font-size: 13px;
            margin-bottom: 10px;
        }

        .inv-stat-value {
            color: #222222;
            font-size: 32px;
            font-weight: 700;
            line-height: 1.2;
            letter-spacing: -.5px;
        }

        .inv-stat-caption {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 10px;
        }

        /* STOCK DISTRIBUTION */

        .inv-overview {
            padding: 28px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            margin-bottom: 36px;
        }

        .inv-overview-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 24px;
        }

        .inv-overview-header h2 {
            color: #222222;
            font-size: 21px;
            font-weight: 600;
            margin: 0;
        }

        .inv-overview-header span {
            color: #6a6a6a;
            font-size: 13px;
        }

        .inv-distribution {
            display: flex;
            width: 100%;
            height: 16px;
            overflow: hidden;
            border-radius: 999px;
            background: #f2f2f2;
        }

        .inv-distribution-segment {
            height: 100%;
            min-width: 0;
        }

        .inv-distribution-segment.available {
            background: #198754;
        }

        .inv-distribution-segment.low {
            background: #d4a72c;
        }

        .inv-distribution-segment.out {
            background: #ff385c;
        }

        .inv-legend {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 24px;
            margin-top: 20px;
        }

        .inv-legend-item {
            display: flex;
            align-items: center;
            gap: 8px;
            color: #6a6a6a;
            font-size: 13px;
        }

        .inv-legend-item strong {
            color: #222222;
        }

        .inv-legend-dot {
            width: 10px;
            height: 10px;
            border-radius: 50%;
        }

        .inv-legend-dot.available {
            background: #198754;
        }

        .inv-legend-dot.low {
            background: #d4a72c;
        }

        .inv-legend-dot.out {
            background: #ff385c;
        }

        /* STOCK ALERT */

        .inv-alert {
            display: flex;
            align-items: flex-start;
            gap: 16px;
            padding: 20px 24px;
            border: 1px solid #f0dca6;
            background: #fffbef;
            border-radius: 12px;
            margin-bottom: 32px;
        }

        .inv-alert svg {
            width: 24px;
            height: 24px;
            color: #856404;
            flex-shrink: 0;
        }

        .inv-alert strong {
            display: block;
            color: #856404;
            font-size: 14px;
            margin-bottom: 6px;
        }

        .inv-alert p {
            color: #75623c;
            font-size: 13px;
            line-height: 1.6;
            margin: 0;
        }

        /* STOCK RECORDS PANEL */

        .inv-records {
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            overflow: hidden;
        }

        .inv-records-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
            padding: 24px;
            border-bottom: 1px solid #dddddd;
        }

        .inv-records-header h2 {
            color: #222222;
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .inv-records-header p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        /* SEARCH AND FILTER */

        .inv-tools {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 12px;
            padding: 20px 24px;
            border-bottom: 1px solid #dddddd;
        }

        .inv-search-form {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 10px;
            flex: 1;
        }

        .inv-search-wrapper {
            position: relative;
            flex: 1;
            min-width: 180px;
            max-width: 420px;
        }

        .inv-search-wrapper svg {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            width: 18px;
            height: 18px;
            color: #6a6a6a;
        }

        .inv-search {
            width: 100%;
            min-height: 44px;
            padding: 10px 16px 10px 42px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 999px;
            font-size: 13px;
            color: #222222;
        }

        .inv-search-button {
            min-height: 44px;
            padding: 10px 20px;
            border: 1px solid #e00b41;
            border-radius: 8px;
            background: #e00b41;
            color: #ffffff;
            font-size: 13px;
            font-weight: 600;
            cursor: pointer;
        }

        .inv-search-button:hover {
            background: #c9143b;
            border-color: #c9143b;
        }

        .inv-reset {
            font-size: 13px;
            color: #222222;
            text-decoration: underline;
        }

        .inv-filter {
            min-height: 44px;
            padding: 10px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 13px;
        }

        /* INVENTORY TABLE */

        .inv-table-wrapper {
            overflow-x: auto;
        }

        .inv-table {
            width: 100%;
            min-width: 850px;
            border-collapse: collapse;
        }

        .inv-table th {
            padding: 16px 20px;
            background: #f7f7f7;
            border-bottom: 1px solid #dddddd;
            text-align: left;
            font-size: 12px;
            color: #6a6a6a;
            font-weight: 600;
            white-space: nowrap;
        }

        .inv-table td {
            padding: 22px 20px;
            border-bottom: 1px solid #ebebeb;
            color: #222222;
            font-size: 14px;
            vertical-align: middle;
        }

        .inv-table tbody tr:last-child td {
            border-bottom: none;
        }

        .inv-table tbody tr:hover {
            background: #fcfcfc;
        }

        .inv-table tr[hidden] {
            display: none !important;
        }

        /* PRODUCT INFORMATION */

        .inv-product-cell {
            display: flex;
            align-items: center;
            gap: 14px;
            min-width: 220px;
        }

        .inv-product-icon {
            display: grid;
            place-items: center;
            width: 48px;
            height: 48px;
            flex-shrink: 0;
            background: #f7f7f7;
            color: #6a6a6a;
            border-radius: 10px;
        }

        .inv-product-icon svg {
            width: 24px;
            height: 24px;
        }

        .inv-product-name {
            font-size: 14px;
            color: #222222;
            font-weight: 600;
            overflow-wrap: anywhere;
            margin-bottom: 5px;
        }

        .inv-product-id {
            color: #6a6a6a;
            font-size: 12px;
        }

        .inv-quantity {
            font-size: 22px;
            font-weight: 700;
            color: #222222;
        }

        .inv-quantity-unit {
            color: #6a6a6a;
            font-size: 11px;
            margin-top: 4px;
        }

        /* STOCK STATUS BADGES */

        .inv-status {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 7px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        .inv-status-dot {
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: currentColor;
        }

        .inv-status.available {
            background: #e8f5ee;
            color: #146c43;
        }

        .inv-status.low {
            background: #fff3cd;
            color: #856404;
        }

        .inv-status.out {
            background: #fff0f3;
            color: #c13515;
        }

        .inv-last-updated {
            color: #6a6a6a;
            font-size: 13px;
            white-space: nowrap;
        }

        /* UPDATE QUANTITY */

        .inv-update-form {
            display: flex;
            flex-wrap: wrap;
            align-items: center;
            gap: 10px;
            margin: 0;
        }

        .inv-quantity-control {
            display: flex;
            align-items: center;
            gap: 6px;
            padding: 5px;
            border: 1px solid #dddddd;
            border-radius: 999px;
            background: #ffffff;
        }

        .inv-quantity-button {
            width: 30px;
            height: 30px;
            display: grid;
            place-items: center;
            border: 1px solid #b0b0b0;
            border-radius: 50%;
            background: #ffffff;
            color: #222222;
            font-size: 18px;
            cursor: pointer;
        }

        .inv-quantity-button:hover {
            background: #f7f7f7;
            border-color: #222222;
        }

        .inv-quantity-input {
            width: 64px;
            height: 32px;
            border: none;
            color: #222222;
            text-align: center;
            background: transparent;
            font-size: 14px;
            font-weight: 600;
            appearance: textfield;
        }

        .inv-quantity-input::-webkit-inner-spin-button,
        .inv-quantity-input::-webkit-outer-spin-button {
            -webkit-appearance: none;
            margin: 0;
        }

        .inv-update-button {
            padding: 10px 15px;
            border: 1px solid #222222;
            border-radius: 8px;
            color: #222222;
            background: #ffffff;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
        }

        .inv-update-button:hover {
            background: #222222;
            color: #ffffff;
        }

        .inv-update-form.changed .inv-update-button {
            background: #e00b41;
            border-color: #e00b41;
            color: #ffffff;
        }

        /* EMPTY STATE */

        .inv-empty {
            text-align: center;
            padding: 48px 24px !important;
        }

        .inv-empty h3 {
            color: #222222;
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 10px;
        }

        .inv-empty p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        .inv-table-footer {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            padding: 18px 24px;
            background: #f7f7f7;
            border-top: 1px solid #dddddd;
            color: #6a6a6a;
            font-size: 13px;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 1100px) {

            .inv-stats {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 991px) {

            .inv-page {
                padding: 32px 24px;
            }
        }

        @media (max-width: 743px) {

            .inv-page {
                padding: 24px 16px;
            }

            .inv-heading h1 {
                font-size: 27px;
            }

            .inv-stats {
                gap: 12px;
            }

            .inv-stat-card {
                padding: 18px;
            }

            .inv-stat-value {
                font-size: 27px;
            }

            .inv-overview {
                padding: 20px;
            }

            .inv-legend {
                gap: 14px;
            }

            .inv-tools {
                flex-direction: column;
                align-items: stretch;
                padding: 20px;
            }

            .inv-search-form {
                width: 100%;
            }

            .inv-search-wrapper {
                max-width: none;
            }

            .inv-filter {
                width: 100%;
            }

            .inv-records-header {
                padding: 20px;
            }

            .inv-alert {
                padding: 18px;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="inv-page">


    <%-- BACK TO DASHBOARD --%>

    <a href="${pageContext.request.contextPath}/admin/dashboard"
       class="inv-back">

        &larr; Back to Dashboard

    </a>


    <%-- MANAGEMENT NAVIGATION --%>

    <nav class="inv-navigation"
         aria-label="Store management">

        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="inv-nav-link">

            Overview

        </a>

        <a href="${pageContext.request.contextPath}/admin/products"
           class="inv-nav-link">

            Products

        </a>

<a href="${pageContext.request.contextPath}/admin/categories"
           class="inv-nav-link">

            Categories

        </a>

        <a href="${pageContext.request.contextPath}/admin/inventory"
           class="inv-nav-link active"
           aria-current="page">

            Inventory

        </a>

        <a href="${pageContext.request.contextPath}/admin/orders"
           class="inv-nav-link">

            Orders

        </a>

        <a href="${pageContext.request.contextPath}/admin/users"
           class="inv-nav-link">

            Users

        </a>

    </nav>


    <%-- PAGE HEADING --%>

    <section class="inv-heading">

        <div>

            <span class="inv-eyebrow">

                STORE MANAGEMENT

            </span>

            <h1>Inventory management</h1>

            <p>

                Monitor product availability and keep your stock up to date.

            </p>

        </div>

        <a href="${pageContext.request.contextPath}/admin/products"
           class="inv-product-link">

            Manage Products &rarr;

        </a>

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


    <%-- CALCULATE AVAILABLE PRODUCTS --%>

    <c:set var="availableStockCount"
           value="${totalInventoryProducts - lowStockCount - outOfStockCount}" />


    <%-- INVENTORY STATISTICS --%>

    <section class="inv-stats">


        <%-- TOTAL INVENTORY PRODUCTS --%>

        <article class="inv-stat-card">

            <div class="inv-stat-icon">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <rect x="3" y="5"
                          width="18" height="16" rx="2"/>

                    <path d="M3 10h18M9 5v5M15 5v5"/>

                </svg>

            </div>

            <div class="inv-stat-label">

                Total inventory products

            </div>

            <div class="inv-stat-value">

                <c:out value="${totalInventoryProducts}"
                       default="0" />

            </div>

            <div class="inv-stat-caption">

                All inventory records

            </div>

        </article>


        <%-- IN STOCK --%>

        <article class="inv-stat-card">

            <div class="inv-stat-icon available">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     aria-hidden="true">

                    <circle cx="12" cy="12" r="9"/>

                    <path d="m8 12 3 3 5-6"/>

                </svg>

            </div>

            <div class="inv-stat-label">

                Healthy stock

            </div>

            <div class="inv-stat-value">

                <c:out value="${availableStockCount}"
                       default="0" />

            </div>

            <div class="inv-stat-caption">

                More than 5 units available

            </div>

        </article>


        <%-- LOW STOCK --%>

        <article class="inv-stat-card">

            <div class="inv-stat-icon low">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <path d="M12 3 2 21h20L12 3Z"/>

                    <path d="M12 9v5M12 17h.01"/>

                </svg>

            </div>

            <div class="inv-stat-label">

                Low stock

            </div>

            <div class="inv-stat-value">

                <c:out value="${lowStockCount}"
                       default="0" />

            </div>

            <div class="inv-stat-caption">

                Between 1 and 5 units

            </div>

        </article>


        <%-- OUT OF STOCK --%>

        <article class="inv-stat-card">

            <div class="inv-stat-icon out">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     aria-hidden="true">

                    <circle cx="12" cy="12" r="9"/>

                    <path d="m9 9 6 6m0-6-6 6"/>

                </svg>

            </div>

            <div class="inv-stat-label">

                Out of stock

            </div>

            <div class="inv-stat-value">

                <c:out value="${outOfStockCount}"
                       default="0" />

            </div>

            <div class="inv-stat-caption">

                Zero available units

            </div>

        </article>

    </section>


    <%-- STOCK DISTRIBUTION --%>

    <section class="inv-overview">

        <div class="inv-overview-header">

            <h2>Stock distribution</h2>

            <span>

                Inventory availability overview

            </span>

        </div>


        <div class="inv-distribution"
             aria-hidden="true">

            <span class="inv-distribution-segment available"
                  style="width: ${totalInventoryProducts gt 0 ? availableStockCount * 100.0 / totalInventoryProducts : 0}%">

            </span>

            <span class="inv-distribution-segment low"
                  style="width: ${totalInventoryProducts gt 0 ? lowStockCount * 100.0 / totalInventoryProducts : 0}%">

            </span>

            <span class="inv-distribution-segment out"
                  style="width: ${totalInventoryProducts gt 0 ? outOfStockCount * 100.0 / totalInventoryProducts : 0}%">

            </span>

        </div>


        <div class="inv-legend">

            <div class="inv-legend-item">

                <span class="inv-legend-dot available"></span>

                Healthy stock

                <strong>

                    <c:out value="${availableStockCount}"
                           default="0" />

                </strong>

            </div>

            <div class="inv-legend-item">

                <span class="inv-legend-dot low"></span>

                Low stock

                <strong>

                    <c:out value="${lowStockCount}"
                           default="0" />

                </strong>

            </div>

            <div class="inv-legend-item">

                <span class="inv-legend-dot out"></span>

                Out of stock

                <strong>

                    <c:out value="${outOfStockCount}"
                           default="0" />

                </strong>

            </div>

        </div>

    </section>


    <%-- STOCK WARNING --%>

    <c:if test="${lowStockCount gt 0 or outOfStockCount gt 0}">

        <div class="inv-alert">

            <svg viewBox="0 0 24 24"
                 fill="none"
                 stroke="currentColor"
                 stroke-width="1.7"
                 stroke-linecap="round"
                 stroke-linejoin="round"
                 aria-hidden="true">

                <path d="M12 3 2 21h20L12 3Z"/>

                <path d="M12 9v5M12 17h.01"/>

            </svg>

            <div>

                <strong>

                    Inventory attention required

                </strong>

                <p>

                    <c:out value="${lowStockCount + outOfStockCount}" />

                    products have low or unavailable stock.
                    Review their quantities and restock when necessary.

                </p>

            </div>

        </div>

    </c:if>


    <%-- STOCK RECORDS --%>

    <section class="inv-records">


        <%-- RECORDS HEADER --%>

        <div class="inv-records-header">

            <div>

                <h2>Stock records</h2>

                <p>

                    Review product quantities and manage availability.

                </p>

            </div>

        </div>


        <%-- SEARCH AND FILTER --%>

        <div class="inv-tools">


            <%-- SERVER-SIDE SEARCH --%>

            <form action="${pageContext.request.contextPath}/admin/inventory"
                  method="get"
                  class="inv-search-form">

                <div class="inv-search-wrapper">

                    <svg viewBox="0 0 24 24"
                         fill="none"
                         stroke="currentColor"
                         stroke-width="1.7"
                         stroke-linecap="round"
                         aria-hidden="true">

                        <circle cx="11" cy="11" r="7"/>

                        <path d="m16 16 4 4"/>

                    </svg>

                    <input type="search"
                           class="inv-search"
                           id="search"
                           name="search"
                           value="<c:out value='${param.search}' />"
                           placeholder="Search by product name or ID"
                           aria-label="Search inventory">

                </div>

                <button type="submit"
                        class="inv-search-button">

                    Search

                </button>

                <c:if test="${not empty param.search}">

                    <a href="${pageContext.request.contextPath}/admin/inventory"
                       class="inv-reset">

                        Clear search

                    </a>

                </c:if>

            </form>


            <%-- STOCK STATUS FILTER --%>

            <select class="inv-filter"
                    id="stockStatusFilter"
                    aria-label="Filter stock status">

                <option value="all">

                    All stock statuses

                </option>

                <option value="available">

                    Healthy Stock

                </option>

                <option value="low">

                    Low Stock

                </option>

                <option value="out">

                    Out of Stock

                </option>

            </select>

        </div>


        <%-- INVENTORY TABLE --%>

        <div class="inv-table-wrapper">

            <table class="inv-table">

                <thead>

                    <tr>

                        <th scope="col">Product</th>

                        <th scope="col">Quantity</th>

                        <th scope="col">Stock Status</th>

                        <th scope="col">Last Updated</th>

                        <th scope="col">Update Stock</th>

                    </tr>

                </thead>

                <tbody>


                    <c:choose>


                        <%-- EMPTY INVENTORY --%>

                        <c:when test="${empty inventoryItems}">

                            <tr>

                                <td colspan="5"
                                    class="inv-empty">

                                    <h3>No inventory records found</h3>

                                    <p>

                                        Try another search or add products
                                        to your store.

                                    </p>

                                </td>

                            </tr>

                        </c:when>


                        <%-- INVENTORY ITEMS --%>

                        <c:otherwise>

                            <c:forEach var="item"
                                       items="${inventoryItems}">

                                <tr class="inv-stock-row"
                                    data-status="${item.quantity eq 0 ? 'out' : (item.quantity le 5 ? 'low' : 'available')}">


                                    <%-- PRODUCT INFORMATION --%>

                                    <td>

                                        <div class="inv-product-cell">

                                            <div class="inv-product-icon">

                                                <svg viewBox="0 0 24 24"
                                                     fill="none"
                                                     stroke="currentColor"
                                                     stroke-width="1.7"
                                                     stroke-linejoin="round"
                                                     aria-hidden="true">

                                                    <path d="m12 3 9 5v8l-9 5-9-5V8l9-5Z"/>

                                                    <path d="m3 8 9 5 9-5M12 13v8"/>

                                                </svg>

                                            </div>

                                            <div>

                                                <div class="inv-product-name">

                                                    <c:out value="${productNames[item.productId]}"
                                                           default="Unknown Product" />

                                                </div>

                                                <div class="inv-product-id">

                                                    Product ID:

                                                    <c:out value="${item.productId}" />

                                                </div>

                                            </div>

                                        </div>

                                    </td>


                                    <%-- CURRENT QUANTITY --%>

                                    <td>

                                        <div class="inv-quantity">

                                            <c:out value="${item.quantity}" />

                                        </div>

                                        <div class="inv-quantity-unit">

                                            units available

                                        </div>

                                    </td>


                                    <%-- STOCK STATUS --%>

                                    <td>

                                        <c:choose>

                                            <c:when test="${item.quantity eq 0}">

                                                <span class="inv-status out">

                                                    <span class="inv-status-dot"></span>

                                                    Out of Stock

                                                </span>

                                            </c:when>


                                            <c:when test="${item.quantity le 5}">

                                                <span class="inv-status low">

                                                    <span class="inv-status-dot"></span>

                                                    Low Stock

                                                </span>

                                            </c:when>


                                            <c:otherwise>

                                                <span class="inv-status available">

                                                    <span class="inv-status-dot"></span>

                                                    In Stock

                                                </span>

                                            </c:otherwise>

                                        </c:choose>

                                    </td>


                                    <%-- LAST UPDATED --%>

                                    <td>

                                        <span class="inv-last-updated">

                                            <c:out value="${item.lastUpdated}"
                                                   default="—" />

                                        </span>

                                    </td>


                                    <%-- UPDATE QUANTITY --%>

                                    <td>

                                        <form action="${pageContext.request.contextPath}/admin/inventory"
                                              method="post"
                                              class="inv-update-form">

                                            <input type="hidden"
                                                   name="action"
                                                   value="updateQuantity">

                                            <input type="hidden"
                                                   name="productId"
                                                   value="${item.productId}">


                                            <div class="inv-quantity-control">

                                                <button type="button"
                                                        class="inv-quantity-button"
                                                        onclick="adjustInventory(this, -1)"
                                                        aria-label="Decrease stock quantity">

                                                    &minus;

                                                </button>

                                                <input type="number"
                                                       name="quantity"
                                                       class="inv-quantity-input"
                                                       min="0"
                                                       step="1"
                                                       value="${item.quantity}"
                                                       data-original="${item.quantity}"
                                                       oninput="markInventoryChanged(this)"
                                                       aria-label="Stock quantity"
                                                       required>

                                                <button type="button"
                                                        class="inv-quantity-button"
                                                        onclick="adjustInventory(this, 1)"
                                                        aria-label="Increase stock quantity">

                                                    +

                                                </button>

                                            </div>


                                            <button type="submit"
                                                    class="inv-update-button">

                                                Update

                                            </button>

                                        </form>

                                    </td>

                                </tr>

                            </c:forEach>

                        </c:otherwise>

                    </c:choose>


                    <%-- EMPTY FILTER RESULTS --%>

                    <tr id="noStockResults"
                        hidden>

                        <td colspan="5"
                            class="inv-empty">

                            <h3>No matching stock records</h3>

                            <p>

                                Choose a different stock status.

                            </p>

                        </td>

                    </tr>

                </tbody>

            </table>

        </div>


        <%-- TABLE FOOTER --%>

        <div class="inv-table-footer">

            <span id="inventoryRecordCount"
                  aria-live="polite">

                Showing

                <c:out value="${empty inventoryItems ? 0 : inventoryItems.size()}" />

                records

            </span>

            <span>

                Click Update to save stock changes.

            </span>

        </div>

    </section>

</main>


<jsp:include page="/views/common/footer.jsp" />


<script>

    // HIGHLIGHT MODIFIED QUANTITY

    function markInventoryChanged(input) {

        const form = input.closest(".inv-update-form");

        if (!form) {
            return;
        }

        const originalQuantity = Number(
            input.dataset.original
        );

        const currentQuantity = Number(
            input.value
        );

        form.classList.toggle(
            "changed",
            input.value !== "" &&
            Number.isInteger(currentQuantity) &&
            currentQuantity >= 0 &&
            currentQuantity !== originalQuantity
        );
    }


    // INCREASE OR DECREASE STOCK QUANTITY

    function adjustInventory(button, amount) {

        const control = button.closest(
            ".inv-quantity-control"
        );

        if (!control) {
            return;
        }

        const input = control.querySelector(
            ".inv-quantity-input"
        );

        if (!input) {
            return;
        }

        const current = Math.trunc(
            Number(input.value)
        ) || 0;

        input.value = Math.max(
            0,
            current + amount
        );

        markInventoryChanged(input);
    }


    // CLIENT-SIDE STOCK STATUS FILTER

    (function () {

        "use strict";

        const filter = document.getElementById(
            "stockStatusFilter"
        );

        const rows = document.querySelectorAll(
            ".inv-stock-row"
        );

        const noResults = document.getElementById(
            "noStockResults"
        );

        const recordCount = document.getElementById(
            "inventoryRecordCount"
        );


        function filterStockRecords() {

            const selectedStatus = filter.value;

            let visibleCount = 0;

            rows.forEach(function (row) {

                const status = row.dataset.status;

                const visible =
                    selectedStatus === "all" ||
                    status === selectedStatus;

                row.hidden = !visible;

                if (visible) {

                    visibleCount++;

                }

            });

            noResults.hidden =
                visibleCount !== 0 ||
                rows.length === 0;

            recordCount.textContent =
                "Showing " + visibleCount +
                " of " + rows.length + " records";
        }


        filter.addEventListener(
            "change",
            filterStockRecords
        );

    })();

</script>

</body>
</html>