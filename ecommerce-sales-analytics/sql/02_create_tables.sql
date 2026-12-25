-- MySQL 8.0.16+; parent tables before children.
CREATE TABLE IF NOT EXISTS `customers` (
    `customer_id` VARCHAR(20) NOT NULL,
    `customer_signup_date` DATE NOT NULL,
    `gender` VARCHAR(100) NOT NULL,
    `age` INT UNSIGNED,
    `age_group` VARCHAR(100) NOT NULL,
    `state` VARCHAR(100) NOT NULL,
    `city` VARCHAR(100) NOT NULL,
    `pincode_prefix` CHAR(3) NOT NULL,
    `customer_segment` VARCHAR(100) NOT NULL,
    `preferred_device` VARCHAR(100),
    `preferred_payment_method` VARCHAR(100) NOT NULL,
    `acquisition_channel` VARCHAR(100) NOT NULL,
    `total_orders` INT UNSIGNED NOT NULL,
    `total_spend` DECIMAL(16,2) NOT NULL,
    `last_order_date` DATE,
    `average_order_value` DECIMAL(16,2) NOT NULL,
    `customer_status` VARCHAR(100) NOT NULL,
    `loyalty_tier` VARCHAR(100) NOT NULL,
    PRIMARY KEY (`customer_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `products` (
    `product_id` VARCHAR(20) NOT NULL,
    `product_name` VARCHAR(150) NOT NULL,
    `category` VARCHAR(100) NOT NULL,
    `subcategory` VARCHAR(100) NOT NULL,
    `brand` VARCHAR(100) NOT NULL,
    `price` DECIMAL(16,2) NOT NULL,
    `cost_price` DECIMAL(16,2) NOT NULL,
    `discount_range` VARCHAR(100) NOT NULL,
    `rating_average` DECIMAL(3,2),
    `rating_count` INT UNSIGNED NOT NULL,
    `stock_quantity` INT UNSIGNED NOT NULL,
    `product_launch_date` DATE NOT NULL,
    `product_type` VARCHAR(100) NOT NULL,
    `return_rate_baseline` DECIMAL(6,4) NOT NULL,
    PRIMARY KEY (`product_id`),
    CHECK (price > 0),
    CHECK (cost_price >= 0),
    CHECK (rating_average BETWEEN 1 AND 5),
    CHECK (return_rate_baseline BETWEEN 0 AND 1)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `marketing_campaigns` (
    `campaign_id` VARCHAR(20) NOT NULL,
    `campaign_name` VARCHAR(150) NOT NULL,
    `channel` VARCHAR(100) NOT NULL,
    `campaign_start_date` DATE NOT NULL,
    `campaign_end_date` DATE NOT NULL,
    `campaign_type` VARCHAR(100) NOT NULL,
    `target_segment` VARCHAR(100) NOT NULL,
    `discount_percentage` DECIMAL(5,2) NOT NULL,
    `conversions` INT UNSIGNED NOT NULL,
    `revenue_generated` DECIMAL(16,2) NOT NULL,
    `impressions` INT UNSIGNED NOT NULL,
    `clicks` INT UNSIGNED NOT NULL,
    `campaign_cost` DECIMAL(16,2) NOT NULL,
    `roi` DECIMAL(12,4) NOT NULL,
    PRIMARY KEY (`campaign_id`)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `orders` (
    `order_id` VARCHAR(20) NOT NULL,
    `customer_id` VARCHAR(20) NOT NULL,
    `order_date` DATE NOT NULL,
    `order_time` TIME NOT NULL,
    `order_status` VARCHAR(100) NOT NULL,
    `shipping_method` VARCHAR(100) NOT NULL,
    `delivery_city` VARCHAR(100) NOT NULL,
    `delivery_state` VARCHAR(100) NOT NULL,
    `coupon_code` VARCHAR(100),
    `discount_percentage` DECIMAL(5,2) NOT NULL,
    `marketing_channel` VARCHAR(100) NOT NULL,
    `subtotal` DECIMAL(16,2) NOT NULL,
    `shipping_fee` DECIMAL(16,2) NOT NULL,
    `tax_amount` DECIMAL(16,2) NOT NULL,
    `final_amount` DECIMAL(16,2) NOT NULL,
    `campaign_id` VARCHAR(20),
    PRIMARY KEY (`order_id`),
    FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`),
    FOREIGN KEY (`campaign_id`) REFERENCES `marketing_campaigns` (`campaign_id`),
    CHECK (discount_percentage BETWEEN 0 AND 100),
    CHECK (final_amount >= 0),
    INDEX ix_orders_status_date (order_status, order_date),
    INDEX ix_orders_customer_date (customer_id, order_date)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `order_items` (
    `order_item_id` VARCHAR(20) NOT NULL,
    `order_id` VARCHAR(20) NOT NULL,
    `product_id` VARCHAR(20) NOT NULL,
    `quantity` INT UNSIGNED NOT NULL,
    `unit_price` DECIMAL(16,2) NOT NULL,
    `discount_percentage` DECIMAL(5,2) NOT NULL,
    `item_revenue` DECIMAL(16,2) NOT NULL,
    `item_cost` DECIMAL(16,2) NOT NULL,
    `profit` DECIMAL(16,2) NOT NULL,
    PRIMARY KEY (`order_item_id`),
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
    FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
    CHECK (quantity > 0),
    CHECK (unit_price > 0),
    CHECK (discount_percentage BETWEEN 0 AND 100),
    CHECK (item_revenue >= 0),
    CHECK (item_cost >= 0),
    INDEX ix_items_order_product (order_id, product_id)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `payments` (
    `payment_id` VARCHAR(20) NOT NULL,
    `order_id` VARCHAR(20) NOT NULL,
    `payment_date` DATE NOT NULL,
    `payment_method` VARCHAR(100) NOT NULL,
    `payment_status` VARCHAR(100) NOT NULL,
    `amount_paid` DECIMAL(16,2) NOT NULL,
    `transaction_fee` DECIMAL(16,2) NOT NULL,
    `refund_amount` DECIMAL(16,2) NOT NULL,
    PRIMARY KEY (`payment_id`),
    UNIQUE (order_id),
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
    CHECK (amount_paid >= 0),
    CHECK (transaction_fee >= 0),
    CHECK (refund_amount BETWEEN 0 AND amount_paid)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `shipments` (
    `shipment_id` VARCHAR(20) NOT NULL,
    `order_id` VARCHAR(20) NOT NULL,
    `warehouse_city` VARCHAR(100) NOT NULL,
    `delivery_city` VARCHAR(100) NOT NULL,
    `shipping_method` VARCHAR(100) NOT NULL,
    `dispatch_date` DATE NOT NULL,
    `expected_delivery_date` DATE NOT NULL,
    `actual_delivery_date` DATE,
    `delivery_days` INT UNSIGNED,
    `delivery_status` VARCHAR(100) NOT NULL,
    `delayed_flag` INT UNSIGNED NOT NULL,
    PRIMARY KEY (`shipment_id`),
    UNIQUE (order_id),
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
    CHECK (delayed_flag IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `returns` (
    `return_id` VARCHAR(20) NOT NULL,
    `order_id` VARCHAR(20) NOT NULL,
    `customer_id` VARCHAR(20) NOT NULL,
    `product_id` VARCHAR(20) NOT NULL,
    `return_date` DATE NOT NULL,
    `return_reason` VARCHAR(100) NOT NULL,
    `refund_amount` DECIMAL(16,2) NOT NULL,
    `return_status` VARCHAR(100) NOT NULL,
    PRIMARY KEY (`return_id`),
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
    FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`),
    FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
    CHECK (refund_amount >= 0)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `customer_reviews` (
    `review_id` VARCHAR(20) NOT NULL,
    `order_id` VARCHAR(20) NOT NULL,
    `customer_id` VARCHAR(20) NOT NULL,
    `product_id` VARCHAR(20) NOT NULL,
    `review_date` DATE NOT NULL,
    `rating` INT UNSIGNED NOT NULL,
    `review_sentiment` VARCHAR(100),
    `verified_purchase` BOOLEAN NOT NULL,
    PRIMARY KEY (`review_id`),
    FOREIGN KEY (`order_id`) REFERENCES `orders` (`order_id`),
    FOREIGN KEY (`customer_id`) REFERENCES `customers` (`customer_id`),
    FOREIGN KEY (`product_id`) REFERENCES `products` (`product_id`),
    CHECK (rating BETWEEN 1 AND 5),
    CHECK (verified_purchase IN (0,1))
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
