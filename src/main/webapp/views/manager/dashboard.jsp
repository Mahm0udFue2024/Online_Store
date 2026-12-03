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

    <title>Manager Dashboard | OnlineStore</title>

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


<%-- ===================================== --%>
<%-- MAIN DASHBOARD --%>
<%-- ===================================== --%>

<main class="os-dashboard">

    <div class="container">

        <%-- DASHBOARD HEADER --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Manager Dashboard
                </h1>

                <p class="os-dashboard-subtitle">

                    Welcome back,

                    <strong>
                        <c:out value="${currentUser.username}" />
                    </strong>

                </p>

            </div>

            <span class="badge bg-dark">
                MANAGER
            </span>

        </div>


        <%-- ===================================== --%>
        <%-- STORE OVERVIEW --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Store Overview
            </h2>

            <div class="row g-4">

                <%-- TOTAL USERS --%>

                <div class="col-12 col-sm-6 col-lg-3">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Users
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalUsers}" />
                        </div>

                        <div class="os-stat-footer">
                            All registered accounts
                        </div>

                    </div>

                </div>


                <%-- TOTAL CUSTOMERS --%>

                <div class="col-12 col-sm-6 col-lg-3">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Customers
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalCustomers}" />
                        </div>

                        <div class="os-stat-footer">
                            Customer accounts
                        </div>

                    </div>

                </div>


                <%-- TOTAL PRODUCTS --%>

                <div class="col-12 col-sm-6 col-lg-3">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Products
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalProducts}" />
                        </div>

                        <div class="os-stat-footer">
                            Active and inactive products
                        </div>

                    </div>

                </div>


                <%-- TOTAL ORDERS --%>

                <div class="col-12 col-sm-6 col-lg-3">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Orders
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalOrders}" />
                        </div>

                        <div class="os-stat-footer">
                            All customer orders
                        </div>

                    </div>

                </div>

            </div>

        </section>


        <%-- ===================================== --%>
        <%-- SALES OVERVIEW --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Sales Overview
            </h2>

            <div class="row g-4">

                <%-- TOTAL SALES --%>

                <div class="col-12 col-lg-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Sales
                        </div>

                        <div class="os-stat-value">

                            <fmt:formatNumber
                                value="${totalSales}"
                                minFractionDigits="2"
                                maxFractionDigits="2" />

                        </div>

                        <div class="os-stat-footer">
                            Paid payments from non-cancelled orders
                        </div>

                    </div>

                </div>


                <%-- ACTIVE PRODUCTS --%>

                <div class="col-12 col-lg-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Active Products
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${activeProducts}" />
                        </div>

                        <div class="os-stat-footer">
                            Products available in the catalog
                        </div>

                    </div>

                </div>

            </div>

        </section>


        <%-- ===================================== --%>
        <%-- USER MANAGEMENT OVERVIEW --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                User Management Overview
            </h2>

            <div class="row g-4">

                <%-- ADMIN ACCOUNTS --%>

                <div class="col-12 col-md-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Admin Accounts
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalAdmins}" />
                        </div>

                        <div class="os-stat-footer">
                            Accounts with ADMIN role
                        </div>

                        <a href="${pageContext.request.contextPath}/manager/admins"
                           class="btn btn-outline-dark mt-3">

                            Manage Admins

                        </a>

                    </div>

                </div>


                <%-- DELIVERY PERSONNEL --%>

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
        <%-- ORDER STATUS OVERVIEW --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Order Status Overview
            </h2>

            <div class="os-table-card">

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>

                        <tr>

                            <th scope="col">
                                Order Status
                            </th>

                            <th scope="col">
                                Number of Orders
                            </th>

                        </tr>

                        </thead>

                        <tbody>

                        <%-- PENDING --%>

                        <tr>

                            <td>

                                <span class="os-status os-status-pending">
                                    Pending
                                </span>

                            </td>

                            <td>
                                <c:out value="${pendingOrders}" />
                            </td>

                        </tr>


                        <%-- PAID --%>

                        <tr>

                            <td>

                                <span class="os-status os-status-paid">
                                    Paid
                                </span>

                            </td>

                            <td>
                                <c:out value="${paidOrders}" />
                            </td>

                        </tr>


                        <%-- SHIPPED --%>

                        <tr>

                            <td>

                                <span class="os-status os-status-shipped">
                                    Shipped
                                </span>

                            </td>

                            <td>
                                <c:out value="${shippedOrders}" />
                            </td>

                        </tr>


                        <%-- DELIVERED --%>

                        <tr>

                            <td>

                                <span class="os-status os-status-delivered">
                                    Delivered
                                </span>

                            </td>

                            <td>
                                <c:out value="${deliveredOrders}" />
                            </td>

                        </tr>


                        <%-- CANCELLED --%>

                        <tr>

                            <td>

                                <span class="os-status os-status-cancelled">
                                    Cancelled
                                </span>

                            </td>

                            <td>
                                <c:out value="${cancelledOrders}" />
                            </td>

                        </tr>

                        </tbody>

                    </table>

                </div>

            </div>

        </section>


        <%-- ===================================== --%>
        <%-- MANAGEMENT ACCESS --%>
        <%-- ===================================== --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Management Access
            </h2>

            <div class="row g-4">

                <%-- ADMIN MANAGEMENT --%>

                <div class="col-12 col-md-6">

                    <div class="os-form-card h-100">

                        <h4 class="mb-3">
                            Admin Management
                        </h4>

                        <p class="text-muted mb-4">

                            Create, activate, deactivate and manage
                            administrator accounts.

                        </p>

                        <a href="${pageContext.request.contextPath}/manager/admins"
                           class="btn btn-dark">

                            Manage Admin Accounts

                        </a>

                    </div>

                </div>


                <%-- ADMIN DASHBOARD --%>

                <div class="col-12 col-md-6">

                    <div class="os-form-card h-100">

                        <h4 class="mb-3">
                            Store Administration
                        </h4>

                        <p class="text-muted mb-4">

                            Access the administration dashboard
                            to monitor store operations.

                        </p>

                        <a href="${pageContext.request.contextPath}/admin/dashboard"
                           class="btn btn-dark">

                            Open Admin Dashboard

                        </a>

                    </div>

                </div>

            </div>


                <%-- DELIVERY MANAGEMENT --%>

                <div class="col-12 col-md-6">

                    <div class="os-form-card h-100">

                        <h4 class="mb-3">
                            Delivery Management
                        </h4>

                        <p class="text-muted mb-4">
                            Create new delivery personnel accounts
                            and assign delivery access.
                        </p>

                        <button type="button"
                                class="btn btn-dark"
                                data-bs-toggle="collapse"
                                data-bs-target="#addDeliveryForm"
                                aria-expanded="false"
                                aria-controls="addDeliveryForm">
                            Add Delivery
                        </button>

                        <div class="collapse mt-4" id="addDeliveryForm">

                            <form action="${pageContext.request.contextPath}/admin/users"
                                  method="post">

                                <input type="hidden"
                                       name="action"
                                       value="create">

                                <input type="hidden"
                                       name="role"
                                       value="DELIVERY">

                                <div class="mb-3">
                                    <label for="deliveryUsername"
                                           class="form-label">
                                        Username
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="deliveryUsername"
                                           name="username"
                                           minlength="3"
                                           maxlength="50"
                                           required>
                                </div>

                                <div class="mb-3">
                                    <label for="deliveryEmail"
                                           class="form-label">
                                        Email
                                    </label>

                                    <input type="email"
                                           class="form-control"
                                           id="deliveryEmail"
                                           name="email"
                                           maxlength="255"
                                           required>
                                </div>

                                <div class="mb-3">
                                    <label for="deliveryPassword"
                                           class="form-label">
                                        Password
                                    </label>

                                    <input type="password"
                                           class="form-control"
                                           id="deliveryPassword"
                                           name="password"
                                           minlength="8"
                                           maxlength="255"
                                           autocomplete="new-password"
                                           required>
                                </div>

                                <div class="mb-3">
                                    <label for="deliveryPhone"
                                           class="form-label">
                                        Phone (Optional)
                                    </label>

                                    <input type="tel"
                                           class="form-control"
                                           id="deliveryPhone"
                                           name="phone"
                                           maxlength="20">
                                </div>

                                <div class="mb-3">
                                    <label for="deliveryVehicle"
                                           class="form-label">
                                        Vehicle (Optional)
                                    </label>

                                    <input type="text"
                                           class="form-control"
                                           id="deliveryVehicle"
                                           name="vehicle"
                                           maxlength="100"
                                           placeholder="e.g. Motorcycle">
                                </div>

                                <button type="submit"
                                        class="btn btn-dark w-100">
                                    Create Delivery
                                </button>

                            </form>

                        </div>

                    </div>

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