package com.onlinestore.controller;

import com.onlinestore.dao.CategoryDAO;
import com.onlinestore.dao.ProductDAO;
import com.onlinestore.model.Category;
import com.onlinestore.model.Product;
import com.onlinestore.model.User;
import com.onlinestore.util.DatabaseConnection;

import jakarta.servlet.ServletException;
import jakarta.servlet.annotation.WebServlet;
import jakarta.servlet.http.HttpServlet;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import jakarta.servlet.http.HttpSession;

import java.io.IOException;
import java.math.BigDecimal;
import java.net.URLEncoder;
import java.nio.charset.StandardCharsets;
import java.sql.Connection;
import java.sql.PreparedStatement;
import java.sql.ResultSet;
import java.sql.SQLException;
import java.util.ArrayList;
import java.util.HashMap;
import java.util.List;
import java.util.Map;

/**
 * ProductController
 *
 * Handles:
 * - Public product catalog
 * - Product details
 * - Product searching
 * - Category filtering
 * - Admin product management
 * - Product creation
 * - Product updates
 * - Product activation/deactivation
 * - Product deletion
 *
 * Uses the existing ProductDAO and CategoryDAO.
 */
@WebServlet(
        urlPatterns = {
                "/products",
                "/products/*",
                "/admin/products"
        }
)
public class ProductController extends HttpServlet {

    private static final long serialVersionUID = 1L;

    private ProductDAO productDAO;
    private CategoryDAO categoryDAO;

    /**
     * Initialize DAO objects.
     */
    @Override
    public void init() throws ServletException {

        productDAO = new ProductDAO();
        categoryDAO = new CategoryDAO();
    }

    /**
     * Handle GET requests.
     */
    @Override
    protected void doGet(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        String servletPath = request.getServletPath();

        try {

            if ("/admin/products".equals(servletPath)) {

                if (!isAdminOrManager(request)) {
                    response.sendError(
                            HttpServletResponse.SC_FORBIDDEN
                    );
                    return;
                }

                showAdminProducts(request, response);
                return;
            }

            if ("/products".equals(servletPath)) {

                String pathInfo = request.getPathInfo();

                if (pathInfo != null
                        && !pathInfo.equals("/")
                        && !pathInfo.isBlank()) {

                    showProductDetails(request, response, pathInfo);

                } else {

                    showProductCatalog(request, response);
                }

                return;
            }

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );

        } catch (SQLException e) {

            log("Error loading products", e);

            throw new ServletException(
                    "Unable to load product information.",
                    e
            );
        }
    }

    /**
     * Handle product management POST requests.
     */
    @Override
    protected void doPost(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws ServletException, IOException {

        request.setCharacterEncoding("UTF-8");

        if (!"/admin/products".equals(
                request.getServletPath())) {

            response.sendError(
                    HttpServletResponse.SC_METHOD_NOT_ALLOWED
            );
            return;
        }

        if (!isAdminOrManager(request)) {

            response.sendError(
                    HttpServletResponse.SC_FORBIDDEN
            );
            return;
        }

        String action = request.getParameter("action");

        if (action == null || action.isBlank()) {

            redirectError(
                    request,
                    response,
                    "Invalid product action."
            );
            return;
        }

        try {

            switch (action) {

                case "create":
                    createProduct(request, response);
                    break;

                case "update":
                    updateProduct(request, response);
                    break;

                case "toggleActive":
                    toggleProductStatus(request, response);
                    break;

                case "delete":
                    deleteProduct(request, response);
                    break;

                default:
                    redirectError(
                            request,
                            response,
                            "Unknown product action."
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

            log("Product management database error", e);

            redirectError(
                    request,
                    response,
                    "Database operation failed."
            );
        }
    }

    /**
     * Display the public product catalog.
     *
     * Supports:
     * - Search by name
     * - Filter by category
     * - Combined search and category filtering
     */
    private void showProductCatalog(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, ServletException, IOException {

        String search = trim(
                request.getParameter("search")
        );

        String categoryParameter = trim(
                request.getParameter("categoryId")
        );

        List<Product> products;

        if (!search.isEmpty()) {

            products = productDAO.search(search);

        } else if (!categoryParameter.isEmpty()) {

            int categoryId = parsePositiveId(
                    categoryParameter,
                    "Category ID"
            );

            products = productDAO.findByCategory(categoryId);

        } else {

            products = productDAO.findAll();
        }

        /*
         * Apply category filtering when a search term
         * and category ID are both supplied.
         */
        if (!search.isEmpty()
                && !categoryParameter.isEmpty()) {

            int categoryId = parsePositiveId(
                    categoryParameter,
                    "Category ID"
            );

            products.removeIf(
                    product ->
                            product.getCategoryId() != categoryId
            );
        }

        /*
         * Public catalog must contain active products.
         */
        products.removeIf(
                product -> !product.isActive()
        );

        List<Category> categories = categoryDAO.findAll();

        request.setAttribute("products", products);
        request.setAttribute("categories", categories);

        request.setAttribute(
                "categoryNames",
                buildCategoryNames(categories)
        );

        request.setAttribute(
                "stockQuantities",
                loadStockQuantities()
        );

        request.getRequestDispatcher(
                "/views/customer/product-list.jsp"
        ).forward(request, response);
    }

    /**
     * Display details for one active product.
     */
    private void showProductDetails(
            HttpServletRequest request,
            HttpServletResponse response,
            String pathInfo
    ) throws SQLException, ServletException, IOException {

        String idValue = pathInfo.substring(1);

        /*
         * Reject paths with additional segments.
         */
        if (idValue.isEmpty()
                || idValue.contains("/")) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );
            return;
        }

        int productId;

        try {

            productId = parsePositiveId(
                    idValue,
                    "Product ID"
            );

        } catch (IllegalArgumentException e) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );
            return;
        }

        /*
         * findById() returns active products only.
         */
        Product product = productDAO.findById(productId);

        if (product == null) {

            response.sendError(
                    HttpServletResponse.SC_NOT_FOUND
            );
            return;
        }

        Category category = categoryDAO.findById(
                product.getCategoryId()
        );

        String categoryName = "Uncategorized";

        if (category != null) {

            categoryName = category.getName();
        }

        Map<Integer, Integer> stockQuantities =
                loadStockQuantities();

        int stockQuantity = stockQuantities.getOrDefault(
                productId,
                0
        );

        request.setAttribute("product", product);

        request.setAttribute(
                "categoryName",
                categoryName
        );

        request.setAttribute(
                "stockQuantity",
                stockQuantity
        );

        request.getRequestDispatcher(
                "/views/customer/product-details.jsp"
        ).forward(request, response);
    }

    /**
     * Display the admin product management page.
     *
     * Includes active and inactive products.
     */
    private void showAdminProducts(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, ServletException, IOException {

        List<Product> products =
                productDAO.findAllIncludingInactive();

        List<Category> categories =
                categoryDAO.findAll();

        int activeProducts = 0;

        for (Product product : products) {

            if (product.isActive()) {

                activeProducts++;
            }
        }

        request.setAttribute(
                "products",
                products
        );

        request.setAttribute(
                "categories",
                categories
        );

        request.setAttribute(
                "categoryNames",
                buildCategoryNames(categories)
        );

        request.setAttribute(
                "totalProducts",
                products.size()
        );

        request.setAttribute(
                "activeProducts",
                activeProducts
        );

        /*
         * Load product selected for editing.
         */
        String action = request.getParameter("action");

        if ("edit".equals(action)) {

            int productId = parsePositiveId(
                    request.getParameter("id"),
                    "Product ID"
            );

            Product editProduct = null;

            /*
             * The DAO's findById() excludes inactive
             * products, so search the complete admin list.
             */
            for (Product product : products) {

                if (product.getId() == productId) {

                    editProduct = product;
                    break;
                }
            }

            if (editProduct == null) {

                response.sendError(
                        HttpServletResponse.SC_NOT_FOUND
                );
                return;
            }

            request.setAttribute(
                    "editProduct",
                    editProduct
            );
        }

        request.getRequestDispatcher(
                "/views/admin/product-management.jsp"
        ).forward(request, response);
    }

    /**
     * Create a new product.
     */
    private void createProduct(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, IOException {

        Product product = readProductFromRequest(request);

        int initialQuantity = parseNonNegativeInt(
                request.getParameter("initialQuantity"),
                "Initial quantity"
        );

        /*
         * ProductDAO.save() inserts the product and creates
         * its inventory record with quantity 0.
         */
        boolean created = productDAO.save(product);

        if (!created) {

            redirectError(
                    request,
                    response,
                    "Unable to create product."
            );
            return;
        }

        /*
         * Set initial inventory quantity.
         *
         * This is a separate database operation.
         * Product creation and initial stock assignment
         * are not yet one atomic transaction.
         */
        if (initialQuantity > 0) {

            String sql = """
                    UPDATE inventory
                    SET quantity = ?,
                        last_updated = CURRENT_TIMESTAMP
                    WHERE product_id = ?
                    """;

            try (Connection conn =
                         DatabaseConnection.getConnection();

                 PreparedStatement stmt =
                         conn.prepareStatement(sql)) {

                stmt.setInt(1, initialQuantity);
                stmt.setInt(2, product.getId());

                if (stmt.executeUpdate() != 1) {

                    throw new SQLException(
                            "Failed to initialize product inventory."
                    );
                }
            }
        }

        redirectSuccess(
                request,
                response,
                "Product created successfully."
        );
    }

    /**
     * Update an existing product.
     */
    private void updateProduct(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, IOException {

        int productId = parsePositiveId(
                request.getParameter("productId"),
                "Product ID"
        );

        Product existingProduct =
                findAdminProductById(productId);

        if (existingProduct == null) {

            redirectError(
                    request,
                    response,
                    "Product not found."
            );
            return;
        }

        Product updatedProduct =
                readProductFromRequest(request);

        updatedProduct.setId(productId);

        boolean updated = productDAO.update(
                updatedProduct
        );

        if (updated) {

            redirectSuccess(
                    request,
                    response,
                    "Product updated successfully."
            );

        } else {

            redirectError(
                    request,
                    response,
                    "Unable to update product."
            );
        }
    }

    /**
     * Activate or deactivate a product.
     */
    private void toggleProductStatus(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, IOException {

        int productId = parsePositiveId(
                request.getParameter("productId"),
                "Product ID"
        );

        Product product =
                findAdminProductById(productId);

        if (product == null) {

            redirectError(
                    request,
                    response,
                    "Product not found."
            );
            return;
        }

        boolean newStatus = !product.isActive();

        boolean updated = productDAO.setActive(
                productId,
                newStatus
        );

        if (updated) {

            redirectSuccess(
                    request,
                    response,
                    newStatus
                            ? "Product activated successfully."
                            : "Product deactivated successfully."
            );

        } else {

            redirectError(
                    request,
                    response,
                    "Unable to change product status."
            );
        }
    }

    /**
     * Delete a product.
     *
     * ProductDAO handles the database rules:
     * - Products referenced by orders are preserved.
     * - Products referenced by carts are preserved.
     * - Referenced products are deactivated instead.
     */
    private void deleteProduct(
            HttpServletRequest request,
            HttpServletResponse response
    ) throws SQLException, IOException {

        int productId = parsePositiveId(
                request.getParameter("productId"),
                "Product ID"
        );

        boolean deleted = productDAO.delete(
                productId
        );

        if (deleted) {

            redirectSuccess(
                    request,
                    response,
                    "Product removed or deactivated successfully."
            );

        } else {

            redirectError(
                    request,
                    response,
                    "Product not found."
            );
        }
    }

    /**
     * Read and validate product form fields.
     */
    private Product readProductFromRequest(
            HttpServletRequest request
    ) throws SQLException {

        String name = trim(
                request.getParameter("name")
        );

        String description = trim(
                request.getParameter("description")
        );

        String priceText = trim(
                request.getParameter("price")
        );

        String imageUrl = trim(
                request.getParameter("imageUrl")
        );

        int categoryId = parsePositiveId(
                request.getParameter("categoryId"),
                "Category ID"
        );

        if (name.isEmpty() || name.length() > 150) {

            throw new IllegalArgumentException(
                    "Product name must contain 1 to 150 characters."
            );
        }

        if (imageUrl.length() > 500) {

            throw new IllegalArgumentException(
                    "Image URL is too long."
            );
        }

        if (!imageUrl.isEmpty()) {
            boolean externalUrl = imageUrl.startsWith("https://")
                    || imageUrl.startsWith("http://");

            boolean localImage = imageUrl.startsWith("images/products/")
                    && !imageUrl.contains("..")
                    && !imageUrl.contains("\\")
                    && !imageUrl.contains("?")
                    && !imageUrl.contains("#");

            if (!externalUrl && !localImage) {
                throw new IllegalArgumentException(
                        "Image must use HTTP/HTTPS or a local images/products/ path."
                );
            }
        }

        BigDecimal price;

        try {

            price = new BigDecimal(priceText);

        } catch (NumberFormatException e) {

            throw new IllegalArgumentException(
                    "Invalid product price."
            );
        }

        if (price.compareTo(BigDecimal.ZERO) <= 0) {

            throw new IllegalArgumentException(
                    "Product price must be greater than zero."
            );
        }

        if (price.scale() > 2) {

            throw new IllegalArgumentException(
                    "Product price cannot have more than two decimal places."
            );
        }

        /*
         * Verify category exists in the database.
         */
        Category category = categoryDAO.findById(
                categoryId
        );

        if (category == null) {

            throw new IllegalArgumentException(
                    "Selected category does not exist."
            );
        }

        String activeValue = trim(
                request.getParameter("isActive")
        );

        if (!"true".equals(activeValue)
                && !"false".equals(activeValue)) {

            throw new IllegalArgumentException(
                    "Invalid product status."
            );
        }

        Product product = new Product();

        product.setName(name);
        product.setDescription(description);
        product.setPrice(price);
        product.setImageUrl(imageUrl);
        product.setCategoryId(categoryId);
        product.setActive(Boolean.parseBoolean(activeValue));

        return product;
    }

    /**
     * Find a product including inactive products.
     */
    private Product findAdminProductById(
            int productId
    ) throws SQLException {

        List<Product> products =
                productDAO.findAllIncludingInactive();

        for (Product product : products) {

            if (product.getId() == productId) {

                return product;
            }
        }

        return null;
    }

    /**
     * Build a category ID -> name map for JSP pages.
     */
    private Map<Integer, String> buildCategoryNames(
            List<Category> categories
    ) {

        Map<Integer, String> categoryNames =
                new HashMap<>();

        for (Category category : categories) {

            categoryNames.put(
                    category.getId(),
                    category.getName()
            );
        }

        return categoryNames;
    }

    /**
     * Load available stock quantities for all products.
     */
    private Map<Integer, Integer> loadStockQuantities()
            throws SQLException {

        Map<Integer, Integer> quantities =
                new HashMap<>();

        String sql = """
                SELECT product_id, quantity
                FROM inventory
                """;

        try (Connection conn =
                     DatabaseConnection.getConnection();

             PreparedStatement stmt =
                     conn.prepareStatement(sql);

             ResultSet rs =
                     stmt.executeQuery()) {

            while (rs.next()) {

                quantities.put(
                        rs.getInt("product_id"),
                        rs.getInt("quantity")
                );
            }
        }

        return quantities;
    }

    /**
     * Check whether the logged-in user is an
     * administrator or manager.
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
     * Parse and validate a positive integer ID.
     */
    private int parsePositiveId(
            String value,
            String fieldName
    ) {

        try {

            int id = Integer.parseInt(
                    trim(value)
            );

            if (id <= 0) {

                throw new NumberFormatException();
            }

            return id;

        } catch (NumberFormatException e) {

            throw new IllegalArgumentException(
                    "Invalid " + fieldName + "."
            );
        }
    }

    /**
     * Parse and validate a non-negative integer.
     */
    private int parseNonNegativeInt(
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
     * Safely trim nullable strings.
     */
    private String trim(String value) {

        return value == null
                ? ""
                : value.trim();
    }

    /**
     * Redirect with success feedback.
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
     * Redirect with error feedback.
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
     * Build a safe redirect to product management.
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

        String url =
                request.getContextPath()
                        + "/admin/products?"
                        + parameter
                        + "="
                        + encodedMessage;

        response.sendRedirect(url);
    }
}