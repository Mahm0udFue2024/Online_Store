<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>User Management | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* USER MANAGEMENT PAGE */

        .um-page {
            max-width: 1440px;
            min-height: 75vh;
            margin: 0 auto;
            padding: 48px 40px;
            color: #222222;
        }

        /* NAVIGATION */

        .um-back {
            display: inline-block;
            color: #222222;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 28px;
            text-decoration: none;
        }

        .um-back:hover {
            color: #222222;
            text-decoration: underline;
        }

        .um-navigation {
            display: flex;
            align-items: center;
            gap: 28px;
            border-bottom: 1px solid #dddddd;
            margin-bottom: 36px;
            overflow-x: auto;
        }

        .um-nav-link {
            display: block;
            padding: 14px 0;
            color: #6a6a6a;
            font-size: 14px;
            font-weight: 500;
            white-space: nowrap;
            text-decoration: none;
            border-bottom: 2px solid transparent;
        }

        .um-nav-link:hover {
            color: #222222;
        }

        .um-nav-link.active {
            color: #222222;
            font-weight: 600;
            border-bottom-color: #222222;
        }

        /* PAGE HEADING */

        .um-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 24px;
            margin-bottom: 36px;
        }

        .um-eyebrow {
            display: inline-block;
            padding: 7px 14px;
            background: #fff0f3;
            color: #c9143b;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .um-heading h1 {
            color: #222222;
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            margin-bottom: 10px;
        }

        .um-heading p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        /* BUTTONS */

        .um-primary-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            min-height: 46px;
            padding: 12px 22px;
            background: #e00b41;
            color: #ffffff;
            border: 1px solid #e00b41;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
        }

        .um-primary-button:hover {
            background: #c9143b;
            border-color: #c9143b;
            color: #ffffff;
        }

        /* STATISTICS */

        .um-stats {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 24px;
            margin-bottom: 36px;
        }

        .um-stat-card {
            display: flex;
            align-items: flex-start;
            gap: 18px;
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
        }

        .um-stat-icon {
            display: grid;
            place-items: center;
            width: 48px;
            height: 48px;
            flex-shrink: 0;
            border-radius: 10px;
            background: #fff0f3;
            color: #c9143b;
        }

        .um-stat-icon.customer {
            background: #eaf2ff;
            color: #2457a7;
        }

        .um-stat-icon.delivery {
            background: #e8f5ee;
            color: #146c43;
        }

        .um-stat-icon svg {
            width: 25px;
            height: 25px;
        }

        .um-stat-label {
            color: #6a6a6a;
            font-size: 13px;
            margin-bottom: 8px;
        }

        .um-stat-value {
            color: #222222;
            font-size: 32px;
            font-weight: 700;
            line-height: 1.2;
        }

        .um-stat-caption {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 8px;
        }

        /* CREATE USER PANEL */

        .um-create-panel {
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            overflow: hidden;
            margin-bottom: 36px;
            scroll-margin-top: 110px;
        }

        .um-create-panel summary {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 24px;
            background: #f7f7f7;
            cursor: pointer;
            list-style: none;
        }

        .um-create-panel summary::-webkit-details-marker {
            display: none;
        }

        .um-create-panel[open] summary {
            border-bottom: 1px solid #dddddd;
        }

        .um-create-panel summary h2 {
            font-size: 20px;
            font-weight: 600;
            margin: 0 0 6px;
        }

        .um-create-panel summary p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        .um-panel-toggle {
            display: grid;
            place-items: center;
            width: 36px;
            height: 36px;
            flex-shrink: 0;
            border: 1px solid #dddddd;
            border-radius: 50%;
            background: #ffffff;
            color: #222222;
            font-size: 22px;
            transition: transform .2s ease;
        }

        .um-create-panel[open] .um-panel-toggle {
            transform: rotate(45deg);
        }

        .um-form-content {
            padding: 28px;
        }

        /* FORM SECTIONS */

        .um-form-section {
            margin-bottom: 28px;
            padding-bottom: 28px;
            border-bottom: 1px solid #dddddd;
        }

        .um-form-section h3 {
            font-size: 17px;
            font-weight: 600;
            margin-bottom: 22px;
        }

        .um-form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 24px;
        }

        .um-field {
            min-width: 0;
        }

        .um-field.full-width {
            grid-column: 1 / -1;
        }

        .um-field label {
            display: block;
            font-size: 13px;
            font-weight: 600;
            color: #222222;
            margin-bottom: 8px;
        }

        .um-field input,
        .um-field select {
            width: 100%;
            min-height: 50px;
            padding: 12px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 14px;
        }

        .um-field input:focus,
        .um-field select:focus {
            outline: 1px solid #222222;
            border-color: #222222;
        }

        .um-field input::placeholder {
            color: #929292;
        }

        .um-field-hint {
            color: #6a6a6a;
            font-size: 12px;
            line-height: 1.6;
            margin-top: 8px;
        }

        /* PASSWORD VISIBILITY */

        .um-password-wrapper {
            position: relative;
        }

        .um-password-wrapper input {
            padding-right: 76px;
        }

        .um-password-toggle {
            position: absolute;
            right: 14px;
            top: 50%;
            transform: translateY(-50%);
            border: none;
            background: transparent;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
        }

        .um-password-toggle:hover {
            text-decoration: underline;
        }

        /* ROLE SELECTOR */

        .um-role-options {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 16px;
        }

        .um-role-option {
            display: flex;
            align-items: center;
            gap: 14px;
            padding: 20px;
            border: 1px solid #dddddd;
            border-radius: 12px;
            background: #ffffff;
            cursor: pointer;
        }

        .um-role-option:hover {
            border-color: #222222;
        }

        .um-role-option:has(input:checked) {
            border-color: #222222;
            box-shadow: inset 0 0 0 1px #222222;
            background: #f7f7f7;
        }

        .um-role-option input {
            width: 18px;
            height: 18px;
            accent-color: #ff385c;
            flex-shrink: 0;
        }

        .um-role-title {
            display: block;
            font-size: 14px;
            color: #222222;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .um-role-description {
            display: block;
            font-size: 12px;
            color: #6a6a6a;
            line-height: 1.5;
        }

        .um-vehicle-field {
            margin-top: 24px;
        }

        .um-vehicle-field[hidden] {
            display: none !important;
        }

        .um-form-actions {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            gap: 12px;
            margin-top: 28px;
        }

        /* USERS PANEL */

        .um-users-panel {
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            overflow: hidden;
        }

        .um-users-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
            padding: 24px;
            border-bottom: 1px solid #dddddd;
        }

        .um-users-header h2 {
            color: #222222;
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .um-users-header p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        /* SEARCH AND FILTERS */

        .um-filters {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            padding: 20px 24px;
            border-bottom: 1px solid #dddddd;
        }

        .um-search-wrapper {
            position: relative;
            flex: 1;
            min-width: 200px;
            max-width: 420px;
        }

        .um-search-wrapper svg {
            position: absolute;
            top: 50%;
            left: 15px;
            transform: translateY(-50%);
            width: 18px;
            height: 18px;
            color: #6a6a6a;
        }

        .um-search {
            width: 100%;
            min-height: 44px;
            padding: 10px 16px 10px 44px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 999px;
            color: #222222;
            font-size: 13px;
        }

        .um-filter {
            min-height: 44px;
            padding: 10px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 13px;
        }

        /* USERS TABLE */

        .um-table-wrapper {
            overflow-x: auto;
        }

        .um-table {
            width: 100%;
            min-width: 900px;
            border-collapse: collapse;
        }

        .um-table th {
            padding: 16px 20px;
            background: #f7f7f7;
            color: #6a6a6a;
            border-bottom: 1px solid #dddddd;
            font-size: 12px;
            font-weight: 600;
            text-align: left;
            white-space: nowrap;
        }

        .um-table td {
            padding: 22px 20px;
            color: #222222;
            font-size: 14px;
            border-bottom: 1px solid #ebebeb;
            vertical-align: middle;
        }

        .um-table tbody tr:hover {
            background: #fcfcfc;
        }

        .um-table tbody tr:last-child td {
            border-bottom: none;
        }

        .um-table tr[hidden] {
            display: none !important;
        }

        /* USER IDENTITY */

        .um-user-cell {
            display: flex;
            align-items: center;
            gap: 14px;
            min-width: 180px;
        }

        .um-avatar {
            display: grid;
            place-items: center;
            width: 46px;
            height: 46px;
            flex-shrink: 0;
            border-radius: 50%;
            background: #fff0f3;
            color: #c9143b;
            font-size: 18px;
            font-weight: 600;
            text-transform: uppercase;
        }

        .um-avatar.delivery {
            background: #e8f5ee;
            color: #146c43;
        }

        .um-user-name {
            color: #222222;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 5px;
            overflow-wrap: anywhere;
        }

        .um-user-id {
            color: #6a6a6a;
            font-size: 12px;
        }

        .um-user-email {
            color: #6a6a6a;
            font-size: 13px;
            overflow-wrap: anywhere;
        }

        /* ROLE BADGES */

        .um-role-badge {
            display: inline-block;
            padding: 7px 12px;
            border-radius: 999px;
            background: #eaf2ff;
            color: #2457a7;
            font-size: 12px;
            font-weight: 600;
        }

        .um-role-badge.delivery {
            background: #f2f2f2;
            color: #555555;
        }

        /* ACCOUNT STATUS */

        .um-status {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 7px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        .um-status.active {
            background: #e8f5ee;
            color: #146c43;
        }

        .um-status.inactive {
            background: #fff0f3;
            color: #c13515;
        }

        .um-status-dot {
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: currentColor;
        }

        /* MANAGEMENT ACTIONS */

        .um-actions {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
        }

        .um-actions form {
            margin: 0;
        }

        .um-action-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            min-height: 36px;
            padding: 8px 13px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            white-space: nowrap;
        }

        .um-action-button:hover {
            background: #f7f7f7;
            border-color: #222222;
        }

        .um-action-button.delete {
            border-color: #ffd1da;
            color: #c13515;
        }

        .um-action-button.delete:hover {
            background: #fff0f3;
        }

        .um-role-form {
            display: flex;
            align-items: center;
            gap: 8px;
        }

        .um-role-select {
            min-height: 36px;
            padding: 7px 10px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 12px;
        }

        /* EMPTY STATE */

        .um-empty {
            padding: 48px 24px !important;
            text-align: center;
        }

        .um-empty h3 {
            font-size: 20px;
            color: #222222;
            font-weight: 600;
            margin-bottom: 10px;
        }

        .um-empty p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        .um-table-footer {
            padding: 18px 24px;
            background: #f7f7f7;
            border-top: 1px solid #dddddd;
            font-size: 13px;
            color: #6a6a6a;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 991px) {

            .um-page {
                padding: 32px 24px;
            }

            .um-stats {
                gap: 16px;
            }

            .um-stat-card {
                flex-direction: column;
                padding: 20px;
                gap: 14px;
            }
        }

        @media (max-width: 743px) {

            .um-page {
                padding: 24px 16px;
            }

            .um-heading h1 {
                font-size: 27px;
            }

            .um-stats {
                grid-template-columns: 1fr;
            }

            .um-stat-card {
                flex-direction: row;
            }

            .um-form-grid,
            .um-role-options {
                grid-template-columns: 1fr;
            }

            .um-form-content {
                padding: 20px;
            }

            .um-filters {
                flex-direction: column;
                align-items: stretch;
                padding: 20px;
            }

            .um-search-wrapper {
                min-width: 0;
                max-width: none;
            }

            .um-filter {
                width: 100%;
            }

            .um-form-actions button {
                width: 100%;
            }
        }

        @media (prefers-reduced-motion: reduce) {

            .um-panel-toggle {
                transition: none;
            }
        }

        .um-inline-error { color: #b42318; font-size: 13px; margin-top: 8px; }
        #createUserForm [aria-invalid="true"] { border-color: #b42318; }
        #createUserForm [hidden] { display: none !important; }
    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="um-page">

<%-- BACK TO DASHBOARD --%>

    <a href="${pageContext.request.contextPath}/admin/dashboard"
       class="um-back">

        &larr; Back to Dashboard

    </a>

<%-- MANAGEMENT NAVIGATION --%>

    <nav class="um-navigation"
         aria-label="Store management">

        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="um-nav-link">

            Overview

        </a>

        <a href="${pageContext.request.contextPath}/admin/products"
           class="um-nav-link">

            Products

        </a>

<a href="${pageContext.request.contextPath}/admin/categories"
           class="um-nav-link">

            Categories

        </a>

        <a href="${pageContext.request.contextPath}/admin/inventory"
           class="um-nav-link">

            Inventory

        </a>

        <a href="${pageContext.request.contextPath}/admin/orders"
           class="um-nav-link">

            Orders

        </a>

        <a href="${pageContext.request.contextPath}/admin/users"
           class="um-nav-link active"
           aria-current="page">

            Users

        </a>

    </nav>

<%-- PAGE HEADING --%>

    <section class="um-heading">

        <div>

            <span class="um-eyebrow">

                STORE MANAGEMENT

            </span>

            <h1>User management</h1>

            <p>

                Manage customer accounts and delivery personnel.

            </p>

        </div>

        <button type="button"
                class="um-primary-button"
                onclick="openCreateUser()">

            <span aria-hidden="true">+</span>

            Create New User

        </button>

    </section>

    <%-- Only successful actions use a green notification. --%>
    <c:if test="${not empty param.message}">
        <c:set var="successMessage" value="${param.message eq 'created' or param.message eq 'updated' or param.message eq 'deleted' or param.message eq 'roleUpdated'}" />
        <div class="alert ${successMessage ? 'alert-success' : 'alert-danger'}" role="alert">
            <c:choose>
                <c:when test="${param.message eq 'created'}">User created successfully.</c:when>
                <c:when test="${param.message eq 'updated'}">Account updated successfully.</c:when>
                <c:when test="${param.message eq 'deleted'}">User deleted successfully.</c:when>
                <c:when test="${param.message eq 'roleUpdated'}">User role updated successfully.</c:when>
                <c:otherwise><c:out value="${param.message}" /></c:otherwise>
            </c:choose>
        </div>
    </c:if>
    <c:if test="${not empty param.error}">
        <div class="alert alert-danger" role="alert"><c:out value="${param.error}" /></div>
    </c:if>

    <%-- USER STATISTICS --%>

    <section class="um-stats">

<%-- TOTAL MANAGED USERS --%>

        <article class="um-stat-card">

            <div class="um-stat-icon">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     aria-hidden="true">

                    <circle cx="9" cy="8" r="3"/>

                    <path d="M2 21v-2a7 7 0 0 1 14 0v2"/>

                    <path d="M16 5a3 3 0 0 1 0 6M18 14a5 5 0 0 1 4 5v2"/>

                </svg>

            </div>

            <div>

                <div class="um-stat-label">

                    Managed accounts

                </div>

                <div class="um-stat-value">

                    <c:out value="${totalCustomers + totalDelivery}"
                           default="0" />

                </div>

                <div class="um-stat-caption">

                    Customers and delivery users

                </div>

            </div>

        </article>

<%-- CUSTOMER STATISTICS --%>

        <article class="um-stat-card">

            <div class="um-stat-icon customer">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     aria-hidden="true">

                    <circle cx="12" cy="8" r="4"/>

                    <path d="M4 21v-2a8 8 0 0 1 16 0v2"/>

                </svg>

            </div>

            <div>

                <div class="um-stat-label">

                    Total customers

                </div>

                <div class="um-stat-value">

                    <c:out value="${totalCustomers}" default="0" />

                </div>

                <div class="um-stat-caption">

                    Registered customer accounts

                </div>

            </div>

        </article>

<%-- DELIVERY STATISTICS --%>

        <article class="um-stat-card">

            <div class="um-stat-icon delivery">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <rect x="2" y="5"
                          width="13" height="13" rx="1"/>

                    <path d="M15 9h4l3 4v5h-7"/>

                    <circle cx="6" cy="19" r="2"/>

                    <circle cx="18" cy="19" r="2"/>

                </svg>

            </div>

            <div>

                <div class="um-stat-label">

                    Delivery personnel

                </div>

                <div class="um-stat-value">

                    <c:out value="${totalDelivery}" default="0" />

                </div>

                <div class="um-stat-caption">

                    Registered delivery accounts

                </div>

            </div>

        </article>

    </section>

<%-- CREATE USER PANEL --%>

    <details class="um-create-panel"
             id="createUserPanel" ${not empty param.createError ? 'open' : ''}>

        <summary>

            <div>

                <h2>Create a new account</h2>

                <p>

                    Set up a customer or delivery account.

                </p>

            </div>

            <span class="um-panel-toggle"
                  aria-hidden="true">

                +

            </span>

        </summary>

        <div class="um-form-content">

            <form id="createUserForm" action="${pageContext.request.contextPath}/admin/users"
                  method="post">

                <input type="hidden"
                       name="action"
                       value="create">

<div id="createUserError" class="alert alert-danger" role="alert"
                     ${empty param.createError ? 'hidden' : ''}>
                    <c:choose>
                        <c:when test="${param.createError eq 'emailExists'}">This email is already registered.</c:when>
                        <c:when test="${param.createError eq 'usernameExists'}">This username is already taken.</c:when>
                        <c:when test="${param.createError eq 'invalidEmail'}">Please enter a valid email address.</c:when>
                        <c:otherwise>Please check your input or try again.</c:otherwise>
                    </c:choose>
                </div>

                <%-- ACCOUNT INFORMATION --%>

                <section class="um-form-section">

                    <h3>Account information</h3>

                    <div class="um-form-grid">

<%-- USERNAME --%>

                        <div class="um-field">

                            <label for="username">

                                Username

                            </label>

                            <input type="text"
                                   id="username"
                                   name="username"
                                   maxlength="50"
                                   placeholder="Enter username"
                                   autocomplete="username"
                                   required>
                            <div id="usernameError" class="um-inline-error" role="alert" hidden></div>

                        </div>

<%-- EMAIL --%>

                        <div class="um-field">

                            <label for="email">

                                Email address

                            </label>

                            <input type="email"
                                   id="email"
                                   name="email"
                                   maxlength="255"
                                   placeholder="Enter email address"
                                   autocomplete="email"
                                   required>
                            <div id="emailError" class="um-inline-error" role="alert" hidden></div>

                        </div>

<%-- PASSWORD --%>

                        <div class="um-field full-width">

                            <label for="password">

                                Password

                            </label>

                            <div class="um-password-wrapper">

                                <input type="password"
                                       id="password"
                                       name="password"
                                       placeholder="Create a password"
                                       autocomplete="new-password"
                                       required>

                                <button type="button"
                                        class="um-password-toggle"
                                        onclick="toggleUserPassword(this)"
                                        aria-controls="password"
                                        aria-pressed="false">

                                    Show

                                </button>

                            </div>

                        </div>

                    </div>

                </section>

<%-- CONTACT INFORMATION --%>

                <section class="um-form-section">

                    <h3>Contact information</h3>

                    <div class="um-form-grid">

<%-- PHONE --%>

                        <div class="um-field">

                            <label for="phone">

                                Phone number

                            </label>

                            <input type="tel"
                                   id="phone"
                                   name="phone"
                                   maxlength="20"
                                   placeholder="Enter phone number"
                                   autocomplete="tel">

                        </div>

<%-- ADDRESS --%>

                        <div class="um-field">

                            <label for="address">

                                Address

                            </label>

                            <input type="text"
                                   id="address"
                                   name="address"
                                   maxlength="500"
                                   placeholder="Enter address"
                                   autocomplete="street-address">

                        </div>

                    </div>

                </section>

<%-- ROLE SELECTION --%>

                <section>

                    <h3 class="mb-4"
                        style="font-size: 17px; font-weight: 600;">

                        Select account role

                    </h3>

                    <div class="um-role-options"
                         role="group"
                         aria-label="User role">

<%-- CUSTOMER ROLE --%>

                        <label class="um-role-option">

                            <input type="radio"
                                   name="role"
                                   value="CUSTOMER"
                                   onchange="updateVehicleField()"
                                   checked
                                   required>

                            <span>

                                <span class="um-role-title">

                                    Customer

                                </span>

                                <span class="um-role-description">

                                    Browse products, place orders
                                    and track purchases.

                                </span>

                            </span>

                        </label>

<%-- DELIVERY ROLE --%>

                        <label class="um-role-option">

                            <input type="radio"
                                   name="role"
                                   value="DELIVERY"
                                   onchange="updateVehicleField()"
                                   required>

                            <span>

                                <span class="um-role-title">

                                    Delivery personnel

                                </span>

                                <span class="um-role-description">

                                    Manage assigned deliveries
                                    and update shipment status.

                                </span>

                            </span>

                        </label>

                    </div>

<%-- VEHICLE INFORMATION --%>

                    <div class="um-field um-vehicle-field"
                         id="vehicleField">

                        <label for="vehicle">

                            Delivery vehicle

                        </label>

                        <input type="text"
                               id="vehicle"
                               name="vehicle"
                               maxlength="100"
                               placeholder="Motorcycle, car, van...">

                        <div class="um-field-hint">

                            Vehicle information for delivery personnel only.

                        </div>

                    </div>

                </section>

<%-- CREATE USER BUTTON --%>

                <div class="um-form-actions">

                    <button type="submit"
                            class="um-primary-button">

                        Create User

                    </button>

                </div>

            </form>

        </div>

    </details>

<%-- USERS PANEL --%>

    <section class="um-users-panel">

<%-- USERS PANEL HEADER --%>

        <div class="um-users-header">

            <div>

                <h2>Registered users</h2>

                <p>

                    View accounts, manage roles and control account access.

                </p>

            </div>

        </div>

<%-- SEARCH AND FILTERS --%>

        <div class="um-filters">

            <div class="um-search-wrapper">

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
                       class="um-search"
                       id="userSearch"
                       placeholder="Search name, email or ID..."
                       aria-label="Search users">

            </div>

<%-- ROLE FILTER --%>

            <select class="um-filter"
                    id="userRoleFilter"
                    aria-label="Filter user roles">

                <option value="all">

                    All roles

                </option>

                <option value="CUSTOMER">

                    Customers

                </option>

                <option value="DELIVERY">

                    Delivery personnel

                </option>

            </select>

<%-- ACCOUNT STATUS FILTER --%>

            <select class="um-filter"
                    id="userStatusFilter"
                    aria-label="Filter account status">

                <option value="all">

                    All statuses

                </option>

                <option value="active">

                    Active

                </option>

                <option value="inactive">

                    Inactive

                </option>

            </select>

        </div>

<%-- USERS TABLE --%>

        <div class="um-table-wrapper">

            <table class="um-table">

                <thead>

                    <tr>

                        <th scope="col">User</th>

                        <th scope="col">Email Address</th>

                        <th scope="col">Role</th>

                        <th scope="col">Status</th>

                        <th scope="col">Actions</th>

                    </tr>

                </thead>

                <tbody>

                    <c:set var="managedUserCount" value="${0}" />

<%-- REGISTERED USERS --%>

                    <c:forEach var="user"
                               items="${users}">

<%-- ORIGINAL ROLE RESTRICTION --%>

                        <c:if test="${user.role eq 'CUSTOMER'
                            or user.role eq 'DELIVERY'}">

                            <c:set var="managedUserCount"
                                   value="${managedUserCount + 1}" />

                            <tr class="um-user-row"
                                data-role="${user.role}"
                                data-status="${user.active ? 'active' : 'inactive'}">

<%-- USER IDENTITY --%>

                                <td>

                                    <div class="um-user-cell">

                                        <div class="um-avatar ${user.role eq 'DELIVERY' ? 'delivery' : ''}"
                                             aria-hidden="true">

                                            <span class="um-avatar-letter">

                                                U

                                            </span>

                                        </div>

                                        <div>

                                            <div class="um-user-name">

                                                <c:out value="${user.username}" />

                                            </div>

                                            <div class="um-user-id">

                                                ID:

                                                <c:out value="${user.id}" />

                                            </div>

                                        </div>

                                    </div>

                                </td>

<%-- EMAIL --%>

                                <td>

                                    <div class="um-user-email">

                                        <c:out value="${user.email}" />

                                    </div>

                                </td>

<%-- USER ROLE --%>

                                <td>

                                    <span class="um-role-badge ${user.role eq 'DELIVERY' ? 'delivery' : ''}">

                                        <c:out value="${user.role}" />

                                    </span>

                                </td>

<%-- ACCOUNT STATUS --%>

                                <td>

                                    <c:choose>

                                        <c:when test="${user.active}">

                                            <span class="um-status active">

                                                <span class="um-status-dot"></span>

                                                Active

                                            </span>

                                        </c:when>

                                        <c:otherwise>

                                            <span class="um-status inactive">

                                                <span class="um-status-dot"></span>

                                                Inactive

                                            </span>

                                        </c:otherwise>

                                    </c:choose>

                                </td>

<%-- USER ACTIONS --%>

                                <td>

                                    <div class="um-actions">

<%-- TOGGLE ACCOUNT STATUS --%>

                                        <form action="${pageContext.request.contextPath}/admin/users"
                                              method="post"
                                              onsubmit="return confirm('Change this account status?');">

                                            <input type="hidden"
                                                   name="action"
                                                   value="toggleActive">

                                            <input type="hidden"
                                                   name="userId"
                                                   value="${user.id}">

                                            <button type="submit"
                                                    class="um-action-button">

                                                <c:choose>

                                                    <c:when test="${user.active}">

                                                        Deactivate

                                                    </c:when>

                                                    <c:otherwise>

                                                        Activate

                                                    </c:otherwise>

                                                </c:choose>

                                            </button>

                                        </form>

<%-- CHANGE USER ROLE --%>

                                        <form action="${pageContext.request.contextPath}/admin/users"
                                              method="post"
                                              class="um-role-form"
                                              onsubmit="return confirm('Update this user role?');">

                                            <input type="hidden"
                                                   name="action"
                                                   value="changeRole">

                                            <input type="hidden"
                                                   name="userId"
                                                   value="${user.id}">

                                            <select name="role"
                                                    class="um-role-select"
                                                    aria-label="Change user role">

                                                <option value="CUSTOMER"
                                                    ${user.role eq 'CUSTOMER' ? 'selected' : ''}>

                                                    Customer

                                                </option>

                                                <option value="DELIVERY"
                                                    ${user.role eq 'DELIVERY' ? 'selected' : ''}>

                                                    Delivery

                                                </option>

                                            </select>

                                            <button type="submit"
                                                    class="um-action-button">

                                                Update Role

                                            </button>

                                        </form>

<%-- DELETE USER --%>

                                        <form action="${pageContext.request.contextPath}/admin/users"
                                              method="post"
                                              onsubmit="return confirm('Are you sure you want to delete this user?');">

                                            <input type="hidden"
                                                   name="action"
                                                   value="delete">

                                            <input type="hidden"
                                                   name="userId"
                                                   value="${user.id}">

                                            <button type="submit"
                                                    class="um-action-button delete">

                                                Delete

                                            </button>

                                        </form>

                                    </div>

                                </td>

                            </tr>

                        </c:if>

                    </c:forEach>

<%-- EMPTY STATE --%>

                    <c:if test="${managedUserCount eq 0}">

                        <tr>

                            <td colspan="5"
                                class="um-empty">

                                <h3>No registered users</h3>

                                <p>

                                    No customer or delivery accounts found.

                                </p>

                            </td>

                        </tr>

                    </c:if>

<%-- NO FILTER RESULTS --%>

                    <tr id="noUserResults"
                        hidden>

                        <td colspan="5"
                            class="um-empty">

                            <h3>No matching users</h3>

                            <p>

                                Try a different search or filter.

                            </p>

                        </td>

                    </tr>

                </tbody>

            </table>

        </div>

<%-- TABLE FOOTER --%>

        <div class="um-table-footer">

            <span id="userRecordCount"
                  aria-live="polite">

                Showing

                <c:out value="${managedUserCount}" />

                users

            </span>

        </div>

    </section>

</main>

<jsp:include page="/views/common/footer.jsp" />

<script>

    // OPEN CREATE USER PANEL

    function openCreateUser() {

        const panel = document.getElementById(
            "createUserPanel"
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
            "username"
        );

        if (username) {

            username.focus({
                preventScroll: true
            });

        }
    }

    // PASSWORD VISIBILITY

    function toggleUserPassword(button) {

        const input = document.getElementById(
            "password"
        );

        if (!input) {
            return;
        }

        const isHidden =
            input.type === "password";

        input.type =
            isHidden ? "text" : "password";

        button.textContent =
            isHidden ? "Hide" : "Show";

        button.setAttribute(
            "aria-pressed",
            String(isHidden)
        );
    }

    // DISPLAY VEHICLE FIELD FOR DELIVERY USERS

    function updateVehicleField() {

        const role = document.querySelector(
            'input[name="role"]:checked'
        );

        const vehicleField = document.getElementById(
            "vehicleField"
        );

        const vehicleInput = document.getElementById(
            "vehicle"
        );

        if (!role || !vehicleField || !vehicleInput) {
            return;
        }

        const isDelivery =
            role.value === "DELIVERY";

        vehicleField.hidden = !isDelivery;

        // Submit an empty vehicle value for customer accounts.

        if (!isDelivery) {

            vehicleInput.value = "";

        }
    }

    // USER SEARCH AND FILTERS

    (function () {

        "use strict";

        const search = document.getElementById(
            "userSearch"
        );

        const roleFilter = document.getElementById(
            "userRoleFilter"
        );

        const statusFilter = document.getElementById(
            "userStatusFilter"
        );

        const rows = document.querySelectorAll(
            ".um-user-row"
        );

        const noResults = document.getElementById(
            "noUserResults"
        );

        const recordCount = document.getElementById(
            "userRecordCount"
        );

        // GENERATE USER AVATARS

        rows.forEach(function (row) {

            const username = row.querySelector(
                ".um-user-name"
            ).textContent.trim();

            const avatar = row.querySelector(
                ".um-avatar-letter"
            );

            avatar.textContent =
                username.charAt(0).toUpperCase() || "U";

        });

        // FILTER USERS

        function filterUsers() {

            const searchValue = search.value
                .trim()
                .toLowerCase();

            const selectedRole =
                roleFilter.value;

            const selectedStatus =
                statusFilter.value;

            let visibleCount = 0;

            rows.forEach(function (row) {

                const username = row.querySelector(
                    ".um-user-name"
                ).textContent.toLowerCase();

                const email = row.querySelector(
                    ".um-user-email"
                ).textContent.toLowerCase();

                const userId = row.querySelector(
                    ".um-user-id"
                ).textContent.toLowerCase();

                const matchesSearch =
                    username.includes(searchValue) ||
                    email.includes(searchValue) ||
                    userId.includes(searchValue);

                const matchesRole =
                    selectedRole === "all" ||
                    row.dataset.role === selectedRole;

                const matchesStatus =
                    selectedStatus === "all" ||
                    row.dataset.status === selectedStatus;

                const visible =
                    matchesSearch &&
                    matchesRole &&
                    matchesStatus;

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
                " of " + rows.length + " users";
        }

        search.addEventListener(
            "input",
            filterUsers
        );

        roleFilter.addEventListener(
            "change",
            filterUsers
        );

        statusFilter.addEventListener(
            "change",
            filterUsers
        );

        updateVehicleField();

    })();


    // Submit only the create-account form without leaving the page.
    (function () {
        const form = document.getElementById("createUserForm");
        const panel = document.getElementById("createUserPanel");
        const banner = document.getElementById("createUserError");
        const submit = form.querySelector('button[type="submit"]');
        const messages = {
            emailExists: "This email is already registered.",
            usernameExists: "This username is already taken.",
            invalidEmail: "Please enter a valid email address.",
            invalidUsername: "Please enter a valid username.",
            invalidInput: "Please check the account details and password (at least 8 characters).",
            invalidRole: "Please select a valid account role.",
            accessDenied: "You do not have permission to create this account.",
            createFailed: "Unable to create the account. Please try again.",
            databaseError: "A database error occurred. Please try again."
        };

        function clearErrors() {
            banner.hidden = true;
            ["username", "email"].forEach(function (name) {
                const input = form.elements.namedItem(name);
                input.removeAttribute("aria-invalid");
                input.removeAttribute("aria-describedby");
                document.getElementById(name + "Error").hidden = true;
            });
        }

        form.addEventListener("submit", async function (event) {
            event.preventDefault();
            if (submit.disabled) return;
            clearErrors();
            submit.disabled = true;
            try {
                const response = await fetch(form.getAttribute("action"), {
                    method: "POST",
                    credentials: "same-origin",
                    headers: { "X-Requested-With": "XMLHttpRequest" },
                    body: new URLSearchParams(new FormData(form))
                });

                if (response.redirected || response.headers.get("X-Create-Result") !== "1") {
                    throw new Error("Unexpected response");
                }
                const code = (await response.text()).trim();
                if (response.ok && code === "created") {
                    window.location.assign(form.getAttribute("action") + "?message=created");
                    return;
                }

                panel.open = true;
                form.elements.namedItem("password").value = "";
                const field = (code === "emailExists" || code === "invalidEmail") ? "email" :
                    (code === "usernameExists" || code === "invalidUsername") ? "username" : null;
                const text = Object.prototype.hasOwnProperty.call(messages, code) ? messages[code] : "Unable to create the account. Please try again.";
                if (field) {
                    const input = form.elements.namedItem(field);
                    const error = document.getElementById(field + "Error");
                    error.textContent = text;
                    error.hidden = false;
                    input.setAttribute("aria-invalid", "true");
                    input.setAttribute("aria-describedby", error.id);
                    input.focus();
                } else {
                    banner.textContent = text;
                    banner.hidden = false;
                }
            } catch (error) {
                panel.open = true;
                form.elements.namedItem("password").value = "";
                banner.textContent = "Could not confirm the result. Check your session and connection before retrying.";
                banner.hidden = false;
            } finally {
                submit.disabled = false;
            }
        });
    })();

</script>

</body>
</html>