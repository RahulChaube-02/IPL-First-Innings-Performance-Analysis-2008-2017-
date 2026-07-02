=========================================================
Project  : IPL Performance Analysis (2008–2017)
Module   : 01_Data_Profiling
Author   : Rahul Chaube
Database : PostgreSQL

Description:
This script performs initial data profiling on the IPL
dataset to understand its structure, quality and
overall characteristics before analysis.
=========================================================

---------------------------------------------------------
-- Business Question 1
-- How many total records (deliveries) are present?
---------------------------------------------------------

SELECT COUNT(*) AS total_records
FROM ipl_matches;


---------------------------------------------------------
-- Business Question 2
-- How many IPL matches are available?
---------------------------------------------------------

SELECT COUNT(DISTINCT mid) AS total_matches
FROM ipl_matches;


---------------------------------------------------------
-- Business Question 3
-- How many unique batting teams are there?
---------------------------------------------------------

SELECT COUNT(DISTINCT bat_team) AS batting_teams
FROM ipl_matches;


---------------------------------------------------------
-- Business Question 4
-- How many unique bowling teams are there?
---------------------------------------------------------

SELECT COUNT(DISTINCT bowl_team) AS bowling_teams
FROM ipl_matches;


---------------------------------------------------------
-- Business Question 5
-- How many venues hosted IPL matches?
---------------------------------------------------------

SELECT COUNT(DISTINCT venue) AS total_venues
FROM ipl_matches;


---------------------------------------------------------
-- Business Question 6
-- What is the date range of the dataset?
---------------------------------------------------------

SELECT
    MIN(date) AS first_match,
    MAX(date) AS last_match
FROM ipl_matches;


---------------------------------------------------------
-- Business Question 7
-- Display the first 10 records for inspection.
---------------------------------------------------------

SELECT *
FROM ipl_matches
LIMIT 10;


---------------------------------------------------------
-- Business Question 8
-- Check the data types of every column.
---------------------------------------------------------

SELECT
    column_name,
    data_type
FROM information_schema.columns
WHERE table_name = 'ipl_matches'
ORDER BY ordinal_position;


---------------------------------------------------------
-- Business Question 9
-- Check for duplicate rows.
---------------------------------------------------------

SELECT *,
       COUNT(*) AS duplicate_count
FROM ipl_matches
GROUP BY
    mid,
    date,
    venue,
    bat_team,
    bowl_team,
    batsman,
    bowler,
    runs,
    wickets,
    overs,
    runs_last_5,
    wickets_last_5,
    striker,
    non_striker,
    total
HAVING COUNT(*) > 1;


---------------------------------------------------------
-- Business Question 10
-- Check for missing (NULL) values in every column.
---------------------------------------------------------

SELECT
    COUNT(*) AS total_rows,

    COUNT(*) - COUNT(mid) AS mid_nulls,
    COUNT(*) - COUNT(date) AS date_nulls,
    COUNT(*) - COUNT(venue) AS venue_nulls,
    COUNT(*) - COUNT(bat_team) AS bat_team_nulls,
    COUNT(*) - COUNT(bowl_team) AS bowl_team_nulls,
    COUNT(*) - COUNT(batsman) AS batsman_nulls,
    COUNT(*) - COUNT(bowler) AS bowler_nulls,
    COUNT(*) - COUNT(runs) AS runs_nulls,
    COUNT(*) - COUNT(wickets) AS wickets_nulls,
    COUNT(*) - COUNT(overs) AS overs_nulls,
    COUNT(*) - COUNT(runs_last_5) AS runs_last_5_nulls,
    COUNT(*) - COUNT(wickets_last_5) AS wickets_last_5_nulls,
    COUNT(*) - COUNT(striker) AS striker_nulls,
    COUNT(*) - COUNT(non_striker) AS non_striker_nulls,
    COUNT(*) - COUNT(total) AS total_nulls

FROM ipl_matches;


---------------------------------------------------------
-- Business Question 11
-- List all batting teams.
---------------------------------------------------------

SELECT DISTINCT bat_team
FROM ipl_matches
ORDER BY bat_team;


---------------------------------------------------------
-- Business Question 12
-- List all venues.
---------------------------------------------------------

SELECT DISTINCT venue
FROM ipl_matches
ORDER BY venue;


---------------------------------------------------------
-- Business Question 13
-- Basic Dataset Summary
---------------------------------------------------------

SELECT
    COUNT(*) AS total_deliveries,
    COUNT(DISTINCT mid) AS total_matches,
    COUNT(DISTINCT bat_team) AS total_teams,
    COUNT(DISTINCT venue) AS total_venues,
    MIN(date) AS first_match,
    MAX(date) AS last_match
FROM ipl_matches;
