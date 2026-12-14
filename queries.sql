-- NYC yellow taxi, January 2021 (table: yellow_taxi_data, 1,369,765 rows)

-- Q1: trips with more than one passenger on 15 January 2021
select count(*)
from yellow_taxi_data
where tpep_pickup_datetime >= '2021-01-15'
  and tpep_pickup_datetime <  '2021-01-16'
  and passenger_count > 1;
-- result: 10368

-- Q2: day of the longest trip in January 2021
-- Cleaning rules: pickup in January 2021, distance > 0, duration > 0,
-- speed < 80 mph, fare > $1 per mile.
select day, trip_distance, hours, total_amount
from (
    select tpep_pickup_datetime::date as day,
           tpep_pickup_datetime,
           trip_distance,
           total_amount,
           extract(epoch from (tpep_dropoff_datetime - tpep_pickup_datetime)) / 3600.0 as hours
    from yellow_taxi_data
) t
where tpep_pickup_datetime >= '2021-01-01' and tpep_pickup_datetime < '2021-02-01'
  and trip_distance > 0
  and hours > 0
  and trip_distance / hours < 80
  and total_amount / trip_distance > 1
order by trip_distance desc
limit 1;
-- result: 2021-01-20, 427.7 miles, fare $2,292.40

-- Q3: number of trips and average fare per passenger_count
select passenger_count,
       count(*) as trips,
       round(avg(total_amount)::numeric, 2) as avg_fare
from yellow_taxi_data
group by passenger_count
order by passenger_count;
-- Findings:
--   0 passengers: 26,726 trips with a normal fare (about $16), so the count was not entered
--   NULL: 98,352 trips (7%), average fare $31.03, a different kind of record
--   1 to 6 passengers: average fare stays between $16.1 and $17.2, no real pattern
--   7 and 8 passengers: 5 and 2 trips, too few to mean anything
-- The counts add up to 1,369,765, the full table.