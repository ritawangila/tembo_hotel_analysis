create schema tembo_hotel;
set search_path to tembo_hotel;
 
create table staging_bookings(
booking_id text,
guest_name text,
guest_phone TEXT,
guest_city TEXT,
guest_nationality TEXT,
room_no TEXT,
room_type TEXT,
room_rate_per_night TEXT,
check_in_date TEXT,
check_out_date TEXT,
nights_stayed TEXT,
staff_name TEXT,
staff_department TEXT,
staff_salary TEXT,
payment_method TEXT,
booking_status TEXT,
total_amount TEXT,
service_used TEXT,
service_price TEXT,
guest_rating TEXT
);
 
select * from staging_bookings;

create table cleaned_bookings 
as select *from staging_bookings;---- create a duplicate dataset as backup

alter table cleaned_bookings
alter column room_rate_per_night type numeric
using room_rate_per_night::numeric;------ converting the roompernight datatype to numeric

select * from cleaned_bookings;

select sum(room_rate_per_night) from cleaned_bookings;

-- Correcting inconsistencies capitalising the first letters of each name
update cleaned_bookings
set guest_name = initcap(guest_name)
where guest_name != initcap(guest_name);
 
-- Removing leading and trailing spaces in the names
update cleaned_bookings
set guest_name = trim(guest_name)
where guest_name != trim(guest_name);

-- 1a Correcting inconsistencies capitalising the first letters of each name
update cleaned_bookings
set guest_name = initcap(guest_name)
where guest_name!= initcap(guest_name);
 
-- 1b Removing leading and trailing spaces in the names
update cleaned_bookings
set guest_name = trim(guest_name)
where guest_name != trim(guest_name);
 
-- 2a. Removing leading and trailing spaces in the names
update cleaned_bookings
set guest_city = trim(guest_city)
where guest_city != trim(guest_city);
 
-- 2b Correcting spellings the names/labels
UPDATE cleaned_bookings
SET guest_city = 'Thika'
WHERE guest_city = 'Thikax';
 
-- 2c Filling blanks with unknown
UPDATE cleaned_bookings
SET guest_city = 'Unknown'
WHERE guest_city = '';
 
-- 2d. Correcting inconsistencies capitalising the first letters of each name
update cleaned_bookings
set guest_city= initcap(guest_city)
where guest_city!= initcap(guest_city);

-- 3 Standardising the format of Nationality and proper case
update cleaned_bookings
set guest_nationality = 'Kenyan'
where guest_nationality = 'KENYAN';
 
-- 4a. Standardising the different Room_types
update cleaned_bookings
set room_type = initcap(room_type)
where room_type!= initcap(room_type);
 
-- 4b Correcting the spelling from Dlx to Deluxe
update cleaned_bookings
set room_type = 'Deluxe'
where room_type = 'Dlx';
 
-- 4c Correcting the spelling from Std to Standard
update cleaned_bookings
set room_type = 'Standard'
where room_type = 'Std';

sELECT check_in_date, 
COUNT(*) FROM cleaned_bookings GROUP BY check_in_date ORDER BY COUNT(*) DESC;

-- 5 Standardising staff names from leading and trailing spaces
update cleaned_bookings
set staff_name = trim(staff_name)
where staff_name != trim(staff_name);

-- 6. Standardising staff department from the possibility of leading and trailing spaces
update cleaned_bookings
set staff_department = trim(staff_department)
where staff_department != trim(staff_department);

-- 7. Fixed the payment_method and standadised them all
update cleaned_bookings
set payment_method = 'M-Pesa'
where payment_method = 'mpesa';

-- 7b Cleaned out trailing and leading spaces from the payment method
update cleaned_bookings
set payment_method = trim(payment_method)
where payment_method != trim(payment_method);

-- 8a. Standardised the booking status
update cleaned_bookings
set booking_status= initcap(booking_status)
where booking_status!= initcap(booking_status);
 
-- 8b Cleared out trailing and leading spaces in booking status
update cleaned_bookings
set booking_status = trim(booking_status)
where booking_status != trim(booking_status);

-- 9a Triming trailing and leading space from service_used
update cleaned_bookings
set service_used = trim(service_used)
where service_used != trim(service_used);
 
-- 9b Changing the blanks to unknown where exist
UPDATE cleaned_bookings
SET service_used = 'Unknown'
WHERE service_used = '';

select * from cleaned_bookings;

-- 10a Standardised phone numbering with leading zeros
UPDATE cleaned_bookings
SET guest_phone = '0' || RIGHT(guest_phone, 9)
WHERE guest_phone LIKE '+254%';
 
-- 10b Removed trailing spaces from the phone numbers
update cleaned_bookings
set guest_phone = trim(guest_phone)
where guest_phone != trim(guest_phone);

---11 Date update to uniform format
update cleaned_bookings
set check_in_date = to_date(check_in_date,'DD-MM-YYYY')::text
where check_in_date like '%/%';

update cleaned_bookings
set check_in_date = to_date(check_in_date, 'DD-MM-YY')::text
where check_in_date like '%-%' and length (check_in_date) = 8;
 
update cleaned_bookings
set check_in_date = to_date(check_in_date, 'MM-DD-YYYY')::text
where check_in_date like '%-%' and 
length (check_in_date) = 10 and split_part (check_in_date,'-',1)::integer <=12;
 
update cleaning_bookings
set check_in_date = to_date(check_in_date, 'DD-MM-YYYY')::text
where check_in_date like '%-%' and length (check_in_date) = 10 and split_part (check_in_date,'-',2)::integer <=12;


UPDATE cleaned_bookings
SET check_in_date = TO_CHAR(TO_DATE(check_in_date, 'DD-MM-YYYY'), 'YYYY-MM-DD')
WHERE check_in_date LIKE '__-__-____';

--- CHECK OUT DATE 
update cleaned_bookings
set check_out_date = to_date(check_out_date, 'DD-MM-YYYY')::text
where check_out_date like '%/%';
 
update cleaned_bookings
set check_out_date = to_date(check_out_date, 'DD-MM-YY')::text
where check_out_date like '%-%' and length (check_out_date) = 8;
 
update cleaned_bookings
set check_out_date = to_date(check_out_date, 'MM-DD-YYYY')::text
where check_out_date like '%-%' and 
length (check_out_date) = 10 and split_part (check_out_date,'-',1)::integer <=12;

---- dates in the mm-dd-yyyy format- change specifics
update cleaned_bookings
set check_in_date = '2024-11-15'
where check_in_date = '15-11-2024';
 
update cleaned_bookings
set check_out_date = '2024-11-17'
where check_out_date = '17-11-2024';
 

---Remove (-) in phone numbers
update cleaned_bookings
set guest_phone = replace (guest_phone, '-', '')
where guest_phone like '%-%';
 
-- fill in the blanks 
update cleaned_bookings
set guest_phone = 'Unknown'
where guest_phone = '';

--Room_rate _per_night
select * from cleaned_bookings; 

---staff_salary- replace KES with unknowns
update cleaned_bookings
set staff_salary ='Unknown'
where staff_salary= 'KES ,';

----Trimming whitespaces 
update cleaned_bookings
set staff_salary = trim(staff_salary)
where staff_salary != trim(staff_salary);

---total_amount
update cleaned_bookings
set total_amount = replace(total_amount, 'KES ', '')
where total_amount like 'KES %';

update cleaned_bookings
set total_amount = replace(total_amount, 'KES ', '')
where total_amount like 'KES %';
 
update cleaned_bookings
set total_amount = 'Unknown'
where total_amount = ',' or total_amount = '';
 
update cleaned_bookings
set total_amount = replace(total_amount, ',', '')
where total_amount like '%,%' ;

-- SERVICE PRICE
 
update cleaned_bookings
set service_price = trim(service_price)
where service_price != trim(service_price);
 
update cleaned_bookings
set service_price = 'Unknown'
where service_price = '';
 
-- GUEST RATING
update cleaned_bookings
set guest_rating = trim(guest_rating)
where guest_rating != trim(guest_rating);

select * from cleaned_bookings;

DELETE FROM cleaned_bookings
WHERE ctid IN (SELECT ctid FROM (
SELECT ctid,
ROW_NUMBER() OVER (PARTITION BY booking_id
ORDER BY booking_id) AS rn
FROM cleaned_bookings) t WHERE rn > 1);

update cleaned_bookings
set total_amount = null
where total_amount = 'Unknown';

update cleaned_bookings
set staff_salary = null
where staff_salary = 'Unknown';

update cleaned_bookings
set service_price = null
where service_price = 'Unknown';

update cleaned_bookings
set guest_rating = null
where guest_rating = '';

-----Changing Data types
alter table cleaned_bookings
alter column guest_name type varchar(100) using guest_name :: varchar(100);
 
select * from cleaned_bookings;

alter table cleaned_bookings
add constraint pk_booking_id primary key (booking_id);
 
alter table cleaned_bookings
alter column guest_phone type varchar (10) using guest_phone::varchar (10);
 
 
alter table cleaned_bookings
alter column guest_city type varchar (20) using guest_city::varchar (20);
 
select * from cleaned_bookings;

alter table cleaned_bookings
alter column guest_nationality type varchar (20) using guest_nationality::varchar (20);
 
alter table cleaned_bookings
alter column room_no type varchar (5) using room_no::varchar (5);------issue
 
alter table cleaned_bookings
alter column room_type type varchar (20) using room_type::varchar (20);
 
select * from cleaned_bookings; 

alter table cleaned_bookings
alter column room_rate_per_night type decimal using room_rate_per_night::decimal;
 
 
alter table cleaned_bookings
alter column check_in_date type date using check_in_date::date;
 
select * from cleaned_bookings; 

alter table cleaned_bookings
alter column check_out_date type date using check_out_date::date;-------issue
 
 select * from cleaned_bookings;

alter table cleaned_bookings
alter column nights_stayed type int using nights_stayed::int;
 
 
alter table cleaned_bookings
alter column staff_name type varchar (100) using staff_name::varchar (100);
 
 
alter table cleaned_bookings
alter column staff_department type varchar (50) using staff_department::varchar (50);
 
 
alter table cleaned_bookings
alter column staff_salary type decimal using staff_salary::decimal;
 
alter table cleaned_bookings
alter column payment_method type varchar (50) using payment_method::varchar (50);

alter table cleaned_bookings
alter column booking_status type varchar (50) using booking_status::varchar (50);
 
select * from cleaned_bookings;

alter table cleaned_bookings
alter column total_amount type decimal using total_amount::decimal;
 
alter table cleaned_bookings
alter column service_used type varchar (50) using service_used::varchar (50);
 
alter table cleaned_bookings
alter column service_price type decimal using service_price::decimal;
 
alter table cleaned_bookings
alter column guest_rating type int using guest_rating::int;


create table cleaned_bookings_final as
select * from cleaned_bookings;

select * from cleaned_bookings_final;

select * from cleaned_bookings_final 
where total_amount is null;

==================ANALYSIS================
---===1. Revenue analysis: Total revenue by month, by room type, by payment method
--a).Total revenue by month
select
date_part('month',check_out_date) as month,
date_part('year',check_out_date)::text as year,
sum(total_amount) as revenueamount_
from cleaned_bookings_final
group by month,year
order by year,month;

---b).Revenue by room type
select
room_type, sum(total_amount) as Revenue_by_room_type
from cleaned_bookings_final
group by room_type;

--c).Revenue by payment type
select payment_method,
sum(total_amount) as Revenue_by_payment_method
from cleaned_bookings_final
group by payment_method;

---2.Occupancy: 
---a).Room_types Booked the most 
select room_type,count(Booking_id) as bookingcount
from cleaned_bookings_final
group by room_type;

---or showing in desc
with Bookings as 
(select room_type,count(Booking_id) as bookingcount
from cleaned_bookings_final
group by room_type)
select room_type,bookingcount from bookings order by bookingcount desc;

--b).Average nights stayed per room type
select room_type,round(AVG(nights_stayed),0) as avg_stayed_per_roomtype
from cleaned_bookings_final
group by room_type;

---3.Guest insights:  
---a)Top 10 cities where guests come from 
select guest_city,count(booking_id) as count_by_city
from cleaned_bookings_final
group by guest_city 
order by count_by_city desc
limit 10;

---b)Average rating per room type
select room_type, round(avg(guest_rating),2) as avg_rating
from cleaned_bookings_final
group by room_type;

select *from cleaned_bookings_final;

---4.Staff performance: 
--a)Which staff handled the most bookings? 
select * from (
select staff_name,count(booking_id), sum(total_amount), dense_rank() over(order by count(booking_id)desc) 
as bookings_per_staff
from cleaned_bookings_final
group by staff_name)
where bookings_per_staff = 1;

--b)---Which department generates most revenue?
select staff_department, total_rev from (
select staff_department,sum(total_amount) as total_rev,
dense_rank()over(order by sum(total_amount)desc) as revenue_per_department
from cleaned_bookings_final
group by staff_department)
where revenue_per_department= 1;

--OR the CTE way
with revenueby_staff_department_ as (
select staff_department,sum(total_amount) as deptrevenue_
from cleaned_bookings_final
group by staff_department)
select * from revenueby_staff_department_
where deptrevenue_ = (select max(deptrevenue_) from revenueby_staff_department_);

----5).Trends: 
--a)Revenue growth month over month (window function)
--- With percentage comparison
SELECT 
DATE_TRUNC ('month', check_in_date) AS month,
  SUM(total_amount) AS monthly_revenue,
  LAG(SUM(total_amount)) OVER (
    ORDER BY DATE_TRUNC('month',check_in_date )
  ) AS prev_month_revenue,
ROUND(
    (SUM(total_amount) - LAG(SUM(total_amount)) OVER (
        ORDER BY DATE_TRUNC('month', check_in_date))) 
    / LAG(SUM(total_amount)) OVER (ORDER BY DATE_TRUNC('month', check_in_date)
     ) * 100,2
  ) AS mom_growth_pct
FROM cleaned_bookings_final
GROUP BY DATE_TRUNC('month', check_in_date)
ORDER BY month;

----without the percentage comparison
select date_trunc ('month', check_in_date) as month,sum(total_amount) as monthlyrevenue_,
lag(sum(total_amount)) over (order by date_trunc('month',check_in_date )) 
as prevmonthrevenue__,
(sum(total_amount) - lag(sum(total_amount)) 
over (order by date_trunc('month', check_in_date))) as momgrowth_
from cleaned_bookings_final
group by date_trunc('month', check_in_date)
order by month;

---- USING CTE
with monthlyrevenue_ as(
select
date_part('month', check_in_date) as month,
date_part('year', check_in_date)::text as year,
sum(total_amount) as curentmonth_revenue_
from cleaned_bookings_final
group by 1, 2)
select *, lag(curentmonth_revenue_) over(order by mv.year,mv.month ) as previousmonth_
from monthlyrevenue_ mv;

---b).. Busiest vs quietest months
select * from cleaned_bookings_final;

with sum_bookings as (
select date_trunc('month', check_in_date) as month,
date_trunc('year', check_in_date)::text as year,
sum(total_amount) as bookings_per_month_total from cleaned_bookings_final
group by month, year)
select * from sum_bookings
where bookings_per_month_total = (select MAX(bookings_per_month_total) from sum_bookings)or bookings_per_month_total = (select MIN(bookings_per_month_total) from sum_bookings);

----6).Cancellations:  
 ---- a).Cancellation rate per room type.
select booking_status,room_type, count(distinct booking_id)
from cleaned_bookings_final
where booking_status= 'Cancelled'
group by booking_status,room_type;


--Cancellation rate
select room_type,
round(count(case when booking_status = 'Cancelled' then 1 end) * 100.0 / count(*), 2) as cancellationrate_pct_
from cleaned_bookings_final
group by room_type;

---Revenue Lost from cancellations and No shows
select booking_status, sum(total_amount) as lost_revenue
from cleaned_bookings_final
where booking_status= 'Cancelled' or booking_status= 'No Show'
group by booking_status;


---INDEXES
Create index staff_bookings_status on cleaned_bookings_final (staff_name, booking_status);

-- Index on checkin_date (used in every monthly query)_
CREATE INDEX idx_bookings_checkin
ON cleaned_bookings_final(check_in_date);
 
-- Index on roomtype (used in room analysis queries)_
CREATE INDEX idx_bookings_room_type
ON cleaned_bookings_final(room_type);
 
-- Index on bookingstatus (used in cancellation queries)_
CREATE INDEX idx_bookings_status
ON cleaned_bookings_final(booking_status);
 
-- Index on staffname (used in staff performance queries)_
CREATE INDEX idx_bookings_staff
ON cleaned_bookings_final(staff_name);
 
-- Index on guestcity (used in guest insight queries)_
CREATE INDEX idx_bookings_guest_city
ON cleaned_bookings_final(guest_city);


-----VIEWS 
--1). revenue by room view
create view revenue_summary_rooms as select
room_type, sum(total_amount) as Revenue_by_room_type
from cleaned_bookings_final
group by room_type;

select *from revenue_summary_rooms;

--2). revenue by month view
create view revenue_by_month as
select
date_part('month',check_out_date) as month,
date_part('year',check_out_date)::text as year,
sum(total_amount) as revenueamount_
from cleaned_bookings_final
group by month,year
order by year,month;


--3). Occupancy avg view
create view booking_count_by_room_view as
with Bookings as 
(select room_type,count(Booking_id) as bookingcount
from cleaned_bookings_final
group by room_type)
select room_type,bookingcount from bookings order by bookingcount desc;

select * from booking_count_by_room_view;

---4). Guest Insights view 
create view Guest_cities_summary as
select guest_city,count(booking_id) as count_by_city
from cleaned_bookings_final
group by guest_city 
order by count_by_city desc
limit 10;

select * from Guest_cities_summary;

---5). Staff perfomance - revenue by department
create view revenue_by_department_v as
select staff_department, total_rev from (
select staff_department,sum(total_amount) as total_rev,
dense_rank()over(order by sum(total_amount)desc) as revenue_per_department
from cleaned_bookings_final
group by staff_department);

select * from revenue_by_department_v;

-----

























































;


