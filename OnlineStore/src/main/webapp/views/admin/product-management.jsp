<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Product Management | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* PRODUCT MANAGEMENT */

        .pm-page {
            max-width: 1440px;
            min-height: 75vh;
            margin: 0 auto;
            padding: 48px 40px;
        }

        /* PAGE NAVIGATION */

        .pm-back {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            color: #222222;
            font-size: 14px;
            font-weight: 500;
            margin-bottom: 28px;
            text-decoration: none;
        }

        .pm-back:hover {
            color: #222222;
            text-decoration: underline;
        }

        .pm-navigation {
            display: flex;
            align-items: center;
            gap: 28px;
            border-bottom: 1px solid #dddddd;
            margin-bottom: 36px;
            overflow-x: auto;
        }

        .pm-nav-link {
            display: block;
            color: #6a6a6a;
            padding: 14px 0;
            font-size: 14px;
            font-weight: 500;
            white-space: nowrap;
            text-decoration: none;
            border-bottom: 2px solid transparent;
        }

        .pm-nav-link:hover {
            color: #222222;
        }

        .pm-nav-link.active {
            color: #222222;
            font-weight: 600;
            border-bottom-color: #222222;
        }

        /* PAGE HEADING */

        .pm-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 20px;
            margin-bottom: 32px;
        }

        .pm-eyebrow {
            display: inline-block;
            padding: 7px 14px;
            background: #fff0f3;
            color: #c9143b;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .pm-heading h1 {
            font-size: 32px;
            font-weight: 600;
            color: #222222;
            letter-spacing: -1px;
            margin-bottom: 10px;
        }

        .pm-heading p {
            color: #6a6a6a;
            font-size: 14px;
            margin: 0;
        }

        /* BUTTONS */

        .pm-primary-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            gap: 10px;
            min-height: 46px;
            padding: 12px 22px;
            border: 1px solid #e00b41;
            border-radius: 8px;
            background: #e00b41;
            color: #ffffff;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
        }

        .pm-primary-button:hover {
            background: #c9143b;
            border-color: #c9143b;
            color: #ffffff;
        }

        .pm-primary-button:disabled {
            background: #eeeeee;
            border-color: #eeeeee;
            color: #929292;
            cursor: not-allowed;
        }

        .pm-secondary-button {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 12px 22px;
            min-height: 46px;
            border: 1px solid #222222;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
        }

        .pm-secondary-button:hover {
            background: #f7f7f7;
            color: #222222;
        }

        /* STATISTICS */

        .pm-stats {
            display: grid;
            grid-template-columns: repeat(3, minmax(0, 1fr));
            gap: 24px;
            margin-bottom: 36px;
        }

        .pm-stat-card {
            display: flex;
            align-items: flex-start;
            gap: 18px;
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
        }

        .pm-stat-icon {
            width: 48px;
            height: 48px;
            display: grid;
            place-items: center;
            border-radius: 10px;
            background: #fff0f3;
            color: #c9143b;
            flex-shrink: 0;
        }

        .pm-stat-icon.active-icon {
            background: #e8f5ee;
            color: #146c43;
        }

        .pm-stat-icon.inactive-icon {
            background: #f2f2f2;
            color: #6a6a6a;
        }

        .pm-stat-icon svg {
            width: 24px;
            height: 24px;
        }

        .pm-stat-label {
            color: #6a6a6a;
            font-size: 13px;
            margin-bottom: 8px;
        }

        .pm-stat-value {
            color: #222222;
            font-size: 32px;
            font-weight: 700;
            line-height: 1.2;
        }

        .pm-stat-caption {
            font-size: 12px;
            color: #929292;
            margin-top: 8px;
        }

        /* FORM PANELS */

        .pm-form-panel {
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 14px;
            margin-bottom: 36px;
            overflow: hidden;
            scroll-margin-top: 110px;
        }

        .pm-form-panel summary {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 20px;
            padding: 24px;
            cursor: pointer;
            list-style: none;
            background: #f7f7f7;
        }

        .pm-form-panel summary::-webkit-details-marker {
            display: none;
        }

        .pm-form-panel[open] summary {
            border-bottom: 1px solid #dddddd;
        }

        .pm-form-panel summary h2 {
            color: #222222;
            font-size: 20px;
            font-weight: 600;
            margin: 0 0 6px;
        }

        .pm-form-panel summary p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        .pm-panel-toggle {
            width: 36px;
            height: 36px;
            display: grid;
            place-items: center;
            border-radius: 50%;
            border: 1px solid #dddddd;
            background: #ffffff;
            font-size: 22px;
            flex-shrink: 0;
            transition: transform .2s ease;
        }

        .pm-form-panel[open] .pm-panel-toggle {
            transform: rotate(45deg);
        }

        .pm-form-content {
            padding: 28px;
        }

        .pm-form-grid {
            display: grid;
            grid-template-columns: repeat(2, minmax(0, 1fr));
            gap: 24px;
        }

        .pm-field {
            min-width: 0;
        }

        .pm-field.full-width {
            grid-column: 1 / -1;
        }

        .pm-field label {
            display: block;
            color: #222222;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .pm-field input,
        .pm-field select,
        .pm-field textarea {
            width: 100%;
            min-height: 50px;
            padding: 12px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 14px;
        }

        .pm-field input:focus,
        .pm-field select:focus,
        .pm-field textarea:focus {
            border-color: #222222;
            outline: 1px solid #222222;
        }

        .pm-field input::placeholder,
        .pm-field textarea::placeholder {
            color: #929292;
        }

        .pm-field textarea {
            resize: vertical;
            min-height: 110px;
        }

        .pm-field-hint {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 8px;
            line-height: 1.6;
        }

        .pm-form-actions {
            display: flex;
            justify-content: flex-end;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
            padding-top: 24px;
            margin-top: 28px;
            border-top: 1px solid #dddddd;
        }

        /* EDIT PANEL */

        .pm-edit-panel {
            background: #ffffff;
            border: 1px solid #b0b0b0;
            border-radius: 14px;
            margin-bottom: 36px;
            overflow: hidden;
            scroll-margin-top: 110px;
            box-shadow: 0 4px 12px rgba(0,0,0,.06);
        }

        .pm-edit-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 16px;
            padding: 24px;
            background: #f7f7f7;
            border-bottom: 1px solid #dddddd;
        }

        .pm-edit-header h2 {
            color: #222222;
            font-size: 20px;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .pm-edit-header p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        .pm-edit-close {
            color: #222222;
            text-decoration: underline;
            font-size: 13px;
        }

        /* PRODUCT CATALOG */

        .pm-catalog {
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            overflow: hidden;
        }

        .pm-catalog-header {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 20px;
            padding: 24px;
            border-bottom: 1px solid #dddddd;
        }

        .pm-catalog-header h2 {
            font-size: 22px;
            color: #222222;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .pm-catalog-header p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        /* SEARCH AND FILTER */

        .pm-filters {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 12px;
        }

        .pm-search-wrapper {
            position: relative;
        }

        .pm-search-wrapper svg {
            position: absolute;
            left: 15px;
            top: 50%;
            transform: translateY(-50%);
            width: 18px;
            height: 18px;
            color: #6a6a6a;
        }

        .pm-search {
            min-height: 44px;
            width: 240px;
            padding: 10px 16px 10px 42px;
            border: 1px solid #dddddd;
            border-radius: 999px;
            font-size: 13px;
            background: #ffffff;
        }

        .pm-filter {
            min-height: 44px;
            padding: 10px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 13px;
        }

        /* PRODUCT TABLE */

        .pm-table-wrapper {
            overflow-x: auto;
        }

        .pm-table {
            width: 100%;
            border-collapse: collapse;
            min-width: 850px;
        }

        .pm-table th {
            padding: 16px 20px;
            text-align: left;
            color: #6a6a6a;
            background: #f7f7f7;
            font-size: 12px;
            font-weight: 600;
            border-bottom: 1px solid #dddddd;
            white-space: nowrap;
        }

        .pm-table td {
            padding: 20px;
            font-size: 14px;
            color: #222222;
            vertical-align: middle;
            border-bottom: 1px solid #ebebeb;
        }

        .pm-table tbody tr:last-child td {
            border-bottom: none;
        }

        .pm-table tbody tr:hover {
            background: #fcfcfc;
        }

        .pm-product-cell {
            display: flex;
            align-items: center;
            gap: 14px;
            min-width: 200px;
        }

        .pm-product-image {
            width: 64px;
            height: 64px;
            background: #f7f7f7;
            border-radius: 10px;
            border: 1px solid #ebebeb;
            overflow: hidden;
            flex-shrink: 0;
            display: grid;
            place-items: center;
        }

        .pm-product-image img {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }

        .pm-product-image svg {
            width: 26px;
            height: 26px;
            color: #6a6a6a;
        }

        .pm-product-name {
            color: #222222;
            font-size: 14px;
            font-weight: 600;
            overflow-wrap: anywhere;
            margin-bottom: 5px;
        }

        .pm-product-id {
            color: #6a6a6a;
            font-size: 12px;
        }

        .pm-price {
            font-weight: 600;
            white-space: nowrap;
        }

        /* STATUS BADGES */

        .pm-status {
            display: inline-flex;
            align-items: center;
            gap: 7px;
            padding: 7px 12px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            white-space: nowrap;
        }

        .pm-status.active {
            background: #e8f5ee;
            color: #146c43;
        }

        .pm-status.inactive {
            background: #f2f2f2;
            color: #6a6a6a;
        }

        .pm-status-dot {
            width: 7px;
            height: 7px;
            border-radius: 50%;
            background: currentColor;
        }

        /* TABLE ACTIONS */

        .pm-actions {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
        }

        .pm-actions form {
            margin: 0;
        }

        .pm-action {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 8px 13px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
            text-decoration: none;
            cursor: pointer;
            white-space: nowrap;
        }

        .pm-action:hover {
            border-color: #222222;
            color: #222222;
            background: #f7f7f7;
        }

        .pm-action.delete {
            color: #c13515;
            border-color: #ffd1da;
        }

        .pm-action.delete:hover {
            background: #fff0f3;
        }

        /* EMPTY STATE */

        .pm-empty {
            text-align: center;
            padding: 48px 24px !important;
            color: #6a6a6a;
        }

        .pm-empty h3 {
            font-size: 20px;
            font-weight: 600;
            color: #222222;
            margin-bottom: 10px;
        }

        .pm-empty p {
            font-size: 14px;
            margin: 0;
        }

        .pm-table-footer {
            padding: 18px 24px;
            background: #f7f7f7;
            border-top: 1px solid #dddddd;
            color: #6a6a6a;
            font-size: 13px;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 991px) {

            .pm-page {
                padding: 32px 24px;
            }

            .pm-stats {
                gap: 16px;
            }

            .pm-stat-card {
                flex-direction: column;
                padding: 20px;
                gap: 14px;
            }
        }

        @media (max-width: 743px) {

            .pm-page {
                padding: 24px 16px;
            }

            .pm-heading h1 {
                font-size: 27px;
            }

            .pm-stats {
                grid-template-columns: 1fr;
            }

            .pm-stat-card {
                flex-direction: row;
            }

            .pm-form-grid {
                grid-template-columns: 1fr;
            }

            .pm-form-content {
                padding: 20px;
            }

            .pm-filters {
                width: 100%;
            }

            .pm-search-wrapper,
            .pm-search {
                width: 100%;
            }

            .pm-filter {
                width: 100%;
            }

            .pm-catalog-header {
                padding: 20px;
            }

            .pm-form-actions {
                justify-content: stretch;
            }

            .pm-form-actions a,
            .pm-form-actions button {
                flex: 1;
            }
        }

        @media (prefers-reduced-motion: reduce) {

            .pm-panel-toggle {
                transition: none;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="pm-page">


    <%-- BACK TO DASHBOARD --%>

    <a href="${pageContext.request.contextPath}/admin/dashboard"
       class="pm-back">

        &larr; Back to Dashboard

    </a>


    <%-- MANAGEMENT NAVIGATION --%>

    <nav class="pm-navigation"
         aria-label="Store management">

        <a href="${pageContext.request.contextPath}/admin/dashboard"
           class="pm-nav-link">

            Overview

        </a>

        <a href="${pageContext.request.contextPath}/admin/products"
           class="pm-nav-link active"
           aria-current="page">

            Products

        </a>

<a href="${pageContext.request.contextPath}/admin/categories"
           class="pm-nav-link">

            Categories

        </a>

        <a href="${pageContext.request.contextPath}/admin/inventory"
           class="pm-nav-link">

            Inventory

        </a>

        <a href="${pageContext.request.contextPath}/admin/orders"
           class="pm-nav-link">

            Orders

        </a>

        <a href="${pageContext.request.contextPath}/admin/users"
           class="pm-nav-link">

            Users

        </a>

    </nav>


    <%-- PAGE HEADING --%>

    <section class="pm-heading">

        <div>

            <span class="pm-eyebrow">

                STORE MANAGEMENT

            </span>

            <h1>Product management</h1>

            <p>

                Organize, update and manage your product catalog.

            </p>

        </div>

        <button type="button"
                class="pm-primary-button"
                onclick="openCreateProduct()">

            <span aria-hidden="true">+</span>

            Add New Product

        </button>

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


    <%-- PRODUCT STATISTICS --%>

    <section class="pm-stats">


        <%-- TOTAL PRODUCTS --%>

        <article class="pm-stat-card">

            <div class="pm-stat-icon">

                <svg viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="1.7"
                     stroke-linejoin="round"
                     aria-hidden="true">

                    <path d="M4 7h16l1 14H3L4 7Z"/>

                    <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                </svg>

            </div>

            <div>

                <div class="pm-stat-label">

                    Total products

                </div>

                <div class="pm-stat-value">

                    <c:out value="${totalProducts}" default="0" />

                </div>

                <div class="pm-stat-caption">

                    All catalog products

                </div>

            </div>

        </article>


        <%-- ACTIVE PRODUCTS --%>

        <article class="pm-stat-card">

            <div class="pm-stat-icon active-icon">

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

                <div class="pm-stat-label">

                    Active products

                </div>

                <div class="pm-stat-value">

                    <c:out value="${activeProducts}" default="0" />

                </div>

                <div class="pm-stat-caption">

                    Visible to customers

                </div>

            </div>

        </article>


        <%-- INACTIVE PRODUCTS --%>

        <article class="pm-stat-card">

            <div class="pm-stat-icon inactive-icon">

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

            <div>

                <div class="pm-stat-label">

                    Inactive products

                </div>

                <div class="pm-stat-value">

                    <c:out value="${totalProducts - activeProducts}"
                           default="0" />

                </div>

                <div class="pm-stat-caption">

                    Hidden from customers

                </div>

            </div>

        </article>

    </section>


    <%-- CREATE PRODUCT --%>

    <details class="pm-form-panel"
             id="createProductPanel">

        <summary>

            <div>

                <h2>Add a new product</h2>

                <p>

                    Create a product and configure its initial stock.

                </p>

            </div>

            <span class="pm-panel-toggle"
                  aria-hidden="true">

                +

            </span>

        </summary>


        <div class="pm-form-content">

            <form action="${pageContext.request.contextPath}/admin/products"
                  method="post">

                <input type="hidden"
                       name="action"
                       value="create">


                <div class="pm-form-grid">


                    <%-- PRODUCT NAME --%>

                    <div class="pm-field">

                        <label for="name">

                            Product name

                        </label>

                        <input type="text"
                               id="name"
                               name="name"
                               maxlength="150"
                               placeholder="Enter product name"
                               required>

                    </div>


                    <%-- CATEGORY --%>

                    <div class="pm-field">

                        <label for="categoryId">

                            Category

                        </label>

                        <select id="categoryId"
                                name="categoryId"
                                required>

                            <option value="" selected disabled>

                                Select Category

                            </option>

                            <c:forEach var="category"
                                       items="${categories}">

                                <option value="${category.id}">

                                    <c:out value="${category.name}" />

                                </option>

                            </c:forEach>

                        </select>

                        <c:if test="${empty categories}">

                            <div class="pm-field-hint">

                                No categories available.
                                Categories must be created first.

                            </div>

                        </c:if>

                    </div>


                    <%-- PRICE --%>

                    <div class="pm-field">

                        <label for="price">

                            Price

                        </label>

                        <input type="number"
                               id="price"
                               name="price"
                               min="0.01"
                               step="0.01"
                               placeholder="0.00"
                               required>

                    </div>


                    <%-- IMAGE URL --%>

                    <div class="pm-field">

                        <label for="imageUrl">

                            Image URL

                        </label>

                        <input type="text"
                               id="imageUrl"
                               name="imageUrl"
                               maxlength="500"
                               placeholder="images/products/product.jpg">

                        <div class="pm-field-hint">

                            Enter the product image path or URL.

                        </div>

                    </div>


                    <%-- INITIAL STOCK --%>

                    <div class="pm-field">

                        <label for="initialQuantity">

                            Initial stock quantity

                        </label>

                        <input type="number"
                               id="initialQuantity"
                               name="initialQuantity"
                               min="0"
                               step="1"
                               value="0"
                               required>

                    </div>


                    <%-- PRODUCT STATUS --%>

                    <div class="pm-field">

                        <label for="isActive">

                            Product status

                        </label>

                        <select id="isActive"
                                name="isActive">

                            <option value="true" selected>

                                Active

                            </option>

                            <option value="false">

                                Inactive

                            </option>

                        </select>

                    </div>


                    <%-- DESCRIPTION --%>

                    <div class="pm-field full-width">

                        <label for="description">

                            Description

                        </label>

                        <textarea id="description"
                                  name="description"
                                  rows="4"
                                  placeholder="Describe the product..."></textarea>

                    </div>

                </div>


                <%-- SUBMIT PRODUCT --%>

                <div class="pm-form-actions">

                    <button type="submit"
                            class="pm-primary-button"
                            ${empty categories ? 'disabled' : ''}>

                        Add Product

                    </button>

                </div>

            </form>

        </div>

    </details>


    <%-- EDIT PRODUCT --%>

    <c:if test="${not empty editProduct}">

        <section class="pm-edit-panel"
                 id="editProductPanel">

            <div class="pm-edit-header">

                <div>

                    <h2>Edit product</h2>

                    <p>

                        Editing:

                        <c:out value="${editProduct.name}" />

                    </p>

                </div>

                <a href="${pageContext.request.contextPath}/admin/products"
                   class="pm-edit-close">

                    Close editor

                </a>

            </div>


            <div class="pm-form-content">

                <form action="${pageContext.request.contextPath}/admin/products"
                      method="post">

                    <input type="hidden"
                           name="action"
                           value="update">

                    <input type="hidden"
                           name="productId"
                           value="${editProduct.id}">


                    <div class="pm-form-grid">


                        <%-- EDIT NAME --%>

                        <div class="pm-field">

                            <label for="editName">

                                Product name

                            </label>

                            <input type="text"
                                   id="editName"
                                   name="name"
                                   maxlength="150"
                                   value="<c:out value='${editProduct.name}' />"
                                   required>

                        </div>


                        <%-- EDIT CATEGORY --%>

                        <div class="pm-field">

                            <label for="editCategoryId">

                                Category

                            </label>

                            <select id="editCategoryId"
                                    name="categoryId"
                                    required>

                                <c:forEach var="category"
                                           items="${categories}">

                                    <option value="${category.id}"
                                        ${category.id eq editProduct.categoryId ? 'selected' : ''}>

                                        <c:out value="${category.name}" />

                                    </option>

                                </c:forEach>

                            </select>

                        </div>


                        <%-- EDIT PRICE --%>

                        <div class="pm-field">

                            <label for="editPrice">

                                Price

                            </label>

                            <input type="number"
                                   id="editPrice"
                                   name="price"
                                   min="0.01"
                                   step="0.01"
                                   value="${editProduct.price}"
                                   required>

                        </div>


                        <%-- EDIT IMAGE --%>

                        <div class="pm-field">

                            <label for="editImageUrl">

                                Image URL

                            </label>

                            <input type="text"
                                   id="editImageUrl"
                                   name="imageUrl"
                                   maxlength="500"
                                   value="<c:out value='${editProduct.imageUrl}' />">

                        </div>


                        <%-- EDIT STATUS --%>

                        <div class="pm-field">

                            <label for="editIsActive">

                                Product status

                            </label>

                            <select id="editIsActive"
                                    name="isActive">

                                <option value="true"
                                    ${editProduct.active ? 'selected' : ''}>

                                    Active

                                </option>

                                <option value="false"
                                    ${not editProduct.active ? 'selected' : ''}>

                                    Inactive

                                </option>

                            </select>

                        </div>


                        <%-- EDIT DESCRIPTION --%>

                        <div class="pm-field full-width">

                            <label for="editDescription">

                                Description

                            </label>

                            <textarea id="editDescription"
                                      name="description"
                                      rows="4"><c:out value="${editProduct.description}" /></textarea>

                        </div>

                    </div>


                    <%-- EDIT ACTIONS --%>

                    <div class="pm-form-actions">

                        <a href="${pageContext.request.contextPath}/admin/products"
                           class="pm-secondary-button">

                            Cancel

                        </a>

                        <button type="submit"
                                class="pm-primary-button">

                            Save Changes

                        </button>

                    </div>

                </form>

            </div>

        </section>

    </c:if>


    <%-- PRODUCT CATALOG --%>

    <section class="pm-catalog">


        <%-- CATALOG HEADER --%>

        <div class="pm-catalog-header">

            <div>

                <h2>Product catalog</h2>

                <p>

                    Manage all products in your store.

                </p>

            </div>


            <%-- SEARCH AND FILTER --%>

            <div class="pm-filters">

                <div class="pm-search-wrapper">

                    <svg viewBox="0 0 24 24"
                         fill="none"
                         stroke="currentColor"
                         stroke-width="1.8"
                         stroke-linecap="round"
                         aria-hidden="true">

                        <circle cx="11" cy="11" r="7"/>

                        <path d="m16 16 4 4"/>

                    </svg>

                    <input type="search"
                           class="pm-search"
                           id="productSearch"
                           placeholder="Search products..."
                           aria-label="Search products">

                </div>


                <select class="pm-filter"
                        id="productStatusFilter"
                        aria-label="Filter product status">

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

        </div>


        <%-- PRODUCT TABLE --%>

        <div class="pm-table-wrapper">

            <table class="pm-table">

                <thead>

                    <tr>

                        <th scope="col">Product</th>

                        <th scope="col">Category</th>

                        <th scope="col">Price</th>

                        <th scope="col">Status</th>

                        <th scope="col">Actions</th>

                    </tr>

                </thead>


                <tbody id="productTableBody">

                    <c:choose>


                        <%-- EMPTY STATE --%>

                        <c:when test="${empty products}">

                            <tr>

                                <td colspan="5"
                                    class="pm-empty">

                                    <h3>No products found</h3>

                                    <p>

                                        Add your first product to the catalog.

                                    </p>

                                </td>

                            </tr>

                        </c:when>


                        <%-- PRODUCT ROWS --%>

                        <c:otherwise>

                            <c:forEach var="product"
                                       items="${products}">

                                <tr class="pm-product-row"
                                    data-status="${product.active ? 'active' : 'inactive'}">


                                    <%-- PRODUCT INFORMATION --%>

                                    <td>

                                        <div class="pm-product-cell">

                                            <div class="pm-product-image">

                                                <c:choose>

                                                    <c:when test="${not empty product.imageUrl}">

                                                        <c:choose>

                                                            <c:when test="${product.imageUrl.startsWith('https://') or product.imageUrl.startsWith('http://')}">

                                                                <img src="<c:out value='${product.imageUrl}' />"
                                                                     alt="<c:out value='${product.name}' />"
                                                                     loading="lazy">

                                                            </c:when>

                                                            <c:otherwise>

                                                                <img src="${pageContext.request.contextPath}/<c:out value='${product.imageUrl}' />"
                                                                     alt="<c:out value='${product.name}' />"
                                                                     loading="lazy">

                                                            </c:otherwise>

                                                        </c:choose>

                                                    </c:when>

                                                    <c:otherwise>

                                                        <svg viewBox="0 0 24 24"
                                                             fill="none"
                                                             stroke="currentColor"
                                                             stroke-width="1.7"
                                                             aria-hidden="true">

                                                            <path d="M4 7h16l1 14H3L4 7Z"/>

                                                            <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                                                        </svg>

                                                    </c:otherwise>

                                                </c:choose>

                                            </div>


                                            <div>

                                                <div class="pm-product-name">

                                                    <c:out value="${product.name}" />

                                                </div>

                                                <div class="pm-product-id">

                                                    ID:

                                                    <c:out value="${product.id}" />

                                                </div>

                                            </div>

                                        </div>

                                    </td>


                                    <%-- CATEGORY --%>

                                    <td class="pm-product-category">

                                        <c:choose>

                                            <c:when test="${not empty categoryNames[product.categoryId]}">

                                                <c:out value="${categoryNames[product.categoryId]}" />

                                            </c:when>

                                            <c:otherwise>

                                                <c:out value="${product.categoryId}" />

                                            </c:otherwise>

                                        </c:choose>

                                    </td>


                                    <%-- PRICE --%>

                                    <td class="pm-price">

                                        <fmt:formatNumber
                                            value="${product.price}"
                                            minFractionDigits="2"
                                            maxFractionDigits="2" />

                                    </td>


                                    <%-- STATUS --%>

                                    <td>

                                        <c:choose>

                                            <c:when test="${product.active}">

                                                <span class="pm-status active">

                                                    <span class="pm-status-dot"></span>

                                                    Active

                                                </span>

                                            </c:when>

                                            <c:otherwise>

                                                <span class="pm-status inactive">

                                                    <span class="pm-status-dot"></span>

                                                    Inactive

                                                </span>

                                            </c:otherwise>

                                        </c:choose>

                                    </td>


                                    <%-- PRODUCT ACTIONS --%>

                                    <td>

                                        <div class="pm-actions">


                                            <%-- EDIT --%>

                                            <a href="${pageContext.request.contextPath}/admin/products?action=edit&amp;id=${product.id}#editProductPanel"
                                               class="pm-action">

                                                Edit

                                            </a>


                                            <%-- TOGGLE ACTIVE --%>

                                            <form action="${pageContext.request.contextPath}/admin/products"
                                                  method="post">

                                                <input type="hidden"
                                                       name="action"
                                                       value="toggleActive">

                                                <input type="hidden"
                                                       name="productId"
                                                       value="${product.id}">

                                                <button type="submit"
                                                        class="pm-action">

                                                    <c:choose>

                                                        <c:when test="${product.active}">

                                                            Deactivate

                                                        </c:when>

                                                        <c:otherwise>

                                                            Activate

                                                        </c:otherwise>

                                                    </c:choose>

                                                </button>

                                            </form>


                                            <%-- DELETE --%>

                                            <form action="${pageContext.request.contextPath}/admin/products"
                                                  method="post"
                                                  onsubmit="return confirm('Are you sure you want to delete this product?');">

                                                <input type="hidden"
                                                       name="action"
                                                       value="delete">

                                                <input type="hidden"
                                                       name="productId"
                                                       value="${product.id}">

                                                <button type="submit"
                                                        class="pm-action delete">

                                                    Delete

                                                </button>

                                            </form>

                                        </div>

                                    </td>

                                </tr>

                            </c:forEach>

                        </c:otherwise>

                    </c:choose>


                    <%-- NO FILTER RESULTS --%>

                    <tr id="noFilterResults"
                        hidden>

                        <td colspan="5"
                            class="pm-empty">

                            <h3>No matching products</h3>

                            <p>

                                Try a different search or status filter.

                            </p>

                        </td>

                    </tr>

                </tbody>

            </table>

        </div>


        <%-- TABLE FOOTER --%>

        <div class="pm-table-footer">

            <span id="productCount"
                  aria-live="polite">

                Showing

                <c:out value="${empty products ? 0 : products.size()}" />

                products

            </span>

        </div>

    </section>

</main>


<jsp:include page="/views/common/footer.jsp" />


<script>

    // OPEN CREATE PRODUCT PANEL

    function openCreateProduct() {

        const panel = document.getElementById(
            "createProductPanel"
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

        const nameInput = document.getElementById("name");

        if (nameInput) {

            nameInput.focus({
                preventScroll: true
            });
        }
    }


    // SEARCH AND FILTER PRODUCTS

    (function () {

        "use strict";

        const searchInput = document.getElementById(
            "productSearch"
        );

        const statusFilter = document.getElementById(
            "productStatusFilter"
        );

        const rows = document.querySelectorAll(
            ".pm-product-row"
        );

        const noResults = document.getElementById(
            "noFilterResults"
        );

        const count = document.getElementById(
            "productCount"
        );


        function filterProducts() {

            const searchValue = searchInput.value
                .trim()
                .toLowerCase();

            const selectedStatus = statusFilter.value;

            let visibleCount = 0;


            rows.forEach(function (row) {

                const name = row.querySelector(
                    ".pm-product-name"
                ).textContent.toLowerCase();

                const category = row.querySelector(
                    ".pm-product-category"
                ).textContent.toLowerCase();

                const productId = row.querySelector(
                    ".pm-product-id"
                ).textContent.toLowerCase();

                const status = row.dataset.status;


                const matchesSearch =
                    name.includes(searchValue) ||
                    category.includes(searchValue) ||
                    productId.includes(searchValue);

                const matchesStatus =
                    selectedStatus === "all" ||
                    status === selectedStatus;


                const visible =
                    matchesSearch && matchesStatus;

                row.hidden = !visible;

                if (visible) {

                    visibleCount++;

                }

            });


            noResults.hidden =
                visibleCount !== 0 ||
                rows.length === 0;


            count.textContent =
                "Showing " + visibleCount +
                " of " + rows.length + " products";
        }


        searchInput.addEventListener(
            "input",
            filterProducts
        );

        statusFilter.addEventListener(
            "change",
            filterProducts
        );

    })();

</script>

</body>
</html>