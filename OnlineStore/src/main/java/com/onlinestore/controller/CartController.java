package com.onlinestore.controller;

import com.onlinestore.dao.CartDAO;
import com.onlinestore.dao.InventoryDAO;
import com.onlinestore.dao.ProductDAO;

import com.onlinestore.model.Cart;
import com.onlinestore.model.CartItem;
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

import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * CartController
 *
 * Handles customer shopping cart operations.
 *
 * Features:
 * - Display the customer's shopping cart
 * - Add products to the cart
 * - Update product quantities
 * - Remove products from the cart
 * - Validate product availability
 * - Validate requested quantities against stock
 * - Calculate cart totals using database prices
 * - Restrict cart operations to customers
 *
 * Routes:
 * GET  /cart
 * POST /cart
 */
@WebServlet("/cart")
public class CartController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private CartDAO cartDAO;
    private ProductDAO productDAO;
    private InventoryDAO inventoryDAO;

    /**
     * Initialize the required DAO objects.
     */
    @Override
    public void init() throws ServletException {

        cartDAO = new CartDAO();
        productDAO = new ProductDAO();
        inventoryDAO = new InventoryDAO();
    }

    /**
     * Handle GET requests.
     *
     * Displays the current customer's shopping cart.
     */
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        User customer = getAuthenticatedCustomer(
                request,
                response
        );

        if (customer == null) {
            return;
        }

        try {

            showCart(
                    request,
                    response,
                    customer
            );

        } catch (SQLException e) {

            log("Failed to load shopping cart.", e);

            throw new ServletException(
                    "Unable to load shopping cart.",
                    e
            );
        }
    }

    /**
     * Handle POST requests.
     *
     * Supported actions:
     * - add
     * - update
     * - remove
     */
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        User customer = getAuthenticatedCustomer(
                request,
                response
        );

        if (customer == null) {
            return;
        }

        String action = trim(
                request.getParameter("action")
        );

        try {

            switch (action) {

                case "add":

                    addToCart(
                            request,
                            response,
                            customer
                    );

                    break;

                case "update":

                    updateCartItem(
                            request,
                            response,
                            customer
                    );

                    break;

                case "remove":

                    removeCartItem(
                            request,
                            response,
                            customer
                    );

                    break;

                default:

                    redirectError(
                            request,
                            response,
                            "Invalid cart action."
                    );

                    break;
            }

        } catch (IllegalArgumentException e) {

            redirectError(
                    request,
                    response,
                    e.getMessage()
            );

        } catch (SQLException e) {

            log("Shopping cart operation failed.", e);

            redirectError(
                    request,
                    response,
                    "Unable to complete cart operation."
            );
        }
    }

    /**
     * Display the shopping cart.
     *
     * Product names and prices are obtained from
     * CartDAO rather than from browser input.
     */
    private void showCart(
            HttpServletRequest request,
            HttpServletResponse response,
            User customer
    ) throws SQLException, ServletException, IOException {

        // Get the customer's cart or create it.
        Cart cart = cartDAO.getOrCreateCart(
                customer.getId()
        );

        // Load cart items with current product information.
        List<CartItem> cartItems = cart.getItems();

        // Prepare lookup maps expected by cart.jsp.
        Map<Integer, String> productNames =
                new HashMap<>();

        Map<Integer, java.math.BigDecimal> productPrices =
                new HashMap<>();

        Map<Integer, Integer> productStocks = new HashMap<>();

        for (CartItem item : cartItems) {

            Inventory inventory =
                    inventoryDAO.findByProductId(item.getProductId());

            int availableStock = inventory == null
                    ? 0
                    : Math.max(0, inventory.getQuantity());

            productStocks.put(item.getProductId(), availableStock);


            productNames.put(
                    item.getProductId(),
                    item.getProductName()
            );

            productPrices.put(
                    item.getProductId(),
                    item.getPrice()
            );
        }

        /*
         * Calculate the displayed total using
         * current product prices from the database.
         */
        java.math.BigDecimal cartTotal =
                cart.calculateTotal();

        // Provide data required by the JSP.
        request.setAttribute(
                "cartItems",
                cartItems
        );

        request.setAttribute(
                "productNames",
                productNames
        );

        request.setAttribute(
                "productPrices",
                productPrices
        );

        request.setAttribute(
                "cartTotal",
                cartTotal
        );

        request.setAttribute("productStocks", productStocks);

        // Forward to the existing shopping cart page.
        request.getRequestDispatcher(
                "/views/customer/cart.jsp"
        ).forward(request, response);
    }

    /**
     * Add a product to the customer's cart.
     *
     * If the product already exists in the cart,
     * the requested quantity is added to the
     * existing quantity.
     */
    private void addToCart(
            HttpServletRequest request,
            HttpServletResponse response,
            User customer
    ) throws SQLException, IOException {

        int productId = parsePositiveInteger(
                request.getParameter("productId"),
                "Product ID"
        );

        int quantity = parsePositiveInteger(
                request.getParameter("quantity"),
                "Quantity"
        );

        // Verify that the product exists and is active.
        Product product = productDAO.findById(
                productId
        );

        if (product == null || !product.isActive()) {

            redirectError(
                    request,
                    response,
                    "Product is unavailable."
            );

            return;
        }

        // Get the customer's cart.
        Cart cart = cartDAO.getOrCreateCart(
                customer.getId()
        );

        // Find the quantity already stored in the cart.
        int existingQuantity = getExistingQuantity(
                cart,
                productId
        );

        /*
         * Use long to avoid integer overflow when
         * adding existing and requested quantities.
         */
        long requestedTotal =
                (long) existingQuantity + quantity;

        if (requestedTotal > Integer.MAX_VALUE) {

            redirectError(
                    request,
                    response,
                    "Requested quantity is too large."
            );

            return;
        }

        // Check available inventory.
        if (!hasEnoughStock(
                productId,
                requestedTotal
        )) {

            redirectError(
                    request,
                    response,
                    "Requested quantity exceeds available stock."
            );

            return;
        }

        /*
         * CartDAO.addItem() increases the quantity
         * when the product is already in the cart.
         */
        boolean added = cartDAO.addItem(
                cart.getId(),
                productId,
                quantity
        );

        if (added) {

            redirectSuccess(
                    request,
                    response,
                    "Product added to cart successfully."
            );

        } else {

            redirectError(
                    request,
                    response,
                    "Unable to add product to cart."
            );
        }
    }

    /**
     * Update the quantity of an existing cart item.
     *
     * The submitted quantity replaces the previous
     * quantity rather than increasing it.
     */
    private void updateCartItem(
            HttpServletRequest request,
            HttpServletResponse response,
            User customer
    ) throws SQLException, IOException {

        int productId = parsePositiveInteger(
                request.getParameter("productId"),
                "Product ID"
        );

        int quantity = parsePositiveInteger(
                request.getParameter("quantity"),
                "Quantity"
        );

        // Get the current customer's cart.
        Cart cart = cartDAO.getOrCreateCart(
                customer.getId()
        );

        // Verify that the product exists in this cart.
        int existingQuantity = getExistingQuantity(
                cart,
                productId
        );

        if (existingQuantity == 0) {

            redirectError(
                    request,
                    response,
                    "Product was not found in your cart."
            );

            return;
        }

        // Verify that the product is still available.
        Product product = productDAO.findById(
                productId
        );

        if (product == null || !product.isActive()) {

            redirectError(
                    request,
                    response,
                    "Product is no longer available."
            );

            return;
        }

        // Validate the new quantity against stock.
        if (!hasEnoughStock(
                productId,
                quantity
        )) {

            redirectError(
                    request,
                    response,
                    "Requested quantity exceeds available stock."
            );

            return;
        }

        // Update the cart item quantity.
        boolean updated = cartDAO.updateQuantity(
                cart.getId(),
                productId,
                quantity
        );

        if (updated) {

            redirectSuccess(
                    request,
                    response,
                    "Cart quantity updated successfully."
            );

        } else {

            redirectError(
                    request,
                    response,
                    "Unable to update cart quantity."
            );
        }
    }

    /**
     * Remove one product from the customer's cart.
     *
     * Removing an item does not require the product
     * to be active or available in inventory.
     */
    private void removeCartItem(
            HttpServletRequest request,
            HttpServletResponse response,
            User customer
    ) throws SQLException, IOException {

        int productId = parsePositiveInteger(
                request.getParameter("productId"),
                "Product ID"
        );

        // Get the current customer's cart.
        Cart cart = cartDAO.getOrCreateCart(
                customer.getId()
        );

        // Remove the product from this customer's cart.
        boolean removed = cartDAO.removeItem(
                cart.getId(),
                productId
        );

        if (removed) {

            redirectSuccess(
                    request,
                    response,
                    "Product removed from cart successfully."
            );

        } else {

            redirectError(
                    request,
                    response,
                    "Product was not found in your cart."
            );
        }
    }

    /**
     * Get the quantity of a product already
     * stored in the customer's cart.
     *
     * Returns zero when the product is absent.
     */
    private int getExistingQuantity(
            Cart cart,
            int productId
    ) {

        for (CartItem item : cart.getItems()) {

            if (item.getProductId() == productId) {

                return item.getQuantity();
            }
        }

        return 0;
    }

    /**
     * Check whether the requested quantity
     * is available in inventory.
     *
     * This is a preliminary cart validation.
     * Checkout must repeat stock validation
     * within its database transaction.
     */
    private boolean hasEnoughStock(
            int productId,
            long requestedQuantity
    ) throws SQLException {

        if (requestedQuantity <= 0) {

            return false;
        }

        Inventory inventory =
                inventoryDAO.findByProductId(
                        productId
                );

        if (inventory == null) {

            return false;
        }

        return inventory.getQuantity()
                >= requestedQuantity;
    }

    /**
     * Get the currently authenticated customer.
     *
     * Cart ownership is determined from the
     * session, never from request parameters.
     *
     * Returns null after handling an invalid
     * or unauthorized request.
     */
    private User getAuthenticatedCustomer(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws IOException {

        HttpSession session =
                request.getSession(false);

        if (session == null) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        Object sessionUser =
                session.getAttribute("loggedInUser");

        if (!(sessionUser instanceof User)) {

            response.sendRedirect(
                    request.getContextPath() + "/login"
            );

            return null;
        }

        User user = (User) sessionUser;

        String role = String.valueOf(
                user.getRole()
        );

        // Only customer accounts can access shopping carts.
        if (!"CUSTOMER".equals(role)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN,
                    "Only customers can access shopping carts."
            );

            return null;
        }

        return user;
    }

    /**
     * Parse a strictly positive integer.
     *
     * Used for product IDs and item quantities.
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
     * Safely trim a nullable String.
     */
    private String trim(String value) {

        return value == null
                ? ""
                : value.trim();
    }

    /**
     * Redirect to the shopping cart
     * with a success message.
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
     * Redirect to the shopping cart
     * with an error message.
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
     * Encode feedback messages and redirect
     * to the shopping cart page.
     */
    private void redirectWithMessage(
            HttpServletRequest request,
            HttpServletResponse response,
            String parameter,
            String message
    ) throws IOException {

        // Return an AJAX response without redirecting the browser.
        if ("XMLHttpRequest".equals(
                request.getHeader("X-Requested-With"))
                && "update".equals(request.getParameter("action"))) {

            response.setCharacterEncoding("UTF-8");
            response.setContentType("text/plain");
            response.setHeader("Cache-Control", "no-store");
            response.setHeader("X-Cart-Result", "1");

            if ("error".equals(parameter)) {
                response.setStatus(400);
            } else {
                response.setStatus(200);
            }

            response.getWriter().write(message);

            return;
        }

        String encodedMessage =
                URLEncoder.encode(
                        message,
                        StandardCharsets.UTF_8
                );

        String redirectUrl =
                request.getContextPath()
                        + "/cart?"
                        + parameter
                        + "="
                        + encodedMessage;

        response.sendRedirect(redirectUrl);
    }
}