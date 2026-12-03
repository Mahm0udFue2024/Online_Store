<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html lang="en">

<head>
    <meta charset="UTF-8">

    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>
        <c:choose>
            <c:when test="${showRegister}">Register | OnlineStore</c:when>
            <c:otherwise>Login | OnlineStore</c:otherwise>
        </c:choose>
    </title>

    <%-- Bootswatch Lux --%>
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <%-- Shared CSS --%>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">
</head>

<body>

<main class="auth-container">

    <div class="auth-card">

        <%-- Brand --%>
        <h2 class="brand-title">OnlineStore</h2>

        <p class="brand-subtitle">
            Welcome to your shopping experience
        </p>

        <%-- Login / Register Navigation --%>
        <div class="auth-tabs">

            <a href="${pageContext.request.contextPath}/login"
               class="btn ${showRegister ? 'btn-outline-dark' : 'btn-dark'}">
                Login
            </a>

            <a href="${pageContext.request.contextPath}/register"
               class="btn ${showRegister ? 'btn-dark' : 'btn-outline-dark'}">
                Register
            </a>

        </div>

        <%-- Error Message --%>
        <c:if test="${not empty error}">
            <div class="alert alert-danger" role="alert">
                <c:out value="${error}" />
            </div>
        </c:if>

        <%-- Registration Success --%>
        <c:if test="${param.registered eq '1'}">
            <div class="alert alert-success" role="status">
                Registration successful! Please log in to continue.
            </div>
        </c:if>

        <%-- =============================== --%>
        <%-- LOGIN FORM --%>
        <%-- =============================== --%>

        <c:if test="${not showRegister}">

            <h4 class="mb-4 text-center">
                Sign In
            </h4>

            <form action="${pageContext.request.contextPath}/login"
                  method="post">

                <%-- Username or Email --%>
                <div class="mb-3">

                    <label for="identifier" class="form-label">
                        Username or Email
                    </label>

                    <input type="text"
                           class="form-control"
                           id="identifier"
                           name="identifier"
                           placeholder="Enter username or email"
                           maxlength="255"
                           autocomplete="username"
                           required>

                </div>

                <%-- Password --%>
                <div class="mb-4">

                    <label for="loginPassword" class="form-label">
                        Password
                    </label>

                    <input type="password"
                           class="form-control"
                           id="loginPassword"
                           name="password"
                           placeholder="Enter your password"
                           autocomplete="current-password"
                           required>

                </div>

                <button type="submit"
                        class="btn btn-dark w-100">
                    Login
                </button>

            </form>

            <p class="text-center mt-4 mb-0">

                Don't have an account?

                <a href="${pageContext.request.contextPath}/register">
                    Create Account
                </a>

            </p>

        </c:if>

        <%-- =============================== --%>
        <%-- REGISTRATION FORM --%>
        <%-- =============================== --%>

        <c:if test="${showRegister}">

            <h4 class="mb-4 text-center">
                Create Account
            </h4>

            <form action="${pageContext.request.contextPath}/register"
                  method="post">

                <%-- Username --%>
                <div class="mb-3">

                    <label for="username" class="form-label">
                        Username
                    </label>

                    <input type="text"
                           class="form-control"
                           id="username"
                           name="username"
                           minlength="3"
                           maxlength="50"
                           value="${fn:escapeXml(username)}"
                           autocomplete="username"
                           required>

                </div>

                <%-- Email --%>
                <div class="mb-3">

                    <label for="email" class="form-label">
                        Email
                    </label>

                    <input type="email"
                           class="form-control"
                           id="email"
                           name="email"
                           maxlength="255"
                           value="${fn:escapeXml(email)}"
                           autocomplete="email"
                           required>

                </div>

                <%-- Phone --%>
                <div class="mb-3">

                    <label for="phone" class="form-label">
                        Phone (Optional)
                    </label>

                    <input type="tel"
                           class="form-control"
                           id="phone"
                           name="phone"
                           maxlength="20"
                           value="${fn:escapeXml(phone)}"
                           autocomplete="tel">

                </div>

                <%-- Address --%>
                <div class="mb-3">

                    <label for="address" class="form-label">
                        Address (Optional)
                    </label>

                    <textarea class="form-control"
                              id="address"
                              name="address"
                              rows="2"
                              maxlength="500"
                              autocomplete="street-address"><c:out value="${address}" /></textarea>

                </div>

                <%-- Password --%>
                <div class="mb-3">

                    <label for="registerPassword" class="form-label">
                        Password
                    </label>

                    <input type="password"
                           class="form-control"
                           id="registerPassword"
                           name="password"
                           minlength="8"
                           maxlength="255"
                           autocomplete="new-password"
                           required>

                </div>

                <%-- Confirm Password --%>
                <div class="mb-4">

                    <label for="confirmPassword" class="form-label">
                        Confirm Password
                    </label>

                    <input type="password"
                           class="form-control"
                           id="confirmPassword"
                           name="confirmPassword"
                           minlength="8"
                           maxlength="255"
                           autocomplete="new-password"
                           required>

                </div>

                <button type="submit"
                        class="btn btn-dark w-100">
                    Create Account
                </button>

            </form>

            <p class="text-center mt-4 mb-0">

                Already have an account?

                <a href="${pageContext.request.contextPath}/login">
                    Sign In
                </a>

            </p>

        </c:if>

        <%-- Footer --%>
        <div class="auth-footer">
            &copy; 2026 OnlineStore. All rights reserved.
        </div>

    </div>

</main>

</body>
</html>