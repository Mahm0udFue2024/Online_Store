<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<%-- ========================================== --%>
<%-- ONLINESTORE - SHARED HEADER --%>
<%-- ========================================== --%>

<nav class="navbar navbar-expand-lg os-navbar bg-white border-bottom">

    <div class="container-fluid px-4 px-lg-5">

        <%-- STORE BRAND AND HOME URL --%>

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

        <a class="navbar-brand fw-semibold me-4"
           href="${homeUrl}">
            OnlineStore
        </a>


        <%-- RESPONSIVE NAVIGATION TOGGLER --%>

        <button class="navbar-toggler"
                type="button"
                data-bs-toggle="collapse"
                data-bs-target="#onlineStoreNavbar"
                aria-controls="onlineStoreNavbar"
                aria-expanded="false"
                aria-label="Toggle navigation">

            <span class="navbar-toggler-icon"></span>

        </button>


        <%-- NAVIGATION CONTENT --%>

        <div class="collapse navbar-collapse"
             id="onlineStoreNavbar">

            <div class="navbar-nav d-flex flex-column flex-lg-row align-items-lg-center gap-lg-3 mx-lg-auto">

                <%-- MANAGER NAVIGATION --%>

                <c:if test="${sessionScope.loggedInUser.role eq 'MANAGER'}">

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/manager/dashboard">
                        Dashboard
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/manager/admins">
                        Admin Management
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/dashboard">
                        Admin Dashboard
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/users">
                        User Management
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/products">
                        Products
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/inventory">
                        Inventory
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/orders">
                        Orders
                    </a>

                </c:if>


                <%-- ADMIN NAVIGATION --%>

                <c:if test="${sessionScope.loggedInUser.role eq 'ADMIN'}">

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/dashboard">
                        Dashboard
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/users">
                        User Management
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/products">
                        Products
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/inventory">
                        Inventory
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/admin/orders">
                        Orders
                    </a>

                </c:if>


                <%-- CUSTOMER NAVIGATION --%>

                <c:if test="${sessionScope.loggedInUser.role eq 'CUSTOMER'}">

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/products">
                        Products
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/cart">
                        Shopping Cart
                    </a>

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/orders">
                        My Orders
                    </a>

                </c:if>


                <%-- DELIVERY NAVIGATION --%>

                <c:if test="${sessionScope.loggedInUser.role eq 'DELIVERY'}">

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/delivery/dashboard">
                        Delivery Dashboard
                    </a>

                </c:if>


                <%-- GUEST NAVIGATION --%>

                <c:if test="${empty sessionScope.loggedInUser}">

                    <a class="nav-link"
                       href="${pageContext.request.contextPath}/products">
                        Products
                    </a>

                </c:if>

            </div>


            <%-- USER ACCOUNT ACTIONS --%>

            <div class="d-flex flex-wrap align-items-center gap-3 mt-3 mt-lg-0 ms-lg-auto">

                <c:choose>

                    <%-- LOGGED IN USER --%>

                    <c:when test="${not empty sessionScope.loggedInUser}">

                        <span class="text-muted small">

                            <c:out value="${sessionScope.loggedInUser.username}" />

                        </span>

                        <form action="${pageContext.request.contextPath}/logout"
                              method="post"
                              class="m-0">

                            <button type="submit"
                                    class="btn btn-outline-dark btn-sm">
                                Logout
                            </button>

                        </form>

                    </c:when>


                    <%-- GUEST --%>

                    <c:otherwise>

                        <a href="${pageContext.request.contextPath}/login"
                           class="btn btn-outline-dark btn-sm">
                            Login
                        </a>

                        <a href="${pageContext.request.contextPath}/register"
                           class="btn btn-dark btn-sm">
                            Register
                        </a>

                    </c:otherwise>

                </c:choose>

            </div>

        </div>

    </div>

</nav>

<%-- BOOTSTRAP JAVASCRIPT FOR MOBILE NAVIGATION --%>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>