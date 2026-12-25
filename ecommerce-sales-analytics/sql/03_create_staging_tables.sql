-- Staging preserves text and permits duplicate keys for profiling.
CREATE TABLE IF NOT EXISTS `stg_customers` (
    `customer_id` VARCHAR(255),
    `customer_signup_date` VARCHAR(255),
    `gender` VARCHAR(255),
    `age` VARCHAR(255),
    `age_group` VARCHAR(255),
    `state` VARCHAR(255),
    `city` VARCHAR(255),
    `pincode_prefix` VARCHAR(255),
    `customer_segment` VARCHAR(255),
    `preferred_device` VARCHAR(255),
    `preferred_payment_method` VARCHAR(255),
    `acquisition_channel` VARCHAR(255),
    `total_orders` VARCHAR(255),
    `total_spend` VARCHAR(255),
    `last_order_date` VARCHAR(255),
    `average_order_value` VARCHAR(255),
    `customer_status` VARCHAR(255),
    `loyalty_tier` VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `stg_products` (
    `product_id` VARCHAR(255),
    `product_name` VARCHAR(255),
    `category` VARCHAR(255),
    `subcategory` VARCHAR(255),
    `brand` VARCHAR(255),
    `price` VARCHAR(255),
    `cost_price` VARCHAR(255),
    `discount_range` VARCHAR(255),
    `rating_average` VARCHAR(255),
    `rating_count` VARCHAR(255),
    `stock_quantity` VARCHAR(255),
    `product_launch_date` VARCHAR(255),
    `product_type` VARCHAR(255),
    `return_rate_baseline` VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `stg_marketing_campaigns` (
    `campaign_id` VARCHAR(255),
    `campaign_name` VARCHAR(255),
    `channel` VARCHAR(255),
    `campaign_start_date` VARCHAR(255),
    `campaign_end_date` VARCHAR(255),
    `campaign_type` VARCHAR(255),
    `target_segment` VARCHAR(255),
    `discount_percentage` VARCHAR(255),
    `conversions` VARCHAR(255),
    `revenue_generated` VARCHAR(255),
    `impressions` VARCHAR(255),
    `clicks` VARCHAR(255),
    `campaign_cost` VARCHAR(255),
    `roi` VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `stg_orders` (
    `order_id` VARCHAR(255),
    `customer_id` VARCHAR(255),
    `order_date` VARCHAR(255),
    `order_time` VARCHAR(255),
    `order_status` VARCHAR(255),
    `shipping_method` VARCHAR(255),
    `delivery_city` VARCHAR(255),
    `delivery_state` VARCHAR(255),
    `coupon_code` VARCHAR(255),
    `discount_percentage` VARCHAR(255),
    `marketing_channel` VARCHAR(255),
    `subtotal` VARCHAR(255),
    `shipping_fee` VARCHAR(255),
    `tax_amount` VARCHAR(255),
    `final_amount` VARCHAR(255),
    `campaign_id` VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `stg_order_items` (
    `order_item_id` VARCHAR(255),
    `order_id` VARCHAR(255),
    `product_id` VARCHAR(255),
    `quantity` VARCHAR(255),
    `unit_price` VARCHAR(255),
    `discount_percentage` VARCHAR(255),
    `item_revenue` VARCHAR(255),
    `item_cost` VARCHAR(255),
    `profit` VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `stg_payments` (
    `payment_id` VARCHAR(255),
    `order_id` VARCHAR(255),
    `payment_date` VARCHAR(255),
    `payment_method` VARCHAR(255),
    `payment_status` VARCHAR(255),
    `amount_paid` VARCHAR(255),
    `transaction_fee` VARCHAR(255),
    `refund_amount` VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `stg_shipments` (
    `shipment_id` VARCHAR(255),
    `order_id` VARCHAR(255),
    `warehouse_city` VARCHAR(255),
    `delivery_city` VARCHAR(255),
    `shipping_method` VARCHAR(255),
    `dispatch_date` VARCHAR(255),
    `expected_delivery_date` VARCHAR(255),
    `actual_delivery_date` VARCHAR(255),
    `delivery_days` VARCHAR(255),
    `delivery_status` VARCHAR(255),
    `delayed_flag` VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `stg_returns` (
    `return_id` VARCHAR(255),
    `order_id` VARCHAR(255),
    `customer_id` VARCHAR(255),
    `product_id` VARCHAR(255),
    `return_date` VARCHAR(255),
    `return_reason` VARCHAR(255),
    `refund_amount` VARCHAR(255),
    `return_status` VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;

CREATE TABLE IF NOT EXISTS `stg_customer_reviews` (
    `review_id` VARCHAR(255),
    `order_id` VARCHAR(255),
    `customer_id` VARCHAR(255),
    `product_id` VARCHAR(255),
    `review_date` VARCHAR(255),
    `rating` VARCHAR(255),
    `review_sentiment` VARCHAR(255),
    `verified_purchase` VARCHAR(255)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4;
