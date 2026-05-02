-- 🚀 Load data into staging (update path accordingly)
-- LOAD DATA INFILE '/path/to/rides_data.csv'
-- INTO TABLE staging_rides
-- FIELDS TERMINATED BY ','
-- IGNORE 1 ROWS;

--------------------------------------------------
-- 🧩 Populate dim_location
--------------------------------------------------
INSERT INTO dim_location (zone)
SELECT DISTINCT location
FROM staging_rides;

--------------------------------------------------
-- 🧩 Populate dim_time_clean
--------------------------------------------------
INSERT INTO dim_time_clean (timestamp, hour, day, month)
SELECT DISTINCT 
    request_time,
    HOUR(request_time),
    DAY(request_time),
    MONTH(request_time)
FROM staging_rides;

--------------------------------------------------
-- 🧩 Populate fact_rides
--------------------------------------------------
INSERT INTO fact_rides (
    ride_id,
    user_id,
    driver_id,
    time_id,
    location_id,
    fare_amount,
    ride_status
)
SELECT 
    s.ride_id,
    s.user_id,
    s.driver_id,
    t.time_id,
    l.location_id,
    s.fare_amount,
    s.ride_status
FROM staging_rides s
JOIN dim_location l 
    ON s.location = l.zone
JOIN dim_time_clean t 
    ON s.request_time = t.timestamp;