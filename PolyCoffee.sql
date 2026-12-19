DROP TABLE IF EXISTS reviews CASCADE;
DROP TABLE IF EXISTS inventory_transactions CASCADE;
DROP TABLE IF EXISTS order_vouchers CASCADE;
DROP TABLE IF EXISTS vouchers CASCADE;
DROP TABLE IF EXISTS order_item_toppings CASCADE;
DROP TABLE IF EXISTS order_items CASCADE;
DROP TABLE IF EXISTS orders CASCADE;
DROP TABLE IF EXISTS pagers CASCADE;
DROP TABLE IF EXISTS recipes CASCADE;
DROP TABLE IF EXISTS toppings CASCADE;
DROP TABLE IF EXISTS ingredients CASCADE;
DROP TABLE IF EXISTS product_sizes CASCADE;
DROP TABLE IF EXISTS products CASCADE;
DROP TABLE IF EXISTS categories CASCADE;
DROP TABLE IF EXISTS shifts CASCADE;
DROP TABLE IF EXISTS users CASCADE;
DROP TABLE IF EXISTS roles CASCADE;

CREATE TABLE roles (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE users (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    username VARCHAR(100) NOT NULL UNIQUE,
    password VARCHAR(255) NOT NULL,
    full_name VARCHAR(255) NOT NULL,
    email VARCHAR(255) UNIQUE,
    phone VARCHAR(20) UNIQUE,
    role_id INT NOT NULL REFERENCES roles(id),
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    loyalty_points INT NOT NULL DEFAULT 0,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE shifts (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id),
    shift_name VARCHAR(100) NOT NULL,
    start_time TIMESTAMP NOT NULL,
    end_time TIMESTAMP,
    initial_cash DECIMAL(12,2) NOT NULL DEFAULT 0,
    actual_cash DECIMAL(12,2),
    status VARCHAR(50) NOT NULL DEFAULT 'OPEN'
        CHECK (status IN ('OPEN', 'CLOSED'))
);

CREATE TABLE categories (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE products (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    category_id INT NOT NULL REFERENCES categories(id),
    name VARCHAR(255) NOT NULL,
    description TEXT,
    image_url VARCHAR(500),
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE product_sizes (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_id INT NOT NULL REFERENCES products(id) ON DELETE CASCADE,
    size VARCHAR(10) NOT NULL CHECK (size IN ('S', 'M', 'L')),
    price DECIMAL(12,2) NOT NULL CHECK (price >= 0),
    is_available BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT uq_product_sizes_product_size UNIQUE (product_id, size)
);

CREATE TABLE ingredients (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    item_type VARCHAR(100) NOT NULL,
    unit VARCHAR(50) NOT NULL,
    stock_quantity DECIMAL(12,3) NOT NULL DEFAULT 0,
    min_stock DECIMAL(12,3) NOT NULL DEFAULT 0
);

CREATE TABLE toppings (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    name VARCHAR(150) NOT NULL UNIQUE,
    price DECIMAL(12,2) NOT NULL CHECK (price >= 0),
    ingredient_id INT REFERENCES ingredients(id),
    quantity_required DECIMAL(12,3) DEFAULT 0,
    is_available BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE TABLE recipes (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    product_size_id INT NOT NULL REFERENCES product_sizes(id) ON DELETE CASCADE,
    ingredient_id INT NOT NULL REFERENCES ingredients(id),
    quantity_required DECIMAL(12,3) NOT NULL CHECK (quantity_required > 0),
    CONSTRAINT uq_recipes_size_ingredient UNIQUE (product_size_id, ingredient_id)
);

CREATE TABLE pagers (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    pager_number VARCHAR(50) NOT NULL UNIQUE,
    status VARCHAR(50) NOT NULL DEFAULT 'AVAILABLE'
        CHECK (status IN ('AVAILABLE', 'IN_USE', 'BROKEN'))
);

CREATE TABLE orders (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    customer_id INT REFERENCES users(id),
    staff_id INT REFERENCES users(id),
    shift_id INT REFERENCES shifts(id),
    pager_id INT REFERENCES pagers(id),
    order_type VARCHAR(50) NOT NULL
        CHECK (order_type IN ('DINE_IN', 'TAKEAWAY', 'DELIVERY')),
    total_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    discount_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    final_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    status VARCHAR(50) NOT NULL DEFAULT 'PENDING'
        CHECK (status IN ('PENDING', 'PREPARING', 'READY', 'COMPLETED', 'CANCELLED')),
    payment_method VARCHAR(50) NOT NULL
        CHECK (payment_method IN ('CASH', 'BANK_TRANSFER', 'E_WALLET', 'CARD')),
    customer_name VARCHAR(255),
    customer_phone VARCHAR(20),
    note TEXT,
    order_date TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE order_items (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    product_size_id INT NOT NULL REFERENCES product_sizes(id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(12,2) NOT NULL,
    sugar_level VARCHAR(50),
    ice_level VARCHAR(50),
    subtotal DECIMAL(12,2) NOT NULL
);

CREATE TABLE order_item_toppings (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    order_item_id INT NOT NULL REFERENCES order_items(id) ON DELETE CASCADE,
    topping_id INT NOT NULL REFERENCES toppings(id),
    quantity INT NOT NULL DEFAULT 1 CHECK (quantity > 0),
    unit_price DECIMAL(12,2) NOT NULL,
    CONSTRAINT uq_order_item_toppings_item_topping UNIQUE (order_item_id, topping_id)
);

CREATE TABLE vouchers (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    code VARCHAR(100) NOT NULL UNIQUE,
    discount_type VARCHAR(50) NOT NULL
        CHECK (discount_type IN ('PERCENT', 'FIXED_AMOUNT')),
    discount_value DECIMAL(12,2) NOT NULL,
    max_discount_amount DECIMAL(12,2),
    min_order_value DECIMAL(12,2) NOT NULL DEFAULT 0,
    points_required INT NOT NULL DEFAULT 0,
    usage_limit INT,
    used_count INT NOT NULL DEFAULT 0,
    start_date DATE NOT NULL,
    expiry_date DATE NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT ck_vouchers_dates CHECK (expiry_date >= start_date)
);

CREATE TABLE order_vouchers (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    voucher_id INT NOT NULL REFERENCES vouchers(id),
    order_id INT NOT NULL REFERENCES orders(id) ON DELETE CASCADE,
    discount_applied DECIMAL(12,2) NOT NULL,
    applied_at TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_order_vouchers_order_voucher UNIQUE (order_id, voucher_id)
);

CREATE TABLE inventory_transactions (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    ingredient_id INT NOT NULL REFERENCES ingredients(id),
    user_id INT REFERENCES users(id),
    order_id INT REFERENCES orders(id),
    transaction_type VARCHAR(50) NOT NULL
        CHECK (transaction_type IN ('IMPORT', 'EXPORT_ORDER', 'WASTE', 'ADJUSTMENT')),
    quantity_change DECIMAL(12,3) NOT NULL,
    note TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW()
);

CREATE TABLE reviews (
    id INT GENERATED ALWAYS AS IDENTITY PRIMARY KEY,
    user_id INT NOT NULL REFERENCES users(id),
    product_id INT NOT NULL REFERENCES products(id),
    order_id INT NOT NULL REFERENCES orders(id),
    rating INT NOT NULL CHECK (rating BETWEEN 1 AND 5),
    comment TEXT,
    created_at TIMESTAMP NOT NULL DEFAULT NOW(),
    CONSTRAINT uq_reviews_user_product_order UNIQUE (user_id, product_id, order_id)
);

ALTER TABLE roles ENABLE ROW LEVEL SECURITY;
ALTER TABLE users ENABLE ROW LEVEL SECURITY;
ALTER TABLE shifts ENABLE ROW LEVEL SECURITY;
ALTER TABLE categories ENABLE ROW LEVEL SECURITY;
ALTER TABLE products ENABLE ROW LEVEL SECURITY;
ALTER TABLE product_sizes ENABLE ROW LEVEL SECURITY;
ALTER TABLE ingredients ENABLE ROW LEVEL SECURITY;
ALTER TABLE toppings ENABLE ROW LEVEL SECURITY;
ALTER TABLE recipes ENABLE ROW LEVEL SECURITY;
ALTER TABLE pagers ENABLE ROW LEVEL SECURITY;
ALTER TABLE orders ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_items ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_item_toppings ENABLE ROW LEVEL SECURITY;
ALTER TABLE vouchers ENABLE ROW LEVEL SECURITY;
ALTER TABLE order_vouchers ENABLE ROW LEVEL SECURITY;
ALTER TABLE inventory_transactions ENABLE ROW LEVEL SECURITY;
ALTER TABLE reviews ENABLE ROW LEVEL SECURITY;

INSERT INTO roles (name, description) VALUES
('ADMIN', 'Quản trị viên hệ thống'),
('STAFF', 'Nhân viên bán hàng tại quầy');

INSERT INTO users (username, password, full_name, email, phone, role_id) VALUES
('admin', '123456', 'Quản trị viên', 'admin@polycoffee.vn', '0900000001', 1),
('staff01', '123456', 'Nhân viên 01', 'staff01@polycoffee.vn', '0900000002', 2);
