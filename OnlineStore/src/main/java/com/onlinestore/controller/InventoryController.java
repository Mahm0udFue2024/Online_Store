package com.onlinestore.controller;

import com.onlinestore.dao.InventoryDAO;
import com.onlinestore.dao.ProductDAO;

import com.onlinestore.model.Inventory;
import com.onlinestore.model.Product;
import com.onlinestore.model.User;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;

import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;

import java.sql.SQLException;

import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * InventoryController
 *
 * Handles inventory management operations.
 *
 * Features:
 * - Display inventory records
 * - Display inventory statistics
 * - Search inventory by product name or ID
 * - Update product stock quantities
 * - Validate inventory inputs
 * - Restrict access to Admin and Manager
 *
 * Maps to:
 * GET  /admin/inventory
 * POST /admin/inventory
 */
@WebServlet("/admin/inventory")
public class InventoryController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private InventoryDAO inventoryDAO;
    private ProductDAO productDAO;

    /**
     * Initialize DAO objects.
     */
    @Override
    public void init() throws ServletException {

        inventoryDAO = new InventoryDAO();
        productDAO = new ProductDAO();
    }

    /**
     * Handle inventory GET requests.
     */
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Verify the user's management permissions.
        if (!isAdminOrManager(request)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Access denied."
            );

            return;
        }

        try {

            showInventory(request, response);

        } catch (SQLException e) {

            log("Failed to load inventory records.", e);

            throw new ServletException(
                    "Unable to load inventory information.",
                    e
            );
        }
    }

    /**
     * Handle inventory POST requests.
     */
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        // Verify the user's management permissions.
        if (!isAdminOrManager(request)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Access denied."
            );

            return;
        }

        String action = trim(
                request.getParameter("action")
        );

        try {

            switch (action) {

                case "updateQuantity":

                    updateInventoryQuantity(
                            request,
                            response
                    );

                    break;

                default:

                    redirectError(
                            request,
                            response,
                            "Invalid inventory action."
                    );

                    break;
            }

        } catch (IllegalArgumentException e) {

            // Handle invalid form input.
            redirectError(
                    request,
                    response,
                    e.getMessage()
            );

        } catch (SQLException e) {

            // Do not expose database details to users.
            log("Inventory database operation failed.", e);

            redirectError(
                    request,
                    response,
                    "Unable to update inventory."
            );
        }
    }

    /**
     * Display the inventory management page.
     *
     * Statistics are calculated from all inventory records.
     * Search filtering affects only the displayed table.
     */
    private void showInventory(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, ServletException, IOException {

        // Load all inventory records.
        List<Inventory> allInventory =
                inventoryDAO.findAll();

        // Load all products, including inactive products.
        List<Product> products =
                productDAO.findAllIncludingInactive();

        // Build a product ID to product name lookup.
        Map<Integer, String> productNames =
                buildProductNames(products);

        // Calculate complete inventory statistics.
        int totalInventoryProducts =
                allInventory.size();

        int lowStockCount = 0;
        int outOfStockCount = 0;

        for (Inventory item : allInventory) {

            int quantity = item.getQuantity();

            if (quantity == 0) {

                outOfStockCount++;

            } else if (quantity >= 1 && quantity <= 5) {

                lowStockCount++;
            }
        }

        // Read the optional search parameter.
        String search = trim(
                request.getParameter("search")
        );

        // Apply search to the displayed records only.
        List<Inventory> inventoryItems =
                filterInventory(
                        allInventory,
                        productNames,
                        search
                );

        // Provide the attributes expected by the JSP.
        request.setAttribute(
                "inventoryItems",
                inventoryItems
        );

        request.setAttribute(
                "productNames",
                productNames
        );

        request.setAttribute(
                "totalInventoryProducts",
                totalInventoryProducts
        );

        request.setAttribute(
                "lowStockCount",
                lowStockCount
        );

        request.setAttribute(
                "outOfStockCount",
                outOfStockCount
        );

        // Forward to the existing inventory JSP.
        request.getRequestDispatcher(
                "/views/admin/inventory-management.jsp"
        ).forward(request, response);
    }

    /**
     * Filter inventory records by product name or ID.
     *
     * Product names are searched case-insensitively.
     * Product IDs are matched exactly.
     */
    private List<Inventory> filterInventory(
            List<Inventory> inventory,
            Map<Integer, String> productNames,
            String search
    ) {

        // An empty search returns every inventory record.
        if (search.isEmpty()) {

            return inventory;
        }

        List<Inventory> filteredInventory =
                new ArrayList<>();

        String normalizedSearch =
                search.toLowerCase(java.util.Locale.ROOT);

        for (Inventory item : inventory) {

            int productId = item.getProductId();

            String productName =
                    productNames.getOrDefault(
                            productId,
                            ""
                    );

            // Match product names using partial text.
            boolean matchesName =
                    productName
                            .toLowerCase(java.util.Locale.ROOT)
                            .contains(normalizedSearch);

            // Match product IDs exactly.
            boolean matchesId =
                    String.valueOf(productId).equals(search);

            if (matchesName || matchesId) {

                filteredInventory.add(item);
            }
        }

        return filteredInventory;
    }

    /**
     * Update the stock quantity of an existing product.
     *
     * The quantity represents the new absolute stock level,
     * not an amount to add or subtract.
     */
    private void updateInventoryQuantity(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, IOException {

        // Read and validate the product ID.
        int productId = parsePositiveInteger(
                request.getParameter("productId"),
                "Product ID"
        );

        // Read and validate the new quantity.
        int quantity = parseNonNegativeInteger(
                request.getParameter("quantity"),
                "Quantity"
        );

        // Make sure the inventory record exists.
        Inventory existingInventory =
                inventoryDAO.findByProductId(productId);

        if (existingInventory == null) {

            redirectError(
                    request,
                    response,
                    "Inventory record not found."
            );

            return;
        }

        /*
         * Update the quantity using the DAO.
         *
         * InventoryDAO also updates last_updated
         * and rejects negative quantities.
         */
        boolean updated =
                inventoryDAO.updateQuantity(
                        productId,
                        quantity
                );

        if (updated) {

            redirectSuccess(
                    request,
                    response,
                    "Inventory quantity updated successfully."
            );

        } else {

            redirectError(
                    request,
                    response,
                    "Unable to update inventory quantity."
            );
        }
    }

    /**
     * Build a map of product IDs to product names.
     *
     * This map is used by the inventory JSP
     * to display product names.
     */
    private Map<Integer, String> buildProductNames(
            List<Product> products
    ) {

        Map<Integer, String> productNames =
                new HashMap<>();

        for (Product product : products) {

            productNames.put(
                    product.getId(),
                    product.getName()
            );
        }

        return productNames;
    }

    /**
     * Check whether the current session belongs
     * to an Admin or Manager.
     *
     * The AuthenticationFilter also protects
     * management routes.
     */
    private boolean isAdminOrManager(
            HttpServletRequest request
    ) {

        HttpSession session =
                request.getSession(false);

        if (session == null) {

            return false;
        }

        Object sessionUser =
                session.getAttribute("loggedInUser");

        if (!(sessionUser instanceof User)) {

            return false;
        }

        User user = (User) sessionUser;

        String role = String.valueOf(
                user.getRole()
        );

        return "ADMIN".equals(role)
                || "MANAGER".equals(role);
    }

    /**
     * Parse a positive integer.
     *
     * Used for product IDs.
     */
    private int parsePositiveInteger(
            String value,
            String fieldName
    ) {

        try {

            int number = Integer.parseInt(
                    trim(value)
            );

            if (number <= 0) {

                throw new NumberFormatException();
            }

            return number;

        } catch (NumberFormatException e) {

            throw new IllegalArgumentException(
                    "Invalid " + fieldName + "."
            );
        }
    }

    /**
     * Parse a non-negative integer.
     *
     * Used for inventory quantities.
     * Zero is allowed.
     */
    private int parseNonNegativeInteger(
            String value,
            String fieldName
    ) {

        try {

            int number = Integer.parseInt(
                    trim(value)
            );

            if (number < 0) {

                throw new NumberFormatException();
            }

            return number;

        } catch (NumberFormatException e) {

            throw new IllegalArgumentException(
                    "Invalid " + fieldName + "."
            );
        }
    }

    /**
     * Trim a nullable string.
     */
    private String trim(String value) {

        return value == null
                ? ""
                : value.trim();
    }

    /**
     * Redirect with a success message.
     */
    private void redirectSuccess(
            HttpServletRequest request,
            HttpServletResponse response,
            String message
    ) throws IOException {

        redirectWithMessage(
                request,
                response,
                "message",
                message
        );
    }

    /**
     * Redirect with an error message.
     */
    private void redirectError(
            HttpServletRequest request,
            HttpServletResponse response,
            String message
    ) throws IOException {

        redirectWithMessage(
                request,
                response,
                "error",
                message
        );
    }

    /**
     * Redirect to inventory management with feedback.
     */
    private void redirectWithMessage(
            HttpServletRequest request,
            HttpServletResponse response,
            String parameter,
            String message
    ) throws IOException {

        String encodedMessage =
                URLEncoder.encode(
                        message,
                        StandardCharsets.UTF_8
                );

        String redirectUrl =
                request.getContextPath()
                        + "/admin/inventory?"
                        + parameter
                        + "="
                        + encodedMessage;

        response.sendRedirect(redirectUrl);
    }
}