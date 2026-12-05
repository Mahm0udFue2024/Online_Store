<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>
<%@ taglib prefix="fn" uri="jakarta.tags.functions" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width, initial-scale=1.0">

    <title>
        <c:choose>
            <c:when test="${showRegister}">Register | OnlineStore</c:when>
            <c:otherwise>Login | OnlineStore</c:otherwise>
        </c:choose>
    </title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        /* AUTHENTICATION PAGE */

        .signin-page {
            min-height: 100vh;
            display: grid;
            grid-template-columns: 1fr 1fr;
            background: #ffffff;
        }

        /* LEFT SIDE */

        .signin-visual {
            position: sticky;
            top: 0;
            height: 100vh;
            padding: 24px;
        }

        .signin-image {
            position: relative;
            width: 100%;
            height: 100%;
            border-radius: 24px;
            overflow: hidden;
            background: #222222;
        }

        .signin-image img {
            width: 100%;
            height: 100%;
            object-fit: cover;
        }

        .signin-overlay {
            position: absolute;
            inset: 0;
            background: linear-gradient(
                180deg,
                rgba(0,0,0,.12),
                rgba(0,0,0,.75)
            );
        }

        .signin-visual-content {
            position: absolute;
            bottom: 0;
            left: 0;
            right: 0;
            padding: 48px;
            color: #ffffff;
        }

        .signin-visual-label {
            display: inline-block;
            padding: 8px 16px;
            border: 1px solid rgba(255,255,255,.5);
            border-radius: 999px;
            font-size: 12px;
            font-weight: 600;
            margin-bottom: 24px;
        }

        .signin-visual-content h2 {
            color: #ffffff;
            font-size: clamp(32px, 4vw, 56px);
            font-weight: 600;
            letter-spacing: -2px;
            line-height: 1.1;
            margin-bottom: 20px;
        }

        .signin-visual-content p {
            color: rgba(255,255,255,.85);
            font-size: 16px;
            line-height: 1.7;
            max-width: 420px;
        }

        /* RIGHT SIDE */

        .signin-content {
            display: flex;
            flex-direction: column;
            align-items: center;
            justify-content: center;
            padding: 48px 32px;
        }

        .signin-box {
            width: 100%;
            max-width: 440px;
        }

        /* BRAND */

        .signin-brand {
            display: inline-flex;
            align-items: center;
            gap: 10px;
            color: #ff385c;
            font-size: 26px;
            font-weight: 700;
            letter-spacing: -1.2px;
            margin-bottom: 40px;
        }

        .signin-brand svg {
            width: 32px;
            height: 32px;
        }

        /* HEADING */

        .signin-heading {
            font-size: 30px;
            font-weight: 600;
            color: #222222;
            letter-spacing: -1px;
            margin-bottom: 12px;
        }

        .signin-subtitle {
            color: #6a6a6a;
            font-size: 14px;
            line-height: 1.6;
            margin-bottom: 28px;
        }

        /* LOGIN & REGISTER TABS */

        .signin-tabs {
            display: grid;
            grid-template-columns: 1fr 1fr;
            gap: 5px;
            background: #f7f7f7;
            border: 1px solid #ebebeb;
            padding: 5px;
            border-radius: 999px;
            margin-bottom: 28px;
        }

        .signin-tab {
            text-align: center;
            padding: 12px;
            border-radius: 999px;
            color: #6a6a6a;
            font-size: 14px;
            font-weight: 500;
            text-decoration: none;
        }

        .signin-tab.active {
            background: #ffffff;
            color: #222222;
            font-weight: 600;
            box-shadow: 0 2px 6px rgba(0,0,0,.08);
        }

        /* FORM FIELDS */

        .signin-field {
            margin-bottom: 20px;
        }

        .signin-field label {
            display: block;
            font-size: 13px;
            font-weight: 600;
            color: #222222;
            margin-bottom: 8px;
        }

        .signin-field input,
        .signin-field textarea {
            width: 100%;
            min-height: 54px;
            padding: 14px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 14px;
        }

        .signin-field input:focus,
        .signin-field textarea:focus {
            outline: 1px solid #222222;
            border-color: #222222;
        }

        .signin-field input::placeholder,
        .signin-field textarea::placeholder {
            color: #929292;
        }

        .signin-field textarea {
            resize: vertical;
        }

        /* PASSWORD FIELD */

        .signin-password-wrapper {
            position: relative;
        }

        .signin-password-wrapper input {
            padding-right: 75px;
        }

        .signin-password-toggle {
            position: absolute;
            right: 14px;
            top: 50%;
            transform: translateY(-50%);
            background: transparent;
            border: none;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
        }

        .signin-password-toggle:hover {
            text-decoration: underline;
        }

        .signin-password-hint {
            color: #6a6a6a;
            font-size: 12px;
            margin-top: 8px;
        }

        /* PRIMARY BUTTON */

        .signin-submit {
            width: 100%;
            min-height: 54px;
            padding: 14px 24px;
            border: none;
            border-radius: 8px;
            background: #e00b41;
            color: #ffffff;
            font-size: 15px;
            font-weight: 600;
            cursor: pointer;
            transition: background .2s ease;
        }

        .signin-submit:hover {
            background: #c9143b;
        }

        /* SWITCH ACCOUNT */

        .signin-switch {
            text-align: center;
            color: #6a6a6a;
            font-size: 14px;
            margin-top: 24px;
        }

        .signin-switch a {
            color: #222222;
            font-weight: 600;
            text-decoration: underline;
        }

        /* FOOTER */

        .signin-footer {
            margin-top: 36px;
            padding-top: 24px;
            border-top: 1px solid #ebebeb;
            text-align: center;
            color: #6a6a6a;
            font-size: 12px;
        }

        /* RESPONSIVE DESIGN */

        @media (max-width: 991px) {

            .signin-page {
                grid-template-columns: 1fr;
            }

            .signin-visual {
                display: none;
            }

            .signin-content {
                min-height: 100vh;
                padding: 40px 24px;
            }
        }

        @media (max-width: 576px) {

            .signin-content {
                padding: 32px 20px;
            }

            .signin-heading {
                font-size: 26px;
            }

            .signin-brand {
                margin-bottom: 28px;
            }
        }

    </style>

</head>

<body>

<main class="signin-page">


    <%-- LEFT VISUAL SECTION --%>

    <section class="signin-visual">

        <div class="signin-image">

            <img src="${pageContext.request.contextPath}/images/products/wireless-headphones.jpg"
                 alt="Explore products at OnlineStore">

            <div class="signin-overlay"></div>

            <div class="signin-visual-content">

                <span class="signin-visual-label">
                    THE ONLINESTORE EXPERIENCE
                </span>

                <h2>
                    Find more.
                    <br>
                    Shop your way.
                </h2>

                <p>
                    Discover everyday essentials and products
                    you'll love, all in one place.
                </p>

            </div>

        </div>

    </section>


    <%-- RIGHT AUTHENTICATION SECTION --%>

    <section class="signin-content">

        <div class="signin-box">


            <%-- BRAND --%>

            <div class="signin-brand">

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


            <%-- PAGE HEADING --%>

            <c:choose>

                <c:when test="${showRegister}">

                    <h1 class="signin-heading">
                        Create your account
                    </h1>

                    <p class="signin-subtitle">
                        Join OnlineStore and start exploring
                        products you'll love.
                    </p>

                </c:when>

                <c:otherwise>

                    <h1 class="signin-heading">
                        Welcome back
                    </h1>

                    <p class="signin-subtitle">
                        Log in to continue your shopping experience.
                    </p>

                </c:otherwise>

            </c:choose>


            <%-- AUTHENTICATION TABS --%>

            <nav class="signin-tabs"
                 aria-label="Account access">

                <a href="${pageContext.request.contextPath}/login"
                   class="signin-tab ${showRegister ? '' : 'active'}">

                    Log in

                </a>

                <a href="${pageContext.request.contextPath}/register"
                   class="signin-tab ${showRegister ? 'active' : ''}">

                    Sign up

                </a>

            </nav>


            <%-- ERROR MESSAGE --%>

            <c:if test="${not empty error}">

                <div class="alert alert-danger" role="alert">

                    <c:out value="${error}" />

                </div>

            </c:if>


            <%-- SUCCESS MESSAGE --%>

            <c:if test="${param.registered eq '1'}">

                <div class="alert alert-success" role="status">

                    Registration successful!
                    Please log in to continue.

                </div>

            </c:if>


            <%-- LOGIN FORM --%>

            <c:if test="${not showRegister}">

                <form action="${pageContext.request.contextPath}/login"
                      method="post">


                    <div class="signin-field">

                        <label for="identifier">
                            Username or Email
                        </label>

                        <input type="text"
                               id="identifier"
                               name="identifier"
                               placeholder="Enter your username or email"
                               maxlength="255"
                               autocomplete="username"
                               required>

                    </div>


                    <div class="signin-field">

                        <label for="loginPassword">
                            Password
                        </label>

                        <div class="signin-password-wrapper">

                            <input type="password"
                                   id="loginPassword"
                                   name="password"
                                   placeholder="Enter your password"
                                   autocomplete="current-password"
                                   required>

                            <button type="button"
                                    class="signin-password-toggle"
                                    onclick="togglePassword('loginPassword', this)"
                                    aria-controls="loginPassword"
                                    aria-pressed="false">

                                Show

                            </button>

                        </div>

                    </div>


                    <button type="submit"
                            class="signin-submit">

                        Log in

                    </button>

                </form>


                <p class="signin-switch">

                    New to OnlineStore?

                    <a href="${pageContext.request.contextPath}/register">

                        Create an account

                    </a>

                </p>

            </c:if>


            <%-- REGISTRATION FORM --%>

            <c:if test="${showRegister}">

                <form action="${pageContext.request.contextPath}/register"
                      method="post">


                    <%-- USERNAME --%>

                    <div class="signin-field">

                        <label for="username">
                            Username
                        </label>

                        <input type="text"
                               id="username"
                               name="username"
                               minlength="3"
                               maxlength="50"
                               value="${fn:escapeXml(username)}"
                               placeholder="Choose your username"
                               autocomplete="username"
                               required>

                    </div>


                    <%-- EMAIL --%>

                    <div class="signin-field">

                        <label for="email">
                            Email Address
                        </label>

                        <input type="email"
                               id="email"
                               name="email"
                               maxlength="255"
                               value="${fn:escapeXml(email)}"
                               placeholder="Enter your email address"
                               autocomplete="email"
                               required>

                    </div>


                    <%-- PHONE --%>

                    <div class="signin-field">

                        <label for="phone">
                            Phone Number (Optional)
                        </label>

                        <input type="tel"
                               id="phone"
                               name="phone"
                               maxlength="20"
                               value="${fn:escapeXml(phone)}"
                               placeholder="Enter your phone number"
                               autocomplete="tel">

                    </div>


                    <%-- ADDRESS --%>

                    <div class="signin-field">

                        <label for="address">
                            Address (Optional)
                        </label>

                        <textarea id="address"
                                  name="address"
                                  rows="2"
                                  maxlength="500"
                                  placeholder="Enter your address"
                                  autocomplete="street-address"><c:out value="${address}" /></textarea>

                    </div>


                    <%-- PASSWORD --%>

                    <div class="signin-field">

                        <label for="registerPassword">
                            Password
                        </label>

                        <div class="signin-password-wrapper">

                            <input type="password"
                                   id="registerPassword"
                                   name="password"
                                   minlength="8"
                                   maxlength="255"
                                   placeholder="Create a password"
                                   autocomplete="new-password"
                                   required>

                            <button type="button"
                                    class="signin-password-toggle"
                                    onclick="togglePassword('registerPassword', this)"
                                    aria-controls="registerPassword"
                                    aria-pressed="false">

                                Show

                            </button>

                        </div>

                        <div class="signin-password-hint">

                            Use at least 8 characters.

                        </div>

                    </div>


                    <%-- CONFIRM PASSWORD --%>

                    <div class="signin-field">

                        <label for="confirmPassword">
                            Confirm Password
                        </label>

                        <div class="signin-password-wrapper">

                            <input type="password"
                                   id="confirmPassword"
                                   name="confirmPassword"
                                   minlength="8"
                                   maxlength="255"
                                   placeholder="Confirm your password"
                                   autocomplete="new-password"
                                   required>

                            <button type="button"
                                    class="signin-password-toggle"
                                    onclick="togglePassword('confirmPassword', this)"
                                    aria-controls="confirmPassword"
                                    aria-pressed="false">

                                Show

                            </button>

                        </div>

                    </div>


                    <%-- REGISTER BUTTON --%>

                    <button type="submit"
                            class="signin-submit">

                        Create Account

                    </button>

                </form>


                <p class="signin-switch">

                    Already have an account?

                    <a href="${pageContext.request.contextPath}/login">

                        Log in

                    </a>

                </p>

            </c:if>


            <%-- FOOTER --%>

            <div class="signin-footer">

                &copy; 2026 OnlineStore. All rights reserved.

            </div>

        </div>

    </section>

</main>


<%-- PASSWORD VISIBILITY --%>

<script>

    function togglePassword(inputId, button) {

        const input = document.getElementById(inputId);

        if (!input) {
            return;
        }

        const isHidden = input.type === "password";

        input.type = isHidden ? "text" : "password";

        button.textContent = isHidden ? "Hide" : "Show";

        button.setAttribute(
            "aria-pressed",
            String(isHidden)
        );
    }

</script>

</body>
</html>