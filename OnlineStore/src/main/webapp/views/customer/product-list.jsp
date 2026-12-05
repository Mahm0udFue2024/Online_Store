<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>Explore Products | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* CATALOG LAYOUT */

        .catalog-container {
            max-width: 1440px;
            margin: auto;
            padding: 48px 40px;
        }

        /* HERO */

        .catalog-hero {
            text-align: center;
            padding: 32px 16px 48px;
        }

        .catalog-eyebrow {
            display: inline-block;
            background: #fff0f3;
            color: #c9143b;
            padding: 8px 16px;
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            margin-bottom: 20px;
        }

        .catalog-hero h1 {
            font-size: clamp(32px, 5vw, 54px);
            font-weight: 700;
            letter-spacing: -2px;
            line-height: 1.15;
            margin-bottom: 16px;
            color: #222222;
        }

        .catalog-hero h1 span {
            color: #ff385c;
        }

        .catalog-hero p {
            color: #6a6a6a;
            font-size: 16px;
            margin-bottom: 32px;
        }

        /* SEARCH BAR */

        .catalog-search {
            max-width: 850px;
            margin: 0 auto;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 999px;
            padding: 10px;
            display: grid;
            grid-template-columns: 1.4fr 1fr auto;
            align-items: center;
            box-shadow: 0 4px 16px rgba(0,0,0,.08);
            text-align: left;
        }

        .catalog-search-field {
            padding: 8px 24px;
            min-width: 0;
        }

        .catalog-search-field + .catalog-search-field {
            border-left: 1px solid #dddddd;
        }

        .catalog-search-field label {
            display: block;
            font-size: 12px;
            font-weight: 700;
            color: #222222;
            margin-bottom: 5px;
        }

        .catalog-search-field input,
        .catalog-search-field select {
            width: 100%;
            border: none;
            outline: none;
            background: transparent;
            color: #6a6a6a;
            font-size: 14px;
        }

        .catalog-search-field:focus-within {
            background: #f7f7f7;
            border-radius: 20px;
        }

        .catalog-search-button {
            width: 56px;
            height: 56px;
            border: none;
            border-radius: 50%;
            background: #ff385c;
            color: #ffffff;
            display: grid;
            place-items: center;
            cursor: pointer;
        }

        .catalog-search-button:hover {
            background: #e00b41;
        }

        /* CATEGORY FILTERS */

        .catalog-categories {
            display: flex;
            gap: 12px;
            overflow-x: auto;
            padding: 20px 0 24px;
            border-top: 1px solid #ebebeb;
            border-bottom: 1px solid #ebebeb;
            margin-bottom: 36px;
        }

        .catalog-category {
            display: inline-flex;
            align-items: center;
            justify-content: center;
            padding: 12px 22px;
            border-radius: 999px;
            border: 1px solid #dddddd;
            color: #222222;
            background: #ffffff;
            font-size: 14px;
            font-weight: 500;
            white-space: nowrap;
            text-decoration: none;
        }

        .catalog-category:hover {
            background: #f7f7f7;
            color: #222222;
            border-color: #222222;
        }

        .catalog-category.active {
            background: #222222;
            color: #ffffff;
            border-color: #222222;
        }

        /* SECTION TITLE */

        .catalog-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            margin-bottom: 24px;
        }

        .catalog-heading h2 {
            font-size: 26px;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .catalog-heading p {
            font-size: 14px;
            color: #6a6a6a;
            margin: 0;
        }

        /* PRODUCT GRID */

        .catalog-grid {
            display: grid;
            grid-template-columns: repeat(4, minmax(0, 1fr));
            gap: 36px 24px;
        }

        .catalog-product {
            min-width: 0;
            display: flex;
            flex-direction: column;
        }

        /* PRODUCT IMAGE */

        .catalog-image-wrapper {
            position: relative;
            display: block;
            aspect-ratio: 1 / 1;
            overflow: hidden;
            border-radius: 16px;
            background: #f7f7f7;
        }

        .catalog-image {
            width: 100%;
            height: 100%;
            object-fit: contain;
            display: block;
            transition: transform .3s ease;
        }

        .catalog-image-wrapper:hover .catalog-image {
            transform: scale(1.04);
        }

        .catalog-no-image {
            width: 100%;
            height: 100%;
            display: grid;
            place-items: center;
            color: #6a6a6a;
            font-size: 14px;
        }

        /* STOCK BADGE */

        .catalog-stock {
            position: absolute;
            top: 12px;
            left: 12px;
            padding: 7px 12px;
            border-radius: 999px;
            background: #ffffff;
            font-size: 11px;
            font-weight: 700;
            box-shadow: 0 2px 8px rgba(0,0,0,.08);
        }

        .catalog-stock.available {
            color: #198754;
        }

        .catalog-stock.low {
            color: #946200;
        }

        .catalog-stock.unavailable {
            color: #c13515;
        }

        /* PRODUCT INFORMATION */

        .catalog-product-info {
            padding: 16px 2px;
            flex: 1;
            display: flex;
            flex-direction: column;
        }

        .catalog-product-name {
            color: #222222;
            font-size: 17px;
            font-weight: 600;
            letter-spacing: -.3px;
            margin-bottom: 5px;
            overflow-wrap: anywhere;
        }

        .catalog-product-category {
            color: #6a6a6a;
            font-size: 13px;
            margin-bottom: 8px;
        }

        .catalog-product-description {
            color: #6a6a6a;
            font-size: 14px;
            line-height: 1.5;
            display: -webkit-box;
            -webkit-line-clamp: 2;
            -webkit-box-orient: vertical;
            overflow: hidden;
            margin-bottom: 14px;
        }

        .catalog-price {
            font-size: 21px;
            color: #222222;
            font-weight: 700;
            margin-top: auto;
            margin-bottom: 16px;
        }

        /* PRODUCT ACTIONS */

        .catalog-actions {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 8px;
        }

        .catalog-actions form {
            margin: 0;
        }

        .catalog-details-button,
        .catalog-cart-button {
            display: flex;
            align-items: center;
            justify-content: center;
            min-height: 44px;
            width: 100%;
            padding: 10px;
            border-radius: 8px;
            font-size: 13px;
            font-weight: 600;
            text-align: center;
            text-decoration: none;
        }

        .catalog-details-button {
            background: #ffffff;
            color: #222222;
            border: 1px solid #222222;
        }

        .catalog-details-button:hover {
            background: #f7f7f7;
            color: #222222;
        }

        .catalog-cart-button {
            background: #ff385c;
            color: #ffffff;
            border: 1px solid #ff385c;
        }

        .catalog-cart-button:hover {
            background: #e00b41;
            border-color: #e00b41;
        }

        .catalog-cart-button:disabled {
            color: #6a6a6a;
            background: #f2f2f2;
            border-color: #dddddd;
            cursor: not-allowed;
        }

        /* EMPTY STATE */

        .catalog-empty {
            grid-column: 1 / -1;
            border: 1px solid #dddddd;
            border-radius: 16px;
            padding: 64px 24px;
            text-align: center;
        }

        .catalog-empty h3 {
            font-size: 24px;
            font-weight: 600;
        }

        .catalog-empty p {
            color: #6a6a6a;
            margin-bottom: 24px;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 1200px) {

            .catalog-grid {
                grid-template-columns: repeat(3, minmax(0, 1fr));
            }
        }

        @media (max-width: 991px) {

            .catalog-container {
                padding: 32px 24px;
            }

            .catalog-grid {
                grid-template-columns: repeat(2, minmax(0, 1fr));
            }
        }

        @media (max-width: 600px) {

            .catalog-container {
                padding: 24px 16px;
            }

            .catalog-hero {
                padding: 16px 0 32px;
            }

            .catalog-hero h1 {
                font-size: 34px;
                letter-spacing: -1px;
            }

            .catalog-search {
                grid-template-columns: 1fr;
                border-radius: 20px;
            }

            .catalog-search-field {
                padding: 14px 16px;
            }

            .catalog-search-field + .catalog-search-field {
                border-left: none;
                border-top: 1px solid #ebebeb;
            }

            .catalog-search-button {
                width: 100%;
                border-radius: 12px;
                margin-top: 8px;
            }

            .catalog-grid {
                grid-template-columns: 1fr;
                gap: 28px;
            }

            .catalog-heading h2 {
                font-size: 22px;
            }
        }

        @media (prefers-reduced-motion: reduce) {

            .catalog-image {
                transition: none;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="catalog-container">

    <%-- HERO SECTION --%>

    <section class="catalog-hero">

        <span class="catalog-eyebrow">
            DISCOVER ONLINESTORE
        </span>

        <h1>
            Find something
            <span>you'll love.</span>
        </h1>

        <p>
            Discover everyday essentials, your favorite brands,
            and products worth exploring.
        </p>


        <%-- SEARCH BAR --%>

        <form action="${pageContext.request.contextPath}/products"
              method="get"
              class="catalog-search">

            <div class="catalog-search-field">

                <label for="search">
                    What are you looking for?
                </label>

                <input type="search"
                       id="search"
                       name="search"
                       placeholder="Search products"
                       value="<c:out value='${param.search}' />">

            </div>

            <div class="catalog-search-field">

                <label for="categoryId">
                    Category
                </label>

                <select id="categoryId" name="categoryId">

                    <option value="">
                        All Categories
                    </option>

                    <c:forEach var="category"
                               items="${categories}">

                        <option value="${category.id}"
                            ${param.categoryId eq category.id.toString() ? 'selected' : ''}>

                            <c:out value="${category.name}" />

                        </option>

                    </c:forEach>

                </select>

            </div>

            <button type="submit"
                    class="catalog-search-button"
                    aria-label="Search products">

                <svg xmlns="http://www.w3.org/2000/svg"
                     width="22"
                     height="22"
                     viewBox="0 0 24 24"
                     fill="none"
                     stroke="currentColor"
                     stroke-width="2.2"
                     stroke-linecap="round">

                    <circle cx="11" cy="11" r="7"></circle>
                    <path d="m20 20-4-4"></path>

                </svg>

            </button>

        </form>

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


    <%-- CATEGORY FILTERS --%>

    <nav class="catalog-categories"
         aria-label="Product categories">

        <c:url var="allProductsUrl" value="/products">

            <c:param name="search" value="${param.search}" />

        </c:url>

        <a href="<c:out value='${allProductsUrl}' />"
           class="catalog-category ${empty param.categoryId ? 'active' : ''}">

            All Products

        </a>

        <c:forEach var="category" items="${categories}">

            <c:url var="categoryUrl" value="/products">

                <c:param name="categoryId"
                         value="${category.id}" />

                <c:param name="search"
                         value="${param.search}" />

            </c:url>

            <a href="<c:out value='${categoryUrl}' />"
               class="catalog-category ${param.categoryId eq category.id.toString() ? 'active' : ''}">

                <c:out value="${category.name}" />

            </a>

        </c:forEach>

    </nav>


    <%-- PRODUCT SECTION --%>

    <section>

        <div class="catalog-heading">

            <div>

                <h2>Explore our products</h2>

                <p>Find your next favorite product.</p>

            </div>

        </div>


        <div class="catalog-grid">

            <c:set var="hasActiveProducts" value="${false}" />

            <c:forEach var="product" items="${products}">

                <c:if test="${product.active}">
                    <c:set var="hasActiveProducts" value="${true}" />
                </c:if>

            </c:forEach>

            <c:choose>

                <c:when test="${not hasActiveProducts}">

                    <div class="catalog-empty">

                        <h3>No products found</h3>

                        <p>
                            Try another search or explore all categories.
                        </p>

                        <a href="${pageContext.request.contextPath}/products"
                           class="btn btn-dark">

                            Explore All Products

                        </a>

                    </div>

                </c:when>

                <c:otherwise>

                    <c:forEach var="product"
                               items="${products}">

                        <c:if test="${product.active}">

                            <c:set var="stockQuantity"
                                   value="${stockQuantities[product.id]}" />


                            <article class="catalog-product">


                                <%-- PRODUCT IMAGE --%>

                                <a href="${pageContext.request.contextPath}/products/${product.id}"
                                   class="catalog-image-wrapper"
                                   aria-label="View <c:out value='${product.name}' />">

                                    <c:choose>

                                        <c:when test="${not empty product.imageUrl}">

                                            <img src="${pageContext.request.contextPath}/<c:out value='${product.imageUrl}' />"
                                                 alt="<c:out value='${product.name}' />"
                                                 class="catalog-image"
                                                 loading="lazy">

                                        </c:when>

                                        <c:otherwise>

                                            <div class="catalog-no-image">
                                                No Image Available
                                            </div>

                                        </c:otherwise>

                                    </c:choose>


                                    <%-- STOCK STATUS --%>

                                    <c:choose>

                                        <c:when test="${empty stockQuantity or stockQuantity le 0}">

                                            <span class="catalog-stock unavailable">
                                                Out of Stock
                                            </span>

                                        </c:when>

                                        <c:when test="${stockQuantity le 5}">

                                            <span class="catalog-stock low">

                                                Only
                                                <c:out value="${stockQuantity}" />
                                                Left

                                            </span>

                                        </c:when>

                                        <c:otherwise>

                                            <span class="catalog-stock available">
                                                In Stock
                                            </span>

                                        </c:otherwise>

                                    </c:choose>

                                </a>


                                <%-- PRODUCT INFORMATION --%>

                                <div class="catalog-product-info">

                                    <h3 class="catalog-product-name">

                                        <a href="${pageContext.request.contextPath}/products/${product.id}">

                                            <c:out value="${product.name}" />

                                        </a>

                                    </h3>

                                    <div class="catalog-product-category">

                                        <c:out value="${categoryNames[product.categoryId]}"
                                               default="Uncategorized" />

                                    </div>

                                    <p class="catalog-product-description">

                                        <c:out value="${product.description}"
                                               default="No description available." />

                                    </p>


                                    <%-- PRICE --%>

                                    <div class="catalog-price">

                                        <fmt:formatNumber
                                            value="${product.price}"
                                            minFractionDigits="2"
                                            maxFractionDigits="2" />

                                    </div>


                                    <%-- PRODUCT ACTIONS --%>

                                    <div class="catalog-actions">

                                        <a href="${pageContext.request.contextPath}/products/${product.id}"
                                           class="catalog-details-button">

                                            View Details

                                        </a>

                                        <c:choose>

                                            <c:when test="${not empty stockQuantity and stockQuantity gt 0}">

                                                <form action="${pageContext.request.contextPath}/cart"
                                                      method="post">

                                                    <input type="hidden"
                                                           name="action"
                                                           value="add">

                                                    <input type="hidden"
                                                           name="productId"
                                                           value="${product.id}">

                                                    <input type="hidden"
                                                           name="quantity"
                                                           value="1">

                                                    <button type="submit"
                                                            class="catalog-cart-button">

                                                        Add to Cart

                                                    </button>

                                                </form>

                                            </c:when>

                                            <c:otherwise>

                                                <button type="button"
                                                        class="catalog-cart-button"
                                                        disabled>

                                                    Out of Stock

                                                </button>

                                            </c:otherwise>

                                        </c:choose>

                                    </div>

                                </div>

                            </article>

                        </c:if>

                    </c:forEach>

                </c:otherwise>

            </c:choose>

        </div>

    </section>

</main>

<jsp:include page="/views/common/footer.jsp" />

</body>

</html>