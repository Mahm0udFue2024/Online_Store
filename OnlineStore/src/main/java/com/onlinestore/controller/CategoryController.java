package com.onlinestore.controller;

import com.onlinestore.dao.CategoryDAO;
import com.onlinestore.model.Category;
import com.onlinestore.model.User;
import com.onlinestore.model.enums.Role;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.*;

import java.io.IOException;
import java.sql.SQLException;
import java.util.List;

@WebServlet("/admin/categories")
public class CategoryController extends HttpServlet {

    private CategoryDAO categoryDAO;

    @Override
    public void init() {
        categoryDAO = new CategoryDAO();
    }

    // Display the category management page.
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        if (!hasAccess(request)) {
            response.sendError(403, "Access denied.");
            return;
        }

        try {

            if ("edit".equals(request.getParameter("action"))) {

                int id = parseId(request.getParameter("id"));

                Category category = categoryDAO.findById(id);

                if (category == null) {
                    response.sendError(404, "Category not found.");
                    return;
                }

                request.setAttribute("editCategory", category);
            }

            showPage(request, response);

        } catch (SQLException e) {

            log("Unable to load categories.", e);

            response.sendError(500, "Unable to load categories.");
        }
    }

    // Handle category management actions.
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        if (!hasAccess(request)) {
            response.sendError(403, "Access denied.");
            return;
        }

        request.setCharacterEncoding("UTF-8");

        String action = request.getParameter("action");

        if (action == null) {
            response.sendError(400, "Invalid action.");
            return;
        }

        try {

            switch (action) {

                case "create":
                    saveCategory(request, response, false);
                    break;

                case "update":
                    saveCategory(request, response, true);
                    break;

                case "delete":
                    deleteCategory(request, response);
                    break;

                default:
                    response.sendError(400, "Invalid action.");
            }

        } catch (SQLException e) {

            log("Category management error.", e);

            response.sendError(500, "Unable to complete the operation.");
        }
    }

    // Create or update a category.
    private synchronized void saveCategory(
            HttpServletRequest request,
            HttpServletResponse response,
            boolean update
    ) throws SQLException, ServletException, IOException {

        int id = update
                ? parseId(request.getParameter("categoryId"))
                : 0;

        String name = trim(request.getParameter("name"));

        String description =
                trim(request.getParameter("description"));

        if (update && (id <= 0 || categoryDAO.findById(id) == null)) {

            response.sendError(404, "Category not found.");
            return;
        }

        Category category = new Category(id, name, description);

        if (name.isEmpty() || name.length() > 100) {

            showFormError(
                    request,
                    response,
                    category,
                    update,
                    "Category name must contain 1 to 100 characters."
            );

            return;
        }

        if (description.length() > 500) {

            showFormError(
                    request,
                    response,
                    category,
                    update,
                    "Description must not exceed 500 characters."
            );

            return;
        }

        List<Category> categories = categoryDAO.findAll();

        for (Category existing : categories) {

            if (existing.getId() != id
                    && existing.getName().equalsIgnoreCase(name)) {

                showFormError(
                        request,
                        response,
                        category,
                        update,
                        "Category name already exists."
                );

                return;
            }
        }

        boolean success;

        if (update) {
            success = categoryDAO.update(category);
        } else {
            success = categoryDAO.save(category);
        }

        if (!success) {

            showFormError(
                    request,
                    response,
                    category,
                    update,
                    "Unable to save the category."
            );

            return;
        }

        response.sendRedirect(
                request.getContextPath()
                + "/admin/categories?message="
                + (update ? "updated" : "created")
        );
    }

    // Delete a category using the existing DAO protection.
    private void deleteCategory(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, ServletException, IOException {

        int id = parseId(request.getParameter("categoryId"));

        if (id <= 0 || categoryDAO.findById(id) == null) {

            response.sendError(404, "Category not found.");
            return;
        }

        try {

            boolean deleted = categoryDAO.delete(id);

            if (deleted) {

                response.sendRedirect(
                        request.getContextPath()
                        + "/admin/categories?message=deleted"
                );

                return;
            }

            request.setAttribute(
                    "deleteError",
                    "Unable to delete the category."
            );

        } catch (SQLException e) {

            log("Category deletion rejected.", e);

            request.setAttribute(
                    "deleteError",
                    "Unable to delete this category. Move its products first if it is in use."
            );
        }

        showPage(request, response);
    }

    // Display validation errors inside the form.
    private void showFormError(
            HttpServletRequest request,
            HttpServletResponse response,
            Category category,
            boolean update,
            String error
    ) throws SQLException, ServletException, IOException {

        request.setAttribute("formError", error);

        if (update) {
            request.setAttribute("editCategory", category);
        } else {
            request.setAttribute("newCategory", category);
        }

        showPage(request, response);
    }

    // Send category data to the JSP page.
    private void showPage(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, ServletException, IOException {

        List<Category> categories = categoryDAO.findAll();

        request.setAttribute("categories", categories);

        request.setAttribute("totalCategories", categories.size());

        request.getRequestDispatcher(
                "/views/admin/category-management.jsp"
        ).forward(request, response);
    }

    // Allow only active administrators and managers.
    private boolean hasAccess(HttpServletRequest request) {

        HttpSession session = request.getSession(false);

        if (session == null) {
            return false;
        }

        Object sessionUser = session.getAttribute("loggedInUser");

        if (!(sessionUser instanceof User)) {
            return false;
        }

        User user = (User) sessionUser;

        return user.isActive()
                && (user.getRole() == Role.ADMIN
                || user.getRole() == Role.MANAGER);
    }

    private int parseId(String value) {

        try {
            return Integer.parseInt(value);
        } catch (NumberFormatException e) {
            return -1;
        }
    }

    private String trim(String value) {

        return value == null ? "" : value.trim();
    }
}
