-- Drop tables if exist
DROP TABLE IF EXISTS fact_rides;
DROP TABLE IF EXISTS dim_time_clean;
DROP TABLE IF EXISTS dim_location;
DROP TABLE IF EXISTS staging_rides;

-- 🧩 Staging Table (Raw Data)
CREATE TABLE staging_rides (
    ride_id INT PRIMARY KEY,
    user_id INT,
    driver_id INT,
    request_time DATETIME,
    location VARCHAR(50),
    fare_amount DECIMAL(10,2),
    ride_status VARCHAR(20)
);

-- 🧩 Dimension: Location
CREATE TABLE dim_location (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    zone VARCHAR(50) UNIQUE
);

-- 🧩 Dimension: Time
CREATE TABLE dim_time_clean (
    time_id INT AUTO_INCREMENT PRIMARY KEY,
    timestamp DATETIME,
    hour INT,
    day INT,
    month INT
);

-- 🧩 Fact Table
CREATE TABLE fact_rides (
    ride_id INT PRIMARY KEY,
    user_id INT,
    driver_id INT,
    time_id INT,
    location_id INT,
    fare_amount DECIMAL(10,2),
    ride_status VARCHAR(20),
    
    FOREIGN KEY (time_id) REFERENCES dim_time_clean(time_id),
    FOREIGN KEY (location_id) REFERENCES dim_location(location_id)
);