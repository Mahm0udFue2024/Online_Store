<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<style>

    /* AIRBNB INSPIRED FOOTER */

    .store-footer {
        background: #f7f7f7;
        border-top: 1px solid #dddddd;
        color: #222222;
        margin-top: 64px;
    }

    .store-footer-container {
        max-width: 1440px;
        margin: 0 auto;
        padding: 48px 40px 0;
    }

    /* FOOTER GRID */

    .store-footer-grid {
        display: grid;
        grid-template-columns: 1.3fr 1fr 1fr;
        gap: 48px;
        padding-bottom: 40px;
    }

    /* BRAND */

    .store-footer-brand {
        display: inline-flex;
        align-items: center;
        gap: 10px;
        color: #ff385c;
        font-size: 24px;
        font-weight: 700;
        letter-spacing: -1px;
        margin-bottom: 16px;
    }

    .store-footer-brand svg {
        width: 28px;
        height: 28px;
    }

    .store-footer-description {
        max-width: 320px;
        color: #6a6a6a;
        font-size: 14px;
        line-height: 1.7;
    }

    /* FOOTER SECTIONS */

    .store-footer-heading {
        color: #222222;
        font-size: 15px;
        font-weight: 600;
        margin-bottom: 20px;
        text-transform: none;
        letter-spacing: 0;
    }

    .store-footer-links {
        list-style: none;
        margin: 0;
        padding: 0;
    }

    .store-footer-links li {
        margin-bottom: 14px;
    }

    .store-footer-links a {
        color: #222222;
        font-size: 14px;
        font-weight: 400;
        text-decoration: none;
    }

    .store-footer-links a:hover {
        color: #222222;
        text-decoration: underline;
    }

    /* BOTTOM BAR */

    .store-footer-bottom {
        display: flex;
        align-items: center;
        justify-content: space-between;
        flex-wrap: wrap;
        gap: 20px;
        padding: 24px 0;
        border-top: 1px solid #dddddd;
        font-size: 13px;
        color: #6a6a6a;
    }

    .store-footer-bottom p {
        margin: 0;
    }

    .store-footer-meta {
        display: flex;
        align-items: center;
        gap: 24px;
        flex-wrap: wrap;
    }

    .store-footer-language {
        display: flex;
        align-items: center;
        gap: 8px;
        color: #222222;
        font-weight: 500;
    }

    /* RESPONSIVE DESIGN */

    @media (max-width: 991px) {

        .store-footer-container {
            padding: 40px 24px 0;
        }

        .store-footer-grid {
            gap: 32px;
        }

    }

    @media (max-width: 743px) {

        .store-footer {
            margin-top: 40px;
        }

        .store-footer-container {
            padding: 32px 20px 0;
        }

        .store-footer-grid {
            grid-template-columns: 1fr;
            gap: 24px;
            padding-bottom: 24px;
        }

        .store-footer-column {
            padding-bottom: 16px;
            border-bottom: 1px solid #dddddd;
        }

        .store-footer-column:last-child {
            border-bottom: none;
        }

        .store-footer-bottom {
            flex-direction: column;
            align-items: flex-start;
        }

    }

</style>


<footer class="store-footer">

    <div class="store-footer-container">

        <div class="store-footer-grid">

            <%-- BRAND INFORMATION --%>

            <div class="store-footer-column">

                <div class="store-footer-brand">

                    <svg viewBox="0 0 24 24"
                         fill="none"
                         stroke="currentColor"
                         stroke-width="1.8"
                         stroke-linecap="round"
                         stroke-linejoin="round"
                         aria-hidden="true">

                        <path d="M4 7h16l1 14H3L4 7Z"/>
                        <path d="M8 9V6a4 4 0 0 1 8 0v3"/>

                    </svg>

                    onlinestore

                </div>

                <p class="store-footer-description">

                    <c:choose>

                        <c:when test="${sessionScope.loggedInUser.role eq 'MANAGER'}">
                            Manage your team and oversee store
                            operations from one central workspace.
                        </c:when>

                        <c:when test="${sessionScope.loggedInUser.role eq 'ADMIN'}">
                            Manage products, inventory, users
                            and orders efficiently.
                        </c:when>

                        <c:when test="${sessionScope.loggedInUser.role eq 'DELIVERY'}">
                            Manage assigned deliveries and keep
                            customers connected with their orders.
                        </c:when>

                        <c:when test="${empty sessionScope.loggedInUser or sessionScope.loggedInUser.role eq 'CUSTOMER'}">
                            Discover products you'll love.
                            A simple and convenient online shopping
                            experience, designed around you.
                        </c:when>

                        <c:otherwise>
                            Welcome to OnlineStore.
                        </c:otherwise>

                    </c:choose>

                </p>

            </div>


            <%-- ROLE BASED NAVIGATION --%>

            <div class="store-footer-column">

                <h3 class="store-footer-heading">

                    <c:choose>

                        <c:when test="${sessionScope.loggedInUser.role eq 'MANAGER'}">
                            Management
                        </c:when>

                        <c:when test="${sessionScope.loggedInUser.role eq 'ADMIN'}">
                            Store Management
                        </c:when>

                        <c:when test="${sessionScope.loggedInUser.role eq 'DELIVERY'}">
                            Delivery Operations
                        </c:when>

                        <c:otherwise>
                            Explore
                        </c:otherwise>

                    </c:choose>

                </h3>

                <ul class="store-footer-links">

                    <c:choose>

                        <%-- CUSTOMER LINKS --%>

                        <c:when test="${sessionScope.loggedInUser.role eq 'CUSTOMER'}">

                            <li>
                                <a href="${pageContext.request.contextPath}/products">
                                    All Products
                                </a>
                            </li>

                            <li>
                                <a href="${pageContext.request.contextPath}/cart">
                                    Shopping Cart
                                </a>
                            </li>

                            <li>
                                <a href="${pageContext.request.contextPath}/orders">
                                    My Orders
                                </a>
                            </li>

                        </c:when>


                        <%-- ADMIN LINKS --%>

                        <c:when test="${sessionScope.loggedInUser.role eq 'ADMIN'}">

                            <li>
                                <a href="${pageContext.request.contextPath}/admin/products">
                                    Product Management
                                </a>
                            </li>

                            <li>
                                <a href="${pageContext.request.contextPath}/admin/inventory">
                                    Inventory Management
                                </a>
                            </li>

                            <li>
                                <a href="${pageContext.request.contextPath}/admin/orders">
                                    Order Management
                                </a>
                            </li>

                            <li>
                                <a href="${pageContext.request.contextPath}/admin/users">
                                    User Management
                                </a>
                            </li>

                        </c:when>


                        <%-- MANAGER LINKS --%>

                        <c:when test="${sessionScope.loggedInUser.role eq 'MANAGER'}">

                            <li>
                                <a href="${pageContext.request.contextPath}/manager/admins">
                                    Admin Management
                                </a>
                            </li>

                            <li>
                                <a href="${pageContext.request.contextPath}/admin/products">
                                    Product Management
                                </a>
                            </li>

                            <li>
                                <a href="${pageContext.request.contextPath}/admin/inventory">
                                    Inventory Management
                                </a>
                            </li>

                            <li>
                                <a href="${pageContext.request.contextPath}/admin/orders">
                                    Order Management
                                </a>
                            </li>

                        </c:when>


                        <%-- DELIVERY LINKS --%>

                        <c:when test="${sessionScope.loggedInUser.role eq 'DELIVERY'}">

                            <li>
                                <a href="${pageContext.request.contextPath}/delivery/dashboard">
                                    Assigned Deliveries
                                </a>
                            </li>

                        </c:when>


                        <%-- GUEST LINKS --%>

                        <c:when test="${empty sessionScope.loggedInUser}">

                            <li>
                                <a href="${pageContext.request.contextPath}/products">
                                    All Products
                                </a>
                            </li>

                        </c:when>

                    </c:choose>

                </ul>

            </div>


            <%-- ACCOUNT LINKS --%>

            <div class="store-footer-column">

                <h3 class="store-footer-heading">
                    Your Account
                </h3>

                <ul class="store-footer-links">

                    <c:choose>

                        <%-- GUEST ACCOUNT --%>

                        <c:when test="${empty sessionScope.loggedInUser}">

                            <li>
                                <a href="${pageContext.request.contextPath}/login">
                                    Log in
                                </a>
                            </li>

                            <li>
                                <a href="${pageContext.request.contextPath}/register">
                                    Create an Account
                                </a>
                            </li>

                        </c:when>


                        <%-- MANAGER ACCOUNT --%>

                        <c:when test="${sessionScope.loggedInUser.role eq 'MANAGER'}">

                            <li>
                                <a href="${pageContext.request.contextPath}/manager/dashboard">
                                    Manager Dashboard
                                </a>
                            </li>

                        </c:when>


                        <%-- ADMIN ACCOUNT --%>

                        <c:when test="${sessionScope.loggedInUser.role eq 'ADMIN'}">

                            <li>
                                <a href="${pageContext.request.contextPath}/admin/dashboard">
                                    Admin Dashboard
                                </a>
                            </li>

                        </c:when>


                        <%-- DELIVERY ACCOUNT --%>

                        <c:when test="${sessionScope.loggedInUser.role eq 'DELIVERY'}">

                            <li>
                                <a href="${pageContext.request.contextPath}/delivery/dashboard">
                                    Delivery Dashboard
                                </a>
                            </li>

                        </c:when>


                        <%-- CUSTOMER ACCOUNT --%>

                        <c:when test="${sessionScope.loggedInUser.role eq 'CUSTOMER'}">

                            <li>
                                <a href="${pageContext.request.contextPath}/orders">
                                    Order History
                                </a>
                            </li>

                        </c:when>

                    </c:choose>

                </ul>

            </div>

        </div>


        <%-- COPYRIGHT BAR --%>

        <div class="store-footer-bottom">

            <p>
                &copy; 2026 OnlineStore. All rights reserved.
            </p>

            <div class="store-footer-meta">

                <span class="store-footer-language">

                    <svg width="18"
                         height="18"
                         viewBox="0 0 24 24"
                         fill="none"
                         stroke="currentColor"
                         stroke-width="1.5"
                         aria-hidden="true">

                        <circle cx="12" cy="12" r="9"/>
                        <ellipse cx="12" cy="12" rx="4" ry="9"/>
                        <path d="M3 12h18"/>

                    </svg>

                    English

                </span>

            </div>

        </div>

    </div>

</footer>