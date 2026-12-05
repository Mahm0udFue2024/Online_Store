<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Delivery Dashboard | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* DELIVERY DASHBOARD */

        .dl-page {
            max-width: 1440px;
            min-height: 75vh;
            margin: 0 auto;
            padding: 48px 40px;
            color: #222222;
        }

        /* PAGE HEADING */

        .dl-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 36px;
        }

        .dl-eyebrow {
            display: inline-block;
            padding: 7px 14px;
            background: #fff0f3;
            color: #c9143b;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .dl-heading h1 {
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            margin-bottom: 12px;
        }

        .dl-heading p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        .dl-role-badge {
            padding: 10px 18px;
            border: 1px solid #dddddd;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
        }

        /* DELIVERY STATISTICS */

        .dl-stats {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 24px;
            margin-bottom: 36px;
        }

        .dl-stat-card {
            display: flex;
            align-items: flex-start;
            gap: 18px;
            padding: 24px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
        }

        .dl-stat-icon {
            display: grid;
            place-items: center;
            width: 50px;
            height: 50px;
            flex-shrink: 0;
            background: #fff0f3;
            color: #c9143b;
            border-radius: 10px;
        }

        .dl-stat-icon.transit {
            background: #eaf2ff;
            color: #2457a7;
        }

        .dl-stat-icon.delivered {
            background: #e8f5ee;
            color: #146c43;
        }

        .dl-stat-icon svg {
            width: 26px;
            height: 26px;
        }

        .dl-stat-label {
            color: #6a6a6a;
            font-size: 13px;
            margin-bottom: 8px;
        }

        .dl-stat-value {
            color: #222222;
            font-size: 32px;
            font-weight: 700;
            line-height: 1.2;
        }

        .dl-stat-caption {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 10px;
        }

        /* DELIVERY COMPLETION */

        .dl-performance {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 28px;
            padding: 28px;
            background: #222222;
            color: #ffffff;
            border-radius: 14px;
            margin-bottom: 36px;
        }

        .dl-performance-info {
            flex: 1;
            min-width: 180px;
        }

        .dl-performance h2 {
            color: #ffffff;
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 10px;
        }

        .dl-performance p {
            font-size: 13px;
            color: rgba(255,255,255,.7);
            margin: 0;
        }

        .dl-performance-progress {
            flex: 1;
            min-width: 220px;
        }

        .dl-performance-label {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
            font-size: 13px;
            margin-bottom: 12px;
        }

        .dl-performance-track {
            width: 100%;
            height: 10px;
            border-radius: 999px;
            background: rgba(255,255,255,.18);
            overflow: hidden;
        }

        .dl-performance-fill {
            display: block;
            height: 100%;
            max-width: 100%;
            background: #ff385c;
            border-radius: 999px;
        }

        /* SEARCH AND FILTER PANEL */

        .dl-filter-panel {
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            margin-bottom: 36px;
        }

        .dl-filter-panel h2 {
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 20px;
        }

        .dl-filter-form {
            display: grid;
            grid-template-columns: minmax(0, 1fr) 210px auto auto;
            gap: 12px;
            align-items: center;
        }

        .dl-search-wrapper {
            position: relative;
        }

        .dl-search-wrapper svg {
            position: absolute;
            top: 50%;
            left: 16px;
            transform: translateY(-50%);
            width: 18px;
            height: 18px;
            color: #6a6a6a;
        }

        .dl-search {
            width: 100%;
            min-height: 48px;
            padding: 12px 16px 12px 44px;
            border: 1px solid #dddddd;
            border-radius: 999px;
            background: #ffffff;
            color: #222222;
            font-size: 13px;
        }

        .dl-select {
            width: 100%;
            min-height: 48px;
            padding: 12px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 13px;
        }

        .dl-search:focus,
        .dl-select:focus {
            outline: 1px solid #222222;
            border-color: #222222;
        }

        /* BUTTONS */

        .dl-primary-button,
        .dl-secondary-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            min-height: 46px;
            padding: 12px 20px;
            border-radius: 8px;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
        }

        .dl-primary-button {
            border: 1px solid #e00b41;
            background: #e00b41;
            color: #ffffff;
        }

        .dl-primary-button:hover {
            background: #c9143b;
            border-color: #c9143b;
            color: #ffffff;
        }

        .dl-secondary-button {
            border: 1px solid #222222;
            background: #ffffff;
            color: #222222;
        }

        .dl-secondary-button:hover {
            background: #f7f7f7;
            color: #222222;
        }

        /* SHIPMENTS SECTION */

        .dl-section-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
            margin-bottom: 24px;
        }

        .dl-section-heading h2 {
            font-size: 24px;
            font-weight: 600;
            margin: 0;
        }

        .dl-record-count {
            color: #6a6a6a;
            font-size: 13px;
        }

        .dl-list {
            display: grid;
            gap: 24px;
        }

        .dl-list [hidden] {
            display: none !important;
        }

        /* SHIPMENT CARD */

        .dl-card {
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            overflow: hidden;
        }

        .dl-card-header {
            display: flex;
            align-items: center;
            justify-content: space-between;
            flex-wrap: wrap;
            gap: 20px;
            padding: 22px 24px;
            background: #f7f7f7;
            border-bottom: 1px solid #ebebeb;
        }

        .dl-card-identity {
            display: flex;
            align-items: center;
            gap: 16px;
        }

        .dl-card-icon {
            display: grid;
            place-items: center;
            width: 48px;
            height: 48px;
            flex-shrink: 0;
            border: 1px solid #dddddd;
            border-radius: 10px;
            background: #ffffff;
            color: #222222;
        }

        .dl-card-icon svg {
            width: 25px;
            height: 25px;
        }

        .dl-order-id {
            display: inline-block;
            color: #222222;
            font-size: 18px;
            font-weight: 600;
            text-decoration: none;
            margin-bottom: 6px;
        }

        .dl-order-id:hover {
            color: #c9143b;
            text-decoration: underline;
        }

        .dl-shipment-id {
            color: #6a6a6a;
            font-size: 12px;
        }

        /* SHIPMENT STATUS */

        .dl-status {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 8px 14px;
            border-radius: 999px;
            background: #eeeeee;
            color: #555555;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        .dl-status::before {
            content: "";
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: currentColor;
        }

        .dl-status.PREPARING {
            background: #fff3cd;
            color: #856404;
        }

        .dl-status.IN_TRANSIT {
            background: #eaf2ff;
            color: #2457a7;
        }

        .dl-status.DELIVERED {
            background: #e8f5ee;
            color: #146c43;
        }

        /* SHIPMENT INFORMATION */

        .dl-card-body {
            display: grid;
            grid-template-columns: minmax(0, 1fr)
                                   minmax(0, 1.3fr);
            gap: 36px;
            padding: 28px 24px;
        }

        .dl-information {
            min-width: 0;
        }

        .dl-information-label {
            display: flex;
            align-items: center;
            gap: 8px;
            font-size: 13px;
            font-weight: 500;
            color: #6a6a6a;
            margin-bottom: 12px;
        }

        .dl-information-label svg {
            width: 18px;
            height: 18px;
        }

        .dl-address {
            color: #222222;
            font-size: 16px;
            font-weight: 600;
            line-height: 1.7;
            overflow-wrap: anywhere;
            white-space: pre-line;
            margin-bottom: 16px;
        }

        .dl-muted {
            color: #6a6a6a;
            font-size: 13px;
            line-height: 1.7;
            margin-bottom: 6px;
            overflow-wrap: anywhere;
        }

        .dl-muted strong {
            color: #222222;
            font-weight: 600;
        }

        /* DELIVERY TIMELINE */

        .dl-track {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            list-style: none;
            padding: 0;
            margin: 22px 0 24px;
        }

        .dl-track li {
            position: relative;
            padding-top: 28px;
            color: #929292;
            font-size: 12px;
        }

        .dl-track li::before {
            content: "";
            position: absolute;
            top: 7px;
            left: 0;
            right: 0;
            height: 3px;
            background: #dddddd;
        }

        .dl-track li:last-child::before {
            display: none;
        }

        .dl-track li::after {
            content: "";
            position: absolute;
            top: 0;
            left: 0;
            width: 17px;
            height: 17px;
            border: 2px solid #b0b0b0;
            border-radius: 50%;
            background: #ffffff;
        }

        .dl-track li.on {
            color: #222222;
            font-weight: 600;
        }

        .dl-track li.on::after {
            background: #ff385c;
            border-color: #ff385c;
        }

        .dl-track li.past::before {
            background: #ff385c;
        }

        /* SHIPMENT ACTIONS */

        .dl-card-footer {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
            padding: 20px 24px;
            border-top: 1px solid #ebebeb;
        }

        .dl-action-info {
            flex: 1;
            min-width: 180px;
        }

        .dl-action-title {
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 5px;
        }

        .dl-action-description {
            color: #6a6a6a;
            font-size: 12px;
            line-height: 1.6;
        }

        .dl-actions {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }

        .dl-actions form {
            margin: 0;
        }

        .dl-completed {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 12px 16px;
            border-radius: 8px;
            background: #e8f5ee;
            color: #146c43;
            font-size: 13px;
            font-weight: 600;
        }

        /* EMPTY STATE */

        .dl-empty {
            padding: 64px 24px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            text-align: center;
        }

        .dl-empty-icon {
            width: 90px;
            height: 90px;
            display: grid;
            place-items: center;
            margin: 0 auto 24px;
            background: #fff0f3;
            color: #ff385c;
            border-radius: 50%;
        }

        .dl-empty-icon svg {
            width: 42px;
            height: 42px;
        }

        .dl-empty h3 {
            font-size: 24px;
            font-weight: 600;
            margin-bottom: 12px;
        }

        .dl-empty p {
            color: #6a6a6a;
            font-size: 14px;
            line-height: 1.6;
            margin: 0;
        }

        /* SHIPMENT DETAILS DRAWER */

        .dl-shade {
            position: fixed;
            inset: 0;
            background: rgba(0,0,0,.45);
            z-index: 1040;
        }

        .dl-drawer {
            position: fixed;
            top: 0;
            right: 0;
            bottom: 0;
            width: min(560px, 100%);
            background: #ffffff;
            overflow-y: auto;
            z-index: 1050;
            box-shadow: -12px 0 32px rgba(0,0,0,.12);
        }

        .dl-drawer-header {
            position: sticky;
            top: 0;
            z-index: 2;
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 16px;
            padding: 24px 28px;
            border-bottom: 1px solid #dddddd;
            background: #ffffff;
        }

        .dl-drawer-header h2 {
            font-size: 23px;
            font-weight: 600;
            margin: 0;
        }

        .dl-drawer-close {
            display: grid;
            place-items: center;
            width: 38px;
            height: 38px;
            border: 1px solid #dddddd;
            border-radius: 50%;
            color: #222222;
            font-size: 22px;
            text-decoration: none;
        }

        .dl-drawer-close:hover {
            background: #f7f7f7;
            color: #222222;
        }

        .dl-drawer-content {
            padding: 28px;
        }

        .dl-drawer-section {
            border-bottom: 1px solid #dddddd;
            padding-bottom: 28px;
            margin-bottom: 28px;
        }

        .dl-drawer-section h3 {
            font-size: 19px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        .dl-facts {
            display: grid;
            grid-template-columns: 130px minmax(0, 1fr);
            gap: 20px 16px;
            margin: 0;
            font-size: 14px;
        }

        .dl-facts dt {
            color: #6a6a6a;
            font-weight: 400;
        }

        .dl-facts dd {
            color: #222222;
            font-weight: 500;
            margin: 0;
            overflow-wrap: anywhere;
        }

        .dl-drawer-address {
            padding: 20px;
            border-radius: 10px;
            background: #f7f7f7;
            font-size: 15px;
            font-weight: 500;
            line-height: 1.7;
            white-space: pre-line;
            overflow-wrap: anywhere;
        }

        body:has(.dl-drawer) {
            overflow: hidden;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 991px) {

            .dl-page {
                padding: 32px 24px;
            }

            .dl-stats {
                gap: 16px;
            }

            .dl-stat-card {
                flex-direction: column;
                padding: 20px;
                gap: 14px;
            }

            .dl-filter-form {
                grid-template-columns: 1fr 1fr;
            }
        }

        @media (max-width: 743px) {

            .dl-page {
                padding: 24px 16px;
            }

            .dl-heading h1 {
                font-size: 27px;
            }

            .dl-stats {
                grid-template-columns: 1fr;
            }

            .dl-stat-card {
                flex-direction: row;
            }

            .dl-filter-form,
            .dl-card-body {
                grid-template-columns: 1fr;
            }

            .dl-filter-panel,
            .dl-performance {
                padding: 20px;
            }

            .dl-card-header,
            .dl-card-body,
            .dl-card-footer {
                padding: 20px;
            }

            .dl-card-body {
                gap: 24px;
            }

            .dl-card-footer {
                align-items: stretch;
                flex-direction: column;
            }

            .dl-actions {
                display: grid;
                grid-template-columns: 1fr;
                width: 100%;
            }

            .dl-actions form,
            .dl-actions button,
            .dl-actions a {
                width: 100%;
            }

            .dl-track li {
                font-size: 11px;
            }

            .dl-drawer-header,
            .dl-drawer-content {
                padding: 20px;
            }

            .dl-facts {
                grid-template-columns: 110px minmax(0, 1fr);
                font-size: 13px;
                gap: 16px 12px;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="dl-page">


    <%-- PAGE HEADING --%>

    <section class="dl-heading">

        <div>

            <span class="dl-eyebrow">

                DELIVERY WORKSPACE

            </span>

            <h1>My deliveries</h1>

            <p>

                Welcome back,

                <strong>

                    <c:out value="${sessionScope.loggedInUser.username}" />

                </strong>

                . Manage and track your assigned shipments.

            </p>

        </div>

        <span class="dl-role-badge">

            DELIVERY

        </span>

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


    <%-- DELIVERY STATISTICS --%>

    <section class="dl-stats">


        <%-- ASSIGNED SHIPMENTS --%>

        <article class="dl-stat-card">

            <div class="dl-stat-icon">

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

                <div class="dl-stat-label">

                    Assigned shipments

                </div>

                <div class="dl-stat-value">

                    <c:out value="${totalAssignedShipments}"
                           default="0" />

                </div>

                <div class="dl-stat-caption">

                    All assigned deliveries

                </div>

            </div>

        </article>


        <%-- IN TRANSIT --%>

        <article class="dl-stat-card">

            <div class="dl-stat-icon transit">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <rect x="2" y="5"
                          width="13" height="13"
                          rx="1"/>

                    <path d="M15 9h4l3 4v5h-7"/>

                    <circle cx="6" cy="19" r="2"/>

                    <circle cx="18" cy="19" r="2"/>

                </svg>

            </div>

            <div>

                <div class="dl-stat-label">

                    In transit

                </div>

                <div class="dl-stat-value">

                    <c:out value="${inTransitCount}"
                           default="0" />

                </div>

                <div class="dl-stat-caption">

                    Currently on the way

                </div>

            </div>

        </article>


        <%-- DELIVERED --%>

        <article class="dl-stat-card">

            <div class="dl-stat-icon delivered">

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

                <div class="dl-stat-label">

                    Delivered

                </div>

                <div class="dl-stat-value">

                    <c:out value="${deliveredCount}"
                           default="0" />

                </div>

                <div class="dl-stat-caption">

                    Successfully completed

                </div>

            </div>

        </article>

    </section>


    <%-- DELIVERY COMPLETION OVERVIEW --%>

    <section class="dl-performance">

        <div class="dl-performance-info">

            <h2>Delivery completion</h2>

            <p>

                Track your completed shipments
                compared with your assigned deliveries.

            </p>

        </div>


        <div class="dl-performance-progress">

            <div class="dl-performance-label">

                <span>Completed deliveries</span>

                <strong>

                    <c:out value="${deliveredCount}" default="0" />

                    /

                    <c:out value="${totalAssignedShipments}" default="0" />

                </strong>

            </div>


            <div class="dl-performance-track"
                 aria-hidden="true">

                <span class="dl-performance-fill"
                      style="width: ${totalAssignedShipments gt 0 ? deliveredCount * 100.0 / totalAssignedShipments : 0}%">

                </span>

            </div>

        </div>

    </section>


    <%-- SEARCH AND FILTER --%>

    <section class="dl-filter-panel">

        <h2>Find shipments</h2>

        <form class="dl-filter-form"
              id="shipmentFilter">


            <%-- SEARCH --%>

            <div class="dl-search-wrapper">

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
                       class="dl-search"
                       id="shipmentSearch"
                       aria-label="Search shipments"
                       placeholder="Search order, shipment or address...">

            </div>


            <%-- STATUS FILTER --%>

            <select class="dl-select"
                    id="shipmentStatus"
                    aria-label="Shipment status">

                <option value="">

                    All statuses

                </option>

                <option value="PREPARING">

                    Preparing

                </option>

                <option value="IN_TRANSIT">

                    In transit

                </option>

                <option value="DELIVERED">

                    Delivered

                </option>

            </select>


            <button type="submit"
                    class="dl-primary-button">

                Search

            </button>


            <button type="reset"
                    class="dl-secondary-button">

                Clear

            </button>

        </form>

    </section>


    <%-- ASSIGNED SHIPMENTS --%>

    <section>

        <div class="dl-section-heading">

            <h2>Assigned shipments</h2>

            <span class="dl-record-count"
                  id="shipmentRecordCount"
                  aria-live="polite">

                Showing

                <c:out value="${empty shipments ? 0 : shipments.size()}" />

                shipments

            </span>

        </div>


        <div class="dl-list"
             id="assigned-shipments">


            <%-- EMPTY STATE --%>

            <c:if test="${empty shipments}">

                <div class="dl-empty">

                    <div class="dl-empty-icon">

                        <svg viewBox="0 0 24 24"
                             fill="none"
                             stroke="currentColor"
                             stroke-width="1.5"
                             stroke-linejoin="round"
                             aria-hidden="true">

                            <rect x="2" y="5"
                                  width="13" height="13" rx="1"/>

                            <path d="M15 9h4l3 4v5h-7"/>

                            <circle cx="6" cy="19" r="2"/>

                            <circle cx="18" cy="19" r="2"/>

                        </svg>

                    </div>

                    <h3>No assigned shipments</h3>

                    <p>

                        New shipments will appear here when
                        they are assigned to your delivery account.

                    </p>

                </div>

            </c:if>


            <%-- SHIPMENT CARDS --%>

            <c:forEach var="shipment" items="${shipments}">


                <%-- ORIGINAL DELIVERY PROGRESS LOGIC --%>

                <c:set var="step"
                       value="${shipment.status eq 'DELIVERED' ? 4
                           : (shipment.status eq 'IN_TRANSIT' ? 3
                           : (shipment.status eq 'PREPARING' ? 2 : 1))}" />


                <article class="dl-card dl-shipment-row"
                         data-order="${shipment.orderId}"
                         data-shipment="${shipment.id}"
                         data-status="<c:out value='${shipment.status}' />">


                    <%-- SHIPMENT HEADER --%>

                    <div class="dl-card-header">

                        <div class="dl-card-identity">

                            <div class="dl-card-icon">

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

                                <a href="${pageContext.request.contextPath}/delivery/dashboard?action=view&amp;shipmentId=${shipment.id}"
                                   class="dl-order-id">

                                    Order #<c:out value="${shipment.orderId}" />

                                </a>

                                <div class="dl-shipment-id">

                                    Shipment #<c:out value="${shipment.id}" />

                                </div>

                            </div>

                        </div>


                        <%-- SHIPMENT STATUS --%>

                        <span class="dl-status <c:out value='${shipment.status}' />">

                            <c:choose>

                                <c:when test="${shipment.status eq 'PREPARING'}">

                                    Preparing

                                </c:when>

                                <c:when test="${shipment.status eq 'IN_TRANSIT'}">

                                    In Transit

                                </c:when>

                                <c:when test="${shipment.status eq 'DELIVERED'}">

                                    Delivered

                                </c:when>

                                <c:otherwise>

                                    <c:out value="${shipment.status}" />

                                </c:otherwise>

                            </c:choose>

                        </span>

                    </div>


                    <%-- SHIPMENT INFORMATION --%>

                    <div class="dl-card-body">


                        <%-- DELIVERY ADDRESS --%>

                        <div class="dl-information">

                            <div class="dl-information-label">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.7"
                                     stroke-linejoin="round"
                                     aria-hidden="true">

                                    <path d="M20 10c0 5-8 11-8 11S4 15 4 10a8 8 0 1 1 16 0Z"/>

                                    <circle cx="12" cy="10" r="3"/>

                                </svg>

                                Delivery address

                            </div>


                            <div class="dl-address"
                                 dir="auto">

                                <c:out value="${shippingAddresses[shipment.orderId]}"
                                       default="Address not available" />

                            </div>


                            <div class="dl-muted">

                                Estimated delivery:

                                <strong>

                                    <c:out value="${shipment.estimatedDelivery}"
                                           default="Not Set" />

                                </strong>

                            </div>

                        </div>


                        <%-- DELIVERY PROGRESS --%>

                        <div class="dl-information">

                            <div class="dl-information-label">

                                Delivery progress

                            </div>


                            <ol class="dl-track"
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


                            <%-- TRACKING NUMBER --%>

                            <div class="dl-muted">

                                Tracking number:

                                <strong>

                                    <c:out value="${shipment.trackingNumber}"
                                           default="Not Available" />

                                </strong>

                            </div>


                            <%-- CARRIER --%>

                            <div class="dl-muted">

                                Carrier:

                                <strong>

                                    <c:out value="${shipment.carrier}"
                                           default="Not Assigned" />

                                </strong>

                            </div>

                        </div>

                    </div>


                    <%-- SHIPMENT ACTIONS --%>

                    <div class="dl-card-footer">


                        <%-- ACTION INFORMATION --%>

                        <div class="dl-action-info">

                            <c:choose>

                                <c:when test="${shipment.status eq 'PREPARING'}">

                                    <div class="dl-action-title">

                                        Ready to start delivery?

                                    </div>

                                    <div class="dl-action-description">

                                        Update the shipment when you begin delivery.

                                    </div>

                                </c:when>


                                <c:when test="${shipment.status eq 'IN_TRANSIT'}">

                                    <div class="dl-action-title">

                                        Delivery in progress

                                    </div>

                                    <div class="dl-action-description">

                                        Confirm completion after delivering the order
                                        and collecting any required cash payment.

                                    </div>

                                </c:when>


                                <c:when test="${shipment.status eq 'DELIVERED'}">

                                    <div class="dl-action-title">

                                        Delivery completed

                                    </div>

                                    <div class="dl-action-description">

                                        This shipment has been successfully delivered.

                                    </div>

                                </c:when>


                                <c:otherwise>

                                    <div class="dl-action-description">

                                        No available action for this shipment status.

                                    </div>

                                </c:otherwise>

                            </c:choose>

                        </div>


                        <div class="dl-actions">


                            <%-- VIEW DETAILS --%>

                            <a href="${pageContext.request.contextPath}/delivery/dashboard?action=view&amp;shipmentId=${shipment.id}"
                               class="dl-secondary-button">

                                View Details

                            </a>


                            <c:choose>


                                <%-- START DELIVERY --%>

                                <c:when test="${shipment.status eq 'PREPARING'}">

                                    <form method="post"
                                          action="${pageContext.request.contextPath}/delivery/dashboard">

                                        <input type="hidden"
                                               name="action"
                                               value="updateStatus">

                                        <input type="hidden"
                                               name="shipmentId"
                                               value="${shipment.id}">

                                        <input type="hidden"
                                               name="status"
                                               value="IN_TRANSIT">


                                        <button type="submit"
                                                class="dl-primary-button">

                                            Start Delivery &rarr;

                                        </button>

                                    </form>

                                </c:when>


                                <%-- COMPLETE DELIVERY --%>

                                <c:when test="${shipment.status eq 'IN_TRANSIT'}">

                                    <form method="post"
                                          action="${pageContext.request.contextPath}/delivery/dashboard"
                                          onsubmit="return confirm('Confirm that the order has been delivered and any Cash on Delivery payment collected?');">

                                        <input type="hidden"
                                               name="action"
                                               value="updateStatus">

                                        <input type="hidden"
                                               name="shipmentId"
                                               value="${shipment.id}">

                                        <input type="hidden"
                                               name="status"
                                               value="DELIVERED">


                                        <button type="submit"
                                                class="dl-primary-button">

                                            &#10003; Mark as Delivered

                                        </button>

                                    </form>

                                </c:when>


                                <%-- DELIVERY COMPLETED --%>

                                <c:when test="${shipment.status eq 'DELIVERED'}">

                                    <span class="dl-completed">

                                        &#10003; Completed

                                    </span>

                                </c:when>

                            </c:choose>

                        </div>

                    </div>

                </article>

            </c:forEach>


            <%-- EMPTY FILTER RESULTS --%>

            <div class="dl-empty"
                 id="noMatch"
                 hidden>

                <h3>No matching shipments</h3>

                <p>

                    Try a different order number, address
                    or shipment status.

                </p>

            </div>

        </div>

    </section>


    <%-- SHIPMENT DETAILS DRAWER --%>

    <c:if test="${not empty selectedShipment}">


        <%-- BACKDROP --%>

        <a href="${pageContext.request.contextPath}/delivery/dashboard"
           class="dl-shade"
           aria-label="Close shipment details">

        </a>


        <aside class="dl-drawer"
               id="shipment-details"
               aria-labelledby="shipmentDetailsTitle">


            <%-- DRAWER HEADER --%>

            <header class="dl-drawer-header">

                <h2 id="shipmentDetailsTitle">

                    Shipment #<c:out value="${selectedShipment.id}" />

                </h2>

                <a href="${pageContext.request.contextPath}/delivery/dashboard"
                   class="dl-drawer-close"
                   id="closeShipmentDetails"
                   aria-label="Close shipment details">

                    &times;

                </a>

            </header>


            <div class="dl-drawer-content">


                <%-- SHIPMENT INFORMATION --%>

                <section class="dl-drawer-section">

                    <h3>Shipment information</h3>

                    <dl class="dl-facts">

                        <dt>Order number</dt>

                        <dd>

                            #<c:out value="${selectedShipment.orderId}" />

                        </dd>


                        <dt>Shipment status</dt>

                        <dd>

                            <span class="dl-status <c:out value='${selectedShipment.status}' />">

                                <c:out value="${selectedShipment.status}" />

                            </span>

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


                        <dt>Shipped date</dt>

                        <dd>

                            <c:out value="${selectedShipment.shippedDate}"
                                   default="Not Available" />

                        </dd>


                        <dt>Est. delivery</dt>

                        <dd>

                            <c:out value="${selectedShipment.estimatedDelivery}"
                                   default="Not Set" />

                        </dd>

                    </dl>

                </section>


                <%-- DELIVERY ADDRESS --%>

                <section class="dl-drawer-section">

                    <h3>Delivery address</h3>

                    <div class="dl-drawer-address"
                         dir="auto">

                        <c:out value="${selectedShippingAddress}"
                               default="Not Available" />

                    </div>

                </section>


                <%-- BACK BUTTON --%>

                <a href="${pageContext.request.contextPath}/delivery/dashboard"
                   class="dl-primary-button w-100">

                    Back to My Deliveries

                </a>

            </div>

        </aside>

    </c:if>

</main>


<jsp:include page="/views/common/footer.jsp" />


<script>

    // SHIPMENT SEARCH AND FILTER

    (function () {

        "use strict";

        const form = document.getElementById(
            "shipmentFilter"
        );

        const search = document.getElementById(
            "shipmentSearch"
        );

        const status = document.getElementById(
            "shipmentStatus"
        );

        const rows = document.querySelectorAll(
            ".dl-shipment-row"
        );

        const noMatch = document.getElementById(
            "noMatch"
        );

        const recordCount = document.getElementById(
            "shipmentRecordCount"
        );


        function applyFilters() {

            const query = search.value
                .trim()
                .toLowerCase()
                .replace(/^#/, "");

            const selectedStatus =
                status.value;

            let visibleCount = 0;


            rows.forEach(function (row) {

                const address = row.querySelector(
                    ".dl-address"
                ).textContent;

                const searchableText = [

                    row.dataset.order,

                    row.dataset.shipment,

                    address

                ].join(" ").toLowerCase();


                const matchesSearch =
                    searchableText.includes(query);


                const matchesStatus =
                    !selectedStatus ||
                    row.dataset.status === selectedStatus;


                const visible =
                    matchesSearch &&
                    matchesStatus;


                row.hidden = !visible;


                if (visible) {

                    visibleCount++;

                }

            });


            noMatch.hidden =
                visibleCount !== 0 ||
                rows.length === 0;


            recordCount.textContent =
                "Showing " + visibleCount +
                " of " + rows.length + " shipments";
        }


        // SEARCH FORM SUBMISSION

        form.addEventListener("submit", function (event) {

            event.preventDefault();

            applyFilters();

        });


        // RESET FILTERS

        form.addEventListener("reset", function () {

            setTimeout(applyFilters, 0);

        });


        // LIVE SEARCH

        search.addEventListener(
            "input",
            applyFilters
        );


        // STATUS FILTER

        status.addEventListener(
            "change",
            applyFilters
        );

    })();


    // SHIPMENT DETAILS DRAWER

    (function () {

        const drawer = document.getElementById(
            "shipment-details"
        );

        const closeButton = document.getElementById(
            "closeShipmentDetails"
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