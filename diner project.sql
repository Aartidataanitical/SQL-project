
CREATE TABLE sales (
  "customer_id" VARCHAR(1),
  "order_date" DATE,
  "product_id" INTEGER
);

INSERT INTO sales
  ("customer_id", "order_date", "product_id")
VALUES
  ('A', '2021-01-01', '1'),
  ('A', '2021-01-01', '2'),
  ('A', '2021-01-07', '2'),
  ('A', '2021-01-10', '3'),
  ('A', '2021-01-11', '3'),
  ('A', '2021-01-11', '3'),
  ('B', '2021-01-01', '2'),
  ('B', '2021-01-02', '2'),
  ('B', '2021-01-04', '1'),
  ('B', '2021-01-11', '1'),
  ('B', '2021-01-16', '3'),
  ('B', '2021-02-01', '3'),
  ('C', '2021-01-01', '3'),
  ('C', '2021-01-01', '3'),
  ('C', '2021-01-07', '3');
 

CREATE TABLE menu (
  "product_id" INTEGER,
  "product_name" VARCHAR(5),
  "price" INTEGER
);

INSERT INTO menu
  ("product_id", "product_name", "price")
VALUES
  ('1', 'sushi', '10'),
  ('2', 'curry', '15'),
  ('3', 'ramen', '12');
  

CREATE TABLE members (
  "customer_id" VARCHAR(1),
  "join_date" DATE
);

INSERT INTO members
  ("customer_id", "join_date")
VALUES
  ('A', '2021-01-07'),
  ('B', '2021-01-09');

--#1. What is the total amount each customer spent at the restaurant?
select s.customer_id,sum(m.price)
from sales as s
inner join menu as m
on m.product_id=s.product_id
group by customer_id
order by customer_id

--#2.How many days has each customer visited the restaurant?
select customer_id,count(distinct(order_date))
from sales
group by customer_id

--#3.What was the first item from the menu purchased by each customer?
with cte as(select s.customer_id,s.order_date,m.product_name, 
rank()over(partition by s.customer_id order by s.order_date)as total_number
from sales as s
left join   menu as m 
on s.product_id=m.product_id
)
select *
from cte
where total_number = 1

--#4.What is the most purchased item on the menu and how many times was it purchased by all customers?

select  product_name,sum(total_numbers)

from(select s.customer_id,m.product_name,count(s.product_id)as total_numbers
from sales as s
left join menu as m 
on s.product_id=m.product_id
group by s.customer_id,  m.product_name
)
group by  product_name
limit 1

--#5. Which item was the most popular for each customer?
with cte2 as (select  *,
dense_rank()over(partition by customer_id order by total_numbers)as rn
from(select s.customer_id,m.product_name,count(s.product_id)as total_numbers
from sales as s
left join menu as m 
on s.product_id=m.product_id
group by s.customer_id, m.product_name
order by customer_id 
))
select customer_id,product_name from cte2
where rn = 1

--#6 Which item was purchased first by the customer after they became a member?
select *
from(select mem.join_date,s.customer_id,s.order_date,m.product_name ,
dense_rank()over(partition by s.customer_id order by s.order_date)
from sales as s
right join  members as mem
on mem.customer_id=s.customer_id
left join menu as m 
on m.product_id=s.product_id
where s.order_date>=mem.join_date
)
where dense_rank = 1
                              
--#7 Which item was purchased just before the customer became a member?
select customer_id,product_name
from(select mem.join_date,s.customer_id,s.order_date,m.product_name ,
rank()over(partition by s.customer_id order by s.order_date)
from sales as s
right join  members as mem
on mem.customer_id=s.customer_id
left join menu as m 
on m.product_id=s.product_id
where s.order_date<mem.join_date
)
where rank = 1 

--#8 What is the total items and amount spent for each member before they became a member?
with cte4 as (select mem.join_date,s.customer_id,s.order_date,m.product_name ,m.price,
count(m.product_name)over(partition by s.customer_id )as total_items
from sales as s
right join  members as mem
on mem.customer_id=s.customer_id
left join menu as m 
on m.product_id=s.product_id
where s.order_date<mem.join_date)
select customer_id,total_items,sum(price)total_spent
from cte4
group by customer_id,total_items

--#9. If each $1 spent equates to 10 points and sushi has a 2x points multiplier -
--how many points would each customer have?
with cte5 as (select s.customer_id,s.order_date,m.product_name,m.price,
case
	when m.product_name = 'curry' then m.price*10
	when m.product_name = 'sushi' then m.price*20
	when m.product_name = 'ramen' then m.price*10
end as total_points
from sales as s
left join menu as m 
on m.product_id=s.product_id
order by s.customer_id)
select customer_id,sum(total_points)
from cte5
group by customer_id

--#10 In the first week after a customer joins the program (including their join date)
--they earn 2x points on all items, not just sushi - how many points do customer
-- A and B have at the end of January?

select customer_id,sum(total_points)
from(select s.customer_id,s.order_date,mem. join_date,
m.product_name,
case
	when s.order_date between mem.join_date and (mem.join_date +interval '6 days')
	and m.product_name = 'sushi' then m.price*20
	else m.price*10
end as total_points
from sales as s
inner join members as mem
on mem.customer_id = s.customer_id
inner join menu as m
on m.product_id=s.product_id
Where s.order_date <= '2021-01-31')
group by customer_id




  
   
