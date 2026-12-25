-- Run only after staging checks, within the load transaction.
INSERT INTO `customers` (`customer_id`, `customer_signup_date`, `gender`, `age`, `age_group`, `state`, `city`, `pincode_prefix`, `customer_segment`, `preferred_device`, `preferred_payment_method`, `acquisition_channel`, `total_orders`, `total_spend`, `last_order_date`, `average_order_value`, `customer_status`, `loyalty_tier`)
SELECT
    NULLIF(TRIM(`customer_id`), ''),
    STR_TO_DATE(NULLIF(TRIM(`customer_signup_date`), ''), '%Y-%m-%d'),
    NULLIF(TRIM(`gender`), ''),
    CAST(CAST(NULLIF(TRIM(`age`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    NULLIF(TRIM(`age_group`), ''),
    NULLIF(TRIM(`state`), ''),
    NULLIF(TRIM(`city`), ''),
    NULLIF(TRIM(`pincode_prefix`), ''),
    NULLIF(TRIM(`customer_segment`), ''),
    NULLIF(TRIM(`preferred_device`), ''),
    NULLIF(TRIM(`preferred_payment_method`), ''),
    NULLIF(TRIM(`acquisition_channel`), ''),
    CAST(CAST(NULLIF(TRIM(`total_orders`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    CAST(NULLIF(TRIM(`total_spend`), '') AS DECIMAL(16,2)),
    STR_TO_DATE(NULLIF(TRIM(`last_order_date`), ''), '%Y-%m-%d'),
    CAST(NULLIF(TRIM(`average_order_value`), '') AS DECIMAL(16,2)),
    NULLIF(TRIM(`customer_status`), ''),
    NULLIF(TRIM(`loyalty_tier`), '')
FROM `stg_customers`;

INSERT INTO `products` (`product_id`, `product_name`, `category`, `subcategory`, `brand`, `price`, `cost_price`, `discount_range`, `rating_average`, `rating_count`, `stock_quantity`, `product_launch_date`, `product_type`, `return_rate_baseline`)
SELECT
    NULLIF(TRIM(`product_id`), ''),
    NULLIF(TRIM(`product_name`), ''),
    NULLIF(TRIM(`category`), ''),
    NULLIF(TRIM(`subcategory`), ''),
    NULLIF(TRIM(`brand`), ''),
    CAST(NULLIF(TRIM(`price`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`cost_price`), '') AS DECIMAL(16,2)),
    NULLIF(TRIM(`discount_range`), ''),
    CAST(NULLIF(TRIM(`rating_average`), '') AS DECIMAL(3,2)),
    CAST(CAST(NULLIF(TRIM(`rating_count`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(`stock_quantity`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    STR_TO_DATE(NULLIF(TRIM(`product_launch_date`), ''), '%Y-%m-%d'),
    NULLIF(TRIM(`product_type`), ''),
    CAST(NULLIF(TRIM(`return_rate_baseline`), '') AS DECIMAL(6,4))
FROM `stg_products`;

INSERT INTO `marketing_campaigns` (`campaign_id`, `campaign_name`, `channel`, `campaign_start_date`, `campaign_end_date`, `campaign_type`, `target_segment`, `discount_percentage`, `conversions`, `revenue_generated`, `impressions`, `clicks`, `campaign_cost`, `roi`)
SELECT
    NULLIF(TRIM(`campaign_id`), ''),
    NULLIF(TRIM(`campaign_name`), ''),
    NULLIF(TRIM(`channel`), ''),
    STR_TO_DATE(NULLIF(TRIM(`campaign_start_date`), ''), '%Y-%m-%d'),
    STR_TO_DATE(NULLIF(TRIM(`campaign_end_date`), ''), '%Y-%m-%d'),
    NULLIF(TRIM(`campaign_type`), ''),
    NULLIF(TRIM(`target_segment`), ''),
    CAST(NULLIF(TRIM(`discount_percentage`), '') AS DECIMAL(5,2)),
    CAST(CAST(NULLIF(TRIM(`conversions`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    CAST(NULLIF(TRIM(`revenue_generated`), '') AS DECIMAL(16,2)),
    CAST(CAST(NULLIF(TRIM(`impressions`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    CAST(CAST(NULLIF(TRIM(`clicks`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    CAST(NULLIF(TRIM(`campaign_cost`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`roi`), '') AS DECIMAL(12,4))
FROM `stg_marketing_campaigns`;

INSERT INTO `orders` (`order_id`, `customer_id`, `order_date`, `order_time`, `order_status`, `shipping_method`, `delivery_city`, `delivery_state`, `coupon_code`, `discount_percentage`, `marketing_channel`, `subtotal`, `shipping_fee`, `tax_amount`, `final_amount`, `campaign_id`)
SELECT
    NULLIF(TRIM(`order_id`), ''),
    NULLIF(TRIM(`customer_id`), ''),
    STR_TO_DATE(NULLIF(TRIM(`order_date`), ''), '%Y-%m-%d'),
    CAST(NULLIF(TRIM(`order_time`), '') AS TIME),
    NULLIF(TRIM(`order_status`), ''),
    NULLIF(TRIM(`shipping_method`), ''),
    NULLIF(TRIM(`delivery_city`), ''),
    NULLIF(TRIM(`delivery_state`), ''),
    NULLIF(TRIM(`coupon_code`), ''),
    CAST(NULLIF(TRIM(`discount_percentage`), '') AS DECIMAL(5,2)),
    NULLIF(TRIM(`marketing_channel`), ''),
    CAST(NULLIF(TRIM(`subtotal`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`shipping_fee`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`tax_amount`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`final_amount`), '') AS DECIMAL(16,2)),
    NULLIF(TRIM(`campaign_id`), '')
FROM `stg_orders`;

INSERT INTO `order_items` (`order_item_id`, `order_id`, `product_id`, `quantity`, `unit_price`, `discount_percentage`, `item_revenue`, `item_cost`, `profit`)
SELECT
    NULLIF(TRIM(`order_item_id`), ''),
    NULLIF(TRIM(`order_id`), ''),
    NULLIF(TRIM(`product_id`), ''),
    CAST(CAST(NULLIF(TRIM(`quantity`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    CAST(NULLIF(TRIM(`unit_price`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`discount_percentage`), '') AS DECIMAL(5,2)),
    CAST(NULLIF(TRIM(`item_revenue`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`item_cost`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`profit`), '') AS DECIMAL(16,2))
FROM `stg_order_items`;

INSERT INTO `payments` (`payment_id`, `order_id`, `payment_date`, `payment_method`, `payment_status`, `amount_paid`, `transaction_fee`, `refund_amount`)
SELECT
    NULLIF(TRIM(`payment_id`), ''),
    NULLIF(TRIM(`order_id`), ''),
    STR_TO_DATE(NULLIF(TRIM(`payment_date`), ''), '%Y-%m-%d'),
    NULLIF(TRIM(`payment_method`), ''),
    NULLIF(TRIM(`payment_status`), ''),
    CAST(NULLIF(TRIM(`amount_paid`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`transaction_fee`), '') AS DECIMAL(16,2)),
    CAST(NULLIF(TRIM(`refund_amount`), '') AS DECIMAL(16,2))
FROM `stg_payments`;

INSERT INTO `shipments` (`shipment_id`, `order_id`, `warehouse_city`, `delivery_city`, `shipping_method`, `dispatch_date`, `expected_delivery_date`, `actual_delivery_date`, `delivery_days`, `delivery_status`, `delayed_flag`)
SELECT
    NULLIF(TRIM(`shipment_id`), ''),
    NULLIF(TRIM(`order_id`), ''),
    NULLIF(TRIM(`warehouse_city`), ''),
    NULLIF(TRIM(`delivery_city`), ''),
    NULLIF(TRIM(`shipping_method`), ''),
    STR_TO_DATE(NULLIF(TRIM(`dispatch_date`), ''), '%Y-%m-%d'),
    STR_TO_DATE(NULLIF(TRIM(`expected_delivery_date`), ''), '%Y-%m-%d'),
    STR_TO_DATE(NULLIF(TRIM(`actual_delivery_date`), ''), '%Y-%m-%d'),
    CAST(CAST(NULLIF(TRIM(`delivery_days`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    NULLIF(TRIM(`delivery_status`), ''),
    CAST(CAST(NULLIF(TRIM(`delayed_flag`), '') AS DECIMAL(20,2)) AS UNSIGNED)
FROM `stg_shipments`;

INSERT INTO `returns` (`return_id`, `order_id`, `customer_id`, `product_id`, `return_date`, `return_reason`, `refund_amount`, `return_status`)
SELECT
    NULLIF(TRIM(`return_id`), ''),
    NULLIF(TRIM(`order_id`), ''),
    NULLIF(TRIM(`customer_id`), ''),
    NULLIF(TRIM(`product_id`), ''),
    STR_TO_DATE(NULLIF(TRIM(`return_date`), ''), '%Y-%m-%d'),
    NULLIF(TRIM(`return_reason`), ''),
    CAST(NULLIF(TRIM(`refund_amount`), '') AS DECIMAL(16,2)),
    NULLIF(TRIM(`return_status`), '')
FROM `stg_returns`;

INSERT INTO `customer_reviews` (`review_id`, `order_id`, `customer_id`, `product_id`, `review_date`, `rating`, `review_sentiment`, `verified_purchase`)
SELECT
    NULLIF(TRIM(`review_id`), ''),
    NULLIF(TRIM(`order_id`), ''),
    NULLIF(TRIM(`customer_id`), ''),
    NULLIF(TRIM(`product_id`), ''),
    STR_TO_DATE(NULLIF(TRIM(`review_date`), ''), '%Y-%m-%d'),
    CAST(CAST(NULLIF(TRIM(`rating`), '') AS DECIMAL(20,2)) AS UNSIGNED),
    NULLIF(TRIM(`review_sentiment`), ''),
    CASE LOWER(NULLIF(TRIM(`verified_purchase`), '')) WHEN 'true' THEN 1 WHEN 'false' THEN 0 END
FROM `stg_customer_reviews`;
