## Cleaning the Brazillian E-commerce Dataset

-- 1. Schema integration & merging
create table olist_cleaned_orders as
select 
    o.order_id,
    o.customer_id,
    o.order_status,
    o.order_purchase_timestamp,
    o.order_delivered_customer_date,
    o.order_estimated_delivery_date,
    oi.product_id,
    oi.freight_value,
    p.product_category_name,
    t.product_category_name_english,
    c.customer_city,
    c.customer_state
from olist_orders_dataset as o
join olist_order_items_dataset as oi
on o.order_id = oi.order_id
join olist_products_dataset as p
on oi.product_id = p.product_id
join olist_customers_dataset as c
on o.customer_id = c.customer_id
left join product_category_name_translation as t
on p.product_category_name = t.`ï»¿product_category_name`
;

select *
from olist_cleaned_orders;

-- 2. Standardizing the Timestamps
-- Convert string timestamps to proper Datetime format
update olist_cleaned_orders
set
  order_purchase_timestamp = str_to_date(order_purchase_timestamp,'%Y-%m-%d %H:%i:%s'),
  order_delivered_customer_date = str_to_date(order_delivered_customer_date, '%Y-%m-%d %H:%i:%s'),
  order_estimated_delivery_date = str_to_date(order_estimated_delivery_date, '%Y-%m-%d %H:%i:%s')
  where order_id is not null;
  
  -- Modify the column types permanently`ï»¿product_category_name`
  alter table olist_cleaned_orders
  modify column order_purchase_timestamp datetime,
  modify column  order_estimated_delivery_date datetime;

  -- 3. Handling missing values & nulls
  -- filling missing English category names with the Portugese name or 'Unknown'
  update olist_cleaned_orders
  set product_category_name_english = coalesce(product_category_name_english, product_category_name, 'unknown')
  where product_category_name_english is null;
  
  -- Flagging cancelled orders with missing delivery date
  delete from olist_cleaned_orders
  where order_status = 'canceled' and order_delivered_customer_date is null;
  
  set sql_safe_updates = 0;
  
  -- 4.Text standardizing (City & State)
  -- Convert city names to lowercase and trim whitespace
  update olist_geolocation_dataset
  set geolocation_city = replace(replace(geolocation_city, 'Ã','a'), '£', 'e')
  where geolocation_city is not null;
  
  -- Remove logical errors: Delivery date cannot be before Purchase date
  Delete from olist_orders_dataset
  where order_delivered_customer_date < order_purchase_timestamp;
  
  -- 6. Creating some metrics
  -- Add a column for Delivery Lead Time (in days)
  alter table olist_cleaned_orders
  add column delivery_days int;
  
  update olist_cleaned_orders
  set delivery_days = datediff(order_delivered_customer_date, order_purchase_timestamp)
  where order_delivered_customer_date is not null;
  
  ## The dataset is now ready for analysis
  
  
  
  
