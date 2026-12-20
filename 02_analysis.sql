-- 02_analysis.sql  |  MySQL 8.0+  |  table: sales_clean (created in 01_data_cleaning.sql)
-- Revenue = quantity * unit_price, counted for Delivered orders only.

-- Q1. Category report (delivered orders)

select category, count(*) as total_orders,
sum(quantity * unit_price) as total_revenue,
round(avg(quantity * unit_price),2) as average_order_value
from sales_clean
where order_status = 'Delivered'
group by category
order by total_revenue desc;


-- Q2. Order value lost to cancellations and returns

select order_status,
count(*) as total_orders,
sum(quantity*unit_price) as total_value,
round(sum(quantity*unit_price)*100/sum(sum(quantity*unit_price)) over(),2) 	 as pct_of_value
from  sales_clean
group by order_status
order by total_value desc;

-- Q3. Cancellation rate by payment method

select payment_method, 
count(*) as total_orders,
sum(case when order_status = 'Cancelled' then 1 else 0  end) as cancelled_orders,
round(sum(case when order_status = 'Cancelled' then 1 else 0  end)*(100)/count(*),2) as cancellation_rate
from sales_clean
group by  payment_method
order by cancellation_rate desc;


-- Q4. Late deliveries (delivered orders)

select count(*) as delivered_orders,
sum(case when  delivery_date>promised_date then 1 else 0 end) as late_orders,
round(sum(case when delivery_date>promised_date then 1 else 0 end)*100/count(*),2) as late_pct
from sales_clean
where order_status = 'Delivered';

-- Q4b. Do late deliveries get lower reviews? (extra)
select delivery_date > promised_date as is_late,
count(*) as orders,
round(avg(review_score), 2) as avg_review
from sales_clean
where order_status = 'Delivered'
group by is_late;


-- Q5. Top 3 customers by revenue

select *
from(select customer_id, 
count(*) as total_orders,
sum(quantity*unit_price) as total_revenue,
dense_rank() over(order by sum(quantity*unit_price) desc) as rnk
from sales_clean
where order_status = 'Delivered'
group by customer_id) as a
where rnk<=3;


-- Q6. Month-over-month revenue growth

with monthly as(select 
date_format(order_date,'%Y-%m') as month,
sum(quantity*unit_price) as revenue
from sales_clean
where order_status = 'Delivered'
group by month)
select month, revenue,
lag(revenue,1) over(order by month) as prev_revenue,
round((revenue-lag(revenue,1) over(order by month))*100/lag(revenue) over(order by month),2) as growth_pct
from monthly; 


-- Q7. Late-delivery rate by state

with cte as(select state,
count(*) as delivered_orders,
sum(case when delivery_date>promised_date then 1 else 0 end) as late_orders
from sales_clean
where order_status = 'Delivered'
group by state)
select state, delivered_orders,late_orders,
round(late_orders*100/delivered_orders,2) as late_pct
from cte
order by late_pct desc;


-- Q8. Running total of monthly revenue

with cte as(select 
date_format(order_date, '%Y-%m') as month,
sum(quantity*unit_price) as revenue
from sales_clean
where order_status = 'Delivered'
group by month)
select month, revenue, 
sum(revenue) over(order by month) as running_total,
round((sum(revenue) over(order by month)*100)/sum(revenue) over(),2) as pct_of_year
from cte;


-- Q9. Pareto: customer quintiles by revenue


with customer_revenue as(select customer_id,
sum(quantity*unit_price) revenue
from sales_clean
where order_status = 'Delivered'
group by customer_id),
grouped as(select customer_id, revenue,
ntile(5) over(order by revenue desc) as customer_group
from customer_revenue)
select customer_group, count(*) as customers,
sum(revenue) as total_revenue,
round(sum(revenue)*100/sum(sum(revenue)) over(), 2) as pct_of_revenue
from grouped 
group by customer_group
order by customer_group;
