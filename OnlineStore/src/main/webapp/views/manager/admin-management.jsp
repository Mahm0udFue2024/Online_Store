<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Admin Management | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* ADMIN MANAGEMENT PAGE */

        .am-page {
            max-width: 1440px;
            min-height: 75vh;
            margin: 0 auto;
            padding: 48px 40px;
            color: #222222;
        }

        /* NAVIGATION */

        .am-back {
            display: inline-block;
            color: #222222;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 28px;
            text-decoration: none;
        }

        .am-back:hover {
            color: #222222;
            text-decoration: underline;
        }

        .am-navigation {
            display: flex;
            align-items: center;
            gap: 28px;
            border-bottom: 1px solid #dddddd;
            margin-bottom: 36px;
            overflow-x: auto;
        }

        .am-nav-link {
            padding: 14px 0;
            color: #6a6a6a;
            font-size: 14px;
            font-weight: 500;
            text-decoration: none;
            white-space: nowrap;
            border-bottom: 2px solid transparent;
        }

        .am-nav-link:hover {
            color: #222222;
        }

        .am-nav-link.active {
            color: #222222;
            font-weight: 600;
            border-bottom-color: #222222;
        }

        /* PAGE HEADING */

        .am-heading {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 24px;
            margin-bottom: 36px;
        }

        .am-eyebrow {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 7px 14px;
            background: #222222;
            color: #ffffff;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .am-heading h1 {
            color: #222222;
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            margin-bottom: 10px;
        }

        .am-heading p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        /* BUTTONS */

        .am-primary-button,
        .am-secondary-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            min-height: 46px;
            padding: 12px 22px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
        }

        .am-primary-button {
            background: #e00b41;
            border: 1px solid #e00b41;
            color: #ffffff;
        }

        .am-primary-button:hover {
            background: #c9143b;
            border-color: #c9143b;
            color: #ffffff;
        }

        .am-secondary-button {
            background: #ffffff;
            border: 1px solid #222222;
            color: #222222;
        }

        .am-secondary-button:hover {
            background: #f7f7f7;
            color: #222222;
        }

        /* STATISTICS */

        .am-stats {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 20px;
            margin-bottom: 36px;
        }

        .am-stat-card {
            min-width: 0;
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
        }

        .am-stat-icon {
            width: 46px;
            height: 46px;
            display: grid;
            place-items: center;
            border-radius: 10px;
            background: #fff0f3;
            color: #c9143b;
            margin-bottom: 20px;
        }

        .am-stat-icon.active-icon {
            background: #e8f5ee;
            color: #146c43;
        }

        .am-stat-icon.inactive-icon {
            background: #f2f2f2;
            color: #6a6a6a;
        }

        .am-stat-icon.manager-icon {
            background: #222222;
            color: #ffffff;
        }

        .am-stat-icon svg {
            width: 24px;
            height: 24px;
        }

        .am-stat-label {
            color: #6a6a6a;
            font-size: 13px;
            margin-bottom: 10px;
        }

        .am-stat-value {
            color: #222222;
            font-size: 32px;
            font-weight: 700;
            line-height: 1.2;
            overflow-wrap: anywhere;
        }

        .am-stat-value.manager-name {
            font-size: 22px;
        }

        .am-stat-caption {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 12px;
        }

        /* MANAGEMENT NOTICE */

        .am-notice {
            display: flex;
            align-items: flex-start;
            gap: 16px;
            padding: 22px 24px;
            border: 1px solid #dddddd;
            border-radius: 12px;
            background: #f7f7f7;
            margin-bottom: 36px;
        }

        .am-notice svg {
            width: 25px;
            height: 25px;
            flex-shrink: 0;
            color: #222222;
        }

        .am-notice strong {
            display: block;
            font-size: 14px;
            margin-bottom: 8px;
        }

        .am-notice p {
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.7;
            margin: 0;
        }

        /* CREATE ADMIN PANEL */

        .am-create-panel {
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            overflow: hidden;
            margin-bottom: 36px;
            scroll-margin-top: 110px;
        }

        .am-create-panel summary {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            padding: 24px;
            background: #f7f7f7;
            list-style: none;
            cursor: pointer;
        }

        .am-create-panel summary::-webkit-details-marker {
            display: none;
        }

        .am-create-panel[open] summary {
            border-bottom: 1px solid #dddddd;
        }

        .am-create-panel summary h2 {
            font-size: 20px;
            font-weight: 600;
            margin: 0 0 6px;
        }

        .am-create-panel summary p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        .am-panel-toggle {
            width: 36px;
            height: 36px;
            display: grid;
            place-items: center;
            flex-shrink: 0;
            border: 1px solid #dddddd;
            border-radius: 50%;
            background: #ffffff;
            font-size: 22px;
            transition: transform .2s ease;
        }

        .am-create-panel[open] .am-panel-toggle {
            transform: rotate(45deg);
        }

        .am-form {
            padding: 28px;
        }

        .am-form-section {
            padding-bottom: 28px;
            margin-bottom: 28px;
            border-bottom: 1px solid #dddddd;
        }

        .am-form-section h3 {
            font-size: 18px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        .am-form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 24px;
        }

        .am-field {
            min-width: 0;
        }

        .am-field label {
            display: block;
            color: #222222;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .am-field input {
            width: 100%;
            min-height: 50px;
            padding: 12px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 14px;
        }

        .am-field input:focus {
            outline: 1px solid #222222;
            border-color: #222222;
        }

        .am-field input::placeholder {
            color: #929292;
        }

        .am-field-hint {
            color: #6a6a6a;
            font-size: 12px;
            line-height: 1.6;
            margin-top: 8px;
        }

        /* PASSWORD VISIBILITY */

        .am-password-wrapper {
            position: relative;
        }

        .am-password-wrapper input {
            padding-right: 76px;
        }

        .am-password-toggle {
            position: absolute;
            top: 50%;
            right: 14px;
            transform: translateY(-50%);
            padding: 5px;
            border: none;
            background: transparent;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
        }

        .am-password-toggle:hover {
            text-decoration: underline;
        }

        /* ASSIGNED ROLE */

        .am-assigned-role {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 16px;
            padding: 18px;
            margin-top: 24px;
            border-radius: 10px;
            background: #f7f7f7;
        }

        .am-assigned-role-label {
            font-size: 14px;
            font-weight: 600;
        }

        .am-assigned-role-caption {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 6px;
        }

        .am-role-badge {
            display: inline-block;
            padding: 8px 14px;
            border-radius: 999px;
            background: #222222;
            color: #ffffff;
            font-size: 12px;
            font-weight: 600;
        }

        .am-form-actions {
            display: flex;
            align-items: center;
            justify-content: flex-end;
            flex-wrap: wrap;
            gap: 12px;
            margin-top: 28px;
        }

        /* ADMIN ACCOUNTS PANEL */

        .am-accounts {
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            overflow: hidden;
        }

        .am-accounts-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
            padding: 24px;
            border-bottom: 1px solid #dddddd;
        }

        .am-accounts-header h2 {
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .am-accounts-header p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        /* SEARCH AND FILTER */

        .am-filters {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            padding: 20px 24px;
            border-bottom: 1px solid #dddddd;
        }

        .am-search-wrapper {
            position: relative;
            flex: 1;
            min-width: 200px;
            max-width: 420px;
        }

        .am-search-wrapper svg {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            width: 18px;
            height: 18px;
            color: #6a6a6a;
        }

        .am-search {
            width: 100%;
            min-height: 44px;
            padding: 10px 16px 10px 44px;
            border: 1px solid #dddddd;
            border-radius: 999px;
            background: #ffffff;
            color: #222222;
            font-size: 13px;
        }

        .am-filter {
            min-height: 44px;
            padding: 10px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 13px;
        }

        /* ADMIN TABLE */

        .am-table-wrapper {
            overflow-x: auto;
        }

        .am-table {
            width: 100%;
            min-width: 900px;
            border-collapse: collapse;
        }

        .am-table th {
            padding: 16px 20px;
            text-align: left;
            background: #f7f7f7;
            color: #6a6a6a;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
            border-bottom: 1px solid #dddddd;
        }

        .am-table td {
            padding: 22px 20px;
            vertical-align: middle;
            color: #222222;
            font-size: 14px;
            border-bottom: 1px solid #ebebeb;
        }

        .am-table tbody tr:hover {
            background: #fcfcfc;
        }

        .am-table tbody tr:last-child td {
            border-bottom: none;
        }

        .am-table tr[hidden] {
            display: none !important;
        }

        /* ADMIN IDENTITY */

        .am-admin-cell {
            display: flex;
            align-items: center;
            gap: 14px;
            min-width: 180px;
        }

        .am-avatar {
            width: 46px;
            height: 46px;
            display: grid;
            place-items: center;
            flex-shrink: 0;
            border-radius: 50%;
            background: #fff0f3;
            color: #c9143b;
            font-size: 18px;
            font-weight: 600;
        }

        .am-admin-name {
            color: #222222;
            font-size: 14px;
            font-weight: 600;
            overflow-wrap: anywhere;
            margin-bottom: 5px;
        }

        .am-admin-id {
            color: #6a6a6a;
            font-size: 12px;
        }

        .am-admin-email {
            color: #6a6a6a;
            font-size: 13px;
            overflow-wrap: anywhere;
        }

        /* DEPARTMENT AND LEVEL */

        .am-department {
            color: #222222;
            font-size: 13px;
            font-weight: 500;
        }

        .am-level-badge {
            display: inline-flex;
            align-items: center;
            gap: 6px;
            padding: 7px 12px;
            border-radius: 8px;
            background: #f2f2f2;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        .am-level-badge svg {
            width: 15px;
            height: 15px;
        }

        /* ACCOUNT STATUS */

        .am-status {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 7px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        .am-status.active {
            background: #e8f5ee;
            color: #146c43;
        }

        .am-status.inactive {
            background: #fff0f3;
            color: #c13515;
        }

        .am-status-dot {
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: currentColor;
        }

        /* ACCOUNT ACTIONS */

        .am-actions {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
        }

        .am-actions form {
            margin: 0;
        }

        .am-action-button {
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
            white-space: nowrap;
            cursor: pointer;
        }

        .am-action-button:hover {
            background: #f7f7f7;
            border-color: #222222;
        }

        .am-action-button.delete {
            border-color: #ffd1da;
            color: #c13515;
        }

        .am-action-button.delete:hover {
            background: #fff0f3;
        }

        /* EMPTY STATE */

        .am-empty {
            padding: 48px 24px !important;
            text-align: center;
        }

        .am-empty h3 {
            color: #222222;
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 10px;
        }

        .am-empty p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        .am-table-footer {
            padding: 18px 24px;
            border-top: 1px solid #dddddd;
            background: #f7f7f7;
            color: #6a6a6a;
            font-size: 13px;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 1100px) {

            .am-stats {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 991px) {

            .am-page {
                padding: 32px 24px;
            }
        }

        @media (max-width: 743px) {

            .am-page {
                padding: 24px 16px;
            }

            .am-heading h1 {
                font-size: 27px;
            }

            .am-stats {
                gap: 12px;
            }

            .am-stat-card {
                padding: 18px;
            }

            .am-stat-value {
                font-size: 27px;
            }

            .am-stat-value.manager-name {
                font-size: 18px;
            }

            .am-form-grid {
                grid-template-columns: 1fr;
            }

            .am-form {
                padding: 20px;
            }

            .am-notice {
                padding: 18px;
            }

            .am-filters {
                flex-direction: column;
                align-items: stretch;
                padding: 20px;
            }

            .am-search-wrapper {
                max-width: none;
                min-width: 0;
            }

            .am-filter {
                width: 100%;
            }

            .am-form-actions button {
                flex: 1;
            }
        }

        @media (prefers-reduced-motion: reduce) {

            .am-panel-toggle {
                transition: none;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="am-page">


    <%-- BACK TO MANAGER DASHBOARD --%>

    <a href="${pageContext.request.contextPath}/manager/dashboard"
       class="am-back">

        &larr; Back to Manager Dashboard

    </a>


    <%-- MANAGEMENT NAVIGATION --%>

    <nav class="am-navigation"
         aria-label="Manager navigation">

        <a href="${pageContext.request.contextPath}/manager/dashboard"
           class="am-nav-link">

            Overview

        </a>

        <a href="${pageContext.request.contextPath}/manager/admins"
           class="am-nav-link active"
           aria-current="page">

            Administrators

        </a>

        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="am-nav-link">

            Store Administration

        </a>

    </nav>


    <%-- PAGE HEADING --%>

    <section class="am-heading">

        <div>

            <span class="am-eyebrow">

                MANAGER ONLY

            </span>

            <h1>Administrator management</h1>

            <p>

                Manage your administration team and account access.

            </p>

        </div>

        <button type="button"
                class="am-primary-button"
                onclick="openCreateAdmin()">

            <span aria-hidden="true">+</span>

            Create Administrator

        </button>

    </section>


    <%-- ORIGINAL FEEDBACK MESSAGES --%>

    <c:if test="${not empty param.message}">

        <c:choose>

            <c:when test="${param.message eq 'created'}">

                <div class="alert alert-success" role="status">

                    Admin account created successfully.

                </div>

            </c:when>


            <c:when test="${param.message eq 'updated'}">

                <div class="alert alert-success" role="status">

                    Admin account status updated successfully.

                </div>

            </c:when>


            <c:when test="${param.message eq 'deleted'}">

                <div class="alert alert-success" role="status">

                    Admin account deleted successfully.

                </div>

            </c:when>


            <c:when test="${param.message eq 'usernameExists'}">

                <div class="alert alert-warning" role="alert">

                    This username is already registered.

                </div>

            </c:when>


            <c:when test="${param.message eq 'emailExists'}">

                <div class="alert alert-warning" role="alert">

                    This email is already registered.

                </div>

            </c:when>


            <c:when test="${param.message eq 'invalidInput'
                or param.message eq 'invalidEmail'
                or param.message eq 'invalidUsername'}">

                <div class="alert alert-danger" role="alert">

                    Invalid account information.
                    Please review the form fields.

                </div>

            </c:when>


            <c:when test="${param.message eq 'accessDenied'}">

                <div class="alert alert-danger" role="alert">

                    You do not have permission to perform this action.

                </div>

            </c:when>


            <c:when test="${param.message eq 'deleteFailed'}">

                <div class="alert alert-danger" role="alert">

                    Unable to delete the account.
                    It may have related records.

                </div>

            </c:when>


            <c:when test="${param.message eq 'databaseError'}">

                <div class="alert alert-danger" role="alert">

                    A database error occurred.
                    Please try again.

                </div>

            </c:when>


            <c:otherwise>

                <div class="alert alert-warning" role="alert">

                    The requested operation could not be completed.

                </div>

            </c:otherwise>

        </c:choose>

    </c:if>


    <%-- CALCULATE ADMIN STATISTICS --%>

    <c:set var="activeAdminCount" value="${0}" />

    <c:set var="inactiveAdminCount" value="${0}" />

    <c:forEach var="admin" items="${admins}">

        <c:choose>

            <c:when test="${admin.active}">

                <c:set var="activeAdminCount"
                       value="${activeAdminCount + 1}" />

            </c:when>

            <c:otherwise>

                <c:set var="inactiveAdminCount"
                       value="${inactiveAdminCount + 1}" />

            </c:otherwise>

        </c:choose>

    </c:forEach>


    <%-- ADMIN STATISTICS --%>

    <section class="am-stats">


        <%-- TOTAL ADMIN ACCOUNTS --%>

        <article class="am-stat-card">

            <div class="am-stat-icon">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <path d="M12 3 21 7v6c0 4-9 8-9 8s-9-4-9-8V7l9-4Z"/>

                    <path d="m8 12 3 3 5-6"/>

                </svg>

            </div>

            <div class="am-stat-label">

                Total administrators

            </div>

            <div class="am-stat-value">

                <c:out value="${empty admins ? 0 : admins.size()}" />

            </div>

            <div class="am-stat-caption">

                All administrator accounts

            </div>

        </article>


        <%-- ACTIVE ADMINS --%>

        <article class="am-stat-card">

            <div class="am-stat-icon active-icon">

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

            <div class="am-stat-label">

                Active administrators

            </div>

            <div class="am-stat-value">

                <c:out value="${activeAdminCount}" />

            </div>

            <div class="am-stat-caption">

                Enabled administrator accounts

            </div>

        </article>


        <%-- INACTIVE ADMINS --%>

        <article class="am-stat-card">

            <div class="am-stat-icon inactive-icon">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linecap="round"
                     aria-hidden="true">

                    <circle cx="12" cy="12" r="9"/>

                    <path d="M8 12h8"/>

                </svg>

            </div>

            <div class="am-stat-label">

                Inactive administrators

            </div>

            <div class="am-stat-value">

                <c:out value="${inactiveAdminCount}" />

            </div>

            <div class="am-stat-caption">

                Disabled administrator accounts

            </div>

        </article>


        <%-- CURRENT MANAGER --%>

        <article class="am-stat-card">

            <div class="am-stat-icon manager-icon">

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

            <div class="am-stat-label">

                Current manager

            </div>

            <div class="am-stat-value manager-name">

                <c:out value="${currentUser.username}" />

            </div>

            <div class="am-stat-caption">

                Manager account

            </div>

        </article>

    </section>


    <%-- MANAGEMENT NOTICE --%>

    <section class="am-notice">

        <svg viewBox="0 0 24 24"
             fill="none"
             stroke="currentColor"
             stroke-width="1.7"
             stroke-linejoin="round"
             aria-hidden="true">

            <path d="M12 3 21 7v6c0 4-9 8-9 8s-9-4-9-8V7l9-4Z"/>

            <path d="m8 12 3 3 5-6"/>

        </svg>

        <div>

            <strong>

                Administrator account access

            </strong>

            <p>

                Administrator accounts provide access to store
                management features. Create accounts only for
                authorized personnel and review account access regularly.

            </p>

        </div>

    </section>


    <%-- CREATE ADMINISTRATOR --%>

    <details class="am-create-panel"
             id="createAdminPanel"
             ${param.message eq 'usernameExists'
                or param.message eq 'emailExists'
                or param.message eq 'invalidInput'
                or param.message eq 'invalidEmail'
                or param.message eq 'invalidUsername' ? 'open' : ''}>

        <summary>

            <div>

                <h2>Create administrator</h2>

                <p>

                    Register a new member of your administration team.

                </p>

            </div>

            <span class="am-panel-toggle"
                  aria-hidden="true">

                +

            </span>

        </summary>


        <form action="${pageContext.request.contextPath}/manager/admins"
              method="post"
              class="am-form"
              id="createAdminForm">

            <input type="hidden"
                   name="action"
                   value="create">

            <input type="hidden"
                   name="role"
                   value="ADMIN">


            <%-- ACCOUNT INFORMATION --%>

            <section class="am-form-section">

                <h3>Account information</h3>

                <div class="am-form-grid">


                    <%-- USERNAME --%>

                    <div class="am-field">

                        <label for="username">

                            Username

                        </label>

                        <input type="text"
                               id="username"
                               name="username"
                               minlength="3"
                               maxlength="50"
                               placeholder="Enter username"
                               autocomplete="off"
                               required>

                    </div>


                    <%-- EMAIL --%>

                    <div class="am-field">

                        <label for="email">

                            Email address

                        </label>

                        <input type="email"
                               id="email"
                               name="email"
                               maxlength="255"
                               placeholder="Enter email address"
                               autocomplete="off"
                               required>

                    </div>


                    <%-- PASSWORD --%>

                    <div class="am-field">

                        <label for="password">

                            Password

                        </label>

                        <div class="am-password-wrapper">

                            <input type="password"
                                   id="password"
                                   name="password"
                                   minlength="8"
                                   maxlength="255"
                                   placeholder="Create a password"
                                   autocomplete="new-password"
                                   required>

                            <button type="button"
                                    class="am-password-toggle"
                                    id="adminPasswordToggle"
                                    onclick="toggleAdminPassword(this)"
                                    aria-controls="password"
                                    aria-pressed="false">

                                Show

                            </button>

                        </div>

                        <div class="am-field-hint">

                            Minimum 8 characters.

                        </div>

                    </div>


                    <%-- PHONE --%>

                    <div class="am-field">

                        <label for="phone">

                            Phone number (Optional)

                        </label>

                        <input type="tel"
                               id="phone"
                               name="phone"
                               maxlength="20"
                               placeholder="Enter phone number"
                               autocomplete="off">

                    </div>

                </div>

            </section>


            <%-- ADMINISTRATIVE INFORMATION --%>

            <section>

                <h3 class="mb-4"
                    style="font-size: 18px; font-weight: 600;">

                    Administrative information

                </h3>


                <div class="am-form-grid">


                    <%-- DEPARTMENT --%>

                    <div class="am-field">

                        <label for="department">

                            Department

                        </label>

                        <input type="text"
                               id="department"
                               name="department"
                               maxlength="100"
                               placeholder="e.g. Sales"
                               required>

                    </div>


                    <%-- ADMIN LEVEL --%>

                    <div class="am-field">

                        <label for="adminLevel">

                            Administrator level

                        </label>

                        <input type="number"
                               id="adminLevel"
                               name="adminLevel"
                               min="0"
                               max="100"
                               step="1"
                               value="1"
                               required>

                        <div class="am-field-hint">

                            Enter an administrator level from 0 to 100.

                        </div>

                    </div>

                </div>


                <%-- FIXED ACCOUNT ROLE --%>

                <div class="am-assigned-role">

                    <div>

                        <div class="am-assigned-role-label">

                            Assigned account role

                        </div>

                        <div class="am-assigned-role-caption">

                            This account will be created as an administrator.

                        </div>

                    </div>

                    <span class="am-role-badge">

                        ADMIN

                    </span>

                </div>

            </section>


            <%-- FORM ACTIONS --%>

            <div class="am-form-actions">

                <button type="reset"
                        class="am-secondary-button">

                    Reset

                </button>

                <button type="submit"
                        class="am-primary-button">

                    Create Admin

                </button>

            </div>

        </form>

    </details>


    <%-- ADMIN ACCOUNTS --%>

    <section class="am-accounts">


        <%-- ACCOUNTS HEADER --%>

        <div class="am-accounts-header">

            <div>

                <h2>Administrator accounts</h2>

                <p>

                    View and manage your administration team.

                </p>

            </div>

        </div>


        <%-- SEARCH AND FILTER --%>

        <div class="am-filters">

            <div class="am-search-wrapper">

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
                       id="adminSearch"
                       class="am-search"
                       placeholder="Search name, email, department..."
                       aria-label="Search administrators">

            </div>


            <select id="adminStatusFilter"
                    class="am-filter"
                    aria-label="Filter administrator status">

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


        <%-- ADMIN TABLE --%>

        <div class="am-table-wrapper">

            <table class="am-table">

                <thead>

                    <tr>

                        <th scope="col">Administrator</th>

                        <th scope="col">Email Address</th>

                        <th scope="col">Department</th>

                        <th scope="col">Admin Level</th>

                        <th scope="col">Status</th>

                        <th scope="col">Actions</th>

                    </tr>

                </thead>


                <tbody>


                    <%-- ADMINISTRATOR ROWS --%>

                    <c:forEach var="admin" items="${admins}">

                        <tr class="am-admin-row"
                            data-status="${admin.active ? 'active' : 'inactive'}">


                            <%-- ADMIN IDENTITY --%>

                            <td>

                                <div class="am-admin-cell">

                                    <div class="am-avatar"
                                         aria-hidden="true">

                                        <span class="am-avatar-letter">

                                            A

                                        </span>

                                    </div>


                                    <div>

                                        <div class="am-admin-name">

                                            <c:out value="${admin.username}" />

                                        </div>

                                        <div class="am-admin-id">

                                            ID:

                                            <c:out value="${admin.id}" />

                                        </div>

                                    </div>

                                </div>

                            </td>


                            <%-- EMAIL --%>

                            <td>

                                <div class="am-admin-email">

                                    <c:out value="${admin.email}" />

                                </div>

                            </td>


                            <%-- DEPARTMENT --%>

                            <td>

                                <span class="am-department">

                                    <c:out value="${admin.department}"
                                           default="Not Assigned" />

                                </span>

                            </td>


                            <%-- ADMIN LEVEL --%>

                            <td>

                                <span class="am-level-badge">

                                    <svg viewBox="0 0 24 24"
                                         fill="none"
                                         stroke="currentColor"
                                         stroke-width="1.7"
                                         aria-hidden="true">

                                        <path d="M12 3 21 7v6c0 4-9 8-9 8s-9-4-9-8V7l9-4Z"/>

                                    </svg>

                                    Level

                                    <c:out value="${admin.adminLevel}" />

                                </span>

                            </td>


                            <%-- ACCOUNT STATUS --%>

                            <td>

                                <c:choose>

                                    <c:when test="${admin.active}">

                                        <span class="am-status active">

                                            <span class="am-status-dot"></span>

                                            Active

                                        </span>

                                    </c:when>

                                    <c:otherwise>

                                        <span class="am-status inactive">

                                            <span class="am-status-dot"></span>

                                            Inactive

                                        </span>

                                    </c:otherwise>

                                </c:choose>

                            </td>


                            <%-- ACCOUNT ACTIONS --%>

                            <td>

                                <div class="am-actions">


                                    <%-- ACTIVATE / DEACTIVATE --%>

                                    <form action="${pageContext.request.contextPath}/manager/admins"
                                          method="post"
                                          onsubmit="return confirm('Change this administrator account status?');">

                                        <input type="hidden"
                                               name="action"
                                               value="toggleActive">

                                        <input type="hidden"
                                               name="userId"
                                               value="${admin.id}">


                                        <button type="submit"
                                                class="am-action-button">

                                            <c:choose>

                                                <c:when test="${admin.active}">

                                                    Deactivate

                                                </c:when>

                                                <c:otherwise>

                                                    Activate

                                                </c:otherwise>

                                            </c:choose>

                                        </button>

                                    </form>


                                    <%-- DELETE ADMIN --%>

                                    <form action="${pageContext.request.contextPath}/manager/admins"
                                          method="post"
                                          onsubmit="return confirm('Are you sure you want to delete this administrator?');">

                                        <input type="hidden"
                                               name="action"
                                               value="delete">

                                        <input type="hidden"
                                               name="userId"
                                               value="${admin.id}">


                                        <button type="submit"
                                                class="am-action-button delete">

                                            Delete

                                        </button>

                                    </form>

                                </div>

                            </td>

                        </tr>

                    </c:forEach>


                    <%-- EMPTY STATE --%>

                    <c:if test="${empty admins}">

                        <tr>

                            <td colspan="6"
                                class="am-empty">

                                <h3>No administrators found</h3>

                                <p>

                                    Create your first administrator account.

                                </p>

                            </td>

                        </tr>

                    </c:if>


                    <%-- EMPTY SEARCH RESULTS --%>

                    <tr id="noAdminResults"
                        hidden>

                        <td colspan="6"
                            class="am-empty">

                            <h3>No matching administrators</h3>

                            <p>

                                Try a different search or status filter.

                            </p>

                        </td>

                    </tr>

                </tbody>

            </table>

        </div>


        <%-- TABLE FOOTER --%>

        <div class="am-table-footer">

            <span id="adminRecordCount"
                  aria-live="polite">

                Showing

                <c:out value="${empty admins ? 0 : admins.size()}" />

                administrators

            </span>

        </div>

    </section>

</main>


<jsp:include page="/views/common/footer.jsp" />


<script>

    // OPEN CREATE ADMIN PANEL

    function openCreateAdmin() {

        const panel = document.getElementById(
            "createAdminPanel"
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

    function toggleAdminPassword(button) {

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


    // SEARCH AND FILTER ADMINISTRATORS

    (function () {

        "use strict";

        const search = document.getElementById(
            "adminSearch"
        );

        const statusFilter = document.getElementById(
            "adminStatusFilter"
        );

        const rows = document.querySelectorAll(
            ".am-admin-row"
        );

        const noResults = document.getElementById(
            "noAdminResults"
        );

        const recordCount = document.getElementById(
            "adminRecordCount"
        );

        const form = document.getElementById(
            "createAdminForm"
        );


        // GENERATE ADMIN AVATARS

        rows.forEach(function (row) {

            const username = row.querySelector(
                ".am-admin-name"
            ).textContent.trim();

            const avatar = row.querySelector(
                ".am-avatar-letter"
            );

            avatar.textContent =
                username.charAt(0).toUpperCase() || "A";

        });


        // FILTER ADMIN ACCOUNTS

        function filterAdmins() {

            const searchValue = search.value
                .trim()
                .toLowerCase();

            const selectedStatus =
                statusFilter.value;

            let visibleCount = 0;


            rows.forEach(function (row) {

                const username = row.querySelector(
                    ".am-admin-name"
                ).textContent.toLowerCase();

                const email = row.querySelector(
                    ".am-admin-email"
                ).textContent.toLowerCase();

                const department = row.querySelector(
                    ".am-department"
                ).textContent.toLowerCase();

                const adminId = row.querySelector(
                    ".am-admin-id"
                ).textContent.toLowerCase();


                const matchesSearch =
                    username.includes(searchValue) ||
                    email.includes(searchValue) ||
                    department.includes(searchValue) ||
                    adminId.includes(searchValue);


                const matchesStatus =
                    selectedStatus === "all" ||
                    row.dataset.status === selectedStatus;


                const visible =
                    matchesSearch &&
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
                " of " + rows.length +
                " administrators";
        }


        search.addEventListener(
            "input",
            filterAdmins
        );

        statusFilter.addEventListener(
            "change",
            filterAdmins
        );


        // RESET PASSWORD VISIBILITY

        if (form) {

            form.addEventListener("reset", function () {

                const password = document.getElementById(
                    "password"
                );

                const toggle = document.getElementById(
                    "adminPasswordToggle"
                );

                password.type = "password";

                toggle.textContent = "Show";

                toggle.setAttribute(
                    "aria-pressed",
                    "false"
                );

            });

        }

    })();

</script>

</body>
</html>