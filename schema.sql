-- ================================
-- BookHaven Database Schema
-- ================================

-- Drop existing tables if re-running
DROP TABLE IF EXISTS inventory_transactions, payments, order_items, orders,
addresses, customers, book_categories, categories, book_authors,
books, authors, publishers CASCADE;

-- ----------------
-- Publishers
-- ----------------
CREATE TABLE publishers (
    publisher_id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL UNIQUE,
    website VARCHAR(255),
    created_at TIMESTAMPTZ DEFAULT now()
);

-- ----------------
-- Authors
-- ----------------
CREATE TABLE authors (
    author_id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    bio TEXT,
    birth_date DATE,
    created_at TIMESTAMPTZ DEFAULT now(),
    UNIQUE (first_name, last_name, birth_date)
);

-- ----------------
-- Books
-- ----------------
CREATE TABLE books (
    book_id SERIAL PRIMARY KEY,
    isbn VARCHAR(13) UNIQUE,
    title VARCHAR(255) NOT NULL,
    subtitle VARCHAR(255),
    description TEXT,
    publisher_id INT REFERENCES publishers(publisher_id) ON DELETE SET NULL,
    publication_date DATE,
    pages INT CHECK (pages > 0),
    language VARCHAR(50),
    list_price DECIMAL(12,2) CHECK (list_price >= 0),
    stock_count INT DEFAULT 0 CHECK (stock_count >= 0),
    created_at TIMESTAMPTZ DEFAULT now(),
    active BOOLEAN DEFAULT TRUE
);

-- ----------------
-- Book ↔ Authors (Many-to-Many)
-- ----------------
CREATE TABLE book_authors (
    book_id INT REFERENCES books(book_id) ON DELETE CASCADE,
    author_id INT REFERENCES authors(author_id) ON DELETE CASCADE,
    author_order SMALLINT DEFAULT 1,
    contrib_role VARCHAR(50) DEFAULT 'Author',
    PRIMARY KEY (book_id, author_id)
);

-- ----------------
-- Categories / Genres
-- ----------------
CREATE TABLE categories (
    category_id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT
);

CREATE TABLE book_categories (
    book_id INT REFERENCES books(book_id) ON DELETE CASCADE,
    category_id INT REFERENCES categories(category_id) ON DELETE CASCADE,
    PRIMARY KEY (book_id, category_id)
);

-- ----------------
-- Customers
-- ----------------
CREATE TABLE customers (
    customer_id SERIAL PRIMARY KEY,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    phone VARCHAR(30),
    created_at TIMESTAMPTZ DEFAULT now(),
    is_active BOOLEAN DEFAULT TRUE
);

-- ----------------
-- Addresses
-- ----------------
CREATE TABLE addresses (
    address_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id) ON DELETE CASCADE,
    line1 VARCHAR(255) NOT NULL,
    line2 VARCHAR(255),
    city VARCHAR(100) NOT NULL,
    state VARCHAR(100),
    postal_code VARCHAR(30),
    country VARCHAR(100) NOT NULL,
    is_billing BOOLEAN DEFAULT FALSE,
    is_shipping BOOLEAN DEFAULT TRUE
);

-- ----------------
-- Orders
-- ----------------
CREATE TABLE orders (
    order_id SERIAL PRIMARY KEY,
    customer_id INT REFERENCES customers(customer_id) ON DELETE SET NULL,
    order_date TIMESTAMPTZ DEFAULT now(),
    status VARCHAR(20) NOT NULL DEFAULT 'pending',
    billing_address_id INT REFERENCES addresses(address_id) ON DELETE SET NULL,
    shipping_address_id INT REFERENCES addresses(address_id) ON DELETE SET NULL,
    total_amount DECIMAL(12,2) CHECK (total_amount >= 0)
);

-- ----------------
-- Order Items
-- ----------------
CREATE TABLE order_items (
    order_item_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id) ON DELETE CASCADE,
    book_id INT REFERENCES books(book_id),
    quantity INT NOT NULL CHECK (quantity > 0),
    unit_price DECIMAL(12,2) NOT NULL CHECK (unit_price >= 0),
    line_total DECIMAL(12,2) NOT NULL CHECK (line_total >= 0)
);

-- ----------------
-- Payments
-- ----------------
CREATE TABLE payments (
    payment_id SERIAL PRIMARY KEY,
    order_id INT REFERENCES orders(order_id) ON DELETE CASCADE,
    payment_date TIMESTAMPTZ DEFAULT now(),
    amount DECIMAL(12,2) NOT NULL CHECK (amount >= 0),
    method VARCHAR(50),
    status VARCHAR(20) DEFAULT 'authorized'
);

-- ----------------
-- Inventory Transactions
-- ----------------
CREATE TABLE inventory_transactions (
    inventory_id SERIAL PRIMARY KEY,
    book_id INT REFERENCES books(book_id) ON DELETE CASCADE,
    change_qty INT NOT NULL,
    reason VARCHAR(255),
    created_at TIMESTAMPTZ DEFAULT now(),
    performed_by VARCHAR(100)
);

-- ----------------
-- Indexes
-- ----------------
CREATE INDEX idx_books_title ON books(title);
CREATE INDEX idx_customers_email ON customers(email);
CREATE INDEX idx_orders_customer_date ON orders(customer_id, order_date);
CREATE INDEX idx_order_items_order ON order_items(order_id);

