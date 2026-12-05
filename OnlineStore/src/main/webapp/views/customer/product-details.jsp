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

    <%-- <%-- Bootswatch Lux --%>
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <%-- Shared CSS --%>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css"> --%>
          <link rel="stylesheet" href="${pageContext.request.contextPath}/css/OnlineStore_OpenDesign_style.css">
</head>

<body>

<%-- ========================================== --%>
<%-- SHARED HEADER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/header.jsp" />


<%-- ========================================== --%>
<%-- PRODUCT DETAILS --%>
<%-- ========================================== --%>

<main class="os-dashboard">

    <div class="container">

        <%-- ========================================== --%>
        <%-- PAGE HEADER --%>
        <%-- ========================================== --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Product Details
                </h1>

                <p class="os-dashboard-subtitle">
                    Explore product information and availability.
                </p>

            </div>

            <a href="${pageContext.request.contextPath}/products"
               class="btn btn-outline-dark">
                Back to Products
            </a>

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
        <%-- PRODUCT AVAILABILITY CHECK --%>
        <%-- ========================================== --%>

        <c:choose>

            <%-- PRODUCT NOT FOUND --%>

            <c:when test="${empty product}">

                <section class="os-section">

                    <div class="os-form-card text-center">

                        <h3 class="mb-3">
                            Product Not Found
                        </h3>

                        <p class="text-muted">
                            The requested product is unavailable
                            or does not exist.
                        </p>

                        <a href="${pageContext.request.contextPath}/products"
                           class="btn btn-dark">
                            Browse Products
                        </a>

                    </div>

                </section>

            </c:when>


            <%-- ========================================== --%>
            <%-- PRODUCT INFORMATION --%>
            <%-- ========================================== --%>

            <c:otherwise>

                <section class="os-section">

                    <div class="os-form-card">

                        <div class="row g-4">

                            <%-- ========================================== --%>
                            <%-- PRODUCT IMAGE --%>
                            <%-- ========================================== --%>

                            <div class="col-12 col-lg-6">

                                <div class="text-center">

                                    <c:choose>

                                        <c:when test="${not empty product.imageUrl}">

                                            <img src="${pageContext.request.contextPath}/<c:out value='${product.imageUrl}' />"
                                                 alt="<c:out value='${product.name}' />"
                                                 class="img-fluid rounded"
                                                 loading="lazy">

                                        </c:when>

                                        <c:otherwise>

                                            <div class="bg-light border rounded p-5">

                                                <h5 class="text-muted mb-0">
                                                    No Image Available
                                                </h5>

                                            </div>

                                        </c:otherwise>

                                    </c:choose>

                                </div>

                            </div>


                            <%-- ========================================== --%>
                            <%-- PRODUCT DETAILS --%>
                            <%-- ========================================== --%>

                            <div class="col-12 col-lg-6">

                                <%-- PRODUCT NAME --%>

                                <h2 class="mb-3">
                                    <c:out value="${product.name}" />
                                </h2>


                                <%-- CATEGORY --%>

                                <p class="text-muted mb-3">

                                    <strong>Category:</strong>

                                    <c:out value="${categoryName}"
                                           default="Uncategorized" />

                                </p>


                                <%-- PRODUCT PRICE --%>

                                <h3 class="mb-4">

                                    <fmt:formatNumber
                                        value="${product.price}"
                                        minFractionDigits="2"
                                        maxFractionDigits="2" />

                                </h3>


                                <%-- PRODUCT STATUS --%>

                                <div class="mb-3">

                                    <strong>Product Status:</strong>

                                    <c:choose>

                                        <c:when test="${product.active}">

                                            <span class="badge bg-success">
                                                Active
                                            </span>

                                        </c:when>

                                        <c:otherwise>

                                            <span class="badge bg-danger">
                                                Unavailable
                                            </span>

                                        </c:otherwise>

                                    </c:choose>

                                </div>


                                <%-- STOCK STATUS --%>

                                <div class="mb-4">

                                    <strong>Availability:</strong>

                                    <c:choose>

                                        <c:when test="${empty stockQuantity or stockQuantity le 0}">

                                            <span class="badge bg-danger">
                                                Out of Stock
                                            </span>

                                        </c:when>

                                        <c:when test="${stockQuantity le 5}">

                                            <span class="badge bg-warning text-dark">

                                                Only
                                                <c:out value="${stockQuantity}" />
                                                left

                                            </span>

                                        </c:when>

                                        <c:otherwise>

                                            <span class="badge bg-success">
                                                In Stock
                                            </span>

                                        </c:otherwise>

                                    </c:choose>

                                </div>


                                <%-- PRODUCT DESCRIPTION --%>

                                <div class="mb-4">

                                    <h5>
                                        Description
                                    </h5>

                                    <p class="text-muted">

                                        <c:out value="${product.description}"
                                               default="No description available." />

                                    </p>

                                </div>


                                <%-- ========================================== --%>
                                <%-- ADD TO CART --%>
                                <%-- ========================================== --%>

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

                                            <div class="mb-3">

                                                <label for="quantity"
                                                       class="form-label">
                                                    Quantity
                                                </label>

                                                <input type="number"
                                                       class="form-control"
                                                       id="quantity"
                                                       name="quantity"
                                                       min="1"
                                                       max="${stockQuantity}"
                                                       step="1"
                                                       value="1"
                                                       required>

                                                <small class="text-muted">

                                                    Available:
                                                    <c:out value="${stockQuantity}" />
                                                    units

                                                </small>

                                            </div>


                                            <%-- SUBMIT --%>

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
                                            Product Unavailable
                                        </button>

                                    </c:otherwise>

                                </c:choose>


                                <%-- BACK BUTTON --%>

                                <div class="mt-3">

                                    <a href="${pageContext.request.contextPath}/products"
                                       class="btn btn-outline-dark w-100">
                                        Continue Shopping
                                    </a>

                                </div>

                            </div>

                        </div>

                    </div>

                </section>

            </c:otherwise>

        </c:choose>

    </div>

</main>


<%-- ========================================== --%>
<%-- SHARED FOOTER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>