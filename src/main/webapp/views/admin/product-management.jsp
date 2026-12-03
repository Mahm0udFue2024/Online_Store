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

    <title>Product Management | OnlineStore</title>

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
                    Product Management
                </h1>

                <p class="os-dashboard-subtitle">
                    Add, update and manage store products.
                </p>
            </div>

            <span class="badge bg-dark">
                PRODUCT MANAGEMENT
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
        <%-- PRODUCT STATISTICS --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Product Overview
            </h2>

            <div class="row g-4">

                <%-- TOTAL PRODUCTS --%>

                <div class="col-12 col-md-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Products
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalProducts}" default="0" />
                        </div>

                        <div class="os-stat-footer">
                            All products in the catalog
                        </div>

                    </div>

                </div>

                <%-- ACTIVE PRODUCTS --%>

                <div class="col-12 col-md-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Active Products
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${activeProducts}" default="0" />
                        </div>

                        <div class="os-stat-footer">
                            Products visible to customers
                        </div>

                    </div>

                </div>

            </div>

        </section>

        <%-- ========================================== --%>
        <%-- CREATE PRODUCT --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Add New Product
            </h2>

            <div class="os-form-card">

                <form action="${pageContext.request.contextPath}/admin/products"
                      method="post">

                    <input type="hidden"
                           name="action"
                           value="create">

                    <div class="row g-3">

                        <%-- PRODUCT NAME --%>

                        <div class="col-12 col-md-6">

                            <label for="name" class="form-label">
                                Product Name
                            </label>

                            <input type="text"
                                   class="form-control"
                                   id="name"
                                   name="name"
                                   maxlength="150"
                                   required>

                        </div>

                        <%-- CATEGORY --%>

                        <div class="col-12 col-md-6">

                            <label for="categoryId" class="form-label">
                                Category
                            </label>

                            <select class="form-select"
                                    id="categoryId"
                                    name="categoryId"
                                    required>

                                <option value="" selected disabled>
                                    Select Category
                                </option>

                                <c:forEach var="category" items="${categories}">
                                    <option value="${category.id}">
                                        <c:out value="${category.name}" />
                                    </option>
                                </c:forEach>

                            </select>

                            <c:if test="${empty categories}">
                                <small class="text-muted">
                                    No categories available. Categories must be
                                    created before adding products.
                                </small>
                            </c:if>

                        </div>

                        <%-- PRICE --%>

                        <div class="col-12 col-md-6">

                            <label for="price" class="form-label">
                                Price
                            </label>

                            <input type="number"
                                   class="form-control"
                                   id="price"
                                   name="price"
                                   min="0.01"
                                   step="0.01"
                                   required>

                        </div>

                        <%-- IMAGE URL --%>

                        <div class="col-12 col-md-6">

                            <label for="imageUrl" class="form-label">
                                Image URL
                            </label>

                            <input type="text"
                                   class="form-control"
                                   id="imageUrl"
                                   name="imageUrl"
                                   maxlength="500"
                                   placeholder="https://example.com/product.jpg">

                        </div>

                        <%-- INITIAL STOCK --%>

                        <div class="col-12 col-md-6">

                            <label for="initialQuantity" class="form-label">
                                Initial Stock Quantity
                            </label>

                            <input type="number"
                                   class="form-control"
                                   id="initialQuantity"
                                   name="initialQuantity"
                                   min="0"
                                   step="1"
                                   value="0"
                                   required>

                        </div>

                        <%-- ACTIVE STATUS --%>

                        <div class="col-12 col-md-6">

                            <label for="isActive" class="form-label">
                                Product Status
                            </label>

                            <select class="form-select"
                                    id="isActive"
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

                        <div class="col-12">

                            <label for="description" class="form-label">
                                Description
                            </label>

                            <textarea class="form-control"
                                      id="description"
                                      name="description"
                                      rows="4"
                                      placeholder="Enter product description"></textarea>

                        </div>

                    </div>

                    <div class="mt-4">

                        <button type="submit"
                                class="btn btn-dark"
                                <c:if test="${empty categories}">disabled</c:if>>

                            Add Product

                        </button>

                    </div>

                </form>

            </div>

        </section>

        <%-- ========================================== --%>
        <%-- PRODUCT LIST --%>
        <%-- ========================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Product List
            </h2>

            <div class="os-table-card">

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>
                            <tr>
                                <th>ID</th>
                                <th>Product</th>
                                <th>Category</th>
                                <th>Price</th>
                                <th>Status</th>
                                <th>Actions</th>
                            </tr>
                        </thead>

                        <tbody>

                            <c:choose>

                                <c:when test="${empty products}">

                                    <tr>
                                        <td colspan="6"
                                            class="text-center py-4">
                                            No products found.
                                        </td>
                                    </tr>

                                </c:when>

                                <c:otherwise>

                                    <c:forEach var="product"
                                               items="${products}">

                                        <tr>

                                            <%-- PRODUCT ID --%>

                                            <td>
                                                <c:out value="${product.id}" />
                                            </td>

                                            <%-- PRODUCT NAME --%>

                                            <td>
                                                <strong>
                                                    <c:out value="${product.name}" />
                                                </strong>
                                            </td>

                                            <%-- CATEGORY --%>

                                            <td>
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

                                            <td>
                                                <fmt:formatNumber
                                                    value="${product.price}"
                                                    minFractionDigits="2"
                                                    maxFractionDigits="2" />
                                            </td>

                                            <%-- STATUS --%>

                                            <td>
                                                <c:choose>

                                                    <c:when test="${product.active}">
                                                        <span class="badge bg-success">
                                                            Active
                                                        </span>
                                                    </c:when>

                                                    <c:otherwise>
                                                        <span class="badge bg-danger">
                                                            Inactive
                                                        </span>
                                                    </c:otherwise>

                                                </c:choose>
                                            </td>

                                            <%-- ACTIONS --%>

                                            <td>

                                                <div class="d-flex flex-wrap gap-2">

                                                    <%-- EDIT PRODUCT --%>

                                                    <a class="btn btn-outline-primary btn-sm"
                                                       href="${pageContext.request.contextPath}/admin/products?action=edit&id=${product.id}">
                                                        Edit
                                                    </a>

                                                    <%-- TOGGLE STATUS --%>

                                                    <form action="${pageContext.request.contextPath}/admin/products"
                                                          method="post">

                                                        <input type="hidden"
                                                               name="action"
                                                               value="toggleActive">

                                                        <input type="hidden"
                                                               name="productId"
                                                               value="${product.id}">

                                                        <button type="submit"
                                                                class="btn btn-outline-dark btn-sm">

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

                                                    <%-- DELETE PRODUCT --%>

                                                    <form action="${pageContext.request.contextPath}/admin/products"
                                                          method="post">

                                                        <input type="hidden"
                                                               name="action"
                                                               value="delete">

                                                        <input type="hidden"
                                                               name="productId"
                                                               value="${product.id}">

                                                        <button type="submit"
                                                                class="btn btn-outline-danger btn-sm">
                                                            Delete
                                                        </button>

                                                    </form>

                                                </div>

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

        <%-- ========================================== --%>
        <%-- EDIT PRODUCT --%>
        <%-- ========================================== --%>

        <c:if test="${not empty editProduct}">

            <section class="os-section">

                <h2 class="os-section-title">
                    Edit Product
                </h2>

                <div class="os-form-card">

                    <form action="${pageContext.request.contextPath}/admin/products"
                          method="post">

                        <input type="hidden"
                               name="action"
                               value="update">

                        <input type="hidden"
                               name="productId"
                               value="${editProduct.id}">

                        <div class="row g-3">

                            <div class="col-12 col-md-6">
                                <label for="editName" class="form-label">
                                    Product Name
                                </label>

                                <input type="text"
                                       class="form-control"
                                       id="editName"
                                       name="name"
                                       maxlength="150"
                                       value="<c:out value='${editProduct.name}' />"
                                       required>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="editCategoryId" class="form-label">
                                    Category
                                </label>

                                <select class="form-select"
                                        id="editCategoryId"
                                        name="categoryId"
                                        required>

                                    <c:forEach var="category" items="${categories}">
                                        <option value="${category.id}"
                                            ${category.id eq editProduct.categoryId ? 'selected' : ''}>
                                            <c:out value="${category.name}" />
                                        </option>
                                    </c:forEach>

                                </select>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="editPrice" class="form-label">
                                    Price
                                </label>

                                <input type="number"
                                       class="form-control"
                                       id="editPrice"
                                       name="price"
                                       min="0.01"
                                       step="0.01"
                                       value="${editProduct.price}"
                                       required>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="editImageUrl" class="form-label">
                                    Image URL
                                </label>

                                <input type="text"
                                       class="form-control"
                                       id="editImageUrl"
                                       name="imageUrl"
                                       maxlength="500"
                                       value="<c:out value='${editProduct.imageUrl}' />">
                            </div>

                            <div class="col-12">
                                <label for="editDescription" class="form-label">
                                    Description
                                </label>

                                <textarea class="form-control"
                                          id="editDescription"
                                          name="description"
                                          rows="4"><c:out value="${editProduct.description}" /></textarea>
                            </div>

                            <div class="col-12 col-md-6">
                                <label for="editIsActive" class="form-label">
                                    Product Status
                                </label>

                                <select class="form-select"
                                        id="editIsActive"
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

                        </div>

                        <div class="mt-4 d-flex gap-2">

                            <button type="submit"
                                    class="btn btn-dark">
                                Save Changes
                            </button>

                            <a href="${pageContext.request.contextPath}/admin/products"
                               class="btn btn-outline-secondary">
                                Cancel
                            </a>

                        </div>

                    </form>

                </div>

            </section>

        </c:if>

    </div>

</main>

<%-- ========================================== --%>
<%-- SHARED FOOTER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>