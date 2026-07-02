=========================================================
Project  : IPL Performance Analysis (2008–2017)
Module   : 03_Player_Analysis
Author   : Rahul Chaube
Database : PostgreSQL

Description:
This script performs batting and player analysis
to identify top performers across IPL seasons.

=========================================================


----------------------------------------------------------
-- Business Question 1
-- Top 10 Run Scorers
----------------------------------------------------------
SELECT
    batsman,
    SUM(innings_runs) AS total_runs
FROM player_runs_each_innings
GROUP BY batsman
ORDER BY total_runs DESC
LIMIT 10;


----------------------------------------------------------
-- Business Question 2
-- Top 10 Players by Innings Played
----------------------------------------------------------
SELECT
    batsman,
    COUNT(DISTINCT mid) AS innings_played
FROM ipl_matches
GROUP BY batsman
ORDER BY innings_played DESC
LIMIT 10;


----------------------------------------------------------
-- Business Question 3
-- Highest Average Runs Per Innings
-- (Minimum 10 innings played)
----------------------------------------------------------
SELECT
    batsman,
    COUNT(*) AS innings,
    ROUND(AVG(innings_runs),2) AS avg_runs_per_innings
FROM player_runs_each_innings
GROUP BY batsman
HAVING COUNT(*) >= 10
ORDER BY avg_runs_per_innings DESC;


----------------------------------------------------------
-- Business Question 4
-- Players with Most 50s
----------------------------------------------------------
select batsman, 
	count(*) as Fifties 
from player_runs_each_innings 
where innings_runs>=50
group by batsman
order by 2 desc;


----------------------------------------------------------
-- Business Question 5
-- Players with Most 100s
----------------------------------------------------------
select batsman, 
	count(*) as centuries 
from player_runs_each_innings 
where innings_runs>=100
group by batsman
order by 2 desc;


----------------------------------------------------------
-- Business Question 6
-- Highest Individual Score
----------------------------------------------------------
SELECT Batsman as player,
		mid as Match, 
		innings_runs as Score
from player_runs_each_innings
order by score desc limit 1;


----------------------------------------------------------
-- Business Question 7
-- Most Consistent Batsmen
-- (Minimum 20 innings)
----------------------------------------------------------
select batsman,
    COUNT(*) AS innings,
    ROUND(AVG(innings_runs),2) AS average_runs,
    ROUND(STDDEV(innings_runs),2) AS consistency_score
from player_runs_each_innings
GROUP BY batsman
HAVING COUNT(*) >= 20
ORDER BY consistency_score ASC,
         average_runs DESC;


----------------------------------------------------------
-- Business Question 8
-- Purple Cap Winner of Every IPL Season
----------------------------------------------------------
WITH wicket_events AS
(
    SELECT
        mid,
        EXTRACT(YEAR FROM date) AS season,
        bowler,

        wickets -
        LAG(wickets,1,0)
        OVER
        (
            PARTITION BY mid
            ORDER BY overs
        ) AS wicket
    FROM ipl_matches
),

bowling_summary AS
(
    SELECT
        season,
        bowler,
        SUM(wicket) AS wickets
    FROM wicket_events
    WHERE wicket > 0
    GROUP BY season, bowler
),

ranked_bowlers AS
(
    SELECT
        *,
        RANK() OVER
        (
            PARTITION BY season
            ORDER BY wickets DESC
        ) AS purple_rank
    FROM bowling_summary
)

SELECT
    season,
    bowler,
    wickets
FROM ranked_bowlers
WHERE purple_rank = 1
ORDER BY season;


----------------------------------------------------------
-- Business Question 9
-- Orange Cap Winner of Every IPL Season
----------------------------------------------------------
WITH Batting_ings as 
	(SELECT season, batsman, 
	sum(innings_runs) as season_runs,
	rank() over(partition by season order by season, 
		sum(innings_runs) desc) as runs_rankings
from runs_per_ings_dated
group by season, batsman 
)

select  Batsman, 
	season_runs, 
	season
from batting_ings 
where runs_rankings=1
order by 3;


----------------------------------------------------------
-- Business Question 10
-- Top 5 Batsmen for Every Team
----------------------------------------------------------
with bat_ings as (
select  bat_team, 
	batsman, 
	sum(innings_runs) as totalruns, 
 	rank() over(partition by bat_team order by sum(innings_runs) desc) as rankings
 from batting_innings 
 group by batsman, bat_team
 )

select * FROM bat_ings 
where rankings<=5;