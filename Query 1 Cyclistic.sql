-- Step 1: Import the data
CREATE DATABASE IF NOT EXISTS cyclistic;
USE cyclistic;

-- 1a. Create the two raw tables
CREATE TABLE IF NOT EXISTS divvy_2019_q1 (
  trip_id VARCHAR(50), start_time VARCHAR(50), end_time VARCHAR(50),
  bikeid VARCHAR(50), tripduration VARCHAR(50),
  from_station_id VARCHAR(50), from_station_name VARCHAR(255),
  to_station_id VARCHAR(50), to_station_name VARCHAR(255),
  usertype VARCHAR(50), gender VARCHAR(50), birthyear VARCHAR(50)
);

CREATE TABLE IF NOT EXISTS divvy_2020_q1 (
  ride_id VARCHAR(50), rideable_type VARCHAR(50),
  started_at VARCHAR(50), ended_at VARCHAR(50),
  start_station_name VARCHAR(255), start_station_id VARCHAR(50),
  end_station_name VARCHAR(255), end_station_id VARCHAR(50),
  start_lat VARCHAR(50), start_lng VARCHAR(50),
  end_lat VARCHAR(50), end_lng VARCHAR(50),
  member_casual VARCHAR(50)
);

-- Step 2: Load the data
-- TRUNCATE empties each table first, so rerunning the script never loads the rows twice
TRUNCATE TABLE divvy_2019_q1;
LOAD DATA LOCAL INFILE 'C:/Users/HP/Downloads/Cyclistic_Case_Study/Raw Data/Divvy_Trips_2019_Q1.csv'
INTO TABLE divvy_2019_q1
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

TRUNCATE TABLE divvy_2020_q1;
LOAD DATA LOCAL INFILE 'C:/Users/HP/Downloads/Cyclistic_Case_Study/Raw Data/Divvy_Trips_2020_Q1.csv'
INTO TABLE divvy_2020_q1
FIELDS TERMINATED BY ',' OPTIONALLY ENCLOSED BY '"'
LINES TERMINATED BY '\n'
IGNORE 1 ROWS;

-- Step 2: Explore the data

-- 2a. Total rows in each table
SELECT '2019 Q1' AS dataset, COUNT(*) AS total_rows FROM divvy_2019_q1
UNION ALL
SELECT '2020 Q1', COUNT(*) FROM divvy_2020_q1;

-- 2b. Rider types in each table (distinct values)
SELECT usertype, COUNT(*) AS rides
FROM divvy_2019_q1
GROUP BY usertype;

SELECT member_casual, COUNT(*) AS rides
FROM divvy_2020_q1
GROUP BY member_casual;

-- 2c. Date range in each table
SELECT MIN(start_time) AS first_ride, MAX(start_time) AS last_ride
FROM divvy_2019_q1;

SELECT MIN(started_at) AS first_ride, MAX(started_at) AS last_ride
FROM divvy_2020_q1;

-- 2d. Minimum, maximum and mean ride length in minutes
SELECT
  ROUND(MIN(TIMESTAMPDIFF(SECOND, CAST(start_time AS DATETIME), CAST(end_time AS DATETIME)) / 60), 1) AS min_ride_min,
  ROUND(MAX(TIMESTAMPDIFF(SECOND, CAST(start_time AS DATETIME), CAST(end_time AS DATETIME)) / 60), 1) AS max_ride_min,
  ROUND(AVG(TIMESTAMPDIFF(SECOND, CAST(start_time AS DATETIME), CAST(end_time AS DATETIME)) / 60), 1) AS mean_ride_min
FROM divvy_2019_q1;

SELECT
  ROUND(MIN(TIMESTAMPDIFF(SECOND, CAST(started_at AS DATETIME), CAST(ended_at AS DATETIME)) / 60), 1) AS min_ride_min,
  ROUND(MAX(TIMESTAMPDIFF(SECOND, CAST(started_at AS DATETIME), CAST(ended_at AS DATETIME)) / 60), 1) AS max_ride_min,
  ROUND(AVG(TIMESTAMPDIFF(SECOND, CAST(started_at AS DATETIME), CAST(ended_at AS DATETIME)) / 60), 1) AS mean_ride_min
FROM divvy_2020_q1;

-- 2e. HQ QR test trips (2020)
SELECT COUNT(*) AS hq_qr_trips
FROM divvy_2020_q1
WHERE start_station_name = 'HQ QR';

-- Step 3: Combine both years into one clean table
-- UNION ALL stacks 2019 on top of 2020 (JOIN is used in Step 5d)
DROP TABLE IF EXISTS trips_combined;

CREATE TABLE trips_combined AS
SELECT
  ride_id,
  started_at,
  ended_at,
  start_station_name,
  end_station_name,
  member_casual,
  TIMESTAMPDIFF(SECOND, started_at, ended_at) / 60 AS ride_length_min,
  DAYOFWEEK(started_at) AS day_of_week,
  MONTH(started_at)     AS month,
  YEAR(started_at)      AS year
FROM (
  SELECT
    trip_id                         AS ride_id,
    CAST(start_time AS DATETIME)    AS started_at,
    CAST(end_time AS DATETIME)      AS ended_at,
    from_station_name               AS start_station_name,
    to_station_name                 AS end_station_name,
    CASE TRIM(usertype)
      WHEN 'Subscriber' THEN 'member'
      WHEN 'Customer'   THEN 'casual'
    END                             AS member_casual
  FROM divvy_2019_q1

  UNION ALL

  SELECT
    ride_id,
    CAST(started_at AS DATETIME),
    CAST(ended_at AS DATETIME),
    start_station_name,
    end_station_name,
    TRIM(REPLACE(member_casual, '\r', ''))
  FROM divvy_2020_q1
) AS all_trips
WHERE TIMESTAMPDIFF(SECOND, started_at, ended_at) > 0
  AND start_station_name <> 'HQ QR';


-- 3a. Check the combined table (should show 4 rows, 788,189 rides in total)
SELECT year, member_casual, COUNT(*) AS rides
FROM trips_combined
GROUP BY year, member_casual
ORDER BY year, member_casual;

-- 3b. Confirm no bad rows remain (should be 0)
SELECT COUNT(*) AS bad_rows
FROM trips_combined
WHERE ride_length_min <= 0
   OR start_station_name = 'HQ QR';

-- Step 4: Summary statistics

-- 4a. Rides, average and longest ride by rider type
SELECT
  member_casual,
  COUNT(*)                                  AS total_rides,
  ROUND(AVG(ride_length_min), 1)            AS avg_ride_min,
  ROUND(MAX(ride_length_min) / 60 / 24, 1)  AS longest_ride_days
FROM trips_combined
GROUP BY member_casual;

-- 4b. Same summary, split by year
SELECT
  year,
  member_casual,
  COUNT(*)                        AS total_rides,
  ROUND(AVG(ride_length_min), 1)  AS avg_ride_min
FROM trips_combined
GROUP BY year, member_casual
ORDER BY year, member_casual;

-- 4c. Rides and average length by day of week (1 = Sunday ... 7 = Saturday)
SELECT
  member_casual,
  day_of_week,
  COUNT(*)                        AS total_rides,
  ROUND(AVG(ride_length_min), 1)  AS avg_ride_min
FROM trips_combined
GROUP BY member_casual, day_of_week
ORDER BY member_casual, day_of_week;

-- 4d. Rides by month
SELECT
  year,
  month,
  member_casual,
  COUNT(*) AS total_rides
FROM trips_combined
GROUP BY year, month, member_casual
ORDER BY year, month, member_casual;

-- Step 5: Save key trends as tables

-- 5a. Summary by rider type and day of week
DROP TABLE IF EXISTS summary_by_day;

CREATE TABLE summary_by_day AS
SELECT
  member_casual,
  day_of_week,
  COUNT(*)                        AS total_rides,
  ROUND(AVG(ride_length_min), 1)  AS avg_ride_min
FROM trips_combined
GROUP BY member_casual, day_of_week;

SELECT * FROM summary_by_day
ORDER BY member_casual, day_of_week;

-- 5b. Summary by month
DROP TABLE IF EXISTS summary_by_month;

CREATE TABLE summary_by_month AS
SELECT
  year,
  month,
  member_casual,
  COUNT(*) AS total_rides
FROM trips_combined
GROUP BY year, month, member_casual;

SELECT * FROM summary_by_month
ORDER BY year, month, member_casual;

-- 5c. Top 10 start stations for casual riders
DROP TABLE IF EXISTS top_casual_stations;

CREATE TABLE top_casual_stations AS
SELECT
  start_station_name,
  COUNT(*) AS casual_rides
FROM trips_combined
WHERE member_casual = 'casual'
GROUP BY start_station_name
ORDER BY casual_rides DESC
LIMIT 10;

SELECT * FROM top_casual_stations
ORDER BY casual_rides DESC;

-- 5d. JOIN: casual vs member rides at the top casual stations
DROP TABLE IF EXISTS station_comparison;

CREATE TABLE station_comparison AS
SELECT
  c.start_station_name,
  c.casual_rides,
  COALESCE(m.member_rides, 0) AS member_rides,
  ROUND(c.casual_rides / (c.casual_rides + COALESCE(m.member_rides, 0)) * 100, 1) AS casual_share_pct
FROM top_casual_stations AS c
LEFT JOIN (
  SELECT start_station_name, COUNT(*) AS member_rides
  FROM trips_combined
  WHERE member_casual = 'member'
  GROUP BY start_station_name
) AS m
  ON c.start_station_name = m.start_station_name;

SELECT * FROM station_comparison
ORDER BY casual_rides DESC;
