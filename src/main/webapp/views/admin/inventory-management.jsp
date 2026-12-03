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

    <title>Inventory Management | OnlineStore</title>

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

<main class="os-dashboard">

    <div class="container">

        <%-- ========================================== --%>
        <%-- PAGE HEADER --%>
        <%-- ========================================== --%>

        <div class="os-dashboard-header">

            <div>
                <h1 class="os-dashboard-title">
                    Inventory Management
                </h1>

                <p class="os-dashboard-subtitle">
                    Monitor stock levels and update product inventory.
                </p>
            </div>

            <span class="badge bg-dark">
                INVENTORY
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
        <%-- INVENTORY STATISTICS --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Inventory Overview
            </h2>

            <div class="row g-4">

                <%-- INVENTORY PRODUCTS --%>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Products in Inventory
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalInventoryProducts}" default="0" />
                        </div>

                        <div class="os-stat-footer">
                            Products with inventory records
                        </div>

                    </div>

                </div>

                <%-- LOW STOCK --%>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Low Stock
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${lowStockCount}" default="0" />
                        </div>

                        <div class="os-stat-footer">
                            Products with 1–5 units remaining
                        </div>

                    </div>

                </div>

                <%-- OUT OF STOCK --%>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Out of Stock
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${outOfStockCount}" default="0" />
                        </div>

                        <div class="os-stat-footer">
                            Products with zero available units
                        </div>

                    </div>

                </div>

            </div>

        </section>

        <%-- ========================================== --%>
        <%-- INVENTORY SEARCH --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Search Inventory
            </h2>

            <div class="os-form-card">

                <form action="${pageContext.request.contextPath}/admin/inventory"
                      method="get">

                    <div class="row g-3 align-items-end">

                        <div class="col-12 col-md-9">

                            <label for="search" class="form-label">
                                Product Name or ID
                            </label>

                            <input type="search"
                                   class="form-control"
                                   id="search"
                                   name="search"
                                   value="<c:out value='${param.search}' />"
                                   placeholder="Search by product name or ID">

                        </div>

                        <div class="col-12 col-md-3">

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
        <%-- INVENTORY TABLE --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Stock Records
            </h2>

            <div class="os-table-card">

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>
                            <tr>
                                <th>Product ID</th>
                                <th>Product Name</th>
                                <th>Quantity</th>
                                <th>Stock Status</th>
                                <th>Last Updated</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>

                            <c:choose>

                                <c:when test="${empty inventoryItems}">

                                    <tr>
                                        <td colspan="6"
                                            class="text-center py-4">
                                            No inventory records found.
                                        </td>
                                    </tr>

                                </c:when>

                                <c:otherwise>

                                    <c:forEach var="item"
                                               items="${inventoryItems}">

                                        <tr>

                                            <%-- PRODUCT ID --%>

                                            <td>
                                                <c:out value="${item.productId}" />
                                            </td>

                                            <%-- PRODUCT NAME --%>

                                            <td>
                                                <c:out value="${productNames[item.productId]}"
                                                       default="Unknown Product" />
                                            </td>

                                            <%-- QUANTITY --%>

                                            <td>
                                                <strong>
                                                    <c:out value="${item.quantity}" />
                                                </strong>
                                            </td>

                                            <%-- STOCK STATUS --%>

                                            <td>
                                                <c:choose>

                                                    <c:when test="${item.quantity eq 0}">
                                                        <span class="badge bg-danger">
                                                            Out of Stock
                                                        </span>
                                                    </c:when>

                                                    <c:when test="${item.quantity le 5}">
                                                        <span class="badge bg-warning text-dark">
                                                            Low Stock
                                                        </span>
                                                    </c:when>

                                                    <c:otherwise>
                                                        <span class="badge bg-success">
                                                            In Stock
                                                        </span>
                                                    </c:otherwise>

                                                </c:choose>
                                            </td>

                                            <%-- LAST UPDATED --%>

                                            <td>
                                                <c:out value="${item.lastUpdated}"
                                                       default="—" />
                                            </td>

                                            <%-- UPDATE STOCK --%>

                                            <td>

                                                <form action="${pageContext.request.contextPath}/admin/inventory"
                                                      method="post"
                                                      class="d-flex align-items-center gap-2">

                                                    <input type="hidden"
                                                           name="action"
                                                           value="updateQuantity">

                                                    <input type="hidden"
                                                           name="productId"
                                                           value="${item.productId}">

                                                    <input type="number"
                                                           name="quantity"
                                                           class="form-control form-control-sm"
                                                           min="0"
                                                           step="1"
                                                           value="${item.quantity}"
                                                           aria-label="Stock quantity"
                                                           style="width: 100px;"
                                                           required>

                                                    <button type="submit"
                                                            class="btn btn-outline-dark btn-sm">
                                                        Update
                                                    </button>

                                                </form>

                                            </td>

                                        </tr>

                                    </c:forEach>

                                </c:otherwise>

                            </c:choose>

                        </tbody>

                    </table>

                </div>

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