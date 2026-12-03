<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>User Management | OnlineStore</title>

    <%-- Bootswatch Lux --%>
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <%-- Shared CSS --%>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

</head>

<body>

<%-- ===================================== --%>
<%-- SHARED HEADER --%>
<%-- ===================================== --%>

<jsp:include page="/views/common/header.jsp" />


<main class="os-dashboard">

    <div class="container">

        <%-- ===================================== --%>
        <%-- PAGE HEADER --%>
        <%-- ===================================== --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    User Management
                </h1>

                <p class="os-dashboard-subtitle">
                    Manage customer and delivery accounts.
                </p>

            </div>

            <span class="badge bg-dark">
                USER MANAGEMENT
            </span>

        </div>


        <%-- ===================================== --%>
        <%-- FEEDBACK MESSAGES --%>
        <%-- ===================================== --%>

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


        <%-- ===================================== --%>
        <%-- USER STATISTICS --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                User Overview
            </h2>

            <div class="row g-4">

                <%-- CUSTOMERS --%>

                <div class="col-12 col-md-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Customers
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalCustomers}" />
                        </div>

                        <div class="os-stat-footer">
                            Registered customer accounts
                        </div>

                    </div>

                </div>


                <%-- DELIVERY USERS --%>

                <div class="col-12 col-md-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Delivery Personnel
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalDelivery}" />
                        </div>

                        <div class="os-stat-footer">
                            Registered delivery accounts
                        </div>

                    </div>

                </div>

            </div>

        </section>


        <%-- ===================================== --%>
        <%-- CREATE USER --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Create User
            </h2>

            <div class="os-form-card">

                <form action="${pageContext.request.contextPath}/admin/users"
                      method="post">

                    <input type="hidden"
                           name="action"
                           value="create">

                    <div class="row g-3">

                        <%-- USERNAME --%>

                        <div class="col-12 col-md-6">

                            <label for="username"
                                   class="form-label">

                                Username

                            </label>

                            <input type="text"
                                   class="form-control"
                                   id="username"
                                   name="username"
                                   maxlength="50"
                                   autocomplete="username"
                                   required>

                        </div>


                        <%-- EMAIL --%>

                        <div class="col-12 col-md-6">

                            <label for="email"
                                   class="form-label">

                                Email Address

                            </label>

                            <input type="email"
                                   class="form-control"
                                   id="email"
                                   name="email"
                                   maxlength="255"
                                   autocomplete="email"
                                   required>

                        </div>


                        <%-- PASSWORD --%>

                        <div class="col-12 col-md-6">

                            <label for="password"
                                   class="form-label">

                                Password

                            </label>

                            <input type="password"
                                   class="form-control"
                                   id="password"
                                   name="password"
                                   autocomplete="new-password"
                                   required>

                        </div>


                        <%-- ROLE --%>

                        <div class="col-12 col-md-6">

                            <label for="role"
                                   class="form-label">

                                User Role

                            </label>

                            <select class="form-select"
                                    id="role"
                                    name="role"
                                    required>

                                <option value="CUSTOMER">
                                    Customer
                                </option>

                                <option value="DELIVERY">
                                    Delivery
                                </option>

                            </select>

                        </div>


                        <%-- PHONE --%>

                        <div class="col-12 col-md-6">

                            <label for="phone"
                                   class="form-label">

                                Phone Number

                            </label>

                            <input type="tel"
                                   class="form-control"
                                   id="phone"
                                   name="phone"
                                   maxlength="20">

                        </div>


                        <%-- ADDRESS --%>

                        <div class="col-12 col-md-6">

                            <label for="address"
                                   class="form-label">

                                Address

                            </label>

                            <input type="text"
                                   class="form-control"
                                   id="address"
                                   name="address"
                                   maxlength="500">

                        </div>


                        <%-- VEHICLE --%>

                        <div class="col-12 col-md-6">

                            <label for="vehicle"
                                   class="form-label">

                                Vehicle (Delivery Only)

                            </label>

                            <input type="text"
                                   class="form-control"
                                   id="vehicle"
                                   name="vehicle"
                                   maxlength="100">

                        </div>

                    </div>


                    <%-- SUBMIT --%>

                    <div class="mt-4">

                        <button type="submit"
                                class="btn btn-dark">

                            Create User

                        </button>

                    </div>

                </form>

            </div>

        </section>


        <%-- ===================================== --%>
        <%-- USER LIST --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Registered Users
            </h2>

            <div class="os-table-card">

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>

                        <tr>

                            <th>ID</th>
                            <th>Username</th>
                            <th>Email</th>
                            <th>Role</th>
                            <th>Status</th>
                            <th>Actions</th>

                        </tr>

                        </thead>

                        <tbody>

                        <c:choose>

                            <c:when test="${empty users}">

                                <tr>

                                    <td colspan="6"
                                        class="text-center py-4">

                                        No customer or delivery accounts found.

                                    </td>

                                </tr>

                            </c:when>

                            <c:otherwise>

                                <c:forEach var="user"
                                           items="${users}">

                                    <c:if test="${user.role eq 'CUSTOMER' or user.role eq 'DELIVERY'}">

                                        <tr>

                                            <%-- USER ID --%>

                                            <td>
                                                <c:out value="${user.id}" />
                                            </td>


                                            <%-- USERNAME --%>

                                            <td>
                                                <c:out value="${user.username}" />
                                            </td>


                                            <%-- EMAIL --%>

                                            <td>
                                                <c:out value="${user.email}" />
                                            </td>


                                            <%-- ROLE --%>

                                            <td>

                                                <span class="badge bg-secondary">
                                                    <c:out value="${user.role}" />
                                                </span>

                                            </td>


                                            <%-- STATUS --%>

                                            <td>

                                                <c:choose>

                                                    <c:when test="${user.active}">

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

                                                    <%-- TOGGLE STATUS --%>

                                                    <form action="${pageContext.request.contextPath}/admin/users"
                                                          method="post">

                                                        <input type="hidden"
                                                               name="action"
                                                               value="toggleActive">

                                                        <input type="hidden"
                                                               name="userId"
                                                               value="${user.id}">

                                                        <button type="submit"
                                                                class="btn btn-outline-dark btn-sm">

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


                                                    <%-- CHANGE ROLE --%>

                                                    <form action="${pageContext.request.contextPath}/admin/users"
                                                          method="post">

                                                        <input type="hidden"
                                                               name="action"
                                                               value="changeRole">

                                                        <input type="hidden"
                                                               name="userId"
                                                               value="${user.id}">

                                                        <select name="role"
                                                                class="form-select form-select-sm"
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
                                                                class="btn btn-outline-primary btn-sm mt-2">

                                                            Update Role

                                                        </button>

                                                    </form>


                                                    <%-- DELETE USER --%>

                                                    <form action="${pageContext.request.contextPath}/admin/users"
                                                          method="post">

                                                        <input type="hidden"
                                                               name="action"
                                                               value="delete">

                                                        <input type="hidden"
                                                               name="userId"
                                                               value="${user.id}">

                                                        <button type="submit"
                                                                class="btn btn-outline-danger btn-sm">

                                                            Delete

                                                        </button>

                                                    </form>

                                                </div>

                                            </td>

                                        </tr>

                                    </c:if>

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


<%-- ===================================== --%>
<%-- SHARED FOOTER --%>
<%-- ===================================== --%>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>