-- Creating a database for uber analysis
CREATE DATABASE uber_analysis;
-- Using the created database
USE uber_analysis;

-- Creating table with some columns as text type and change it later due to import issues
CREATE TABLE uber_requests (
    request_id INT,
    pickup_point VARCHAR(20),
    driver_id VARCHAR(20), -- change later to int
    status VARCHAR(30),
    request_timestamp VARCHAR(25), -- change later to datetime
    drop_timestamp VARCHAR(25), -- change later to datetime
    request_hour INT,
    request_date VARCHAR(15)  -- change later to date
);

-- Check whether the records are imported
SELECT * FROM uber_analysis.uber_requests;

-- Check how many records have imported
SELECT COUNT(*) FROM uber_analysis.uber_requests;

-- Change driver_id from VARCHAR to INT
-- 1. To do so, 1st find the missing driver ID's
SELECT Count(*) FROM uber_requests WHERE driver_id = '' OR driver_id IS NULL;
-- 2. Replace it with -1
SET SQL_SAFE_UPDATES = 0;

UPDATE uber_requests
SET driver_id = '-1'
WHERE driver_id = '' OR driver_id IS NULL;

-- 3. Now convert it to int
ALTER TABLE uber_requests MODIFY COLUMN driver_id INT;

-- Convert request_timestamp and drop_timestamp to DATETIME
-- 1. Add new columns for proper DATETIME
ALTER TABLE uber_requests ADD COLUMN request_timestamp_dt DATETIME;
ALTER TABLE uber_requests ADD COLUMN drop_timestamp_dt DATETIME;

-- 2. Fill them using STR_TO_DATE (your format is dd-mm-yyyy hh:mm)
UPDATE uber_requests SET request_timestamp_dt = STR_TO_DATE(request_timestamp, '%d-%m-%Y %H:%i');
UPDATE uber_requests
SET drop_timestamp_dt = STR_TO_DATE(drop_timestamp, '%d-%m-%Y %H:%i')
WHERE drop_timestamp IS NOT NULL AND drop_timestamp != '';

-- To convert text request_date column DATE column
-- 1. Add a New DATE Column
ALTER TABLE uber_requests ADD COLUMN request_date_dt DATE;
-- 2. Update the New Column with STR_TO_DATE
UPDATE uber_requests
SET request_date_dt = STR_TO_DATE(request_date, '%d-%m-%Y');

-- Droping all the 3 old columnss that we converted from text to date
ALTER TABLE uber_requests 
DROP COLUMN request_timestamp, 
DROP COLUMN drop_timestamp, 
DROP COLUMN request_date;

-- Viewing the table structure along with it's values
SELECT * FROM uber_analysis.uber_requests;

-- Analysis and Gaining insights
-- 1. How many total trips (completed) are there?
SELECT COUNT(*) AS total_completed_trips
FROM uber_requests
WHERE status = 'Trip Completed';

-- 2. How many trips per pickup point (Airport vs City)?
SELECT pickup_point, COUNT(*) AS trip_count
FROM uber_requests
GROUP BY pickup_point;

-- 3. In which hours is cancellation most frequent?
SELECT request_hour, COUNT(*) AS cancelled_count
FROM uber_requests
WHERE status = 'Cancelled'
GROUP BY request_hour
ORDER BY request_hour;

-- 4. In which hours is unavailability of cars most frequent?
SELECT request_hour, COUNT(*) AS cars_unavailability_count
FROM uber_requests
WHERE status = 'No Cars Available'
GROUP BY request_hour
ORDER BY request_hour;

-- 5. Which days are busiest 
SELECT DAYNAME(request_date_dt) AS day, COUNT(*) AS requests
FROM uber_requests
GROUP BY day
ORDER BY requests DESC;

-- 6. Requests Per Driver (Driver Workload Analysis)
SELECT driver_id, COUNT(*) AS requests_handled
FROM uber_requests
WHERE driver_id != -1
GROUP BY driver_id
ORDER BY requests_handled DESC
LIMIT 10;

-- 7. Where do most cancellations or “no cars” happen (Airport vs City)?
SELECT pickup_point, status, COUNT(*) AS count_cancelled_unavailable
FROM uber_requests
WHERE status IN ('Cancelled', 'No Cars Available')
GROUP BY pickup_point, status
ORDER BY 3 DESC;

