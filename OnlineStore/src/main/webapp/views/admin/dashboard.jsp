<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Admin Dashboard | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* ADMIN DASHBOARD DESIGN */

        .admin-layout {
            display: grid;
            grid-template-columns: 250px minmax(0, 1fr);
            min-height: 85vh;
            background: #ffffff;
        }

        /* SIDEBAR */

        .admin-sidebar {
            position: sticky;
            top: 80px;
            align-self: start;
            min-height: calc(100vh - 80px);
            padding: 32px 20px;
            border-right: 1px solid #dddddd;
            background: #ffffff;
        }

        .admin-sidebar-caption {
            color: #929292;
            font-size: 11px;
            font-weight: 600;
            letter-spacing: 1px;
            text-transform: uppercase;
            padding: 0 14px;
            margin-bottom: 16px;
        }

        .admin-sidebar-group {
            margin-bottom: 36px;
        }

        .admin-sidebar-link {
            display: flex;
            align-items: center;
            gap: 12px;
            padding: 14px;
            margin-bottom: 6px;
            border-radius: 8px;
            color: #222222;
            font-size: 14px;
            font-weight: 500;
            text-decoration: none;
        }

        .admin-sidebar-link svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .admin-sidebar-link:hover {
            background: #f7f7f7;
            color: #222222;
        }

        .admin-sidebar-link.active {
            background: #fff0f3;
            color: #c9143b;
            font-weight: 600;
        }

        .admin-sidebar-account {
            border-top: 1px solid #dddddd;
            padding: 24px 12px;
        }

        .admin-sidebar-account-name {
            font-size: 14px;
            font-weight: 600;
            overflow-wrap: anywhere;
            margin-bottom: 6px;
        }

        .admin-sidebar-account-role {
            color: #6a6a6a;
            font-size: 12px;
        }

        /* MAIN CONTENT */

        .admin-content {
            width: 100%;
            max-width: 1500px;
            margin: 0 auto;
            padding: 40px;
            min-width: 0;
        }

        .admin-welcome {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 36px;
        }

        .admin-eyebrow {
            display: inline-block;
            padding: 7px 14px;
            border-radius: 999px;
            background: #fff0f3;
            color: #c9143b;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .admin-welcome h1 {
            color: #222222;
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            margin-bottom: 10px;
            overflow-wrap: anywhere;
        }

        .admin-welcome p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        .admin-role {
            padding: 10px 18px;
            border: 1px solid #dddddd;
            border-radius: 999px;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
        }

        /* SECTION HEADINGS */

        .admin-section {
            margin-bottom: 40px;
        }

        .admin-section-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            margin-bottom: 24px;
        }

        .admin-section-heading h2 {
            font-size: 22px;
            font-weight: 600;
            color: #222222;
            margin: 0;
        }

        .admin-section-heading span {
            color: #6a6a6a;
            font-size: 13px;
        }

        /* KPI CARDS */

        .admin-kpi-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 20px;
        }

        .admin-kpi {
            min-width: 0;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            padding: 22px;
        }

        .admin-kpi-icon {
            display: grid;
            place-items: center;
            width: 44px;
            height: 44px;
            border-radius: 10px;
            background: #fff0f3;
            color: #c9143b;
            margin-bottom: 20px;
        }

        .admin-kpi-icon svg {
            width: 23px;
            height: 23px;
        }

        .admin-kpi-label {
            color: #6a6a6a;
            font-size: 13px;
            margin-bottom: 10px;
        }

        .admin-kpi-value {
            color: #222222;
            font-size: 32px;
            font-weight: 700;
            line-height: 1.2;
            letter-spacing: -1px;
            overflow-wrap: anywhere;
        }

        .admin-kpi-caption {
            color: #929292;
            font-size: 12px;
            margin-top: 12px;
        }

        /* ANALYTICS GRID */

        .admin-analytics-grid {
            display: grid;
            grid-template-columns: minmax(0, 1fr)
                                   minmax(0, 1.4fr);
            gap: 24px;
        }

        .admin-panel {
            min-width: 0;
            padding: 28px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
        }

        .admin-panel h3 {
            color: #222222;
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        /* SALES CARD */

        .admin-sales-card {
            display: flex;
            flex-direction: column;
            justify-content: space-between;
        }

        .admin-sales-label {
            color: #6a6a6a;
            font-size: 14px;
            margin-bottom: 12px;
        }

        .admin-sales-value {
            color: #222222;
            font-size: clamp(28px, 3vw, 42px);
            font-weight: 700;
            letter-spacing: -1.5px;
            overflow-wrap: anywhere;
            margin-bottom: 12px;
        }

        .admin-sales-note {
            color: #6a6a6a;
            font-size: 13px;
        }

        .admin-sales-divider {
            border-top: 1px solid #dddddd;
            margin: 28px 0;
        }

        .admin-pending-box {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            padding: 18px;
            background: #f7f7f7;
            border-radius: 10px;
        }

        .admin-pending-label {
            font-size: 14px;
            font-weight: 600;
        }

        .admin-pending-caption {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 5px;
        }

        .admin-pending-value {
            font-size: 26px;
            font-weight: 700;
        }

        /* ORDER STATUS CHART */

        .admin-chart-row {
            margin-bottom: 24px;
        }

        .admin-chart-row:last-child {
            margin-bottom: 0;
        }

        .admin-chart-label {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            font-size: 13px;
            margin-bottom: 10px;
        }

        .admin-chart-label strong {
            font-weight: 600;
            color: #222222;
        }

        .admin-chart-track {
            width: 100%;
            height: 9px;
            border-radius: 999px;
            background: #f2f2f2;
            overflow: hidden;
        }

        .admin-chart-fill {
            display: block;
            height: 100%;
            max-width: 100%;
            border-radius: 999px;
        }

        .admin-chart-fill.pending {
            background: #d4a72c;
        }

        .admin-chart-fill.paid {
            background: #198754;
        }

        .admin-chart-fill.shipped {
            background: #5384c9;
        }

        .admin-chart-fill.delivered {
            background: #38a169;
        }

        .admin-chart-fill.cancelled {
            background: #ff385c;
        }

        /* MANAGEMENT CARDS */

        .admin-management-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 20px;
        }

        .admin-management-card {
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            color: #222222;
            text-decoration: none;
            transition: border-color .2s ease,
                        box-shadow .2s ease;
        }

        .admin-management-card:hover {
            border-color: #b0b0b0;
            color: #222222;
            box-shadow: 0 2px 6px rgba(0,0,0,.04),
                        0 4px 8px rgba(0,0,0,.08);
        }

        .admin-management-icon {
            width: 48px;
            height: 48px;
            display: grid;
            place-items: center;
            border-radius: 10px;
            background: #f7f7f7;
            color: #222222;
            margin-bottom: 20px;
        }

        .admin-management-icon svg {
            width: 25px;
            height: 25px;
        }

        .admin-management-card h3 {
            font-size: 17px;
            font-weight: 600;
            margin-bottom: 10px;
        }

        .admin-management-card p {
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.6;
            margin-bottom: 20px;
        }

        .admin-management-action {
            color: #c9143b;
            font-size: 13px;
            font-weight: 600;
            margin-top: auto;
        }

        /* USER STATISTICS */

        .admin-users-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 20px;
        }

        .admin-user-stat {
            padding: 24px;
            background: #f7f7f7;
            border-radius: 14px;
        }

        .admin-user-stat-label {
            color: #6a6a6a;
            font-size: 14px;
            margin-bottom: 12px;
        }

        .admin-user-stat-value {
            color: #222222;
            font-size: 30px;
            font-weight: 700;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 1200px) {

            .admin-layout {
                grid-template-columns: 220px minmax(0, 1fr);
            }

            .admin-content {
                padding: 28px;
            }

            .admin-kpi-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

            .admin-management-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 991px) {

            .admin-layout {
                grid-template-columns: 1fr;
            }

            .admin-sidebar {
                position: static;
                min-height: auto;
                padding: 16px;
                border-right: none;
                border-bottom: 1px solid #dddddd;
                display: flex;
                gap: 12px;
                overflow-x: auto;
            }

            .admin-sidebar-group {
                display: flex;
                gap: 8px;
                margin: 0;
            }

            .admin-sidebar-caption,
            .admin-sidebar-account {
                display: none;
            }

            .admin-sidebar-link {
                white-space: nowrap;
                margin: 0;
            }

            .admin-analytics-grid {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 576px) {

            .admin-content {
                padding: 24px 16px;
            }

            .admin-welcome h1 {
                font-size: 26px;
            }

            .admin-kpi-grid {
                gap: 12px;
            }

            .admin-kpi {
                padding: 16px;
            }

            .admin-kpi-value {
                font-size: 26px;
            }

            .admin-management-grid,
            .admin-users-grid {
                grid-template-columns: 1fr;
            }

            .admin-panel {
                padding: 20px;
            }
        }

        @media (prefers-reduced-motion: reduce) {

            .admin-management-card {
                transition: none;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<div class="admin-layout">


    <%-- SIDEBAR --%>

    <aside class="admin-sidebar">

        <div class="admin-sidebar-group">

            <div class="admin-sidebar-caption">
                Workspace
            </div>

            <a href="${pageContext.request.contextPath}/admin/dashboard"
               class="admin-sidebar-link active"
               aria-current="page">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     aria-hidden="true">

                    <rect x="3" y="3" width="7" height="7" rx="1"/>
                    <rect x="14" y="3" width="7" height="7" rx="1"/>
                    <rect x="3" y="14" width="7" height="7" rx="1"/>
                    <rect x="14" y="14" width="7" height="7" rx="1"/>

                </svg>

                Overview

            </a>

        </div>


        <div class="admin-sidebar-group">

            <div class="admin-sidebar-caption">
                Store Management
            </div>


            <a href="${pageContext.request.contextPath}/admin/products"
               class="admin-sidebar-link">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <path d="M4 7h16l1 14H3L4 7Z"/>
                    <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                </svg>

                Products

            </a>

<a href="${pageContext.request.contextPath}/admin/categories"
               class="admin-sidebar-link">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <path d="M4 7h16l1 14H3L4 7Z"/>
                    <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                </svg>

                Categories

            </a>


            <a href="${pageContext.request.contextPath}/admin/inventory"
               class="admin-sidebar-link">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     aria-hidden="true">

                    <rect x="3" y="5" width="18" height="16" rx="2"/>
                    <path d="M3 10h18M9 5v5M15 5v5"/>

                </svg>

                Inventory

            </a>


            <a href="${pageContext.request.contextPath}/admin/orders"
               class="admin-sidebar-link">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     aria-hidden="true">

                    <rect x="4" y="6" width="16" height="15" rx="2"/>
                    <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                </svg>

                Orders

            </a>

        </div>


        <div class="admin-sidebar-group">

            <div class="admin-sidebar-caption">
                Administration
            </div>


            <a href="${pageContext.request.contextPath}/admin/users"
               class="admin-sidebar-link">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     aria-hidden="true">

                    <circle cx="12" cy="8" r="4"/>
                    <path d="M4 21v-2a8 8 0 0 1 16 0v2"/>

                </svg>

                Users

            </a>


            <c:if test="${currentUser.role eq 'MANAGER'}">

                <a href="${pageContext.request.contextPath}/manager/dashboard"
                   class="admin-sidebar-link">

                    <svg viewBox="0 0 24 24"
                         fill="none"
                         stroke="currentColor"
                         stroke-width="1.7"
                         aria-hidden="true">

                        <path d="M3 12h18M12 3v18"/>
                        <rect x="3" y="3" width="18" height="18" rx="3"/>

                    </svg>

                    Manager Dashboard

                </a>

            </c:if>

        </div>


        <div class="admin-sidebar-account">

            <div class="admin-sidebar-account-name">

                <c:out value="${currentUser.username}" />

            </div>

            <div class="admin-sidebar-account-role">

                <c:out value="${currentUser.role}" />

                Account

            </div>

        </div>

    </aside>


    <%-- MAIN DASHBOARD --%>

    <main class="admin-content">


        <%-- WELCOME HEADER --%>

        <section class="admin-welcome">

            <div>

                <span class="admin-eyebrow">
                    STORE ADMINISTRATION
                </span>

                <h1>

                    Welcome back,
                    <c:out value="${currentUser.username}" />

                </h1>

                <p>
                    Here's an overview of your store performance.
                </p>

            </div>

            <span class="admin-role">

                <c:out value="${currentUser.role}" />

            </span>

        </section>


        <%-- STORE OVERVIEW --%>

        <section class="admin-section">

            <div class="admin-section-heading">

                <h2>Store overview</h2>

                <span>Store statistics</span>

            </div>


            <div class="admin-kpi-grid">


                <%-- TOTAL PRODUCTS --%>

                <article class="admin-kpi">

                    <div class="admin-kpi-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <path d="M4 7h16l1 14H3L4 7Z"/>
                            <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                        </svg>

                    </div>

                    <div class="admin-kpi-label">
                        Total Products
                    </div>

                    <div class="admin-kpi-value">

                        <c:out value="${totalProducts}" default="0"/>

                    </div>

                    <div class="admin-kpi-caption">
                        All store products
                    </div>

                </article>


                <%-- ACTIVE PRODUCTS --%>

                <article class="admin-kpi">

                    <div class="admin-kpi-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <circle cx="12" cy="12" r="9"/>
                            <path d="m8 12 3 3 5-6"/>

                        </svg>

                    </div>

                    <div class="admin-kpi-label">
                        Active Products
                    </div>

                    <div class="admin-kpi-value">

                        <c:out value="${activeProducts}" default="0"/>

                    </div>

                    <div class="admin-kpi-caption">
                        Available in catalog
                    </div>

                </article>


                <%-- CUSTOMERS --%>

                <article class="admin-kpi">

                    <div class="admin-kpi-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <circle cx="12" cy="8" r="4"/>
                            <path d="M4 21v-2a8 8 0 0 1 16 0v2"/>

                        </svg>

                    </div>

                    <div class="admin-kpi-label">
                        Customers
                    </div>

                    <div class="admin-kpi-value">

                        <c:out value="${totalCustomers}" default="0"/>

                    </div>

                    <div class="admin-kpi-caption">
                        Registered customers
                    </div>

                </article>


                <%-- TOTAL ORDERS --%>

                <article class="admin-kpi">

                    <div class="admin-kpi-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <rect x="4" y="6" width="16" height="15" rx="2"/>
                            <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                        </svg>

                    </div>

                    <div class="admin-kpi-label">
                        Total Orders
                    </div>

                    <div class="admin-kpi-value">

                        <c:out value="${totalOrders}" default="0"/>

                    </div>

                    <div class="admin-kpi-caption">
                        Customer orders
                    </div>

                </article>

            </div>

        </section>


        <%-- SALES & ORDER ANALYTICS --%>

        <section class="admin-section">

            <div class="admin-section-heading">

                <h2>Performance overview</h2>

            </div>

            <div class="admin-analytics-grid">


                <%-- SALES CARD --%>

                <article class="admin-panel admin-sales-card">

                    <div>

                        <h3>Sales overview</h3>

                        <div class="admin-sales-label">
                            Total Sales
                        </div>

                        <div class="admin-sales-value">

                            <fmt:formatNumber
                                value="${totalSales}"
                                minFractionDigits="2"
                                maxFractionDigits="2"/>

                        </div>

                        <div class="admin-sales-note">

                            Paid, non-cancelled orders

                        </div>

                    </div>


                    <div>

                        <div class="admin-sales-divider"></div>

                        <div class="admin-pending-box">

                            <div>

                                <div class="admin-pending-label">
                                    Pending Orders
                                </div>

                                <div class="admin-pending-caption">
                                    Awaiting processing
                                </div>

                            </div>

                            <div class="admin-pending-value">

                                <c:out value="${pendingOrders}" default="0"/>

                            </div>

                        </div>

                    </div>

                </article>


                <%-- ORDER STATUS CHART --%>

                <article class="admin-panel">

                    <h3>Order status overview</h3>


                    <%-- PENDING --%>

                    <div class="admin-chart-row">

                        <div class="admin-chart-label">

                            <span>Pending</span>

                            <strong>

                                <c:out value="${pendingOrders}" default="0"/>

                            </strong>

                        </div>

                        <div class="admin-chart-track">

                            <span class="admin-chart-fill pending"
                                  style="width: ${totalOrders gt 0 ? pendingOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>


                    <%-- PAID --%>

                    <div class="admin-chart-row">

                        <div class="admin-chart-label">

                            <span>Paid</span>

                            <strong>

                                <c:out value="${paidOrders}" default="0"/>

                            </strong>

                        </div>

                        <div class="admin-chart-track">

                            <span class="admin-chart-fill paid"
                                  style="width: ${totalOrders gt 0 ? paidOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>


                    <%-- SHIPPED --%>

                    <div class="admin-chart-row">

                        <div class="admin-chart-label">

                            <span>Shipped</span>

                            <strong>

                                <c:out value="${shippedOrders}" default="0"/>

                            </strong>

                        </div>

                        <div class="admin-chart-track">

                            <span class="admin-chart-fill shipped"
                                  style="width: ${totalOrders gt 0 ? shippedOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>


                    <%-- DELIVERED --%>

                    <div class="admin-chart-row">

                        <div class="admin-chart-label">

                            <span>Delivered</span>

                            <strong>

                                <c:out value="${deliveredOrders}" default="0"/>

                            </strong>

                        </div>

                        <div class="admin-chart-track">

                            <span class="admin-chart-fill delivered"
                                  style="width: ${totalOrders gt 0 ? deliveredOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>


                    <%-- CANCELLED --%>

                    <div class="admin-chart-row">

                        <div class="admin-chart-label">

                            <span>Cancelled</span>

                            <strong>

                                <c:out value="${cancelledOrders}" default="0"/>

                            </strong>

                        </div>

                        <div class="admin-chart-track">

                            <span class="admin-chart-fill cancelled"
                                  style="width: ${totalOrders gt 0 ? cancelledOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>

                </article>

            </div>

        </section>


        <%-- QUICK MANAGEMENT --%>

        <section class="admin-section">

            <div class="admin-section-heading">

                <h2>Quick management</h2>

                <span>Manage your workspace</span>

            </div>


            <div class="admin-management-grid">


                <%-- PRODUCTS --%>

                <a href="${pageContext.request.contextPath}/admin/products"
                   class="admin-management-card">

                    <div class="admin-management-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <path d="M4 7h16l1 14H3L4 7Z"/>
                            <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                        </svg>

                    </div>

                    <h3>Product Management</h3>

                    <p>
                        Add, edit and manage your product catalog.
                    </p>

                    <span class="admin-management-action">
                        Manage Products &rarr;
                    </span>

                </a>


                <%-- INVENTORY --%>

                <a href="${pageContext.request.contextPath}/admin/inventory"
                   class="admin-management-card">

                    <div class="admin-management-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <rect x="3" y="5" width="18" height="16" rx="2"/>
                            <path d="M3 10h18M9 5v5M15 5v5"/>

                        </svg>

                    </div>

                    <h3>Inventory Management</h3>

                    <p>
                        Control product stock and availability.
                    </p>

                    <span class="admin-management-action">
                        Manage Inventory &rarr;
                    </span>

                </a>


                <%-- ORDERS --%>

                <a href="${pageContext.request.contextPath}/admin/orders"
                   class="admin-management-card">

                    <div class="admin-management-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <rect x="4" y="6" width="16" height="15" rx="2"/>
                            <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                        </svg>

                    </div>

                    <h3>Order Management</h3>

                    <p>
                        Review and manage customer orders.
                    </p>

                    <span class="admin-management-action">
                        Manage Orders &rarr;
                    </span>

                </a>


                <%-- USERS --%>

                <a href="${pageContext.request.contextPath}/admin/users"
                   class="admin-management-card">

                    <div class="admin-management-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <circle cx="12" cy="8" r="4"/>
                            <path d="M4 21v-2a8 8 0 0 1 16 0v2"/>

                        </svg>

                    </div>

                    <h3>User Management</h3>

                    <p>
                        Manage customers and delivery personnel.
                    </p>

                    <span class="admin-management-action">
                        Manage Users &rarr;
                    </span>

                </a>


                <%-- DELIVERY --%>

                <a href="${pageContext.request.contextPath}/admin/users"
                   class="admin-management-card">

                    <div class="admin-management-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <rect x="2" y="5" width="13" height="13" rx="1"/>
                            <path d="M15 9h4l3 4v5h-7"/>

                            <circle cx="6" cy="19" r="2"/>
                            <circle cx="18" cy="19" r="2"/>

                        </svg>

                    </div>

                    <h3>Delivery Management</h3>

                    <p>
                        Create and manage delivery personnel accounts.
                    </p>

                    <span class="admin-management-action">
                        Manage Delivery &rarr;
                    </span>

                </a>


                <%-- MANAGER ACCESS --%>

                <c:if test="${currentUser.role eq 'MANAGER'}">

                    <a href="${pageContext.request.contextPath}/manager/dashboard"
                       class="admin-management-card">

                        <div class="admin-management-icon">

                            <svg viewBox="0 0 24 24"
                                 fill="none"
                                 stroke="currentColor"
                                 stroke-width="1.7"
                                 aria-hidden="true">

                                <rect x="3" y="3" width="18" height="18" rx="3"/>
                                <path d="M3 10h18M10 10v11"/>

                            </svg>

                        </div>

                        <h3>Manager Dashboard</h3>

                        <p>
                            Return to the manager administration workspace.
                        </p>

                        <span class="admin-management-action">
                            Open Dashboard &rarr;
                        </span>

                    </a>

                </c:if>

            </div>

        </section>


        <%-- USER OVERVIEW --%>

        <section class="admin-section">

            <div class="admin-section-heading">

                <h2>User overview</h2>

            </div>

            <div class="admin-users-grid">


                <div class="admin-user-stat">

                    <div class="admin-user-stat-label">
                        Total Users
                    </div>

                    <div class="admin-user-stat-value">

                        <c:out value="${totalUsers}" default="0"/>

                    </div>

                </div>


                <div class="admin-user-stat">

                    <div class="admin-user-stat-label">
                        Admin Accounts
                    </div>

                    <div class="admin-user-stat-value">

                        <c:out value="${totalAdmins}" default="0"/>

                    </div>

                </div>


                <div class="admin-user-stat">

                    <div class="admin-user-stat-label">
                        Delivery Personnel
                    </div>

                    <div class="admin-user-stat-value">

                        <c:out value="${totalDelivery}" default="0"/>

                    </div>

                </div>

            </div>

        </section>

    </main>

</div>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>