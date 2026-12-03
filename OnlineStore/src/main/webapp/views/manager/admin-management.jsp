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

    <title>Admin Management | OnlineStore</title>

    <%-- Bootswatch Lux --%>
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <%-- Shared CSS --%>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

</head>

<body>

<%-- ===================================== --%>
<%-- NAVBAR --%>
<%-- ===================================== --%>

<nav class="navbar navbar-expand-lg os-navbar">

    <div class="container">

        <a class="navbar-brand"
           href="${pageContext.request.contextPath}/manager/dashboard">
            OnlineStore
        </a>

        <button class="navbar-toggler"
                type="button"
                data-bs-toggle="collapse"
                data-bs-target="#managerNavbar"
                aria-controls="managerNavbar"
                aria-expanded="false"
                aria-label="Toggle navigation">

            <span class="navbar-toggler-icon"></span>

        </button>

        <div class="collapse navbar-collapse"
             id="managerNavbar">

            <ul class="navbar-nav me-auto">

                <li class="nav-item">

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/manager/dashboard">
                        Dashboard
                    </a>

                </li>

                <li class="nav-item">

                    <a class="nav-link active"
                       href="${pageContext.request.contextPath}/manager/admins">
                        Admin Management
                    </a>

                </li>

                <li class="nav-item">

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/dashboard">
                        Admin Dashboard
                    </a>

                </li>

            </ul>

            <div class="os-navbar-actions">

                <span class="text-muted">

                    <c:out value="${currentUser.username}" />

                </span>

                <form action="${pageContext.request.contextPath}/logout"
                      method="post">

                    <button type="submit"
                            class="btn btn-outline-dark btn-sm">
                        Logout
                    </button>

                </form>

            </div>

        </div>

    </div>

</nav>


<%-- ===================================== --%>
<%-- MAIN CONTENT --%>
<%-- ===================================== --%>

<main class="os-dashboard">

    <div class="container">

        <%-- PAGE HEADER --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Admin Management
                </h1>

                <p class="os-dashboard-subtitle">
                    Create and manage administrator accounts.
                </p>

            </div>

            <span class="badge bg-dark">
                MANAGER ONLY
            </span>

        </div>


        <%-- ===================================== --%>
        <%-- FEEDBACK MESSAGES --%>
        <%-- ===================================== --%>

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


        <%-- ===================================== --%>
        <%-- ADMIN OVERVIEW --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Administrator Overview
            </h2>

            <div class="row g-4">

                <div class="col-12 col-md-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Admin Accounts
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${admins.size()}" />
                        </div>

                        <div class="os-stat-footer">
                            Registered administrators
                        </div>

                    </div>

                </div>

                <div class="col-12 col-md-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Current User
                        </div>

                        <div class="os-stat-value fs-4">
                            <c:out value="${currentUser.username}" />
                        </div>

                        <div class="os-stat-footer">
                            Manager account
                        </div>

                    </div>

                </div>

            </div>

        </section>


        <%-- ===================================== --%>
        <%-- CREATE ADMIN --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Create Administrator
            </h2>

            <div class="os-form-card">

                <h4 class="mb-3">
                    New Admin Account
                </h4>

                <p class="text-muted mb-4">
                    Create a new administrator with access
                    to store management features.
                </p>

                <form action="${pageContext.request.contextPath}/manager/admins"
                      method="post">

                    <input type="hidden"
                           name="action"
                           value="create">

                    <input type="hidden"
                           name="role"
                           value="ADMIN">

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
                                   minlength="3"
                                   maxlength="50"
                                   autocomplete="off"
                                   required>

                        </div>


                        <%-- EMAIL --%>

                        <div class="col-12 col-md-6">

                            <label for="email"
                                   class="form-label">
                                Email
                            </label>

                            <input type="email"
                                   class="form-control"
                                   id="email"
                                   name="email"
                                   maxlength="255"
                                   autocomplete="off"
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
                                   minlength="8"
                                   maxlength="255"
                                   autocomplete="new-password"
                                   required>

                            <div class="form-text">
                                Minimum 8 characters.
                            </div>

                        </div>


                        <%-- PHONE --%>

                        <div class="col-12 col-md-6">

                            <label for="phone"
                                   class="form-label">
                                Phone (Optional)
                            </label>

                            <input type="tel"
                                   class="form-control"
                                   id="phone"
                                   name="phone"
                                   maxlength="20"
                                   autocomplete="off">

                        </div>


                        <%-- ADMIN LEVEL --%>

                        <div class="col-12 col-md-6">

                            <label for="adminLevel"
                                   class="form-label">
                                Admin Level
                            </label>

                            <input type="number"
                                   class="form-control"
                                   id="adminLevel"
                                   name="adminLevel"
                                   min="0"
                                   max="100"
                                   value="1"
                                   required>

                        </div>


                        <%-- DEPARTMENT --%>

                        <div class="col-12 col-md-6">

                            <label for="department"
                                   class="form-label">
                                Department
                            </label>

                            <input type="text"
                                   class="form-control"
                                   id="department"
                                   name="department"
                                   maxlength="100"
                                   placeholder="e.g. Sales"
                                   required>

                        </div>

                    </div>


                    <%-- FORM BUTTONS --%>

                    <div class="os-form-actions">

                        <button type="reset"
                                class="btn btn-outline-secondary">
                            Reset
                        </button>

                        <button type="submit"
                                class="btn btn-dark">
                            Create Admin
                        </button>

                    </div>

                </form>

            </div>

        </section>


        <%-- ===================================== --%>
        <%-- ADMIN ACCOUNTS TABLE --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Admin Accounts
            </h2>

            <div class="os-table-card">

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>

                        <tr>

                            <th scope="col">ID</th>

                            <th scope="col">Username</th>

                            <th scope="col">Email</th>

                            <th scope="col">Department</th>

                            <th scope="col">Level</th>

                            <th scope="col">Status</th>

                            <th scope="col">Actions</th>

                        </tr>

                        </thead>

                        <tbody>

                        <c:forEach var="admin" items="${admins}">

                            <tr>

                                <%-- ID --%>

                                <td>
                                    <c:out value="${admin.id}" />
                                </td>


                                <%-- USERNAME --%>

                                <td>
                                    <strong>
                                        <c:out value="${admin.username}" />
                                    </strong>
                                </td>


                                <%-- EMAIL --%>

                                <td>
                                    <c:out value="${admin.email}" />
                                </td>


                                <%-- DEPARTMENT --%>

                                <td>
                                    <c:out value="${admin.department}" />
                                </td>


                                <%-- ADMIN LEVEL --%>

                                <td>
                                    <c:out value="${admin.adminLevel}" />
                                </td>


                                <%-- STATUS --%>

                                <td>

                                    <c:choose>

                                        <c:when test="${admin.active}">

                                            <span class="os-status os-status-active">
                                                Active
                                            </span>

                                        </c:when>

                                        <c:otherwise>

                                            <span class="os-status os-status-inactive">
                                                Inactive
                                            </span>

                                        </c:otherwise>

                                    </c:choose>

                                </td>


                                <%-- ACTIONS --%>

                                <td>

                                    <div class="os-table-actions">

                                        <%-- ACTIVATE / DEACTIVATE --%>

                                        <form action="${pageContext.request.contextPath}/manager/admins"
                                              method="post">

                                            <input type="hidden"
                                                   name="action"
                                                   value="toggleActive">

                                            <input type="hidden"
                                                   name="userId"
                                                   value="${admin.id}">

                                            <c:choose>

                                                <c:when test="${admin.active}">

                                                    <button type="submit"
                                                            class="btn btn-outline-warning btn-sm">
                                                        Deactivate
                                                    </button>

                                                </c:when>

                                                <c:otherwise>

                                                    <button type="submit"
                                                            class="btn btn-outline-success btn-sm">
                                                        Activate
                                                    </button>

                                                </c:otherwise>

                                            </c:choose>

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
                                                    class="btn btn-outline-danger btn-sm">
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

                                <td colspan="7"
                                    class="text-center text-muted py-5">

                                    No administrator accounts found.

                                </td>

                            </tr>

                        </c:if>

                        </tbody>

                    </table>

                </div>

            </div>

        </section>

    </div>

</main>


<%-- ===================================== --%>
<%-- FOOTER --%>
<%-- ===================================== --%>

<footer class="os-footer">

    <div class="container">

        <div class="row align-items-center">

            <div class="col-md-6">

                <h5 class="os-footer-title">
                    OnlineStore
                </h5>

                <p>
                    Administrator Account Management
                </p>

            </div>

            <div class="col-md-6 text-md-end mt-3 mt-md-0">

                <p>
                    &copy; 2026 OnlineStore.
                    All rights reserved.
                </p>

            </div>

        </div>

    </div>

</footer>


<%-- Bootstrap JavaScript --%>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>