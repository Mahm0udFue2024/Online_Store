<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Manager Dashboard | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* MANAGER DASHBOARD */

        .mgr-layout {
            display: grid;
            grid-template-columns: 250px minmax(0, 1fr);
            min-height: 85vh;
            background: #ffffff;
            color: #222222;
        }

        /* SIDEBAR */

        .mgr-sidebar {
            position: sticky;
            top: 80px;
            align-self: start;
            min-height: calc(100vh - 80px);
            padding: 32px 20px;
            border-right: 1px solid #dddddd;
            background: #ffffff;
        }

        .mgr-sidebar-group {
            margin-bottom: 32px;
        }

        .mgr-sidebar-caption {
            padding: 0 14px;
            margin-bottom: 16px;
            color: #6a6a6a;
            font-size: 11px;
            font-weight: 600;
            letter-spacing: 1px;
            text-transform: uppercase;
        }

        .mgr-sidebar-link {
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

        .mgr-sidebar-link svg {
            width: 20px;
            height: 20px;
            flex-shrink: 0;
        }

        .mgr-sidebar-link:hover {
            background: #f7f7f7;
            color: #222222;
        }

        .mgr-sidebar-link.active {
            background: #fff0f3;
            color: #c9143b;
            font-weight: 600;
        }

        /* MANAGER ACCOUNT */

        .mgr-sidebar-account {
            padding: 24px 12px;
            border-top: 1px solid #dddddd;
        }

        .mgr-account-name {
            font-size: 14px;
            font-weight: 600;
            overflow-wrap: anywhere;
            margin-bottom: 6px;
        }

        .mgr-account-role {
            font-size: 12px;
            color: #6a6a6a;
        }

        /* MAIN CONTENT */

        .mgr-content {
            width: 100%;
            max-width: 1500px;
            min-width: 0;
            margin: 0 auto;
            padding: 40px;
        }

        .mgr-welcome {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 36px;
        }

        .mgr-eyebrow {
            display: inline-block;
            padding: 7px 14px;
            border-radius: 999px;
            background: #fff0f3;
            color: #c9143b;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .mgr-welcome h1 {
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            color: #222222;
            margin-bottom: 10px;
            overflow-wrap: anywhere;
        }

        .mgr-welcome p {
            font-size: 14px;
            color: #6a6a6a;
            margin: 0;
        }

        .mgr-role-badge {
            padding: 10px 18px;
            border-radius: 999px;
            background: #222222;
            color: #ffffff;
            font-size: 12px;
            font-weight: 600;
        }

        /* SECTION HEADINGS */

        .mgr-section {
            margin-bottom: 40px;
        }

        .mgr-section-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 24px;
        }

        .mgr-section-heading h2 {
            font-size: 22px;
            font-weight: 600;
            color: #222222;
            margin: 0;
        }

        .mgr-section-heading span {
            font-size: 13px;
            color: #6a6a6a;
        }

        /* KPI CARDS */

        .mgr-kpi-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 20px;
        }

        .mgr-kpi {
            min-width: 0;
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
        }

        .mgr-kpi-icon {
            width: 46px;
            height: 46px;
            display: grid;
            place-items: center;
            background: #fff0f3;
            color: #c9143b;
            border-radius: 10px;
            margin-bottom: 20px;
        }

        .mgr-kpi-icon svg {
            width: 24px;
            height: 24px;
        }

        .mgr-kpi-label {
            font-size: 13px;
            color: #6a6a6a;
            margin-bottom: 10px;
        }

        .mgr-kpi-value {
            font-size: 32px;
            font-weight: 700;
            letter-spacing: -.5px;
            line-height: 1.2;
            overflow-wrap: anywhere;
        }

        .mgr-kpi-caption {
            font-size: 12px;
            color: #6a6a6a;
            margin-top: 12px;
        }

        /* PERFORMANCE LAYOUT */

        .mgr-performance {
            display: grid;
            grid-template-columns: minmax(0, 1fr)
                                   minmax(0, 1.3fr);
            gap: 24px;
        }

        /* SALES HERO CARD */

        .mgr-sales-card {
            position: relative;
            overflow: hidden;
            display: flex;
            flex-direction: column;
            justify-content: space-between;
            padding: 32px;
            border-radius: 16px;
            background: #222222;
            color: #ffffff;
        }

        .mgr-sales-card::before {
            content: "";
            position: absolute;
            width: 280px;
            height: 280px;
            border: 48px solid rgba(255,255,255,.05);
            border-radius: 50%;
            right: -110px;
            top: -100px;
            pointer-events: none;
        }

        .mgr-sales-content {
            position: relative;
        }

        .mgr-sales-caption {
            display: inline-block;
            font-size: 12px;
            color: rgba(255,255,255,.8);
            margin-bottom: 24px;
        }

        .mgr-sales-card h3 {
            color: #ffffff;
            font-size: 18px;
            font-weight: 500;
            margin-bottom: 16px;
        }

        .mgr-sales-value {
            font-size: clamp(28px, 3.3vw, 46px);
            font-weight: 700;
            letter-spacing: -1.5px;
            line-height: 1.2;
            margin-bottom: 14px;
            overflow-wrap: anywhere;
        }

        .mgr-sales-note {
            font-size: 13px;
            line-height: 1.6;
            color: rgba(255,255,255,.7);
        }

        .mgr-sales-bottom {
            position: relative;
            padding-top: 28px;
            margin-top: 32px;
            border-top: 1px solid rgba(255,255,255,.2);
        }

        .mgr-sales-bottom-label {
            font-size: 13px;
            color: rgba(255,255,255,.7);
            margin-bottom: 10px;
        }

        .mgr-sales-bottom-value {
            font-size: 28px;
            font-weight: 700;
        }

        /* ANALYTICS PANEL */

        .mgr-panel {
            padding: 28px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            min-width: 0;
        }

        .mgr-panel h3 {
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 28px;
        }

        /* ORDER STATUS CHART */

        .mgr-chart-row {
            margin-bottom: 22px;
        }

        .mgr-chart-row:last-child {
            margin-bottom: 0;
        }

        .mgr-chart-label {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            font-size: 13px;
            margin-bottom: 10px;
        }

        .mgr-chart-name {
            display: flex;
            align-items: center;
            gap: 9px;
            color: #6a6a6a;
        }

        .mgr-chart-dot {
            width: 9px;
            height: 9px;
            border-radius: 50%;
        }

        .mgr-chart-track {
            width: 100%;
            height: 10px;
            overflow: hidden;
            border-radius: 999px;
            background: #f2f2f2;
        }

        .mgr-chart-fill {
            display: block;
            height: 100%;
            max-width: 100%;
            border-radius: 999px;
        }

        .mgr-chart-fill.pending,
        .mgr-chart-dot.pending {
            background: #d4a72c;
        }

        .mgr-chart-fill.paid,
        .mgr-chart-dot.paid {
            background: #198754;
        }

        .mgr-chart-fill.shipped,
        .mgr-chart-dot.shipped {
            background: #5384c9;
        }

        .mgr-chart-fill.delivered,
        .mgr-chart-dot.delivered {
            background: #38a169;
        }

        .mgr-chart-fill.cancelled,
        .mgr-chart-dot.cancelled {
            background: #ff385c;
        }

        /* TEAM OVERVIEW */

        .mgr-team-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 24px;
        }

        .mgr-team-card {
            padding: 28px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
        }

        .mgr-team-card-top {
            display: flex;
            justify-content: space-between;
            align-items: flex-start;
            gap: 16px;
        }

        .mgr-team-label {
            font-size: 14px;
            color: #6a6a6a;
            margin-bottom: 10px;
        }

        .mgr-team-value {
            font-size: 34px;
            font-weight: 700;
            line-height: 1.2;
            margin-bottom: 12px;
        }

        .mgr-team-caption {
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.6;
        }

        .mgr-team-icon {
            width: 54px;
            height: 54px;
            display: grid;
            place-items: center;
            flex-shrink: 0;
            background: #f7f7f7;
            border-radius: 12px;
        }

        .mgr-team-icon svg {
            width: 28px;
            height: 28px;
        }

        .mgr-team-action {
            display: inline-block;
            margin-top: 24px;
            color: #c9143b;
            font-size: 13px;
            font-weight: 600;
            text-decoration: none;
        }

        .mgr-team-action:hover {
            color: #c9143b;
            text-decoration: underline;
        }

        /* MANAGEMENT ACCESS */

        .mgr-access-grid {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 20px;
        }

        .mgr-access-card {
            display: flex;
            flex-direction: column;
            align-items: flex-start;
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
        }

        .mgr-access-card h3 {
            font-size: 17px;
            font-weight: 600;
            margin-bottom: 12px;
        }

        .mgr-access-card p {
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.7;
            margin-bottom: 24px;
        }

        .mgr-access-icon {
            width: 46px;
            height: 46px;
            display: grid;
            place-items: center;
            border-radius: 10px;
            background: #fff0f3;
            color: #c9143b;
            margin-bottom: 22px;
        }

        .mgr-access-icon svg {
            width: 24px;
            height: 24px;
        }

        /* BUTTONS */

        .mgr-primary-button,
        .mgr-secondary-button {
            display: inline-flex;
            justify-content: center;
            align-items: center;
            gap: 10px;
            min-height: 44px;
            padding: 12px 18px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
        }

        .mgr-primary-button {
            background: #e00b41;
            border: 1px solid #e00b41;
            color: #ffffff;
        }

        .mgr-primary-button:hover {
            background: #c9143b;
            border-color: #c9143b;
            color: #ffffff;
        }

        .mgr-secondary-button {
            background: #ffffff;
            border: 1px solid #222222;
            color: #222222;
        }

        .mgr-secondary-button:hover {
            background: #f7f7f7;
            color: #222222;
        }

        .mgr-access-card .mgr-primary-button,
        .mgr-access-card .mgr-secondary-button {
            margin-top: auto;
            width: 100%;
        }

        /* CREATE DELIVERY PANEL */

        .mgr-delivery-panel {
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            overflow: hidden;
            scroll-margin-top: 110px;
        }

        .mgr-delivery-panel summary {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 24px;
            background: #f7f7f7;
            cursor: pointer;
            list-style: none;
        }

        .mgr-delivery-panel summary::-webkit-details-marker {
            display: none;
        }

        .mgr-delivery-panel[open] summary {
            border-bottom: 1px solid #dddddd;
        }

        .mgr-delivery-panel summary h2 {
            font-size: 20px;
            font-weight: 600;
            margin: 0 0 8px;
        }

        .mgr-delivery-panel summary p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        .mgr-toggle-icon {
            display: grid;
            place-items: center;
            width: 36px;
            height: 36px;
            flex-shrink: 0;
            border: 1px solid #dddddd;
            border-radius: 50%;
            background: #ffffff;
            font-size: 22px;
            transition: transform .2s ease;
        }

        .mgr-delivery-panel[open] .mgr-toggle-icon {
            transform: rotate(45deg);
        }

        .mgr-form {
            padding: 28px;
        }

        .mgr-form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 24px;
        }

        .mgr-field {
            min-width: 0;
        }

        .mgr-field.full-width {
            grid-column: 1 / -1;
        }

        .mgr-field label {
            display: block;
            color: #222222;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .mgr-field input {
            width: 100%;
            min-height: 50px;
            padding: 12px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 14px;
        }

        .mgr-field input:focus {
            outline: 1px solid #222222;
            border-color: #222222;
        }

        .mgr-field-hint {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 8px;
        }

        /* PASSWORD VISIBILITY */

        .mgr-password-wrapper {
            position: relative;
        }

        .mgr-password-wrapper input {
            padding-right: 76px;
        }

        .mgr-password-toggle {
            position: absolute;
            top: 50%;
            right: 14px;
            transform: translateY(-50%);
            padding: 5px;
            background: transparent;
            border: none;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
        }

        .mgr-password-toggle:hover {
            text-decoration: underline;
        }

        .mgr-form-actions {
            display: flex;
            justify-content: flex-end;
            flex-wrap: wrap;
            gap: 12px;
            margin-top: 28px;
            padding-top: 24px;
            border-top: 1px solid #dddddd;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 1200px) {

            .mgr-layout {
                grid-template-columns: 220px minmax(0, 1fr);
            }

            .mgr-content {
                padding: 28px;
            }

            .mgr-kpi-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }

            .mgr-access-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 991px) {

            .mgr-layout {
                grid-template-columns: 1fr;
            }

            .mgr-sidebar {
                position: static;
                min-height: auto;
                padding: 16px;
                border-right: none;
                border-bottom: 1px solid #dddddd;
                display: flex;
                gap: 12px;
                overflow-x: auto;
            }

            .mgr-sidebar-group {
                display: flex;
                gap: 8px;
                margin: 0;
            }

            .mgr-sidebar-caption,
            .mgr-sidebar-account {
                display: none;
            }

            .mgr-sidebar-link {
                white-space: nowrap;
                margin: 0;
            }

            .mgr-performance {
                grid-template-columns: 1fr;
            }
        }

        @media (max-width: 743px) {

            .mgr-content {
                padding: 24px 16px;
            }

            .mgr-welcome h1 {
                font-size: 27px;
            }

            .mgr-kpi-grid {
                gap: 12px;
            }

            .mgr-kpi {
                padding: 18px;
            }

            .mgr-kpi-value {
                font-size: 26px;
            }

            .mgr-team-grid,
            .mgr-access-grid,
            .mgr-form-grid {
                grid-template-columns: 1fr;
            }

            .mgr-panel,
            .mgr-sales-card,
            .mgr-team-card,
            .mgr-form {
                padding: 22px;
            }

            .mgr-form-actions button {
                width: 100%;
            }
        }

        @media (prefers-reduced-motion: reduce) {

            .mgr-toggle-icon {
                transition: none;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<div class="mgr-layout">


    <%-- MANAGER SIDEBAR --%>

    <aside class="mgr-sidebar">

        <div class="mgr-sidebar-group">

            <div class="mgr-sidebar-caption">
                Management
            </div>

            <a href="${pageContext.request.contextPath}/manager/dashboard"
               class="mgr-sidebar-link active"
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


            <a href="${pageContext.request.contextPath}/manager/admins"
               class="mgr-sidebar-link">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <path d="M12 3 21 7v6c0 4-9 8-9 8s-9-4-9-8V7l9-4Z"/>

                    <path d="m8 12 3 3 5-6"/>

                </svg>

                Administrators

            </a>


            <a href="#deliveryPanel"
               onclick="openDeliveryPanel(); return false;"
               class="mgr-sidebar-link">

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

                Add Delivery

            </a>

        </div>


        <%-- STORE ADMINISTRATION --%>

        <div class="mgr-sidebar-group">

            <div class="mgr-sidebar-caption">
                Store Operations
            </div>


            <a href="${pageContext.request.contextPath}/admin/dashboard"
               class="mgr-sidebar-link">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     aria-hidden="true">

                    <rect x="3" y="3" width="18" height="18" rx="2"/>

                    <path d="M3 10h18M10 10v11"/>

                </svg>

                Admin Dashboard

            </a>


            <a href="${pageContext.request.contextPath}/admin/products"
               class="mgr-sidebar-link">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     aria-hidden="true">

                    <path d="M4 7h16l1 14H3L4 7Z"/>

                    <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                </svg>

                Products

            </a>

<a href="${pageContext.request.contextPath}/admin/categories"
               class="mgr-sidebar-link">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     aria-hidden="true">

                    <path d="M4 7h16l1 14H3L4 7Z"/>

                    <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                </svg>

                Categories

            </a>


            <a href="${pageContext.request.contextPath}/admin/inventory"
               class="mgr-sidebar-link">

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
               class="mgr-sidebar-link">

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


            <a href="${pageContext.request.contextPath}/admin/users"
               class="mgr-sidebar-link">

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

        </div>


        <%-- ACCOUNT INFORMATION --%>

        <div class="mgr-sidebar-account">

            <div class="mgr-account-name">

                <c:out value="${currentUser.username}" />

            </div>

            <div class="mgr-account-role">

                Manager Account

            </div>

        </div>

    </aside>


    <%-- MAIN CONTENT --%>

    <main class="mgr-content">


        <%-- WELCOME SECTION --%>

        <section class="mgr-welcome">

            <div>

                <span class="mgr-eyebrow">

                    MANAGEMENT WORKSPACE

                </span>

                <h1>

                    Welcome back,
                    <c:out value="${currentUser.username}" />

                </h1>

                <p>

                    Monitor your business and manage your store operations.

                </p>

            </div>

            <span class="mgr-role-badge">

                MANAGER

            </span>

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


        <%-- STORE OVERVIEW --%>

        <section class="mgr-section">

            <div class="mgr-section-heading">

                <h2>Business overview</h2>

                <span>Store statistics</span>

            </div>


            <div class="mgr-kpi-grid">


                <%-- TOTAL USERS --%>

                <article class="mgr-kpi">

                    <div class="mgr-kpi-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <circle cx="9" cy="8" r="3"/>

                            <path d="M2 21v-2a7 7 0 0 1 14 0v2"/>

                            <path d="M16 5a3 3 0 0 1 0 6M18 14a5 5 0 0 1 4 5v2"/>

                        </svg>

                    </div>

                    <div class="mgr-kpi-label">

                        Total users

                    </div>

                    <div class="mgr-kpi-value">

                        <c:out value="${totalUsers}" default="0" />

                    </div>

                    <div class="mgr-kpi-caption">

                        All registered accounts

                    </div>

                </article>


                <%-- TOTAL CUSTOMERS --%>

                <article class="mgr-kpi">

                    <div class="mgr-kpi-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <circle cx="12" cy="8" r="4"/>

                            <path d="M4 21v-2a8 8 0 0 1 16 0v2"/>

                        </svg>

                    </div>

                    <div class="mgr-kpi-label">

                        Total customers

                    </div>

                    <div class="mgr-kpi-value">

                        <c:out value="${totalCustomers}" default="0" />

                    </div>

                    <div class="mgr-kpi-caption">

                        Registered customer accounts

                    </div>

                </article>


                <%-- TOTAL PRODUCTS --%>

                <article class="mgr-kpi">

                    <div class="mgr-kpi-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <path d="M4 7h16l1 14H3L4 7Z"/>

                            <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                        </svg>

                    </div>

                    <div class="mgr-kpi-label">

                        Total products

                    </div>

                    <div class="mgr-kpi-value">

                        <c:out value="${totalProducts}" default="0" />

                    </div>

                    <div class="mgr-kpi-caption">

                        Active and inactive products

                    </div>

                </article>


                <%-- TOTAL ORDERS --%>

                <article class="mgr-kpi">

                    <div class="mgr-kpi-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <rect x="4" y="6" width="16" height="15" rx="2"/>

                            <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                        </svg>

                    </div>

                    <div class="mgr-kpi-label">

                        Total orders

                    </div>

                    <div class="mgr-kpi-value">

                        <c:out value="${totalOrders}" default="0" />

                    </div>

                    <div class="mgr-kpi-caption">

                        All customer orders

                    </div>

                </article>

            </div>

        </section>


        <%-- BUSINESS PERFORMANCE --%>

        <section class="mgr-section">

            <div class="mgr-section-heading">

                <h2>Business performance</h2>

            </div>


            <div class="mgr-performance">


                <%-- SALES HERO CARD --%>

                <article class="mgr-sales-card">

                    <div class="mgr-sales-content">

                        <span class="mgr-sales-caption">

                            STORE PERFORMANCE

                        </span>

                        <h3>Total sales</h3>

                        <div class="mgr-sales-value">

                            <fmt:formatNumber
                                value="${totalSales}"
                                minFractionDigits="2"
                                maxFractionDigits="2" />

                        </div>

                        <div class="mgr-sales-note">

                            Paid payments from non-cancelled orders.

                        </div>

                    </div>


                    <div class="mgr-sales-bottom">

                        <div class="mgr-sales-bottom-label">

                            Active catalog products

                        </div>

                        <div class="mgr-sales-bottom-value">

                            <c:out value="${activeProducts}" default="0" />

                        </div>

                    </div>

                </article>


                <%-- ORDER STATUS CHART --%>

                <article class="mgr-panel">

                    <h3>Order status distribution</h3>


                    <%-- PENDING --%>

                    <div class="mgr-chart-row">

                        <div class="mgr-chart-label">

                            <span class="mgr-chart-name">

                                <span class="mgr-chart-dot pending"></span>

                                Pending

                            </span>

                            <strong>

                                <c:out value="${pendingOrders}" default="0" />

                            </strong>

                        </div>

                        <div class="mgr-chart-track">

                            <span class="mgr-chart-fill pending"
                                  style="width: ${totalOrders gt 0 ? pendingOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>


                    <%-- PAID --%>

                    <div class="mgr-chart-row">

                        <div class="mgr-chart-label">

                            <span class="mgr-chart-name">

                                <span class="mgr-chart-dot paid"></span>

                                Paid

                            </span>

                            <strong>

                                <c:out value="${paidOrders}" default="0" />

                            </strong>

                        </div>

                        <div class="mgr-chart-track">

                            <span class="mgr-chart-fill paid"
                                  style="width: ${totalOrders gt 0 ? paidOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>


                    <%-- SHIPPED --%>

                    <div class="mgr-chart-row">

                        <div class="mgr-chart-label">

                            <span class="mgr-chart-name">

                                <span class="mgr-chart-dot shipped"></span>

                                Shipped

                            </span>

                            <strong>

                                <c:out value="${shippedOrders}" default="0" />

                            </strong>

                        </div>

                        <div class="mgr-chart-track">

                            <span class="mgr-chart-fill shipped"
                                  style="width: ${totalOrders gt 0 ? shippedOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>


                    <%-- DELIVERED --%>

                    <div class="mgr-chart-row">

                        <div class="mgr-chart-label">

                            <span class="mgr-chart-name">

                                <span class="mgr-chart-dot delivered"></span>

                                Delivered

                            </span>

                            <strong>

                                <c:out value="${deliveredOrders}" default="0" />

                            </strong>

                        </div>

                        <div class="mgr-chart-track">

                            <span class="mgr-chart-fill delivered"
                                  style="width: ${totalOrders gt 0 ? deliveredOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>


                    <%-- CANCELLED --%>

                    <div class="mgr-chart-row">

                        <div class="mgr-chart-label">

                            <span class="mgr-chart-name">

                                <span class="mgr-chart-dot cancelled"></span>

                                Cancelled

                            </span>

                            <strong>

                                <c:out value="${cancelledOrders}" default="0" />

                            </strong>

                        </div>

                        <div class="mgr-chart-track">

                            <span class="mgr-chart-fill cancelled"
                                  style="width: ${totalOrders gt 0 ? cancelledOrders * 100.0 / totalOrders : 0}%">

                            </span>

                        </div>

                    </div>

                </article>

            </div>

        </section>


        <%-- TEAM OVERVIEW --%>

        <section class="mgr-section">

            <div class="mgr-section-heading">

                <h2>Team overview</h2>

                <span>Administration and delivery</span>

            </div>


            <div class="mgr-team-grid">


                <%-- ADMIN ACCOUNTS --%>

                <article class="mgr-team-card">

                    <div class="mgr-team-card-top">

                        <div>

                            <div class="mgr-team-label">

                                Administrator accounts

                            </div>

                            <div class="mgr-team-value">

                                <c:out value="${totalAdmins}" default="0" />

                            </div>

                            <div class="mgr-team-caption">

                                Registered accounts with ADMIN role.

                            </div>

                        </div>

                        <div class="mgr-team-icon">

                            <svg viewBox="0 0 24 24"
                                 fill="none"
                                 stroke="currentColor"
                                 stroke-width="1.7"
                                 aria-hidden="true">

                                <path d="M12 3 21 7v6c0 4-9 8-9 8s-9-4-9-8V7l9-4Z"/>

                                <path d="m8 12 3 3 5-6"/>

                            </svg>

                        </div>

                    </div>

                    <a href="${pageContext.request.contextPath}/manager/admins"
                       class="mgr-team-action">

                        Manage Administrators &rarr;

                    </a>

                </article>


                <%-- DELIVERY PERSONNEL --%>

                <article class="mgr-team-card">

                    <div class="mgr-team-card-top">

                        <div>

                            <div class="mgr-team-label">

                                Delivery personnel

                            </div>

                            <div class="mgr-team-value">

                                <c:out value="${totalDelivery}" default="0" />

                            </div>

                            <div class="mgr-team-caption">

                                Registered delivery accounts.

                            </div>

                        </div>

                        <div class="mgr-team-icon">

                            <svg viewBox="0 0 24 24"
                                 fill="none"
                                 stroke="currentColor"
                                 stroke-width="1.7"
                                 aria-hidden="true">

                                <rect x="2" y="5"
                                      width="13" height="13" rx="1"/>

                                <path d="M15 9h4l3 4v5h-7"/>

                                <circle cx="6" cy="19" r="2"/>

                                <circle cx="18" cy="19" r="2"/>

                            </svg>

                        </div>

                    </div>

                    <a href="${pageContext.request.contextPath}/admin/users"
                       class="mgr-team-action">

                        Manage Delivery Accounts &rarr;

                    </a>

                </article>

            </div>

        </section>


        <%-- MANAGEMENT ACCESS --%>

        <section class="mgr-section">

            <div class="mgr-section-heading">

                <h2>Management access</h2>

                <span>Manage your workspace</span>

            </div>


            <div class="mgr-access-grid">


                <%-- ADMIN MANAGEMENT --%>

                <article class="mgr-access-card">

                    <div class="mgr-access-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <circle cx="10" cy="8" r="4"/>

                            <path d="M2 21v-2a8 8 0 0 1 16 0v2"/>

                            <path d="M20 7v6M17 10h6"/>

                        </svg>

                    </div>

                    <h3>Admin Management</h3>

                    <p>

                        Create administrator accounts and manage
                        their account access.

                    </p>

                    <a href="${pageContext.request.contextPath}/manager/admins"
                       class="mgr-primary-button">

                        Manage Admin Accounts

                    </a>

                </article>


                <%-- STORE ADMINISTRATION --%>

                <article class="mgr-access-card">

                    <div class="mgr-access-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.7"
                             aria-hidden="true">

                            <rect x="3" y="3" width="18" height="18" rx="2"/>

                            <path d="M3 10h18M10 10v11"/>

                        </svg>

                    </div>

                    <h3>Store Administration</h3>

                    <p>

                        Access the administration dashboard
                        and manage daily store operations.

                    </p>

                    <a href="${pageContext.request.contextPath}/admin/dashboard"
                       class="mgr-secondary-button">

                        Open Admin Dashboard

                    </a>

                </article>


                <%-- DELIVERY MANAGEMENT --%>

                <article class="mgr-access-card">

                    <div class="mgr-access-icon">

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

                        Create new delivery personnel accounts
                        directly from your management workspace.

                    </p>

                    <button type="button"
                            class="mgr-secondary-button"
                            onclick="openDeliveryPanel()">

                        + Add Delivery

                    </button>

                </article>

            </div>

        </section>


        <%-- CREATE DELIVERY ACCOUNT --%>

        <section class="mgr-section">

            <details class="mgr-delivery-panel"
                     id="deliveryPanel">

                <summary>

                    <div>

                        <h2>Create delivery account</h2>

                        <p>

                            Register a new member of your delivery team.

                        </p>

                    </div>

                    <span class="mgr-toggle-icon"
                          aria-hidden="true">

                        +

                    </span>

                </summary>


                <form action="${pageContext.request.contextPath}/admin/users"
                      method="post"
                      class="mgr-form">

                    <input type="hidden"
                           name="action"
                           value="create">

                    <input type="hidden"
                           name="role"
                           value="DELIVERY">


                    <div class="mgr-form-grid">


                        <%-- USERNAME --%>

                        <div class="mgr-field">

                            <label for="deliveryUsername">

                                Username

                            </label>

                            <input type="text"
                                   id="deliveryUsername"
                                   name="username"
                                   minlength="3"
                                   maxlength="50"
                                   placeholder="Enter username"
                                   autocomplete="username"
                                   required>

                        </div>


                        <%-- EMAIL --%>

                        <div class="mgr-field">

                            <label for="deliveryEmail">

                                Email address

                            </label>

                            <input type="email"
                                   id="deliveryEmail"
                                   name="email"
                                   maxlength="255"
                                   placeholder="Enter email address"
                                   autocomplete="email"
                                   required>

                        </div>


                        <%-- PASSWORD --%>

                        <div class="mgr-field full-width">

                            <label for="deliveryPassword">

                                Password

                            </label>

                            <div class="mgr-password-wrapper">

                                <input type="password"
                                       id="deliveryPassword"
                                       name="password"
                                       minlength="8"
                                       maxlength="255"
                                       placeholder="Create a password"
                                       autocomplete="new-password"
                                       required>

                                <button type="button"
                                        class="mgr-password-toggle"
                                        onclick="toggleDeliveryPassword(this)"
                                        aria-controls="deliveryPassword"
                                        aria-pressed="false">

                                    Show

                                </button>

                            </div>

                            <div class="mgr-field-hint">

                                Use at least 8 characters.

                            </div>

                        </div>


                        <%-- PHONE --%>

                        <div class="mgr-field">

                            <label for="deliveryPhone">

                                Phone number (Optional)

                            </label>

                            <input type="tel"
                                   id="deliveryPhone"
                                   name="phone"
                                   maxlength="20"
                                   placeholder="Enter phone number"
                                   autocomplete="tel">

                        </div>


                        <%-- VEHICLE --%>

                        <div class="mgr-field">

                            <label for="deliveryVehicle">

                                Vehicle (Optional)

                            </label>

                            <input type="text"
                                   id="deliveryVehicle"
                                   name="vehicle"
                                   maxlength="100"
                                   placeholder="Motorcycle, car, van...">

                        </div>

                    </div>


                    <%-- FORM ACTIONS --%>

                    <div class="mgr-form-actions">

                        <button type="button"
                                class="mgr-secondary-button"
                                onclick="document.getElementById('deliveryPanel').open = false;">

                            Cancel

                        </button>

                        <button type="submit"
                                class="mgr-primary-button">

                            Create Delivery

                        </button>

                    </div>

                </form>

            </details>

        </section>

    </main>

</div>


<jsp:include page="/views/common/footer.jsp" />


<script>

    // OPEN DELIVERY ACCOUNT FORM

    function openDeliveryPanel() {

        const panel = document.getElementById(
            "deliveryPanel"
        );

        if (!panel) {
            return;
        }

        panel.open = true;

        panel.scrollIntoView({

            behavior: window.matchMedia(
                "(prefers-reduced-motion: reduce)"
            ).matches ? "auto" : "smooth",

            block: "start"

        });

        const username = document.getElementById(
            "deliveryUsername"
        );

        if (username) {

            username.focus({
                preventScroll: true
            });

        }
    }


    // DELIVERY PASSWORD VISIBILITY

    function toggleDeliveryPassword(button) {

        const input = document.getElementById(
            "deliveryPassword"
        );

        if (!input) {
            return;
        }

        const isHidden = input.type === "password";

        input.type = isHidden
            ? "text"
            : "password";

        button.textContent = isHidden
            ? "Hide"
            : "Show";

        button.setAttribute(
            "aria-pressed",
            String(isHidden)
        );
    }

</script>

</body>
</html>