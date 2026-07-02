=========================================================
Project  : IPL Performance Analysis (2008–2017)
Module   : 04_Venue_Analysis
Author   : Rahul Chaube
Database : PostgreSQL

Description:
This script analyzes venue performance, scoring trends,
and batting conditions across IPL venues.

=========================================================


----------------------------------------------------------
-- Business Question 1
-- Which venue has hosted the most matches?
----------------------------------------------------------
select venue, COUNT(DISTINCT mid) as matches_hosted
from ipl_matches
GROUP BY venue
ORDER BY matches_hosted desc;


----------------------------------------------------------
-- Business Question 2
-- Which venue has the highest average innings score?
----------------------------------------------------------
WITH innings as
(
    SELECT distinct mid, venue, total
    from ipl_matches
)
select venue,
    ROUND(AVG(total),2) as average_score
FROM innings
GROUP BY venue
ORDER BY average_score desc;


----------------------------------------------------------
-- Business Question 3
-- Which venue has witnessed the highest innings score?
----------------------------------------------------------
with innings as
(
    SELECT DISTINCT mid, venue, bat_team, total
    from ipl_matches
)
select
    venue,
    bat_team,
    total as highest_score
FROM innings
ORDER BY highest_score desc
LIMIT 10;


----------------------------------------------------------
-- Business Question 4
-- Which venue has hosted the most 200+ totals?
----------------------------------------------------------
WITH innings as
(
    select DISTINCT  mid,venue, total
    from ipl_matches
)
select
    venue,
    COUNT(*) AS innings_200_plus
FROM innings
WHERE total >= 200
GROUP BY venue
ORDER BY innings_200_plus DESC;


----------------------------------------------------------
-- Business Question 5
-- Which venue is the most batting-friendly?
----------------------------------------------------------
WITH innings AS
(
   select DISTINCT  mid,venue, total
    from ipl_matches
)

SELECT
    venue,
    COUNT(*) AS innings,
    ROUND(AVG(total),2) AS average_score
FROM innings
GROUP BY venue
HAVING COUNT(*) >= 10
ORDER BY average_score DESC;


----------------------------------------------------------
-- Business Question 6
-- Which venue is the most bowling-friendly?
----------------------------------------------------------
WITH innings AS
(
 select DISTINCT  mid,venue, total
    from ipl_matches
)

SELECT
    venue,
    COUNT(*) AS innings,
    ROUND(AVG(total),2) AS average_score
FROM innings
GROUP BY venue
HAVING COUNT(*) >= 10
ORDER BY average_score ASC;


----------------------------------------------------------
-- Business Question 7
-- Score Distribution by Venue
----------------------------------------------------------
WITH innings AS
(
  select DISTINCT  mid,venue, total
    from ipl_matches
)

SELECT venue,

    CASE
        WHEN total < 100 THEN 'Below 100'
        WHEN total BETWEEN 100 AND 149 THEN '100-149'
        WHEN total BETWEEN 150 AND 179 THEN '150-179'
        WHEN total BETWEEN 180 AND 199 THEN '180-199'
        ELSE '200+'
    END AS score_range,
	
COUNT(*) as innings
from innings
GROUP BY venue, score_range
ORDER BY venue, score_range;


----------------------------------------------------------
-- Business Question 8
-- Average Wickets Lost at Each Venue
----------------------------------------------------------
with innings as
( select mid,venue, MAX(wickets) as wickets_lost
    from ipl_matches
    GROUP BY mid, venue
)
select venue, ROUND(AVG(wickets_lost),2) as average_wickets_lost
FROM innings
GROUP BY venue
ORDER BY average_wickets_lost desc;