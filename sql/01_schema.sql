USE olist_dw;

CREATE TABLE dim_customer (
    customer_key INT AUTO_INCREMENT PRIMARY KEY,
    customer_unique_id VARCHAR(32) NOT NULL UNIQUE,
    city VARCHAR(100),
    state VARCHAR(2)
);

CREATE TABLE dim_product (
    product_key INT AUTO_INCREMENT PRIMARY KEY,
    product_id VARCHAR(32) NOT NULL UNIQUE,
    category_name VARCHAR(100),
    category_name_english VARCHAR(100),
    product_weight_g INT
);

CREATE TABLE dim_seller (
    seller_key INT AUTO_INCREMENT PRIMARY KEY,
    seller_id VARCHAR(32) NOT NULL UNIQUE,
    city VARCHAR(100),
    state VARCHAR(2)
);

CREATE TABLE dim_date (
    date_key INT PRIMARY KEY,
    full_date DATE NOT NULL UNIQUE,
    year INT,
    month INT,
    quarter INT,
    day INT,
    weekday VARCHAR(10)
);

CREATE TABLE fact_orders (
    order_id VARCHAR(32) PRIMARY KEY,
    customer_key INT NOT NULL,
    purchase_date_key INT NOT NULL,
    order_status VARCHAR(20),
    purchased_at DATETIME,
    delivered_at DATETIME NULL,
    estimated_delivery_at DATETIME,
    delay_days DECIMAL(8,2) NULL,
    is_late TINYINT NULL,
    items_total DECIMAL(12,2),
    freight_total DECIMAL(12,2),
    payment_total DECIMAL(12,2),
    review_score DECIMAL(3,2) NULL,

    CONSTRAINT fk_orders_customer
        FOREIGN KEY (customer_key)
        REFERENCES dim_customer(customer_key),

    CONSTRAINT fk_orders_purchase_date
        FOREIGN KEY (purchase_date_key)
        REFERENCES dim_date(date_key)
);

CREATE TABLE fact_order_items (
    order_id VARCHAR(32) NOT NULL,
    order_item_id INT NOT NULL,
    product_key INT NOT NULL,
    seller_key INT NOT NULL,
    price DECIMAL(10,2),
    freight_value DECIMAL(10,2),

    PRIMARY KEY (order_id, order_item_id),

    CONSTRAINT fk_items_order
        FOREIGN KEY (order_id)
        REFERENCES fact_orders(order_id),

    CONSTRAINT fk_items_product
        FOREIGN KEY (product_key)
        REFERENCES dim_product(product_key),

    CONSTRAINT fk_items_seller
        FOREIGN KEY (seller_key)
        REFERENCES dim_seller(seller_key)
);