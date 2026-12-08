<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<style>

    /* AIRBNB INSPIRED NAVIGATION */

    .store-header {
        position: sticky;
        top: 0;
        z-index: 1030;
        background: #ffffff;
        border-bottom: 1px solid #dddddd;
    }

    .store-header-inner {
        max-width: 1440px;
        min-height: 80px;
        margin: 0 auto;
        padding: 12px 40px;
    }

    /* BRAND */

    .store-brand {
        display: inline-flex;
        align-items: center;
        gap: 10px;
        color: #ff385c;
        font-size: 25px;
        font-weight: 700;
        letter-spacing: -1.3px;
        text-decoration: none;
        white-space: nowrap;
    }

    .store-brand:hover {
        color: #e00b41;
    }

    .store-brand svg {
        width: 32px;
        height: 32px;
        flex-shrink: 0;
    }

    /* NAVIGATION LINKS */

    .store-navigation {
        gap: 8px;
    }

    .store-header .store-nav-link {
        display: flex;
        align-items: center;
        gap: 8px;
        padding: 12px 18px;
        border-radius: 999px;
        font-size: 14px;
        font-weight: 500;
        letter-spacing: 0;
        text-transform: none;
        color: #222222;
        white-space: nowrap;
        text-decoration: none;
        transition: background .2s ease;
    }

    .store-header .store-nav-link:hover {
        color: #222222;
        background: #f7f7f7;
    }

    .store-nav-link svg {
        width: 19px;
        height: 19px;
        flex-shrink: 0;
    }

    /* ACCOUNT */

    .store-account {
        display: flex;
        align-items: center;
        gap: 12px;
    }

    .store-account-trigger {
        display: flex;
        align-items: center;
        gap: 12px;
        min-height: 48px;
        padding: 7px 9px 7px 16px;
        background: #ffffff;
        color: #222222;
        border: 1px solid #dddddd;
        border-radius: 999px;
        cursor: pointer;
        transition: box-shadow .2s ease;
    }

    .store-account-trigger:hover {
        box-shadow: 0 2px 6px rgba(0,0,0,.10);
    }

    .store-account-avatar {
        display: grid;
        place-items: center;
        width: 34px;
        height: 34px;
        border-radius: 50%;
        background: #6a6a6a;
        color: #ffffff;
    }

    .store-account-avatar svg {
        width: 20px;
        height: 20px;
    }

    /* ACCOUNT DROPDOWN */

    .store-header .dropdown-menu {
        min-width: 240px;
        padding: 8px;
        background: #ffffff;
        border: 1px solid #ebebeb;
        border-radius: 14px;
        box-shadow: 0 2px 6px rgba(0,0,0,.04),
                    0 4px 8px rgba(0,0,0,.10);
    }

    .store-header .dropdown-item {
        padding: 13px 16px;
        font-size: 14px;
        font-weight: 500;
        text-transform: none;
        letter-spacing: 0;
        border-radius: 8px;
        color: #222222;
    }

    .store-header .dropdown-item:hover {
        background: #f7f7f7;
        color: #222222;
    }

    .store-user-information {
        padding: 12px 16px;
        border-bottom: 1px solid #ebebeb;
        margin-bottom: 6px;
    }

    .store-user-name {
        color: #222222;
        font-size: 15px;
        font-weight: 600;
        overflow-wrap: anywhere;
    }

    .store-user-role {
        color: #6a6a6a;
        font-size: 12px;
        margin-top: 4px;
    }

    /* GUEST BUTTON */

    .store-register {
        display: inline-flex;
        align-items: center;
        justify-content: center;
        min-height: 44px;
        padding: 12px 22px;
        background: #ff385c;
        color: #ffffff;
        border-radius: 999px;
        font-size: 14px;
        font-weight: 600;
        text-decoration: none;
    }

    .store-register:hover {
        background: #e00b41;
        color: #ffffff;
    }

    /* MOBILE NAVIGATION */

    .store-header .navbar-toggler {
        padding: 10px;
        border: 1px solid #dddddd;
        border-radius: 10px;
        box-shadow: none;
    }

    @media (max-width: 991.98px) {

        .store-header-inner {
            min-height: 72px;
            padding: 12px 20px;
        }

        .store-brand {
            font-size: 22px;
        }

        .store-header .navbar-collapse {
            padding-top: 20px;
            padding-bottom: 12px;
        }

        .store-navigation {
            gap: 4px;
        }

        .store-account {
            margin-top: 16px;
            padding-top: 16px;
            border-top: 1px solid #ebebeb;
            flex-wrap: wrap;
        }

        .store-header .dropdown-menu {
            max-width: 100%;
            box-shadow: none;
        }
    }

    @media (prefers-reduced-motion: reduce) {

        .store-header * {
            transition: none;
        }
    }

</style>


<%-- HOME URL BASED ON USER ROLE --%>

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


<header class="store-header">

    <nav class="navbar navbar-expand-lg p-0">

        <div class="container-fluid store-header-inner">

            <%-- BRAND --%>

            <a class="store-brand" href="${homeUrl}">

                <svg xmlns="http://www.w3.org/2000/svg"
                     viewBox="0 0 24 24"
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

            </a>


            <%-- MOBILE MENU --%>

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

                <ul class="navbar-nav mx-lg-auto
                           align-items-lg-center store-navigation">


                    <%-- CUSTOMER & GUEST NAVIGATION --%>

                    <c:if test="${empty sessionScope.loggedInUser
                                  or sessionScope.loggedInUser.role eq 'CUSTOMER'}">

                        <li class="nav-item">

                            <a class="store-nav-link"
                               href="${pageContext.request.contextPath}/products">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.6"
                                     aria-hidden="true">

                                    <rect x="3" y="3"
                                          width="7" height="7" rx="1"/>

                                    <rect x="14" y="3"
                                          width="7" height="7" rx="1"/>

                                    <rect x="3" y="14"
                                          width="7" height="7" rx="1"/>

                                    <rect x="14" y="14"
                                          width="7" height="7" rx="1"/>

                                </svg>

                                Explore Products

                            </a>

                        </li>

                    </c:if>


                    <c:if test="${sessionScope.loggedInUser.role eq 'CUSTOMER'}">

                        <li class="nav-item">

                            <a class="store-nav-link"
                               href="${pageContext.request.contextPath}/cart">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.7"
                                     stroke-linecap="round"
                                     stroke-linejoin="round"
                                     aria-hidden="true">

                                    <path d="M3 3h2l3 12h11l3-9H6"/>

                                    <circle cx="9" cy="20" r="1"/>

                                    <circle cx="19" cy="20" r="1"/>

                                </svg>

                                Shopping Cart

                            </a>

                        </li>

                        <li class="nav-item">

                            <a class="store-nav-link"
                               href="${pageContext.request.contextPath}/orders">

                                <svg viewBox="0 0 24 24"
                                     fill="none"
                                     stroke="currentColor"
                                     stroke-width="1.7"
                                     stroke-linejoin="round"
                                     aria-hidden="true">

                                    <rect x="4" y="6"
                                          width="16" height="15" rx="2"/>

                                    <path d="M9 6V3h6v3M8 12h8M8 16h6"/>

                                </svg>

                                My Orders

                            </a>

                        </li>

                    </c:if>


                    <%-- ADMIN NAVIGATION --%>

                    <c:if test="${sessionScope.loggedInUser.role eq 'ADMIN'}">

                        <li class="nav-item">

                            <a class="store-nav-link"
                               href="${pageContext.request.contextPath}/admin/dashboard">

                                Dashboard

                            </a>

                        </li>

                        <li class="nav-item dropdown">

                            <a class="store-nav-link dropdown-toggle"
                               href="#"
                               role="button"
                               data-bs-toggle="dropdown"
                               aria-expanded="false">

                                Store Management

                            </a>

                            <ul class="dropdown-menu">

                                <li>
                                    <a class="dropdown-item"
                                       href="${pageContext.request.contextPath}/admin/products">
                                        Products
                                    </a>

<a class="dropdown-item"
                                       href="${pageContext.request.contextPath}/admin/categories">
                                        Categories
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

                                <li>
                                    <a class="dropdown-item"
                                       href="${pageContext.request.contextPath}/admin/users">
                                        User Management
                                    </a>
                                </li>

                            </ul>

                        </li>

                    </c:if>


                    <%-- MANAGER NAVIGATION --%>

                    <c:if test="${sessionScope.loggedInUser.role eq 'MANAGER'}">

                        <li class="nav-item">

                            <a class="store-nav-link"
                               href="${pageContext.request.contextPath}/manager/dashboard">

                                Dashboard

                            </a>

                        </li>

                        <li class="nav-item dropdown">

                            <a class="store-nav-link dropdown-toggle"
                               href="#"
                               role="button"
                               data-bs-toggle="dropdown"
                               aria-expanded="false">

                                Store Management

                            </a>

                            <ul class="dropdown-menu">

                                <li>
                                    <a class="dropdown-item"
                                       href="${pageContext.request.contextPath}/admin/products">
                                        Products
                                    </a>

<a class="dropdown-item"
                                       href="${pageContext.request.contextPath}/admin/categories">
                                        Categories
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

                            <a class="store-nav-link dropdown-toggle"
                               href="#"
                               role="button"
                               data-bs-toggle="dropdown"
                               aria-expanded="false">

                                Administration

                            </a>

                            <ul class="dropdown-menu">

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


                    <%-- DELIVERY NAVIGATION --%>

                    <c:if test="${sessionScope.loggedInUser.role eq 'DELIVERY'}">

                        <li class="nav-item">

                            <a class="store-nav-link"
                               href="${pageContext.request.contextPath}/delivery/dashboard">

                                Delivery Dashboard

                            </a>

                        </li>

                    </c:if>

                </ul>


                <%-- ACCOUNT AREA --%>

                <div class="store-account">

                    <c:choose>

                        <c:when test="${not empty sessionScope.loggedInUser}">

                            <div class="dropdown">

                                <button class="store-account-trigger"
                                        type="button"
                                        data-bs-toggle="dropdown"
                                        aria-expanded="false"
                                        aria-label="Account menu">

                                    <svg width="18"
                                         height="18"
                                         viewBox="0 0 24 24"
                                         fill="none"
                                         stroke="currentColor"
                                         stroke-width="2"
                                         stroke-linecap="round"
                                         aria-hidden="true">

                                        <path d="M4 6h16M4 12h16M4 18h16"/>

                                    </svg>

                                    <span class="store-account-avatar">

                                        <svg viewBox="0 0 24 24"
                                             fill="none"
                                             stroke="currentColor"
                                             stroke-width="1.8"
                                             stroke-linecap="round"
                                             aria-hidden="true">

                                            <circle cx="12" cy="8" r="4"/>

                                            <path d="M4 21v-2a8 8 0 0 1 16 0v2"/>

                                        </svg>

                                    </span>

                                </button>


                                <ul class="dropdown-menu dropdown-menu-end">

                                    <li class="store-user-information">

                                        <div class="store-user-name">

                                            <c:out value="${sessionScope.loggedInUser.username}" />

                                        </div>

                                        <div class="store-user-role">

                                            <c:out value="${sessionScope.loggedInUser.role}" />

                                            Account

                                        </div>

                                    </li>

                                    <c:if test="${sessionScope.loggedInUser.role eq 'CUSTOMER'}">

                                        <li>

                                            <a class="dropdown-item"
                                               href="${pageContext.request.contextPath}/orders">

                                                My Orders

                                            </a>

                                        </li>

                                        <li>

                                            <a class="dropdown-item"
                                               href="${pageContext.request.contextPath}/cart">

                                                Shopping Cart

                                            </a>

                                        </li>

                                    </c:if>

                                    <li>

                                        <a class="dropdown-item"
                                           href="${homeUrl}">

                                            Home

                                        </a>

                                    </li>

                                    <li>
                                        <hr class="dropdown-divider">
                                    </li>

                                    <li>

                                        <form action="${pageContext.request.contextPath}/logout"
                                              method="post"
                                              class="m-0">

                                            <button type="submit"
                                                    class="dropdown-item">

                                                Log out

                                            </button>

                                        </form>

                                    </li>

                                </ul>

                            </div>

                        </c:when>

                        <c:otherwise>

                            <a href="${pageContext.request.contextPath}/login"
                               class="store-nav-link">

                                Log in

                            </a>

                            <a href="${pageContext.request.contextPath}/register"
                               class="store-register">

                                Sign up

                            </a>

                        </c:otherwise>

                    </c:choose>

                </div>

            </div>

        </div>

    </nav>

</header>


<%-- BOOTSTRAP JAVASCRIPT --%>

<script src="https://cdn.jsdelivr.net/npm/bootstrap@5.3.3/dist/js/bootstrap.bundle.min.js"></script>