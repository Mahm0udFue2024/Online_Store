<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fmt" uri="jakarta.tags.fmt" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Product Details | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* PRODUCT DETAILS - AIRBNB DESIGN */

        .details-container {
            max-width: 1280px;
            margin: 0 auto;
            padding: 48px 40px;
        }

        /* BREADCRUMB */

        .details-breadcrumb {
            display: flex;
            align-items: center;
            flex-wrap: wrap;
            gap: 10px;
            font-size: 14px;
            color: #6a6a6a;
            margin-bottom: 32px;
        }

        .details-breadcrumb a {
            color: #222222;
            text-decoration: underline;
        }

        /* PRODUCT TITLE */

        .details-heading {
            margin-bottom: 32px;
        }

        .details-heading h1 {
            color: #222222;
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            margin-bottom: 12px;
            overflow-wrap: anywhere;
        }

        .details-category {
            font-size: 14px;
            color: #6a6a6a;
        }

        /* MAIN GRID */

        .details-grid {
            display: grid;
            grid-template-columns: minmax(0, 1.6fr) minmax(0, 1fr);
            gap: 64px;
            align-items: start;
        }

        /* PRODUCT IMAGE */

        .details-image-box {
            position: relative;
            aspect-ratio: 1 / 1;
            display: flex;
            align-items: center;
            justify-content: center;
            background: #f7f7f7;
            border-radius: 16px;
            overflow: hidden;
        }

        .details-photo {
            width: 100%;
            height: 100%;
            object-fit: contain;
        }

        .details-no-image {
            color: #6a6a6a;
            font-size: 16px;
        }

        .details-image-badge {
            position: absolute;
            top: 20px;
            left: 20px;
            padding: 8px 16px;
            border-radius: 999px;
            background: #ffffff;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
            box-shadow: 0 2px 6px rgba(0,0,0,.08);
        }

        /* DESCRIPTION */

        .details-description {
            padding: 32px 0;
            border-bottom: 1px solid #dddddd;
        }

        .details-description h2 {
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 20px;
        }

        .details-description p {
            color: #3f3f3f;
            font-size: 16px;
            line-height: 1.8;
            margin: 0;
            overflow-wrap: anywhere;
            white-space: pre-line;
        }

        /* PRODUCT INFORMATION */

        .details-information {
            padding: 32px 0;
        }

        .details-information h2 {
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        .details-info-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 20px;
            padding: 16px 0;
            border-bottom: 1px solid #ebebeb;
            font-size: 14px;
        }

        .details-info-label {
            color: #6a6a6a;
        }

        .details-info-value {
            color: #222222;
            font-weight: 600;
            text-align: right;
            overflow-wrap: anywhere;
        }

        /* PURCHASE CARD */

        .details-purchase-card {
            position: sticky;
            top: 108px;
            background: #ffffff;
            border: 1px solid #dddddd;
            border-radius: 16px;
            padding: 28px;
            box-shadow: 0 2px 6px rgba(0,0,0,.04),
                        0 4px 8px rgba(0,0,0,.10);
        }

        .details-price-label {
            font-size: 13px;
            color: #6a6a6a;
            margin-bottom: 8px;
        }

        .details-price {
            color: #222222;
            font-size: 34px;
            font-weight: 700;
            letter-spacing: -1px;
            margin-bottom: 20px;
        }

        /* AVAILABILITY */

        .details-stock {
            display: inline-flex;
            align-items: center;
            gap: 8px;
            padding: 8px 14px;
            border-radius: 999px;
            font-size: 13px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        .details-stock.available {
            background: #e8f5ee;
            color: #146c43;
        }

        .details-stock.low {
            background: #fff3cd;
            color: #856404;
        }

        .details-stock.unavailable {
            background: #fff0f3;
            color: #c13515;
        }

        .details-stock-dot {
            width: 8px;
            height: 8px;
            background: currentColor;
            border-radius: 50%;
        }

        /* QUANTITY SELECTOR */

        .details-quantity {
            border: 1px solid #dddddd;
            border-radius: 8px;
            padding: 16px;
            margin-bottom: 20px;
        }

        .details-quantity label {
            display: block;
            font-size: 13px;
            color: #222222;
            font-weight: 600;
            margin-bottom: 10px;
        }

        .details-quantity-controls {
            display: flex;
            align-items: center;
            justify-content: space-between;
            gap: 12px;
        }

        .details-quantity-button {
            flex-shrink: 0;
            width: 40px;
            height: 40px;
            display: grid;
            place-items: center;
            border: 1px solid #b0b0b0;
            border-radius: 50%;
            background: #ffffff;
            color: #222222;
            font-size: 22px;
            cursor: pointer;
        }

        .details-quantity-button:hover {
            border-color: #222222;
            background: #f7f7f7;
        }

        .details-quantity input {
            flex: 1;
            width: 100%;
            min-width: 0;
            height: 40px;
            border: none;
            background: transparent;
            text-align: center;
            font-weight: 600;
            font-size: 18px;
            appearance: textfield;
        }

        .details-quantity input::-webkit-inner-spin-button,
        .details-quantity input::-webkit-outer-spin-button {
            -webkit-appearance: none;
            margin: 0;
        }

        .details-available-units {
            margin-top: 12px;
            font-size: 12px;
            color: #6a6a6a;
        }

        /* ACTION BUTTONS */

        .details-add-button {
            width: 100%;
            min-height: 52px;
            border: 0;
            border-radius: 8px;
            background: #e00b41;
            color: #ffffff;
            font-size: 16px;
            font-weight: 600;
            padding: 14px 24px;
            cursor: pointer;
        }

        .details-add-button:hover {
            background: #c9143b;
        }

        .details-add-button:disabled {
            background: #f2f2f2;
            color: #6a6a6a;
            cursor: not-allowed;
        }

        .details-back-button {
            display: flex;
            justify-content: center;
            align-items: center;
            width: 100%;
            min-height: 48px;
            margin-top: 12px;
            border: 1px solid #222222;
            border-radius: 8px;
            color: #222222;
            background: #ffffff;
            font-size: 14px;
            font-weight: 600;
            text-decoration: none;
        }

        .details-back-button:hover {
            background: #f7f7f7;
            color: #222222;
        }

        /* PRICE SUMMARY */

        .details-price-summary {
            margin-top: 24px;
            padding-top: 20px;
            border-top: 1px solid #dddddd;
        }

        .details-summary-row {
            display: flex;
            justify-content: space-between;
            align-items: center;
            gap: 16px;
            font-size: 14px;
            margin-bottom: 16px;
        }

        .details-summary-total {
            padding-top: 16px;
            border-top: 1px solid #dddddd;
            font-size: 18px;
            font-weight: 700;
        }

        /* EMPTY STATE */

        .details-empty {
            text-align: center;
            border: 1px solid #dddddd;
            border-radius: 16px;
            padding: 64px 24px;
        }

        .details-empty p {
            color: #6a6a6a;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 991px) {

            .details-container {
                padding: 32px 24px;
            }

            .details-grid {
                grid-template-columns: 1fr 1fr;
                gap: 24px;
            }

            .details-purchase-card {
                padding: 24px;
            }
        }

        @media (max-width: 743px) {

            .details-container {
                padding: 24px 16px;
            }

            .details-heading h1 {
                font-size: 26px;
            }

            .details-grid {
                grid-template-columns: 1fr;
                gap: 24px;
            }

            .details-purchase-card {
                position: static;
                padding: 24px;
                grid-row: 2;
            }

            .details-image-box {
                border-radius: 14px;
            }

            .details-price {
                font-size: 28px;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="details-container">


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


    <c:choose>

        <%-- PRODUCT NOT FOUND --%>

        <c:when test="${empty product}">

            <section class="details-empty">

                <h2>Product not found</h2>

                <p>
                    This product is unavailable or does not exist.
                </p>

                <a href="${pageContext.request.contextPath}/products"
                   class="btn btn-dark">

                    Browse Products

                </a>

            </section>

        </c:when>


        <c:otherwise>


            <%-- BREADCRUMB --%>

            <nav class="details-breadcrumb"
                 aria-label="Breadcrumb">

                <a href="${pageContext.request.contextPath}/products">

                    Explore Products

                </a>

                <span>/</span>

                <span>

                    <c:out value="${categoryName}"
                           default="Uncategorized" />

                </span>

                <span>/</span>

                <span aria-current="page">

                    <c:out value="${product.name}" />

                </span>

            </nav>


            <%-- PRODUCT HEADING --%>

            <section class="details-heading">

                <h1>

                    <c:out value="${product.name}" />

                </h1>

                <div class="details-category">

                    <c:out value="${categoryName}"
                           default="Uncategorized" />

                </div>

            </section>


            <div class="details-grid">


                <%-- LEFT SIDE --%>

                <div>


                    <%-- PRODUCT IMAGE --%>

                    <div class="details-image-box">

                        <span class="details-image-badge">

                            Product Details

                        </span>

                        <c:choose>

                            <c:when test="${not empty product.imageUrl}">

                                <img src="${pageContext.request.contextPath}/<c:out value='${product.imageUrl}' />"
                                     alt="<c:out value='${product.name}' />"
                                     class="details-photo">

                            </c:when>

                            <c:otherwise>

                                <div class="details-no-image">

                                    No Image Available

                                </div>

                            </c:otherwise>

                        </c:choose>

                    </div>


                    <%-- DESCRIPTION --%>

                    <section class="details-description">

                        <h2>About this product</h2>

                        <p>

                            <c:out value="${product.description}"
                                   default="No description available." />

                        </p>

                    </section>


                    <%-- PRODUCT INFORMATION --%>

                    <section class="details-information">

                        <h2>Product information</h2>

                        <div class="details-info-row">

                            <span class="details-info-label">

                                Product Name

                            </span>

                            <span class="details-info-value">

                                <c:out value="${product.name}" />

                            </span>

                        </div>


                        <div class="details-info-row">

                            <span class="details-info-label">

                                Category

                            </span>

                            <span class="details-info-value">

                                <c:out value="${categoryName}"
                                       default="Uncategorized" />

                            </span>

                        </div>


                        <div class="details-info-row">

                            <span class="details-info-label">

                                Product Status

                            </span>

                            <span class="details-info-value">

                                <c:choose>

                                    <c:when test="${product.active}">

                                        Active

                                    </c:when>

                                    <c:otherwise>

                                        Unavailable

                                    </c:otherwise>

                                </c:choose>

                            </span>

                        </div>

                    </section>

                </div>


                <%-- RIGHT SIDE - PURCHASE CARD --%>

                <aside class="details-purchase-card">

                    <div class="details-price-label">

                        Price per item

                    </div>

                    <div class="details-price">

                        <fmt:formatNumber
                            value="${product.price}"
                            minFractionDigits="2"
                            maxFractionDigits="2" />

                    </div>


                    <%-- STOCK STATUS --%>

                    <c:choose>

                        <c:when test="${not product.active}">

                            <div class="details-stock unavailable">

                                <span class="details-stock-dot"></span>

                                Product Unavailable

                            </div>

                        </c:when>


                        <c:when test="${empty stockQuantity or stockQuantity le 0}">

                            <div class="details-stock unavailable">

                                <span class="details-stock-dot"></span>

                                Out of Stock

                            </div>

                        </c:when>


                        <c:when test="${stockQuantity le 5}">

                            <div class="details-stock low">

                                <span class="details-stock-dot"></span>

                                Only <c:out value="${stockQuantity}" /> left

                            </div>

                        </c:when>


                        <c:otherwise>

                            <div class="details-stock available">

                                <span class="details-stock-dot"></span>

                                In Stock

                            </div>

                        </c:otherwise>

                    </c:choose>


                    <%-- ADD TO CART --%>

                    <c:choose>

                        <c:when test="${product.active and not empty stockQuantity and stockQuantity gt 0}">

                            <form action="${pageContext.request.contextPath}/cart"
                                  method="post">

                                <input type="hidden"
                                       name="action"
                                       value="add">

                                <input type="hidden"
                                       name="productId"
                                       value="${product.id}">


                                <%-- QUANTITY --%>

                                <div class="details-quantity">

                                    <label for="quantity">

                                        Quantity

                                    </label>

                                    <div class="details-quantity-controls">

                                        <button type="button"
                                                class="details-quantity-button"
                                                onclick="changeQuantity(-1)"
                                                aria-label="Decrease quantity">

                                            &minus;

                                        </button>

                                        <input type="number"
                                               id="quantity"
                                               name="quantity"
                                               min="1"
                                               max="${stockQuantity}"
                                               step="1"
                                               value="1"
                                               required
                                               oninput="updateTotal()"
                                               onchange="normalizeQuantity()">

                                        <button type="button"
                                                class="details-quantity-button"
                                                onclick="changeQuantity(1)"
                                                aria-label="Increase quantity">

                                            +

                                        </button>

                                    </div>

                                    <div class="details-available-units">

                                        <c:out value="${stockQuantity}" />

                                        units available

                                    </div>

                                </div>


                                <%-- ADD BUTTON --%>

                                <button type="submit"
                                        class="details-add-button">

                                    Add to Cart

                                </button>

                            </form>


                            <%-- PRICE SUMMARY --%>

                            <div class="details-price-summary"
                                 id="priceSummary"
                                 data-price="${product.price}">

                                <div class="details-summary-row">

                                    <span>

                                        Unit Price

                                    </span>

                                    <span>

                                        <fmt:formatNumber
                                            value="${product.price}"
                                            minFractionDigits="2"
                                            maxFractionDigits="2" />

                                    </span>

                                </div>

                                <div class="details-summary-row">

                                    <span>Quantity</span>

                                    <span id="summaryQuantity">1</span>

                                </div>

                                <div class="details-summary-row details-summary-total">

                                    <span>Total</span>

                                    <span id="totalPrice"
                                          aria-live="polite">

                                        <fmt:formatNumber
                                            value="${product.price}"
                                            minFractionDigits="2"
                                            maxFractionDigits="2" />

                                    </span>

                                </div>

                            </div>

                        </c:when>


                        <c:otherwise>

                            <button type="button"
                                    class="details-add-button"
                                    disabled>

                                Product Unavailable

                            </button>

                        </c:otherwise>

                    </c:choose>


                    <a href="${pageContext.request.contextPath}/products"
                       class="details-back-button">

                        Continue Shopping

                    </a>

                </aside>

            </div>

        </c:otherwise>

    </c:choose>

</main>


<jsp:include page="/views/common/footer.jsp" />


<script>

    function changeQuantity(amount) {

        const input = document.getElementById("quantity");

        if (!input) {
            return;
        }

        const min = Number(input.min);
        const max = Number(input.max);

        const current = Number(input.value) || min;

        input.value = Math.min(
            max,
            Math.max(min, Math.trunc(current) + amount)
        );

        updateTotal();
    }


    function normalizeQuantity() {

        const input = document.getElementById("quantity");

        if (!input) {
            return;
        }

        const min = Number(input.min);
        const max = Number(input.max);

        let quantity = Math.trunc(Number(input.value) || min);

        quantity = Math.min(max, Math.max(min, quantity));

        input.value = quantity;

        updateTotal();
    }


    function updateTotal() {

        const input = document.getElementById("quantity");
        const summary = document.getElementById("priceSummary");

        if (!input || !summary) {
            return;
        }

        const quantity = Number(input.value);
        const price = Number(summary.dataset.price);

        if (!Number.isInteger(quantity) ||
            quantity < Number(input.min) ||
            quantity > Number(input.max) ||
            !Number.isFinite(price)) {

            document.getElementById("summaryQuantity")
                .textContent = "—";

            document.getElementById("totalPrice")
                .textContent = "—";

            return;
        }

        document.getElementById("summaryQuantity")
            .textContent = quantity;

        document.getElementById("totalPrice")
            .textContent = (price * quantity)
            .toLocaleString("en-US", {
                minimumFractionDigits: 2,
                maximumFractionDigits: 2
            });
    }

</script>

</body>
</html>