package com.onlinestore.dao;

import com.onlinestore.model.Order;
import com.onlinestore.model.OrderItem;
import com.onlinestore.model.enums.OrderStatus;
import com.onlinestore.model.enums.PaymentStatus;
import com.onlinestore.util.DatabaseConnection;

import java.math.BigDecimal;
import java.sql.*;
import java.util.ArrayList;
import java.util.List;
import java.util.UUID;

/**
 * OrderDAO
 *
 * Handles orders and order items using JDBC.
 *
 * Database tables:
 * - orders
 * - order_items
 * - carts
 * - cart_items
 * - products
 * - inventory
 * - payments
 *
 * Checkout operations run inside one database transaction.
 */
public class OrderDAO {

    /**
     * Get all orders belonging to a specific user.
     */
    public List<Order> findByUser(int userId) throws SQLException {

        List<Order> orders = new ArrayList<>();

        String sql = """
                SELECT *
                FROM orders
                WHERE user_id = ?
                ORDER BY order_date DESC, id DESC
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, userId);

            try (ResultSet rs = stmt.executeQuery()) {

                while (rs.next()) {
                    orders.add(mapOrder(rs));
                }
            }
        }

        return orders;
    }

    /**
     * Find an order by its ID.
     */
    public Order findById(int orderId) throws SQLException {

        String sql = """
                SELECT *
                FROM orders
                WHERE id = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, orderId);

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {

                    Order order = mapOrder(rs);

                    order.setItems(getItems(orderId));

                    return order;
                }
            }
        }

        return null;
    }

    /**
     * Get all orders.
     *
     * Used by Admin and Manager dashboards.
     */
    public List<Order> findAll() throws SQLException {

        List<Order> orders = new ArrayList<>();

        String sql = """
                SELECT *
                FROM orders
                ORDER BY order_date DESC, id DESC
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            while (rs.next()) {
                orders.add(mapOrder(rs));
            }
        }

        return orders;
    }

    /**
     * Get all items belonging to an order.
     *
     * Product names and prices are historical values
     * stored at the time of purchase.
     */
    public List<OrderItem> getItems(int orderId)
            throws SQLException {

        List<OrderItem> items = new ArrayList<>();

        String sql = """
                SELECT *
                FROM order_items
                WHERE order_id = ?
                ORDER BY id
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setInt(1, orderId);

            try (ResultSet rs = stmt.executeQuery()) {

                while (rs.next()) {
                    items.add(mapOrderItem(rs));
                }
            }
        }

        return items;
    }

    /**
     * Change an order status while enforcing valid state transitions.
     *
     * PENDING -> SHIPPED is allowed only for cash on delivery.
     * PAID -> SHIPPED is allowed for paid card orders.
     * SHIPPED -> DELIVERED finalizes cash on delivery payment.
     * PENDING -> CANCELLED restores reserved stock.
     *
     * Card payments must be confirmed via confirmDemoPayment(), not by
     * manually setting the order status to PAID.
     *
     * Paid-order cancellation/refunds are intentionally unsupported:
     * marking a payment REFUNDED without a real refund is misleading.
     */
    public boolean updateStatus(int orderId, OrderStatus status)
            throws SQLException {

        if (orderId <= 0 || status == null) {
            throw new IllegalArgumentException("Valid order and status are required.");
        }
        if (status == OrderStatus.CANCELLED) {
            return cancelPendingOrder(orderId);
        }

        try (Connection conn = DatabaseConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                OrderStatus currentStatus;
                String method;
                PaymentStatus paymentStatus;
                int paymentId;

                try (PreparedStatement stmt = conn.prepareStatement(
                        "SELECT status FROM orders WHERE id = ? FOR UPDATE")) {
                    stmt.setInt(1, orderId);
                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        currentStatus = OrderStatus.valueOf(rs.getString("status"));
                    }
                }

                try (PreparedStatement stmt = conn.prepareStatement(
                        "SELECT id, method, status FROM payments WHERE order_id = ? FOR UPDATE")) {
                    stmt.setInt(1, orderId);
                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Payment record is missing for this order.");
                        }
                        paymentId = rs.getInt("id");
                        method = rs.getString("method");
                        paymentStatus = PaymentStatus.valueOf(rs.getString("status"));
                    }
                }

                if (currentStatus == status) {
                    conn.commit();
                    return true;
                }

                boolean validShipment = status == OrderStatus.SHIPPED && (
                        (currentStatus == OrderStatus.PAID && paymentStatus == PaymentStatus.PAID)
                        || (currentStatus == OrderStatus.PENDING
                            && "CASH_ON_DELIVERY".equals(method)
                            && paymentStatus == PaymentStatus.PENDING));

                boolean validDelivery = status == OrderStatus.DELIVERED
                        && currentStatus == OrderStatus.SHIPPED
                        && (paymentStatus == PaymentStatus.PAID
                            || ("CASH_ON_DELIVERY".equals(method)
                                && paymentStatus == PaymentStatus.PENDING));

                if (!validShipment && !validDelivery) {
                    throw new SQLException("Invalid order status transition.");
                }

                // This is a demo assumption: COD collection is confirmed when
                // staff marks the order as delivered. No real money moves here.
                if (validDelivery && "CASH_ON_DELIVERY".equals(method)
                        && paymentStatus == PaymentStatus.PENDING) {
                    try (PreparedStatement stmt = conn.prepareStatement(
                            "UPDATE payments SET status = 'PAID', "
                            + "paid_at = CURRENT_TIMESTAMP WHERE id = ? AND status = 'PENDING'")) {
                        stmt.setInt(1, paymentId);
                        if (stmt.executeUpdate() != 1) {
                            throw new SQLException("Unable to record COD payment.");
                        }
                    }
                }

                try (PreparedStatement stmt = conn.prepareStatement(
                        "UPDATE orders SET status = ? WHERE id = ? AND status = ?")) {
                    stmt.setString(1, status.name());
                    stmt.setInt(2, orderId);
                    stmt.setString(3, currentStatus.name());
                    if (stmt.executeUpdate() != 1) {
                        throw new SQLException("Order status could not be updated.");
                    }
                }

                conn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                rollbackQuietly(conn, e);
                throw e;
            }
        }
    }

    /**
     * Simulate successful CARD payment for the order's actual owner.
     * Updates payment and order together, and prevents duplicate payment.
     * No credit card details or real payment provider are involved.
     */
    public boolean confirmDemoPayment(int orderId, int userId)
            throws SQLException {
        if (orderId <= 0 || userId <= 0) {
            throw new IllegalArgumentException("Invalid order or user.");
        }
        try (Connection conn = DatabaseConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                OrderStatus orderStatus;
                try (PreparedStatement stmt = conn.prepareStatement(
                        "SELECT status FROM orders WHERE id = ? AND user_id = ? FOR UPDATE")) {
                    stmt.setInt(1, orderId);
                    stmt.setInt(2, userId);
                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        orderStatus = OrderStatus.valueOf(rs.getString("status"));
                    }
                }
                if (orderStatus != OrderStatus.PENDING) {
                    throw new SQLException("Only pending orders can be paid.");
                }

                int paymentId;
                try (PreparedStatement stmt = conn.prepareStatement(
                        "SELECT id, method, status FROM payments WHERE order_id = ? FOR UPDATE")) {
                    stmt.setInt(1, orderId);
                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next()) {
                            throw new SQLException("Payment record is missing.");
                        }
                        if (!"CARD".equals(rs.getString("method"))
                                || PaymentStatus.valueOf(rs.getString("status"))
                                   != PaymentStatus.PENDING) {
                            throw new SQLException("Card payment is not available for this order.");
                        }
                        paymentId = rs.getInt("id");
                    }
                }

                try (PreparedStatement stmt = conn.prepareStatement(
                        "UPDATE payments SET status = 'PAID', transaction_id = ?, "
                        + "paid_at = CURRENT_TIMESTAMP WHERE id = ? AND status = 'PENDING'")) {
                    stmt.setString(1, "DEMO-" + UUID.randomUUID());
                    stmt.setInt(2, paymentId);
                    if (stmt.executeUpdate() != 1) {
                        throw new SQLException("Could not confirm demo payment.");
                    }
                }
                try (PreparedStatement stmt = conn.prepareStatement(
                        "UPDATE orders SET status = 'PAID' WHERE id = ? AND status = 'PENDING'")) {
                    stmt.setInt(1, orderId);
                    if (stmt.executeUpdate() != 1) {
                        throw new SQLException("Could not mark order as paid.");
                    }
                }
                conn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                rollbackQuietly(conn, e);
                throw e;
            }
        }
    }

    /**
     * Cancel an unpaid, pending order and restore all its reserved stock
     * exactly once. Paid or shipped orders cannot be cancelled here.
     */
    public boolean cancelPendingOrder(int orderId) throws SQLException {
        if (orderId <= 0) {
            throw new IllegalArgumentException("Invalid order ID.");
        }
        try (Connection conn = DatabaseConnection.getConnection()) {
            conn.setAutoCommit(false);
            try {
                OrderStatus currentStatus;
                try (PreparedStatement stmt = conn.prepareStatement(
                        "SELECT status FROM orders WHERE id = ? FOR UPDATE")) {
                    stmt.setInt(1, orderId);
                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next()) {
                            conn.rollback();
                            return false;
                        }
                        currentStatus = OrderStatus.valueOf(rs.getString("status"));
                    }
                }
                if (currentStatus != OrderStatus.PENDING) {
                    throw new SQLException("Only pending, unpaid orders can be cancelled.");
                }

                try (PreparedStatement stmt = conn.prepareStatement(
                        "SELECT status FROM payments WHERE order_id = ? FOR UPDATE")) {
                    stmt.setInt(1, orderId);
                    try (ResultSet rs = stmt.executeQuery()) {
                        if (!rs.next() || !"PENDING".equals(rs.getString("status"))) {
                            throw new SQLException("Cannot cancel an order with a non-pending payment.");
                        }
                    }
                }

                // Lock inventory rows in deterministic order to reduce deadlocks.
                String stockSql = "SELECT i.product_id FROM inventory i "
                        + "JOIN order_items oi ON oi.product_id = i.product_id "
                        + "WHERE oi.order_id = ? ORDER BY i.product_id FOR UPDATE";
                try (PreparedStatement stmt = conn.prepareStatement(stockSql)) {
                    stmt.setInt(1, orderId);
                    try (ResultSet rs = stmt.executeQuery()) {
                        while (rs.next()) {
                            // Row locks are held until commit.
                        }
                    }
                }
                String restoreSql = "UPDATE inventory i JOIN order_items oi "
                        + "ON oi.product_id = i.product_id "
                        + "SET i.quantity = i.quantity + oi.quantity, "
                        + "i.last_updated = CURRENT_TIMESTAMP WHERE oi.order_id = ?";
                try (PreparedStatement stmt = conn.prepareStatement(restoreSql)) {
                    stmt.setInt(1, orderId);
                    // An order always has one or more items.
                    if (stmt.executeUpdate() < 1) {
                        throw new SQLException("Failed to restore inventory.");
                    }
                }
                try (PreparedStatement stmt = conn.prepareStatement(
                        "UPDATE orders SET status = 'CANCELLED' "
                        + "WHERE id = ? AND status = 'PENDING'")) {
                    stmt.setInt(1, orderId);
                    if (stmt.executeUpdate() != 1) {
                        throw new SQLException("Could not cancel order.");
                    }
                }
                conn.commit();
                return true;
            } catch (SQLException | RuntimeException e) {
                rollbackQuietly(conn, e);
                throw e;
            }
        }
    }

    /** Keep the original failure and attach rollback problems if any. */
    private void rollbackQuietly(Connection conn, Exception original) {
        try {
            conn.rollback();
        } catch (SQLException rollbackError) {
            original.addSuppressed(rollbackError);
        }
    }

    /**
     * Count orders with a specific status.
     */
    public int countByStatus(OrderStatus status)
            throws SQLException {

        if (status == null) {
            throw new IllegalArgumentException(
                    "Order status is required."
            );
        }

        String sql = """
                SELECT COUNT(*)
                FROM orders
                WHERE status = ?
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql)) {

            stmt.setString(1, status.name());

            try (ResultSet rs = stmt.executeQuery()) {

                if (rs.next()) {
                    return rs.getInt(1);
                }
            }
        }

        return 0;
    }

    /**
     * Calculate total sales from paid payments.
     *
     * Cancelled orders are excluded.
     */
    public BigDecimal sumTotalSales() throws SQLException {

        String sql = """
                SELECT COALESCE(SUM(o.total_amount), 0)
                FROM orders o
                JOIN payments p ON o.id = p.order_id
                WHERE p.status = 'PAID'
                  AND o.status <> 'CANCELLED'
                """;

        try (Connection conn = DatabaseConnection.getConnection();
             PreparedStatement stmt = conn.prepareStatement(sql);
             ResultSet rs = stmt.executeQuery()) {

            if (rs.next()) {
                return rs.getBigDecimal(1);
            }
        }

        return BigDecimal.ZERO;
    }

    /**
     * Create an order using one JDBC transaction.
     *
     * Steps:
     * 1. Validate customer
     * 2. Lock customer cart
     * 3. Read cart items
     * 4. Lock and validate inventory
     * 5. Calculate total using database prices
     * 6. Insert order
     * 7. Insert order items
     * 8. Insert payment
     * 9. Decrease inventory
     * 10. Clear cart
     * 11. Commit
     *
     * On failure, all changes are rolled back.
     *
     * Both CARD and CASH_ON_DELIVERY start as PENDING.
     * CARD is paid later with confirmDemoPayment().
     */
    public Order createOrder(
            int userId,
            String shippingAddress,
            String paymentMethod,
            PaymentStatus paymentStatus
    ) throws SQLException {

        // Validate required input.
        if (userId <= 0) {
            throw new IllegalArgumentException(
                    "Invalid user."
            );
        }

        if (shippingAddress == null ||
                shippingAddress.trim().isEmpty()) {

            throw new IllegalArgumentException(
                    "Shipping address is required."
            );
        }

        shippingAddress = shippingAddress.trim();

        if (shippingAddress.length() > 500) {
            throw new IllegalArgumentException(
                    "Shipping address is too long."
            );
        }

        if (paymentMethod == null || paymentStatus == null) {
            throw new IllegalArgumentException(
                    "Payment information is required."
            );
        }

        // Validate supported payment combinations.
        if ("CASH_ON_DELIVERY".equals(paymentMethod)) {

            if (paymentStatus != PaymentStatus.PENDING) {
                throw new IllegalArgumentException(
                        "Cash payment must start as PENDING."
                );
            }

        } else if ("CARD".equals(paymentMethod)) {

            if (paymentStatus != PaymentStatus.PENDING) {
                throw new IllegalArgumentException(
                        "Card payment must start as PENDING."
                );
            }

        } else {
            throw new IllegalArgumentException(
                    "Invalid payment method."
            );
        }

        try (Connection conn = DatabaseConnection.getConnection()) {

            conn.setAutoCommit(false);

            try {

                // =====================================
                // 1. VALIDATE CUSTOMER
                // =====================================

                String userSql = """
                        SELECT role, is_active
                        FROM users
                        WHERE id = ?
                        """;

                try (PreparedStatement stmt =
                             conn.prepareStatement(userSql)) {

                    stmt.setInt(1, userId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (!rs.next()) {
                            throw new SQLException(
                                    "User not found."
                            );
                        }

                        if (!rs.getBoolean("is_active")) {
                            throw new SQLException(
                                    "Account disabled."
                            );
                        }

                        if (!"CUSTOMER".equals(rs.getString("role"))) {
                            throw new SQLException(
                                    "Only customers can place orders."
                            );
                        }
                    }
                }

                // =====================================
                // 2. LOCK CUSTOMER CART
                // =====================================

                int cartId;

                String cartSql = """
                        SELECT id
                        FROM carts
                        WHERE user_id = ?
                        FOR UPDATE
                        """;

                try (PreparedStatement stmt =
                             conn.prepareStatement(cartSql)) {

                    stmt.setInt(1, userId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (!rs.next()) {
                            throw new SQLException(
                                    "Shopping cart not found."
                            );
                        }

                        cartId = rs.getInt("id");
                    }
                }

                // =====================================
                // 3. READ CART ITEMS
                // =====================================

                List<int[]> cartItems = new ArrayList<>();

                String cartItemsSql = """
                        SELECT product_id, quantity
                        FROM cart_items
                        WHERE cart_id = ?
                        ORDER BY product_id
                        FOR UPDATE
                        """;

                try (PreparedStatement stmt =
                             conn.prepareStatement(cartItemsSql)) {

                    stmt.setInt(1, cartId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        while (rs.next()) {

                            cartItems.add(new int[]{
                                    rs.getInt("product_id"),
                                    rs.getInt("quantity")
                            });
                        }
                    }
                }

                if (cartItems.isEmpty()) {
                    throw new SQLException(
                            "Shopping cart is empty."
                    );
                }

                // =====================================
                // 4. VALIDATE PRODUCTS AND INVENTORY
                // =====================================

                List<OrderItem> orderItems = new ArrayList<>();

                BigDecimal totalAmount = BigDecimal.ZERO;

                String productSql = """
                        SELECT
                            p.id,
                            p.name,
                            p.price,
                            p.is_active,
                            i.quantity AS stock
                        FROM products p
                        JOIN inventory i
                            ON i.product_id = p.id
                        WHERE p.id = ?
                        FOR UPDATE
                        """;

                for (int[] cartItem : cartItems) {

                    int productId = cartItem[0];
                    int quantity = cartItem[1];

                    if (quantity <= 0) {
                        throw new SQLException(
                                "Invalid product quantity."
                        );
                    }

                    try (PreparedStatement stmt =
                                 conn.prepareStatement(productSql)) {

                        stmt.setInt(1, productId);

                        try (ResultSet rs = stmt.executeQuery()) {

                            if (!rs.next()) {
                                throw new SQLException(
                                        "Product not found: " + productId
                                );
                            }

                            if (!rs.getBoolean("is_active")) {
                                throw new SQLException(
                                        "A product in your cart is unavailable."
                                );
                            }

                            int availableStock = rs.getInt("stock");

                            if (availableStock < quantity) {
                                throw new SQLException(
                                        "Insufficient stock for: "
                                        + rs.getString("name")
                                );
                            }

                            BigDecimal price =
                                    rs.getBigDecimal("price");

                            String productName =
                                    rs.getString("name");

                            OrderItem item = new OrderItem();

                            item.setProductId(productId);
                            item.setProductName(productName);
                            item.setQuantity(quantity);
                            item.setPrice(price);

                            orderItems.add(item);

                            totalAmount = totalAmount.add(
                                    item.calculateSubtotal()
                            );
                        }
                    }
                }

                // =====================================
                // 5. DETERMINE ORDER STATUS
                // =====================================

                OrderStatus orderStatus = OrderStatus.PENDING;

                // =====================================
                // 6. INSERT ORDER
                // =====================================

                int orderId;

                String insertOrderSql = """
                        INSERT INTO orders
                        (user_id, order_date, total_amount,
                         status, shipping_address)
                        VALUES (?, CURRENT_TIMESTAMP, ?, ?, ?)
                        """;

                try (PreparedStatement stmt =
                             conn.prepareStatement(
                                     insertOrderSql,
                                     Statement.RETURN_GENERATED_KEYS)) {

                    stmt.setInt(1, userId);
                    stmt.setBigDecimal(2, totalAmount);
                    stmt.setString(3, orderStatus.name());
                    stmt.setString(4, shippingAddress);

                    int rows = stmt.executeUpdate();

                    if (rows != 1) {
                        throw new SQLException(
                                "Failed to create order."
                        );
                    }

                    try (ResultSet keys = stmt.getGeneratedKeys()) {

                        if (!keys.next()) {
                            throw new SQLException(
                                    "Failed to retrieve order ID."
                            );
                        }

                        orderId = keys.getInt(1);
                    }
                }

                // =====================================
                // 7. INSERT ORDER ITEMS
                // =====================================

                String insertItemSql = """
                        INSERT INTO order_items
                        (order_id, product_id, product_name,
                         quantity, price)
                        VALUES (?, ?, ?, ?, ?)
                        """;

                for (OrderItem item : orderItems) {

                    try (PreparedStatement stmt =
                                 conn.prepareStatement(
                                         insertItemSql,
                                         Statement.RETURN_GENERATED_KEYS)) {

                        stmt.setInt(1, orderId);
                        stmt.setInt(2, item.getProductId());
                        stmt.setString(3, item.getProductName());
                        stmt.setInt(4, item.getQuantity());
                        stmt.setBigDecimal(5, item.getPrice());

                        int rows = stmt.executeUpdate();

                        if (rows != 1) {
                            throw new SQLException(
                                    "Failed to save order item."
                            );
                        }

                        try (ResultSet keys = stmt.getGeneratedKeys()) {

                            if (keys.next()) {
                                item.setId(keys.getInt(1));
                            }
                        }

                        item.setOrderId(orderId);
                    }
                }

                // =====================================
                // 8. INSERT PAYMENT
                // =====================================

                String transactionId = null;

                // Assigned only when simulated card payment is confirmed.

                String insertPaymentSql = """
                        INSERT INTO payments
                        (order_id, method, amount, status,
                         transaction_id, paid_at)
                        VALUES (?, ?, ?, ?, ?,
                            CASE
                                WHEN ? = 'PAID'
                                THEN CURRENT_TIMESTAMP
                                ELSE NULL
                            END
                        )
                        """;

                try (PreparedStatement stmt =
                             conn.prepareStatement(insertPaymentSql)) {

                    stmt.setInt(1, orderId);
                    stmt.setString(2, paymentMethod);
                    stmt.setBigDecimal(3, totalAmount);
                    stmt.setString(4, paymentStatus.name());
                    stmt.setString(5, transactionId);
                    stmt.setString(6, paymentStatus.name());

                    int rows = stmt.executeUpdate();

                    if (rows != 1) {
                        throw new SQLException(
                                "Failed to create payment."
                        );
                    }
                }

                // =====================================
                // 9. DECREASE INVENTORY
                // =====================================

                String updateInventorySql = """
                        UPDATE inventory
                        SET quantity = quantity - ?,
                            last_updated = CURRENT_TIMESTAMP
                        WHERE product_id = ?
                          AND quantity >= ?
                        """;

                for (OrderItem item : orderItems) {

                    try (PreparedStatement stmt =
                                 conn.prepareStatement(
                                         updateInventorySql)) {

                        stmt.setInt(1, item.getQuantity());
                        stmt.setInt(2, item.getProductId());
                        stmt.setInt(3, item.getQuantity());

                        int rows = stmt.executeUpdate();

                        if (rows != 1) {
                            throw new SQLException(
                                    "Failed to update inventory."
                            );
                        }
                    }
                }

                // =====================================
                // 10. CLEAR SHOPPING CART
                // =====================================

                String clearCartSql = """
                        DELETE FROM cart_items
                        WHERE cart_id = ?
                        """;

                try (PreparedStatement stmt =
                             conn.prepareStatement(clearCartSql)) {

                    stmt.setInt(1, cartId);
                    stmt.executeUpdate();
                }

                String resetTotalSql = """
                        UPDATE carts
                        SET total_amount = 0,
                            updated_at = CURRENT_TIMESTAMP
                        WHERE id = ?
                        """;

                try (PreparedStatement stmt =
                             conn.prepareStatement(resetTotalSql)) {

                    stmt.setInt(1, cartId);

                    if (stmt.executeUpdate() != 1) {
                        throw new SQLException(
                                "Failed to reset shopping cart."
                        );
                    }
                }

                // =====================================
                // 11. FETCH CREATED ORDER
                // =====================================

                Order order = null;

                String createdOrderSql = """
                        SELECT *
                        FROM orders
                        WHERE id = ?
                        """;

                try (PreparedStatement stmt =
                             conn.prepareStatement(createdOrderSql)) {

                    stmt.setInt(1, orderId);

                    try (ResultSet rs = stmt.executeQuery()) {

                        if (rs.next()) {
                            order = mapOrder(rs);
                        }
                    }
                }

                if (order == null) {
                    throw new SQLException(
                            "Could not retrieve created order."
                    );
                }

                order.setItems(orderItems);

                // =====================================
                // 12. COMMIT TRANSACTION
                // =====================================

                conn.commit();

                return order;

            } catch (SQLException | RuntimeException e) {

                try {
                    conn.rollback();
                } catch (SQLException rollbackError) {
                    e.addSuppressed(rollbackError);
                }

                throw e;
            }
        }
    }

    /**
     * Convert a ResultSet row into an Order object.
     */
    private Order mapOrder(ResultSet rs) throws SQLException {

        Order order = new Order();

        order.setId(rs.getInt("id"));
        order.setUserId(rs.getInt("user_id"));
        order.setTotalAmount(rs.getBigDecimal("total_amount"));

        order.setStatus(
                OrderStatus.valueOf(rs.getString("status"))
        );

        order.setShippingAddress(
                rs.getString("shipping_address")
        );

        Timestamp orderDate = rs.getTimestamp("order_date");

        if (orderDate != null) {
            order.setOrderDate(orderDate.toLocalDateTime());
        }

        return order;
    }

    /**
     * Convert a ResultSet row into an OrderItem object.
     */
    private OrderItem mapOrderItem(ResultSet rs)
            throws SQLException {

        OrderItem item = new OrderItem();

        item.setId(rs.getInt("id"));
        item.setOrderId(rs.getInt("order_id"));
        item.setProductId(rs.getInt("product_id"));

        item.setProductName(
                rs.getString("product_name")
        );

        item.setQuantity(rs.getInt("quantity"));
        item.setPrice(rs.getBigDecimal("price"));

        return item;
    }
}