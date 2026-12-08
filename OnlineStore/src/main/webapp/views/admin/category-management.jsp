<%@ page contentType="text/html; charset=UTF-8" pageEncoding="UTF-8" %>
<%@ page isELIgnored="false" %>
<%@ taglib prefix="c" uri="jakarta.tags.core" %>

<!DOCTYPE html>
<html lang="en">

<head>

    <meta charset="UTF-8">
    <meta name="viewport"
          content="width=device-width, initial-scale=1.0">

    <title>Category Management | OnlineStore</title>

    <link rel="stylesheet"
          href="https://cdn.jsdelivr.net/npm/bootswatch@5.3.3/dist/lux/bootstrap.min.css">

    <link rel="stylesheet"
          href="${pageContext.request.contextPath}/css/style.css">

    <style>

        .cm-page {
            max-width: 1440px;
            min-height: 75vh;
            margin: 0 auto;
            padding: 48px 40px;
            color: #222222;
        }

        .cm-back {
            display: inline-block;
            color: #222222;
            font-size: 14px;
            margin-bottom: 28px;
            text-decoration: none;
        }

        .cm-back:hover {
            text-decoration: underline;
        }

        .cm-navigation {
            display: flex;
            gap: 28px;
            border-bottom: 1px solid #dddddd;
            margin-bottom: 36px;
            overflow-x: auto;
        }

        .cm-nav-link {
            padding: 14px 0;
            color: #6a6a6a;
            font-size: 14px;
            font-weight: 500;
            white-space: nowrap;
            text-decoration: none;
            border-bottom: 2px solid transparent;
        }

        .cm-nav-link.active {
            color: #222222;
            font-weight: 600;
            border-bottom-color: #222222;
        }

        .cm-heading {
            display: flex;
            justify-content: space-between;
            align-items: center;
            flex-wrap: wrap;
            gap: 24px;
            margin-bottom: 36px;
        }

        .cm-eyebrow {
            display: inline-block;
            background: #fff0f3;
            color: #c9143b;
            padding: 7px 14px;
            border-radius: 999px;
            font-size: 11px;
            font-weight: 600;
            margin-bottom: 16px;
        }

        .cm-heading h1 {
            font-size: 32px;
            font-weight: 600;
            letter-spacing: -1px;
            margin-bottom: 10px;
        }

        .cm-heading p {
            font-size: 14px;
            color: #6a6a6a;
            margin: 0;
        }

        .cm-primary {
            display: inline-flex;
            justify-content: center;
            align-items: center;
            background: #e00b41;
            color: #ffffff;
            border: 1px solid #e00b41;
            border-radius: 8px;
            padding: 12px 22px;
            min-height: 46px;
            font-size: 14px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
        }

        .cm-primary:hover {
            background: #c9143b;
            color: #ffffff;
        }

        .cm-stat {
            display: flex;
            align-items: center;
            gap: 18px;
            padding: 24px;
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            margin-bottom: 36px;
        }

        .cm-stat-icon {
            display: grid;
            place-items: center;
            width: 48px;
            height: 48px;
            background: #fff0f3;
            color: #c9143b;
            border-radius: 10px;
            flex-shrink: 0;
        }

        .cm-stat-label {
            font-size: 13px;
            color: #6a6a6a;
        }

        .cm-stat-value {
            font-size: 32px;
            font-weight: 700;
        }

        .cm-panel {
            border: 1px solid #dddddd;
            border-radius: 14px;
            background: #ffffff;
            margin-bottom: 36px;
            overflow: hidden;
            scroll-margin-top: 110px;
        }

        .cm-panel summary {
            padding: 24px;
            background: #f7f7f7;
            cursor: pointer;
            font-size: 20px;
            font-weight: 600;
        }

        .cm-panel[open] summary {
            border-bottom: 1px solid #dddddd;
        }

        .cm-form {
            padding: 28px;
        }

        .cm-field {
            margin-bottom: 24px;
        }

        .cm-field label {
            display: block;
            font-size: 14px;
            font-weight: 600;
            margin-bottom: 8px;
        }

        .cm-field input,
        .cm-field textarea {
            width: 100%;
            padding: 14px 16px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            font-size: 14px;
            background: #ffffff;
            color: #222222;
        }

        .cm-field textarea {
            min-height: 110px;
            resize: vertical;
        }

        .cm-field input:focus,
        .cm-field textarea:focus {
            outline: 1px solid #222222;
            border-color: #222222;
        }

        .cm-form-actions {
            display: flex;
            justify-content: flex-end;
            gap: 12px;
        }

        .cm-table-header {
            padding: 24px;
            border-bottom: 1px solid #dddddd;
        }

        .cm-table-header h2 {
            font-size: 22px;
            font-weight: 600;
            margin-bottom: 6px;
        }

        .cm-table-header p {
            color: #6a6a6a;
            font-size: 13px;
            margin: 0;
        }

        .cm-search-container {
            padding: 20px 24px;
            border-bottom: 1px solid #dddddd;
        }

        .cm-search {
            width: 100%;
            max-width: 420px;
            border: 1px solid #dddddd;
            border-radius: 999px;
            padding: 12px 20px;
            font-size: 14px;
        }

        .cm-table-wrapper {
            overflow-x: auto;
        }

        .cm-table {
            width: 100%;
            min-width: 600px;
            border-collapse: collapse;
        }

        .cm-table th {
            background: #f7f7f7;
            color: #6a6a6a;
            font-size: 12px;
            font-weight: 600;
            padding: 16px 20px;
            text-align: left;
        }

        .cm-table td {
            padding: 22px 20px;
            font-size: 14px;
            border-bottom: 1px solid #ebebeb;
            vertical-align: middle;
            overflow-wrap: anywhere;
        }

        .cm-table tr:hover {
            background: #fcfcfc;
        }

        .cm-table tr[hidden] {
            display: none;
        }

        .cm-name {
            font-weight: 600;
        }

        .cm-description {
            color: #6a6a6a;
        }

        .cm-actions {
            display: flex;
            flex-wrap: wrap;
            gap: 10px;
        }

        .cm-actions form {
            margin: 0;
        }

        .cm-action {
            display: inline-flex;
            justify-content: center;
            align-items: center;
            padding: 8px 13px;
            border: 1px solid #dddddd;
            border-radius: 8px;
            background: #ffffff;
            color: #222222;
            font-size: 12px;
            font-weight: 600;
            cursor: pointer;
            text-decoration: none;
        }

        .cm-action:hover {
            background: #f7f7f7;
        }

        .cm-action.delete {
            color: #c13515;
            border-color: #ffd1da;
        }

        .cm-action.delete:hover {
            background: #fff0f3;
        }

        .cm-empty {
            padding: 48px 24px !important;
            text-align: center;
            color: #6a6a6a;
        }

        @media (max-width: 743px) {

            .cm-page {
                padding: 24px 16px;
            }

            .cm-heading h1 {
                font-size: 27px;
            }

            .cm-form {
                padding: 20px;
            }

            .cm-primary {
                width: 100%;
            }
        }

    </style>

</head>

<body>

<jsp:include page="/views/common/header.jsp" />

<main class="cm-page">

    <a href="${pageContext.request.contextPath}/admin/dashboard"
       class="cm-back">
        &larr; Back to Dashboard
    </a>

    <nav class="cm-navigation">

        <a class="cm-nav-link"
           href="${pageContext.request.contextPath}/admin/dashboard">
            Overview
        </a>

        <a class="cm-nav-link"
           href="${pageContext.request.contextPath}/admin/products">
            Products
        </a>

        <a class="cm-nav-link active"
           href="${pageContext.request.contextPath}/admin/categories"
           aria-current="page">
            Categories
        </a>

        <a class="cm-nav-link"
           href="${pageContext.request.contextPath}/admin/inventory">
            Inventory
        </a>

        <a class="cm-nav-link"
           href="${pageContext.request.contextPath}/admin/orders">
            Orders
        </a>

        <a class="cm-nav-link"
           href="${pageContext.request.contextPath}/admin/users">
            Users
        </a>

    </nav>

    <section class="cm-heading">

        <div>

            <span class="cm-eyebrow">STORE MANAGEMENT</span>

            <h1>Category management</h1>

            <p>Create and manage your store product categories.</p>

        </div>

        <button type="button"
                class="cm-primary"
                onclick="openCategoryForm()">
            + Create New Category
        </button>

    </section>

    <%-- Success messages --%>

    <c:choose>

        <c:when test="${param.message eq 'created'}">
            <div class="alert alert-success" role="alert">
                Category created successfully.
            </div>
        </c:when>

        <c:when test="${param.message eq 'updated'}">
            <div class="alert alert-success" role="alert">
                Category updated successfully.
            </div>
        </c:when>

        <c:when test="${param.message eq 'deleted'}">
            <div class="alert alert-success" role="alert">
                Category deleted successfully.
            </div>
        </c:when>

    </c:choose>

    <c:if test="${not empty deleteError}">
        <div class="alert alert-danger" role="alert">
            <c:out value="${deleteError}" />
        </div>
    </c:if>

    <%-- Category statistics --%>

    <section class="cm-stat">

        <div class="cm-stat-icon">

            <svg width="25" height="25"
                 viewBox="0 0 24 24"
                 fill="none"
                 stroke="currentColor"
                 stroke-width="1.7">

                <rect x="3" y="3" width="7" height="7" rx="1"/>
                <rect x="14" y="3" width="7" height="7" rx="1"/>
                <rect x="3" y="14" width="7" height="7" rx="1"/>
                <rect x="14" y="14" width="7" height="7" rx="1"/>

            </svg>

        </div>

        <div>

            <div class="cm-stat-label">Total categories</div>

            <div class="cm-stat-value">
                <c:out value="${totalCategories}" default="0" />
            </div>

        </div>

    </section>

    <%-- Create category form --%>

    <details class="cm-panel"
             id="createCategoryPanel"
             ${not empty newCategory ? 'open' : ''}>

        <summary>Create a new category</summary>

        <form class="cm-form"
              action="${pageContext.request.contextPath}/admin/categories"
              method="post">

            <input type="hidden" name="action" value="create">

            <c:if test="${not empty newCategory and not empty formError}">

                <div class="alert alert-danger" role="alert">
                    <c:out value="${formError}" />
                </div>

            </c:if>

            <div class="cm-field">

                <label for="categoryName">Category name</label>

                <input type="text"
                       id="categoryName"
                       name="name"
                       maxlength="100"
                       placeholder="Enter category name"
                       value="<c:out value='${newCategory.name}' />"
                       required>

            </div>

            <div class="cm-field">

                <label for="categoryDescription">Description</label>

                <textarea id="categoryDescription"
                          name="description"
                          maxlength="500"
                          placeholder="Enter category description"><c:out value="${newCategory.description}" /></textarea>

            </div>

            <div class="cm-form-actions">

                <button type="submit" class="cm-primary">
                    Create Category
                </button>

            </div>

        </form>

    </details>

    <%-- Edit category form --%>

    <c:if test="${not empty editCategory}">

        <section class="cm-panel" id="editCategoryPanel">

            <div class="cm-table-header">

                <h2>Edit category</h2>

                <p>Update category information.</p>

            </div>

            <form class="cm-form"
                  action="${pageContext.request.contextPath}/admin/categories"
                  method="post">

                <input type="hidden" name="action" value="update">

                <input type="hidden"
                       name="categoryId"
                       value="${editCategory.id}">

                <c:if test="${not empty formError}">

                    <div class="alert alert-danger" role="alert">
                        <c:out value="${formError}" />
                    </div>

                </c:if>

                <div class="cm-field">

                    <label for="editName">Category name</label>

                    <input type="text"
                           id="editName"
                           name="name"
                           maxlength="100"
                           value="<c:out value='${editCategory.name}' />"
                           required>

                </div>

                <div class="cm-field">

                    <label for="editDescription">Description</label>

                    <textarea id="editDescription"
                              name="description"
                              maxlength="500"><c:out value="${editCategory.description}" /></textarea>

                </div>

                <div class="cm-form-actions">

                    <a class="cm-action"
                       href="${pageContext.request.contextPath}/admin/categories">
                        Cancel
                    </a>

                    <button type="submit" class="cm-primary">
                        Save Changes
                    </button>

                </div>

            </form>

        </section>

    </c:if>

    <%-- Categories table --%>

    <section class="cm-panel">

        <div class="cm-table-header">

            <h2>Registered categories</h2>

            <p>View, edit and manage existing categories.</p>

        </div>

        <div class="cm-search-container">

            <input type="search"
                   class="cm-search"
                   id="categorySearch"
                   placeholder="Search categories..."
                   aria-label="Search categories">

        </div>

        <div class="cm-table-wrapper">

            <table class="cm-table">

                <thead>

                    <tr>
                        <th>ID</th>
                        <th>Category name</th>
                        <th>Description</th>
                        <th>Actions</th>
                    </tr>

                </thead>

                <tbody>

                    <c:forEach var="category" items="${categories}">

                        <tr class="cm-category-row">

                            <td>#<c:out value="${category.id}" /></td>

                            <td class="cm-name">
                                <c:out value="${category.name}" />
                            </td>

                            <td class="cm-description">
                                <c:out value="${category.description}"
                                       default="No description" />
                            </td>

                            <td>

                                <div class="cm-actions">

                                    <a class="cm-action"
                                       href="${pageContext.request.contextPath}/admin/categories?action=edit&amp;id=${category.id}#editCategoryPanel">
                                        Edit
                                    </a>

                                    <form method="post"
                                          action="${pageContext.request.contextPath}/admin/categories"
                                          onsubmit="return confirm('Delete this category?');">

                                        <input type="hidden"
                                               name="action"
                                               value="delete">

                                        <input type="hidden"
                                               name="categoryId"
                                               value="${category.id}">

                                        <button type="submit"
                                                class="cm-action delete">
                                            Delete
                                        </button>

                                    </form>

                                </div>

                            </td>

                        </tr>

                    </c:forEach>

                    <c:if test="${empty categories}">

                        <tr>
                            <td colspan="4" class="cm-empty">
                                No categories available.
                            </td>
                        </tr>

                    </c:if>

                    <tr id="noSearchResults" hidden>
                        <td colspan="4" class="cm-empty">
                            No matching categories found.
                        </td>
                    </tr>

                </tbody>

            </table>

        </div>

    </section>

</main>

<jsp:include page="/views/common/footer.jsp" />

<script>

    function openCategoryForm() {

        const panel = document.getElementById("createCategoryPanel");

        panel.open = true;

        panel.scrollIntoView({
            behavior: "smooth",
            block: "start"
        });

        document.getElementById("categoryName").focus();
    }

    const search = document.getElementById("categorySearch");

    search.addEventListener("input", function () {

        const value = search.value.trim().toLowerCase();

        const rows = document.querySelectorAll(".cm-category-row");

        let matches = 0;

        rows.forEach(function (row) {

            const found = row.textContent.toLowerCase().includes(value);

            row.hidden = !found;

            if (found) {
                matches++;
            }
        });

        document.getElementById("noSearchResults").hidden =
                matches > 0 || rows.length === 0;
    });

</script>

</body>
</html>
