=========================================================
Project  : IPL Performance Analysis (2008–2017)
Module   : 05_Season_Analysis
Author   : Rahul Chaube
Database : PostgreSQL

Description:
This script analyzes season-wise IPL trends using
first-innings data from 2008 to 2017. It provides
insights into match volume, scoring patterns, batting
conditions, wicket trends, and season-over-season
run growth.

=========================================================

---------------------------------------------------------
--Business Question 1
--Matches played each season?
---------------------------------------------------------
SELECT Extract(Year from date) as Season,
		COUNT(DISTINCT mid) as matches
from ipl_matches 
GROUP BY Extract(Year from date) 
order by season;

---------------------------------------------------------
--Business Question 2
--Lowest Innings Score
---------------------------------------------------------
SELECT distinct 
		mid as match,
		bat_team as team,
		venue,
		total as score
from ipl_matches order by score limit 1;

---------------------------------------------------------
--Business Question 3
--Average first innings score by season
---------------------------------------------------------
SELECT extract(year from date) AS season,
		round(avg(total),2) as avg_scores
from ipl_matches 
group by extract(year from date)
ORDER BY 1;

---------------------------------------------------------
--Business Question 4
--Highest first innings score by season
---------------------------------------------------------
WITH ranked as
(SELECT
    EXTRACT(YEAR from date) as season,
    bat_team,
    total,
    RANK() OVER(partition by EXTRACT(YEAR FROM date)
        order by total desc) AS ranking
FROM innings_summary)
SELECT season,
    bat_team,
    total as highest_score
FROM ranked
WHERE ranking=1
ORDER BY season;

---------------------------------------------------------
--Business Question 5
--Lowest first innings score by season
---------------------------------------------------------
WITH ranked as
(SELECT
    EXTRACT(YEAR from date) as season,
    bat_team,
    total,
    RANK() OVER(partition by EXTRACT(YEAR FROM date)
        order by total) AS ranking
FROM innings_summary)
SELECT season,
    bat_team,
    total as highest_score
FROM ranked
WHERE ranking=1
ORDER BY season;

---------------------------------------------------------
--Business Question 6
--Total runs scored by season
---------------------------------------------------------
SELECT extract(year from date) as season,
sum(total) as runs
from innings_summary
GROUP BY extract(year from date)
ORDER BY season;

---------------------------------------------------------
--Business Question 7
--Average wickets lost by season
---------------------------------------------------------
with wpm as 
( SELECT mid as match,
		extract(year from DATE) season,
		MAX(wickets) as fow
  from ipl_matches GROUP BY mid, extract(year from DATE) order by 1 )

SELECT  season,
		(avg(fow)) as wickets
		from wpm
		GROUP by season
		ORDER BY season;

---------------------------------------------------------
--Business Question 8
--Season-wise Run Growth(%)
---------------------------------------------------------
with lag_CTE as (
	SELECT
	EXTRACT(YEAR from Date) as season,
	sum(total) as runs,
	lag(sum(total),1) over(order by EXTRACT(YEAR from Date) ) as previous_year
	FROM innings_summary
GROUP by EXTRACT(YEAR from Date)
) 
SELECT season,
		runs,
		previous_year,
		((runs-previous_year)*100/previous_year) as Growth_percentage
from lag_CTE
