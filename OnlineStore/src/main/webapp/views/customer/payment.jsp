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

    <title>Payment | OnlineStore</title>

    <%-- Bootswatch Lux --%>
    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <%-- Shared CSS --%>
    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">
</head>

<body>

<%-- ========================================== --%>
<%-- SHARED HEADER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/header.jsp" />


<%-- ========================================== --%>
<%-- PAYMENT PAGE --%>
<%-- ========================================== --%>

<main class="os-dashboard">

    <div class="container">

        <%-- ========================================== --%>
        <%-- PAGE HEADER --%>
        <%-- ========================================== --%>

        <div class="os-dashboard-header">

            <div>

                <h1 class="os-dashboard-title">
                    Payment
                </h1>

                <p class="os-dashboard-subtitle">
                    Review and complete your order payment.
                </p>

            </div>

            <a href="${pageContext.request.contextPath}/orders"
               class="btn btn-outline-dark">
                My Orders
            </a>

        </div>


        <%-- ========================================== --%>
        <%-- FEEDBACK MESSAGES --%>
        <%-- ========================================== --%>

        <c:if test="${not empty param.message}">
            <div class="alert alert-success" role="alert">
                <c:out value="${param.message}" />
            </div>
        </c:if>

        <c:if test="${not empty param.error}">
            <div class="alert alert-danger" role="alert">
                <c:out value="${param.error}" />
            </div>
        </c:if>


        <%-- ========================================== --%>
        <%-- ORDER NOT FOUND --%>
        <%-- ========================================== --%>

        <c:choose>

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


            <%-- ========================================== --%>
            <%-- PAYMENT DETAILS --%>
            <%-- ========================================== --%>

            <c:otherwise>

                <div class="row g-4">

                    <%-- ========================================== --%>
                    <%-- ORDER INFORMATION --%>
                    <%-- ========================================== --%>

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
                                        <c:out value="${payment.method}" default="Not Selected" />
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

                                    <strong>Total Amount</strong>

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


                    <%-- ========================================== --%>
                    <%-- PAYMENT ACTION --%>
                    <%-- ========================================== --%>

                    <div class="col-12 col-lg-7">

                        <section class="os-section">

                            <h2 class="os-section-title">
                                Complete Payment
                            </h2>

                            <div class="os-form-card">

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


                                    <%-- DEMO CARD PAYMENT --%>

                                    <c:when test="${payment.method eq 'CARD'}">

                                        <h4 class="mb-3">
                                            Demo Card Payment
                                        </h4>

                                        <p class="text-muted">

                                            This is a simulated payment.
                                            No real money will be charged,
                                            and no card details are required.

                                        </p>

                                        <form action="${pageContext.request.contextPath}/payment"
                                              method="post">

                                            <input type="hidden"
                                                   name="action"
                                                   value="pay">

                                            <input type="hidden"
                                                   name="orderId"
                                                   value="${order.id}">

                                            <button type="submit"
                                                    class="btn btn-dark w-100">

                                                Confirm Demo Payment

                                            </button>

                                        </form>

                                    </c:when>


                                    <%-- PAYMENT METHOD MISSING --%>

                                    <c:otherwise>

                                        <div class="alert alert-warning">

                                            <h4 class="mb-2">
                                                Payment Unavailable
                                            </h4>

                                            <p class="mb-0">
                                                A valid payment method was not found
                                                for this order.
                                            </p>

                                        </div>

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


<%-- ========================================== --%>
<%-- SHARED FOOTER --%>
<%-- ========================================== --%>

<jsp:include page="/views/common/footer.jsp" />

</body>
</html>