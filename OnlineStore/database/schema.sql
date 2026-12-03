USE onlinestore;

-- 1) Single-table user inheritance: CUSTOMER, DELIVERY, ADMIN, MANAGER.
CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    username VARCHAR(50) NOT NULL,
    email VARCHAR(255) NOT NULL,
    password VARCHAR(255) NOT NULL,
    role VARCHAR(20) NOT NULL DEFAULT 'CUSTOMER',
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    phone VARCHAR(20) NULL,
    vehicle VARCHAR(100) NULL,
    address VARCHAR(500) NULL,
    loyalty_points INT NULL DEFAULT 0,
    admin_level INT NULL,
    department VARCHAR(100) NULL,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    last_login DATETIME NULL,
    CONSTRAINT uq_users_username UNIQUE (username),
    CONSTRAINT uq_users_email UNIQUE (email),
    CONSTRAINT chk_users_username CHECK (username NOT LIKE '%@%'),
    CONSTRAINT chk_users_role CHECK (role IN ('MANAGER','ADMIN','CUSTOMER','DELIVERY')),
    CONSTRAINT chk_users_loyalty_points CHECK (loyalty_points IS NULL OR loyalty_points >= 0),
    CONSTRAINT chk_users_admin_level CHECK (admin_level IS NULL OR admin_level >= 0)
) ENGINE=InnoDB;

-- 2) Category -> products (1:N).
CREATE TABLE IF NOT EXISTS categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description VARCHAR(500) NULL
) ENGINE=InnoDB;

-- 3) Products and their category.
CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(150) NOT NULL,
    description VARCHAR(1000) NULL,
    price DECIMAL(10,2) NOT NULL,
    image_url VARCHAR(2048) NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    category_id INT NOT NULL,
    KEY idx_products_category (category_id),
    CONSTRAINT fk_products_category FOREIGN KEY (category_id)
      REFERENCES categories(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_products_price CHECK (price >= 0)
) ENGINE=InnoDB;

-- 4) One inventory row per product.
CREATE TABLE IF NOT EXISTS inventory (
    id INT AUTO_INCREMENT PRIMARY KEY,
    quantity INT NOT NULL DEFAULT 0,
    last_updated DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    product_id INT NOT NULL,
    CONSTRAINT uq_inventory_product UNIQUE (product_id),
    CONSTRAINT fk_inventory_product FOREIGN KEY (product_id)
      REFERENCES products(id) ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT chk_inventory_quantity CHECK (quantity >= 0)
) ENGINE=InnoDB;

-- 5) At most one cart per user; created when first requested.
CREATE TABLE IF NOT EXISTS carts (
    id INT AUTO_INCREMENT PRIMARY KEY,
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    updated_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    user_id INT NOT NULL,
    CONSTRAINT uq_carts_user UNIQUE (user_id),
    CONSTRAINT fk_carts_user FOREIGN KEY (user_id)
      REFERENCES users(id) ON DELETE CASCADE ON UPDATE RESTRICT,
    CONSTRAINT chk_carts_total CHECK (total_amount >= 0)
) ENGINE=InnoDB;

-- 6) Cart-Product junction: id PK + unique pair (matches CartItem.java).
CREATE TABLE IF NOT EXISTS cart_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    quantity INT NOT NULL,
    cart_id INT NOT NULL,
    product_id INT NOT NULL,
    CONSTRAINT uq_cart_items_pair UNIQUE (cart_id, product_id),
    KEY idx_cart_items_product (product_id),
    CONSTRAINT fk_cart_items_cart FOREIGN KEY (cart_id)
      REFERENCES carts(id) ON DELETE CASCADE ON UPDATE RESTRICT,
    -- RESTRICT prevents deleting a product while cart items still reference it.
    CONSTRAINT fk_cart_items_product FOREIGN KEY (product_id)
      REFERENCES products(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_cart_items_quantity CHECK (quantity > 0)
) ENGINE=InnoDB;

-- 7) Historical orders must not disappear when someone deletes a user.
CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_date DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    total_amount DECIMAL(12,2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    shipping_address VARCHAR(500) NOT NULL,
    user_id INT NOT NULL,
    KEY idx_orders_user (user_id),
    CONSTRAINT fk_orders_user FOREIGN KEY (user_id)
      REFERENCES users(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_orders_total CHECK (total_amount >= 0),
    CONSTRAINT chk_orders_status CHECK (status IN ('PENDING','PAID','SHIPPED','DELIVERED','CANCELLED'))
) ENGINE=InnoDB;

-- 8) Snapshot purchase price and name; do not recalculate from products later.
CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    quantity INT NOT NULL,
    price DECIMAL(10,2) NOT NULL,
    product_name VARCHAR(150) NOT NULL,
    order_id INT NOT NULL,
    product_id INT NOT NULL,
    KEY idx_order_items_order (order_id),
    KEY idx_order_items_product (product_id),
    CONSTRAINT fk_order_items_order FOREIGN KEY (order_id)
      REFERENCES orders(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_order_items_product FOREIGN KEY (product_id)
      REFERENCES products(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_order_items_quantity CHECK (quantity > 0),
    CONSTRAINT chk_order_items_price CHECK (price >= 0)
) ENGINE=InnoDB;

-- 9) Payment: one per order. No card number/CVV/expiry columns.
CREATE TABLE IF NOT EXISTS payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    method VARCHAR(30) NOT NULL,
    amount DECIMAL(12,2) NOT NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PENDING',
    transaction_id VARCHAR(100) NULL,
    paid_at DATETIME NULL,
    order_id INT NOT NULL,
    CONSTRAINT uq_payments_order UNIQUE (order_id),
    CONSTRAINT fk_payments_order FOREIGN KEY (order_id)
      REFERENCES orders(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT chk_payments_method CHECK (method IN ('CASH_ON_DELIVERY','CARD')),
    CONSTRAINT chk_payments_status CHECK (status IN ('PENDING','PAID','FAILED','REFUNDED')),
    CONSTRAINT chk_payments_amount CHECK (amount >= 0)
) ENGINE=InnoDB;

-- 10) At most one shipment per order; delivery worker can be unassigned.
CREATE TABLE IF NOT EXISTS shipments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    carrier VARCHAR(100) NULL,
    tracking_number VARCHAR(100) NULL,
    status VARCHAR(20) NOT NULL DEFAULT 'PREPARING',
    shipped_date DATETIME NULL,
    estimated_delivery DATETIME NULL,
    order_id INT NOT NULL,
    delivery_user_id INT NULL,
    CONSTRAINT uq_shipments_order UNIQUE (order_id),
    KEY idx_shipments_delivery_user (delivery_user_id),
    CONSTRAINT fk_shipments_order FOREIGN KEY (order_id)
      REFERENCES orders(id) ON DELETE RESTRICT ON UPDATE RESTRICT,
    CONSTRAINT fk_shipments_delivery_user FOREIGN KEY (delivery_user_id)
      REFERENCES users(id) ON DELETE SET NULL ON UPDATE RESTRICT,
    CONSTRAINT chk_shipments_status CHECK (status IN ('PREPARING','IN_TRANSIT','DELIVERED','FAILED'))
) ENGINE=InnoDB;

-- Only one initial data record; no SELECT, no BCrypt.
-- Run this INSERT once. Re-running it will raise a duplicate-key error if mahmoud exists.
INSERT INTO users
    (username, email, password, role, is_active, phone, vehicle,
     address, loyalty_points, admin_level, department)
VALUES
    ('mahmoud', 'mahmoud@gmail.com', '12345678', 'MANAGER',
     TRUE, NULL, NULL, NULL, 0, 2, 'Management');