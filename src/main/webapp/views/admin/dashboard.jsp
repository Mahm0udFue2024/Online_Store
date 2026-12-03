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

    <title>Admin Dashboard | OnlineStore</title>

    <%-- Bootswatch Lux --%>
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <%-- Shared CSS --%>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">
</head>

<body>

<%-- NAVBAR --%>

<nav class="navbar navbar-expand-lg os-navbar">

    <div class="container">

        <a class="navbar-brand"
           href="${pageContext.request.contextPath}/admin/dashboard">
            OnlineStore
        </a>

        <button class="navbar-toggler"
                type="button"
                data-bs-toggle="collapse"
                data-bs-target="#adminNavbar"
                aria-controls="adminNavbar"
                aria-expanded="false"
                aria-label="Toggle navigation">

            <span class="navbar-toggler-icon"></span>
        </button>

        <div class="collapse navbar-collapse"
             id="adminNavbar">

            <ul class="navbar-nav me-auto">

                <li class="nav-item">

                    <a class="nav-link active"
                       href="${pageContext.request.contextPath}/admin/dashboard">
                        Dashboard
                    </a>

                </li>

                <c:if test="${currentUser.role eq 'MANAGER'}">

                    <li class="nav-item">

                        <a class="nav-link"
                           href="${pageContext.request.contextPath}/manager/dashboard">
                            Manager Dashboard
                        </a>

                    </li>

                </c:if>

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


<%-- DASHBOARD --%>

<main class="os-dashboard">

    <div class="container">

        <%-- HEADER --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Admin Dashboard
                </h1>

                <p class="os-dashboard-subtitle">

                    Welcome back,
                    <strong>
                        <c:out value="${currentUser.username}" />
                    </strong>

                </p>

            </div>

            <span class="badge bg-dark">
                <c:out value="${currentUser.role}" />
            </span>

        </div>


        <%-- STORE OVERVIEW --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Store Overview
            </h2>

            <div class="row g-4">

                <%-- PRODUCTS --%>

                <div class="col-12 col-sm-6 col-lg-3">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Products
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalProducts}" />
                        </div>

                        <div class="os-stat-footer">
                            All products
                        </div>

                    </div>

                </div>


                <%-- ACTIVE PRODUCTS --%>

                <div class="col-12 col-sm-6 col-lg-3">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Active Products
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${activeProducts}" />
                        </div>

                        <div class="os-stat-footer">
                            Available in catalog
                        </div>

                    </div>

                </div>


                <%-- CUSTOMERS --%>

                <div class="col-12 col-sm-6 col-lg-3">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Customers
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalCustomers}" />
                        </div>

                        <div class="os-stat-footer">
                            Registered customers
                        </div>

                    </div>

                </div>


                <%-- ORDERS --%>

                <div class="col-12 col-sm-6 col-lg-3">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Orders
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalOrders}" />
                        </div>

                        <div class="os-stat-footer">
                            Customer orders
                        </div>

                    </div>

                </div>

            </div>

        </section>


        <%-- QUICK MANAGEMENT --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Quick Management
            </h2>

            <div class="row g-4">

                <div class="col-12 col-md-6">

                    <div class="os-stat-card h-100">
                        <h5>Product Management</h5>
                        <p class="text-muted">
                            Add, edit and manage store products.
                        </p>
                        <a href="${pageContext.request.contextPath}/admin/products"
                           class="btn btn-dark">
                            Manage Products
                        </a>
                    </div>

                </div>

                <div class="col-12 col-md-6">

                    <div class="os-stat-card h-100">
                        <h5>Inventory Management</h5>
                        <p class="text-muted">
                            Manage product stock and availability.
                        </p>
                        <a href="${pageContext.request.contextPath}/admin/inventory"
                           class="btn btn-dark">
                            Manage Inventory
                        </a>
                    </div>

                </div>

                <div class="col-12 col-md-6">

                    <div class="os-stat-card h-100">
                        <h5>Order Management</h5>
                        <p class="text-muted">
                            Review and manage customer orders.
                        </p>
                        <a href="${pageContext.request.contextPath}/admin/orders"
                           class="btn btn-dark">
                            Manage Orders
                        </a>
                    </div>

                </div>

                <div class="col-12 col-md-6">

                    <div class="os-stat-card h-100">
                        <h5>User Management</h5>
                        <p class="text-muted">
                            Manage customers and delivery personnel.
                        </p>
                        <a href="${pageContext.request.contextPath}/admin/users"
                           class="btn btn-dark">
                            Manage Users
                        </a>
                    </div>

                </div>

            </div>

        </section>


        <%-- DELIVERY MANAGEMENT --%>

        <section class="os-section">

            <div class="row g-4">

                <div class="col-12 col-md-6">

                    <div class="os-stat-card h-100">
                        <h5>Delivery Management</h5>

                        <p class="text-muted">
                            Create and manage delivery personnel accounts.
                        </p>

                        <a href="${pageContext.request.contextPath}/admin/users"
                           class="btn btn-dark">
                            Manage Delivery
                        </a>
                    </div>

                </div>

            </div>

        </section>


        <%-- SALES --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Sales Overview
            </h2>

            <div class="row g-4">

                <div class="col-12 col-md-6">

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
                            Paid, non-cancelled orders
                        </div>

                    </div>

                </div>


                <div class="col-12 col-md-6">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Pending Orders
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${pendingOrders}" />
                        </div>

                        <div class="os-stat-footer">
                            Awaiting processing
                        </div>

                    </div>

                </div>

            </div>

        </section>


        <%-- ORDER STATUS --%>

        <section class="os-section">

            <h2 class="os-section-title">
                Order Status Overview
            </h2>

            <div class="os-table-card">

                <div class="table-responsive">

                    <table class="table table-hover align-middle">

                        <thead>
                        <tr>
                            <th scope="col">Status</th>
                            <th scope="col">Orders</th>
                        </tr>
                        </thead>

                        <tbody>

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


        <%-- USER OVERVIEW --%>

        <section class="os-section">

            <h2 class="os-section-title">
                User Overview
            </h2>

            <div class="row g-4">

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Total Users
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalUsers}" />
                        </div>

                    </div>

                </div>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Admin Accounts
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalAdmins}" />
                        </div>

                    </div>

                </div>

                <div class="col-12 col-md-4">

                    <div class="os-stat-card">

                        <div class="os-stat-label">
                            Delivery Personnel
                        </div>

                        <div class="os-stat-value">
                            <c:out value="${totalDelivery}" />
                        </div>

                    </div>

                </div>

            </div>

        </section>

    </div>

</main>


<%-- FOOTER --%>

<footer class="os-footer">

    <div class="container">

        <div class="row align-items-center">

            <div class="col-md-6">

                <h5 class="os-footer-title">
                    OnlineStore
                </h5>

                <p>
                    Administration Panel
                </p>

            </div>

            <div class="col-md-6 text-md-end mt-3 mt-md-0">

                <p>
                    &copy; 2026 OnlineStore. All rights reserved.
                </p>

            </div>

        </div>

    </div>

</footer>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>

</body>
</html>