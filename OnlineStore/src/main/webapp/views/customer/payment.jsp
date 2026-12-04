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

    <title>Secure Demo Payment | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        .os-payment-card {
            background: #ffffff;
            border: 1px solid #e5e7eb;
            border-radius: 16px;
            padding: 30px;
            box-shadow: 0 8px 30px rgba(0, 0, 0, 0.04);
        }

        .os-card-preview {
            background: linear-gradient(135deg, #202734, #374151);
            border-radius: 18px;
            padding: 28px;
            color: #ffffff;
            min-height: 195px;
            margin-bottom: 28px;
            box-shadow: 0 12px 25px rgba(0, 0, 0, 0.12);
        }

        .os-card-preview-title {
            font-size: 13px;
            text-transform: uppercase;
            letter-spacing: 2px;
            opacity: 0.8;
        }

        .os-card-preview-number {
            font-size: 22px;
            letter-spacing: 3px;
            margin-top: 35px;
            margin-bottom: 25px;
            font-family: monospace;
        }

        .os-card-preview-footer {
            display: flex;
            justify-content: space-between;
            align-items: end;
            gap: 15px;
        }

        .os-card-preview-label {
            display: block;
            font-size: 10px;
            opacity: 0.65;
            text-transform: uppercase;
            margin-bottom: 5px;
        }

        .os-card-preview-value {
            font-size: 13px;
            font-weight: 600;
            letter-spacing: 1px;
            word-break: break-word;
        }

        .os-payment-form .form-label {
            font-weight: 600;
            font-size: 13px;
        }

        .os-payment-form .form-control,
        .os-payment-form .form-select {
            min-height: 48px;
            border-radius: 8px;
        }

        .os-payment-form .form-control:focus,
        .os-payment-form .form-select:focus {
            border-color: #374151;
            box-shadow: 0 0 0 0.15rem rgba(55, 65, 81, 0.12);
        }

        .os-demo-note {
            background: #f3f4f6;
            border: 1px solid #e5e7eb;
            border-radius: 10px;
            padding: 16px;
            font-size: 13px;
            margin-bottom: 24px;
        }

        .os-demo-note code {
            font-size: 12px;
            word-break: break-all;
        }

        .os-payment-submit {
            min-height: 52px;
            font-weight: 600;
            border-radius: 8px;
        }

        @media (max-width: 576px) {

            .os-payment-card {
                padding: 20px;
            }

            .os-card-preview {
                padding: 22px;
            }

            .os-card-preview-number {
                font-size: 17px;
                letter-spacing: 2px;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="os-dashboard">

    <div class="container">

        <%-- PAGE HEADER --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Payment
                </h1>

                <p class="os-dashboard-subtitle">
                    Review your order and complete the demo payment.
                </p>

            </div>

            <a href="${pageContext.request.contextPath}/orders"
               class="btn btn-outline-dark">
                My Orders
            </a>

        </div>


        <%-- SUCCESS MESSAGE --%>

        <c:if test="${not empty param.message}">

            <div class="alert alert-success" role="alert">

                <c:out value="${param.message}" />

            </div>

        </c:if>


        <%-- ERROR MESSAGE --%>

        <c:if test="${not empty param.error}">

            <div class="alert alert-danger" role="alert">

                <c:out value="${param.error}" />

            </div>

        </c:if>


        <c:choose>

            <%-- ORDER NOT FOUND --%>

            <c:when test="${empty order}">

                <section class="os-section">

                    <div class="os-form-card text-center">

                        <h3 class="mb-3">
                            Order Not Found
                        </h3>

                        <p class="text-muted mb-4">
                            The requested order is unavailable
                            or does not belong to your account.
                        </p>

                        <a href="${pageContext.request.contextPath}/orders"
                           class="btn btn-dark">

                            View My Orders

                        </a>

                    </div>

                </section>

            </c:when>


            <%-- PAYMENT CONTENT --%>

            <c:otherwise>

                <div class="row g-4">

                    <%-- ORDER SUMMARY --%>

                    <div class="col-12 col-lg-5">

                        <section class="os-section">

                            <h2 class="os-section-title">
                                Order Summary
                            </h2>

                            <div class="os-form-card">

                                <div class="d-flex justify-content-between mb-3">

                                    <span>Order Number</span>

                                    <strong>
                                        #<c:out value="${order.id}" />
                                    </strong>

                                </div>

                                <hr>

                                <div class="d-flex justify-content-between mb-3">

                                    <span>Order Status</span>

                                    <span class="badge bg-secondary">

                                        <c:out value="${order.status}" />

                                    </span>

                                </div>

                                <hr>

                                <div class="d-flex justify-content-between mb-3">

                                    <span>Payment Method</span>

                                    <strong>

                                        <c:out value="${payment.method}"
                                               default="Not Selected" />

                                    </strong>

                                </div>

                                <hr>

                                <div class="d-flex justify-content-between mb-3">

                                    <span>Payment Status</span>

                                    <c:choose>

                                        <c:when test="${payment.status eq 'PAID'}">

                                            <span class="badge bg-success">
                                                Paid
                                            </span>

                                        </c:when>

                                        <c:when test="${payment.status eq 'FAILED'}">

                                            <span class="badge bg-danger">
                                                Failed
                                            </span>

                                        </c:when>

                                        <c:otherwise>

                                            <span class="badge bg-warning text-dark">
                                                Pending
                                            </span>

                                        </c:otherwise>

                                    </c:choose>

                                </div>

                                <hr>

                                <div class="d-flex justify-content-between">

                                    <strong>
                                        Total Amount
                                    </strong>

                                    <h4 class="mb-0">

                                        <fmt:formatNumber
                                            value="${order.totalAmount}"
                                            minFractionDigits="2"
                                            maxFractionDigits="2" />

                                    </h4>

                                </div>

                            </div>

                        </section>

                    </div>


                    <%-- PAYMENT FORM --%>

                    <div class="col-12 col-lg-7">

                        <section class="os-section">

                            <h2 class="os-section-title">
                                Complete Payment
                            </h2>

                            <div class="os-payment-card">

                                <c:choose>

                                    <%-- ALREADY PAID --%>

                                    <c:when test="${payment.status eq 'PAID'}">

                                        <div class="alert alert-success">

                                            <h4 class="mb-2">
                                                Payment Completed
                                            </h4>

                                            <p class="mb-0">
                                                This order has already been paid.
                                                No further payment is required.
                                            </p>

                                        </div>

                                        <a href="${pageContext.request.contextPath}/orders"
                                           class="btn btn-dark">

                                            View My Orders

                                        </a>

                                    </c:when>


                                    <%-- CANCELLED ORDER --%>

                                    <c:when test="${order.status eq 'CANCELLED'}">

                                        <div class="alert alert-danger">

                                            <h4 class="mb-2">
                                                Order Cancelled
                                            </h4>

                                            <p class="mb-0">
                                                Payment is unavailable because
                                                this order has been cancelled.
                                            </p>

                                        </div>

                                    </c:when>


                                    <%-- CASH ON DELIVERY --%>

                                    <c:when test="${payment.method eq 'CASH_ON_DELIVERY'}">

                                        <div class="alert alert-info">

                                            <h4 class="mb-2">
                                                Cash on Delivery
                                            </h4>

                                            <p class="mb-0">
                                                Your order has been placed.
                                                Please prepare the payment amount
                                                when your order is delivered.
                                            </p>

                                        </div>

                                        <a href="${pageContext.request.contextPath}/orders"
                                           class="btn btn-dark">

                                            Track My Order

                                        </a>

                                    </c:when>


                                    <%-- CARD PAYMENT FORM --%>

                                    <c:when test="${payment.method eq 'CARD'
                                        and order.status eq 'PENDING'
                                        and payment.status eq 'PENDING'}">

                                        <div class="os-card-preview">

                                            <div class="os-card-preview-title">
                                                OnlineStore
                                            </div>

                                            <div class="os-card-preview-number"
                                                 id="previewNumber">

                                                **** **** **** ****

                                            </div>

                                            <div class="os-card-preview-footer">

                                                <div>

                                                    <span class="os-card-preview-label">
                                                        Cardholder
                                                    </span>

                                                    <span class="os-card-preview-value"
                                                          id="previewName">

                                                        YOUR NAME

                                                    </span>

                                                </div>

                                                <div>

                                                    <span class="os-card-preview-label">
                                                        Expires
                                                    </span>

                                                    <span class="os-card-preview-value"
                                                          id="previewExpiry">

                                                        MM/YY

                                                    </span>

                                                </div>

                                            </div>

                                        </div>


                                        <h4 class="mb-3">
                                            Demo Card Details
                                        </h4>


                                        <div class="os-demo-note">

                                            <strong class="d-block mb-2">
                                                Educational Payment Simulation
                                            </strong>

                                            <p class="mb-2">
                                                No real money will be charged.
                                                Use only the test card numbers
                                                listed below. Never enter details
                                                from a real payment card.
                                            </p>

                                            <div class="mb-1">
                                                Visa Test:
                                                <code>4242 4242 4242 4242</code>
                                            </div>

                                            <div>
                                                Mastercard Test:
                                                <code>5555 5555 5555 4444</code>
                                            </div>

                                        </div>


                                        <form action="${pageContext.request.contextPath}/payment"
                                              method="post"
                                              id="demoPaymentForm"
                                              class="os-payment-form"
                                              autocomplete="off">

                                            <input type="hidden"
                                                   name="action"
                                                   value="pay">

                                            <input type="hidden"
                                                   name="orderId"
                                                   value="${order.id}">


                                            <%-- CARDHOLDER NAME --%>

                                            <div class="mb-3">

                                                <label for="cardHolder"
                                                       class="form-label">

                                                    Cardholder Name

                                                </label>

                                                <input type="text"
                                                       class="form-control"
                                                       id="cardHolder"
                                                       name="cardHolder"
                                                       maxlength="80"
                                                       minlength="3"
                                                       pattern="[A-Za-z][A-Za-z .'-]{1,79}"
                                                       placeholder="Ahmed Mohamed"
                                                       autocomplete="off"
                                                       required>

                                            </div>


                                            <%-- CARD NUMBER --%>

                                            <div class="mb-3">

                                                <label for="cardNumber"
                                                       class="form-label">

                                                    Demo Card Number

                                                </label>

                                                <input type="text"
                                                       class="form-control"
                                                       id="cardNumber"
                                                       name="cardNumber"
                                                       inputmode="numeric"
                                                       maxlength="19"
                                                       placeholder="4242 4242 4242 4242"
                                                       autocomplete="off"
                                                       spellcheck="false"
                                                       required>

                                                <small class="text-muted">
                                                    Enter one of the supported
                                                    demo card numbers.
                                                </small>

                                            </div>


                                            <%-- EXPIRY DATE --%>

                                            <div class="row g-3 mb-3">

                                                <div class="col-12 col-md-6">

                                                    <label for="expiryMonth"
                                                           class="form-label">

                                                        Expiry Month

                                                    </label>

                                                    <select class="form-select"
                                                            id="expiryMonth"
                                                            name="expiryMonth"
                                                            required>

                                                        <option value="">
                                                            Select Month
                                                        </option>

                                                        <c:forEach begin="1"
                                                                   end="12"
                                                                   var="month">

                                                            <option value="${month}">
                                                                <fmt:formatNumber
                                                                    value="${month}"
                                                                    minIntegerDigits="2" />
                                                            </option>

                                                        </c:forEach>

                                                    </select>

                                                </div>


                                                <div class="col-12 col-md-6">

                                                    <label for="expiryYear"
                                                           class="form-label">

                                                        Expiry Year

                                                    </label>

                                                    <input type="text"
                                                           class="form-control"
                                                           id="expiryYear"
                                                           name="expiryYear"
                                                           inputmode="numeric"
                                                           minlength="4"
                                                           maxlength="4"
                                                           pattern="[0-9]{4}"
                                                           placeholder="2030"
                                                           autocomplete="off"
                                                           required>

                                                </div>

                                            </div>


                                            <%-- CVV --%>

                                            <div class="mb-4">

                                                <label for="cvv"
                                                       class="form-label">

                                                    Demo CVV

                                                </label>

                                                <input type="password"
                                                       class="form-control"
                                                       id="cvv"
                                                       name="cvv"
                                                       inputmode="numeric"
                                                       minlength="3"
                                                       maxlength="3"
                                                       pattern="[0-9]{3}"
                                                       placeholder="123"
                                                       autocomplete="off"
                                                       spellcheck="false"
                                                       required>

                                                <small class="text-muted">
                                                    Use any 3-digit demo value.
                                                    Do not enter a real CVV.
                                                </small>

                                            </div>


                                            <%-- CONFIRM PAYMENT --%>

                                            <button type="submit"
                                                    class="btn btn-dark w-100 os-payment-submit"
                                                    id="payButton">

                                                Confirm Demo Payment

                                            </button>


                                            <p class="text-muted small text-center mt-3 mb-0">

                                                Demonstration only.
                                                No payment processor is connected.

                                            </p>

                                        </form>

                                    </c:when>


                                    <%-- PAYMENT UNAVAILABLE --%>

                                    <c:otherwise>

                                        <div class="alert alert-warning">

                                            <h4 class="mb-2">
                                                Payment Unavailable
                                            </h4>

                                            <p class="mb-0">
                                                This order cannot be paid
                                                in its current state.
                                            </p>

                                        </div>

                                        <a href="${pageContext.request.contextPath}/orders"
                                           class="btn btn-outline-dark">

                                            Back to My Orders

                                        </a>

                                    </c:otherwise>

                                </c:choose>

                            </div>

                        </section>

                    </div>

                </div>

            </c:otherwise>

        </c:choose>

    </div>

</main>


<jsp:include page="/views/common/footer.jsp" />


<script>

    (function () {

        "use strict";

        const form = document.getElementById("demoPaymentForm");

        if (!form) {
            return;
        }

        const cardHolder = document.getElementById("cardHolder");
        const cardNumber = document.getElementById("cardNumber");
        const expiryMonth = document.getElementById("expiryMonth");
        const expiryYear = document.getElementById("expiryYear");
        const cvv = document.getElementById("cvv");

        const previewNumber = document.getElementById("previewNumber");
        const previewName = document.getElementById("previewName");
        const previewExpiry = document.getElementById("previewExpiry");

        const payButton = document.getElementById("payButton");


        // Format the demo card number while typing.
        cardNumber.addEventListener("input", function () {

            let digits = cardNumber.value
                .replace(/\D/g, "")
                .slice(0, 16);

            const groups = digits.match(/.{1,4}/g);

            cardNumber.value = groups
                ? groups.join(" ")
                : "";

            // Display only masked digits in the preview.
            const lastFour = digits.slice(-4);

            previewNumber.textContent = digits.length === 16
                ? "**** **** **** " + lastFour
                : "**** **** **** ****";
        });


        // Update the displayed cardholder name.
        cardHolder.addEventListener("input", function () {

            const name = cardHolder.value.trim();

            previewName.textContent = name
                ? name.toUpperCase()
                : "YOUR NAME";
        });


        // Update the displayed expiry date.
        function updateExpiryPreview() {

            const month = expiryMonth.value;
            const year = expiryYear.value;

            const formattedMonth = month
                ? month.padStart(2, "0")
                : "MM";

            const formattedYear =
                /^[0-9]{4}$/.test(year)
                    ? year.slice(-2)
                    : "YY";

            previewExpiry.textContent =
                formattedMonth + "/" + formattedYear;
        }

        expiryMonth.addEventListener(
            "change",
            updateExpiryPreview
        );

        expiryYear.addEventListener("input", function () {

            expiryYear.value = expiryYear.value
                .replace(/\D/g, "")
                .slice(0, 4);

            updateExpiryPreview();
        });


        // Allow numbers only in the demo CVV field.
        cvv.addEventListener("input", function () {

            cvv.value = cvv.value
                .replace(/\D/g, "")
                .slice(0, 3);
        });


        // Client-side convenience checks.
        // The server performs the actual validation.
        form.addEventListener("submit", function (event) {

            const number = cardNumber.value.replace(/\s/g, "");

            if (!/^[0-9]{16}$/.test(number)) {

                event.preventDefault();

                cardNumber.setCustomValidity(
                    "Enter a 16-digit demo card number."
                );

                cardNumber.reportValidity();
                return;
            }

            cardNumber.setCustomValidity("");

            if (!form.checkValidity()) {

                event.preventDefault();

                form.reportValidity();
                return;
            }

            // Prevent repeated clicks during submission.
            payButton.disabled = true;
            payButton.textContent = "Processing Demo Payment...";
        });


        cardNumber.addEventListener("input", function () {
            cardNumber.setCustomValidity("");
        });

    })();

</script>

</body>
</html>