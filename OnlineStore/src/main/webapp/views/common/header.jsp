<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%-- ==========================================
     ONLINESTORE - RESPONSIVE SHARED HEADER
========================================== --%>

<style>
    .os-navbar {
        min-height: 76px;
        background: #ffffff !important;
        border-bottom: 1px solid #e9ecef;
        box-shadow: 0 2px 14px rgba(0,0,0,0.035);
        position: relative;
        z-index: 1030;
    }

    .os-navbar .navbar-brand {
        font-size: 1.35rem;
        font-weight: 700;
        letter-spacing: 1px;
        color: #151b26;
        white-space: nowrap;
    }

    .os-navbar .nav-link {
        font-size: 0.72rem;
        font-weight: 600;
        letter-spacing: 0.5px;
        color: #49515e;
        padding: 12px 10px !important;
        white-space: nowrap;
        transition: color 0.2s ease;
    }

    .os-navbar .nav-link:hover,
    .os-navbar .nav-link:focus {
        color: #111111;
    }

    .os-navbar .dropdown-menu {
        border: 1px solid #edf0f3;
        border-radius: 12px;
        padding: 8px;
        min-width: 210px;
        box-shadow: 0 12px 32px rgba(0,0,0,0.09);
    }

    .os-navbar .dropdown-item {
        border-radius: 7px;
        padding: 11px 14px;
        font-size: 0.75rem;
        font-weight: 500;
        white-space: nowrap;
    }

    .os-navbar .dropdown-item:hover {
        background: #f3f5f8;
    }

    .os-navbar .os-account {
        display: flex;
        align-items: center;
        gap: 12px;
        flex-shrink: 0;
    }

    .os-navbar .os-user-name {
        font-size: 0.75rem;
        font-weight: 600;
        color: #555d69;
        max-width: 130px;
        overflow: hidden;
        text-overflow: ellipsis;
        white-space: nowrap;
    }

    .os-navbar .os-logout-btn {
        border-radius: 7px;
        padding: 10px 17px;
        white-space: nowrap;
        font-size: 0.7rem;
        font-weight: 600;
    }

    .os-navbar .navbar-toggler {
        border: 1px solid #e5e7eb;
        border-radius: 8px;
    }

    @media (max-width: 991.98px) {
        .os-navbar .navbar-collapse {
            padding-top: 16px;
            padding-bottom: 12px;
        }

        .os-navbar .nav-link {
            padding: 12px 8px !important;
        }

        .os-navbar .dropdown-menu {
            border: 0;
            box-shadow: none;
            background: #f7f8fa;
            margin-bottom: 8px;
        }

        .os-navbar .os-account {
            border-top: 1px solid #edf0f3;
            padding-top: 16px;
            margin-top: 12px;
            justify-content: space-between;
        }
    }
</style>

<nav class="navbar navbar-expand-lg os-navbar">

    <div class="container-fluid px-3 px-lg-4">

        <%-- HOME URL BASED ON ROLE --%>

        <c:choose>
            <c:when test="${sessionScope.loggedInUser.role eq 'MANAGER'}">
                <c:set var="homeUrl"
                       value="${pageContext.request.contextPath}/manager/dashboard" />
            </c:when>

            <c:when test="${sessionScope.loggedInUser.role eq 'ADMIN'}">
                <c:set var="homeUrl"
                       value="${pageContext.request.contextPath}/admin/dashboard" />
            </c:when>

            <c:when test="${sessionScope.loggedInUser.role eq 'DELIVERY'}">
                <c:set var="homeUrl"
                       value="${pageContext.request.contextPath}/delivery/dashboard" />
            </c:when>

            <c:otherwise>
                <c:set var="homeUrl"
                       value="${pageContext.request.contextPath}/products" />
            </c:otherwise>
        </c:choose>

        <%-- BRAND --%>

        <a class="navbar-brand me-4" href="${homeUrl}">
            ONLINESTORE
        </a>

        <%-- MOBILE MENU BUTTON --%>

        <button class="navbar-toggler"
                type="button"
                data-bs-toggle="collapse"
                data-bs-target="#onlineStoreNavbar"
                aria-controls="onlineStoreNavbar"
                aria-expanded="false"
                aria-label="Toggle navigation">

            <span class="navbar-toggler-icon"></span>

        </button>

        <div class="collapse navbar-collapse"
             id="onlineStoreNavbar">

            <ul class="navbar-nav align-items-lg-center gap-lg-2 me-lg-auto">

                <%-- ==========================
                     MANAGER NAVIGATION
                ========================== --%>

                <c:if test="${sessionScope.loggedInUser.role eq 'MANAGER'}">

                    <li class="nav-item">
                        <a class="nav-link"
                           href="${pageContext.request.contextPath}/manager/dashboard">
                            Dashboard
                        </a>
                    </li>

                    <li class="nav-item dropdown">

                        <a class="nav-link dropdown-toggle"
                           href="#"
                           id="managerStoreMenu"
                           role="button"
                           data-bs-toggle="dropdown"
                           aria-expanded="false">
                            Store Management
                        </a>

                        <ul class="dropdown-menu"
                            aria-labelledby="managerStoreMenu">

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/admin/products">
                                    Products
                                </a>
                            </li>

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/admin/inventory">
                                    Inventory
                                </a>
                            </li>

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/admin/orders">
                                    Orders
                                </a>
                            </li>

                        </ul>

                    </li>

                    <li class="nav-item dropdown">

                        <a class="nav-link dropdown-toggle"
                           href="#"
                           id="managerAdminMenu"
                           role="button"
                           data-bs-toggle="dropdown"
                           aria-expanded="false">
                            Administration
                        </a>

                        <ul class="dropdown-menu"
                            aria-labelledby="managerAdminMenu">

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/manager/admins">
                                    Admin Management
                                </a>
                            </li>

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/admin/dashboard">
                                    Admin Dashboard
                                </a>
                            </li>

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/admin/users">
                                    User Management
                                </a>
                            </li>

                        </ul>

                    </li>

                </c:if>

                <%-- ==========================
                     ADMIN NAVIGATION
                ========================== --%>

                <c:if test="${sessionScope.loggedInUser.role eq 'ADMIN'}">

                    <li class="nav-item">
                        <a class="nav-link"
                           href="${pageContext.request.contextPath}/admin/dashboard">
                            Dashboard
                        </a>
                    </li>

                    <li class="nav-item dropdown">

                        <a class="nav-link dropdown-toggle"
                           href="#"
                           id="adminManagementMenu"
                           role="button"
                           data-bs-toggle="dropdown"
                           aria-expanded="false">
                            Store Management
                        </a>

                        <ul class="dropdown-menu"
                            aria-labelledby="adminManagementMenu">

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/admin/users">
                                    User Management
                                </a>
                            </li>

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/admin/products">
                                    Products
                                </a>
                            </li>

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/admin/inventory">
                                    Inventory
                                </a>
                            </li>

                            <li>
                                <a class="dropdown-item"
                                   href="${pageContext.request.contextPath}/admin/orders">
                                    Orders
                                </a>
                            </li>

                        </ul>

                    </li>

                </c:if>

                <%-- ==========================
                     CUSTOMER NAVIGATION
                ========================== --%>

                <c:if test="${sessionScope.loggedInUser.role eq 'CUSTOMER'}">

                    <li class="nav-item">
                        <a class="nav-link"
                           href="${pageContext.request.contextPath}/products">
                            Products
                        </a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link"
                           href="${pageContext.request.contextPath}/cart">
                            Shopping Cart
                        </a>
                    </li>

                    <li class="nav-item">
                        <a class="nav-link"
                           href="${pageContext.request.contextPath}/orders">
                            My Orders
                        </a>
                    </li>

                </c:if>

                <%-- ==========================
                     DELIVERY NAVIGATION
                ========================== --%>

                <c:if test="${sessionScope.loggedInUser.role eq 'DELIVERY'}">

                    <li class="nav-item">
                        <a class="nav-link"
                           href="${pageContext.request.contextPath}/delivery/dashboard">
                            Delivery Dashboard
                        </a>
                    </li>

                </c:if>

                <%-- ==========================
                     GUEST NAVIGATION
                ========================== --%>

                <c:if test="${empty sessionScope.loggedInUser}">

                    <li class="nav-item">
                        <a class="nav-link"
                           href="${pageContext.request.contextPath}/products">
                            Products
                        </a>
                    </li>

                </c:if>

            </ul>

            <%-- ==========================
                 USER ACCOUNT
            ========================== --%>

            <div class="os-account">

                <c:choose>

                    <c:when test="${not empty sessionScope.loggedInUser}">

                        <span class="os-user-name"
                              title="<c:out value='${sessionScope.loggedInUser.username}' />">
                            <c:out value="${sessionScope.loggedInUser.username}" />
                        </span>

                        <form action="${pageContext.request.contextPath}/logout"
                              method="post"
                              class="m-0">

                            <button type="submit"
                                    class="btn btn-outline-dark btn-sm os-logout-btn">
                                Logout
                            </button>

                        </form>

                    </c:when>

                    <c:otherwise>

                        <a href="${pageContext.request.contextPath}/login"
                           class="btn btn-outline-dark btn-sm os-logout-btn">
                            Login
                        </a>

                        <a href="${pageContext.request.contextPath}/register"
                           class="btn btn-dark btn-sm os-logout-btn">
                            Register
                        </a>

                    </c:otherwise>

                </c:choose>

            </div>

        </div>

    </div>

</nav>

<%-- BOOTSTRAP JAVASCRIPT --%>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>
