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

    <title>Products | OnlineStore</title>

    <%-- Bootswatch Lux --%>
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <%-- Shared CSS --%>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

</head>

<body>

<%-- ========================================== --%>
<%-- SHARED HEADER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/header.jsp" />


<%-- ========================================== --%>
<%-- PRODUCT CATALOG --%>
<%-- ========================================== --%>

<main class="os-dashboard">

    <div class="container">

        <%-- ========================================== --%>
        <%-- PAGE HEADER --%>
        <%-- ========================================== --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Our Products
                </h1>

                <p class="os-dashboard-subtitle">
                    Discover products available in our online store.
                </p>

            </div>

            <span class="badge bg-dark">
                PRODUCT CATALOG
            </span>

        </div>


        <%-- ========================================== --%>
        <%-- FEEDBACK MESSAGES --%>
        <%-- ========================================== --%>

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


        <%-- ========================================== --%>
        <%-- SEARCH & CATEGORY FILTER --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <div class="os-form-card">

                <form action="${pageContext.request.contextPath}/products"
                      method="get">

                    <div class="row g-3 align-items-end">

                        <%-- SEARCH --%>

                        <div class="col-12 col-lg-5">

                            <label for="search"
                                   class="form-label">
                                Search Products
                            </label>

                            <input type="search"
                                   id="search"
                                   name="search"
                                   class="form-control"
                                   placeholder="Search by product name"
                                   value="<c:out value='${param.search}' />">

                        </div>


                        <%-- CATEGORY --%>

                        <div class="col-12 col-lg-5">

                            <label for="categoryId"
                                   class="form-label">
                                Category
                            </label>

                            <select id="categoryId"
                                    name="categoryId"
                                    class="form-select">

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


                        <%-- SEARCH BUTTON --%>

                        <div class="col-12 col-lg-2">

                            <button type="submit"
                                    class="btn btn-dark w-100">
                                Search
                            </button>

                        </div>

                    </div>

                </form>

            </div>

        </section>


        <%-- ========================================== --%>
        <%-- PRODUCT LIST --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Available Products
            </h2>

            <div class="row g-4">

                <c:choose>

                    <c:when test="${empty products}">

                        <div class="col-12">

                            <div class="os-form-card text-center">

                                <h4>
                                    No Products Found
                                </h4>

                                <p class="text-muted mb-0">
                                    There are no products matching your search.
                                </p>

                            </div>

                        </div>

                    </c:when>

                    <c:otherwise>

                        <c:forEach var="product"
                                   items="${products}">

                            <%-- SHOW ONLY ACTIVE PRODUCTS --%>

                            <c:if test="${product.active}">

                                <div class="col-12 col-sm-6 col-lg-4">

                                    <div class="os-form-card h-100 d-flex flex-column">

                                        <%-- PRODUCT IMAGE --%>

                                        <div class="text-center mb-3">

                                            <c:choose>

                                                <c:when test="${not empty product.imageUrl}">

                                                    <img src="${pageContext.request.contextPath}/<c:out value='${product.imageUrl}' />"
                                                         alt="<c:out value='${product.name}' />"
                                                         class="os-product-image object-fit-contain rounded"
                                                         loading="lazy">

                                                </c:when>

                                                <c:otherwise>

                                                    <div class="bg-light border rounded p-5">

                                                        <span class="text-muted">
                                                            No Image Available
                                                        </span>

                                                    </div>

                                                </c:otherwise>

                                            </c:choose>

                                        </div>


                                        <%-- PRODUCT NAME --%>

                                        <h4 class="mb-2">

                                            <c:out value="${product.name}" />

                                        </h4>


                                        <%-- CATEGORY --%>

                                        <p class="text-muted mb-2">

                                            <c:out value="${categoryNames[product.categoryId]}"
                                                   default="Uncategorized" />

                                        </p>


                                        <%-- PRODUCT DESCRIPTION --%>

                                        <p class="text-muted">

                                            <c:out value="${product.description}"
                                                   default="No description available." />

                                        </p>


                                        <%-- PRODUCT PRICE --%>

                                        <h4 class="mb-3">

                                            <fmt:formatNumber
                                                value="${product.price}"
                                                minFractionDigits="2"
                                                maxFractionDigits="2" />

                                        </h4>


                                        <%-- STOCK STATUS --%>

                                        <c:set var="stockQuantity"
                                               value="${stockQuantities[product.id]}" />

                                        <div class="mb-3">

                                            <c:choose>

                                                <c:when test="${empty stockQuantity or stockQuantity le 0}">

                                                    <span class="badge bg-danger">
                                                        Out of Stock
                                                    </span>

                                                </c:when>

                                                <c:when test="${stockQuantity le 5}">

                                                    <span class="badge bg-warning text-dark">
                                                        Only <c:out value="${stockQuantity}" /> Left
                                                    </span>

                                                </c:when>

                                                <c:otherwise>

                                                    <span class="badge bg-success">
                                                        In Stock
                                                    </span>

                                                </c:otherwise>

                                            </c:choose>

                                        </div>


                                        <%-- ACTION BUTTONS --%>

                                        <div class="mt-auto">

                                            <%-- VIEW DETAILS --%>

                                            <a href="${pageContext.request.contextPath}/products/${product.id}"
                                               class="btn btn-outline-dark w-100 mb-2">

                                                View Details

                                            </a>


                                            <%-- ADD TO CART --%>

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
                                                                class="btn btn-dark w-100">

                                                            Add to Cart

                                                        </button>

                                                    </form>

                                                </c:when>

                                                <c:otherwise>

                                                    <button type="button"
                                                            class="btn btn-secondary w-100"
                                                            disabled>

                                                        Out of Stock

                                                    </button>

                                                </c:otherwise>

                                            </c:choose>

                                        </div>

                                    </div>

                                </div>

                            </c:if>

                        </c:forEach>

                    </c:otherwise>

                </c:choose>

            </div>

        </section>

    </div>

</main>


<%-- ========================================== --%>
<%-- SHARED FOOTER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>