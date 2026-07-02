=========================================================
Project  : IPL Performance Analysis (2008–2017)
Module   : 00_Create_Views
Author   : Rahul Chaube
Database : PostgreSQL

Description:
This script contains the views information that have been 
created to simplify the further calculations.
=========================================================


----------------------------------------------------------
-- View 1
-- Player Runs in Each Innings
----------------------------------------------------------
Create of replace VIEW player_runs_each_innings AS
SELECT
    mid,
    batsman,
    MAX(striker) AS innings_runs
FROM ipl_matches
GROUP BY mid, batsman
ORDER BY mid;



----------------------------------------------------------
-- View 2
-- Runs Scored by Every Player in Every Season
----------------------------------------------------------
create or replace VIEW runs_per_ings_dated AS
SELECT
    mid,
    EXTRACT(YEAR FROM date) AS season,
    batsman,
    MAX(striker) AS innings_runs
FROM ipl_matches
GROUP BY
    mid,
    season,
    batsman
ORDER BY mid;



----------------------------------------------------------
-- View 3
-- Batting Innings with Team Information
----------------------------------------------------------
Create view batting_innings AS 
    SELECT
        mid,
		bat_team,
        batsman,
        MAX(striker) AS innings_runs
    FROM ipl_matches
    GROUP BY mid, batsman, bat_team order by 1;


---------------------------------------------------------
--View 4
--Bowlers with wickets taken and Rankings
---------------------------------------------------------
CREATE OR REPLACE VIEW bowler_wickets AS

WITH wicket_counter AS
(
    SELECT
        mid,
        bowler,
        overs,
        wickets,
        wickets - LAG(wickets,1,0)
            OVER(PARTITION BY mid ORDER BY overs) AS wicket_on_ball
    FROM ipl_matches
),
bowling_summary AS
(
    SELECT
        bowler,
        SUM(wicket_on_ball) AS total_wickets
    FROM wicket_counter
    WHERE wicket_on_ball > 0
    GROUP BY bowler
)

SELECT
    bowler,
    total_wickets,
    RANK() OVER (ORDER BY total_wickets DESC) AS wicket_rank
FROM bowling_summary;


=========================================================
--View : 5 
--Team level statistics
=========================================================

CREATE OR REPLACE VIEW team_summary AS

WITH innings AS
		(SELECT DISTINCT mid, bat_team, total
   		 FROM ipl_matches),

	team_runs AS
   		(SELECT bat_team,
        SUM(total) AS total_runs,
        ROUND(AVG(total),2) AS average_score,
        MAX(total) AS highest_score,
        ROUND(STDDEV(total),2) AS consistency
    FROM innings
    GROUP BY bat_team),

	scores AS

    	(SELECT bat_team,
        COUNT(*) FILTER (WHERE total>=200) AS score_200_plus,
        COUNT(*) FILTER (WHERE total<100) AS score_below_100
    	FROM innings
    	GROUP BY bat_team)
SELECT
    t.bat_team,
    t.total_runs,
    t.average_score,
    t.highest_score,
    t.consistency,
    s.score_200_plus,
    s.score_below_100
FROM team_runs t
JOIN scores s
ON t.bat_team=s.bat_team;



=========================================================
--View : 6
--Player level batting statistics
=========================================================

CREATE OR REPLACE VIEW player_summary AS

WITH batting AS
	(SELECT batsman,
	SUM(innings_runs) total_runs,
	COUNT(*) innings,
	ROUND(AVG(innings_runs),2) average,
	MAX(innings_runs) highest,
	COUNT(*) FILTER(WHERE innings_runs>=50) fifties,
	COUNT(*) FILTER(WHERE innings_runs>=100) hundreds,
	ROUND(STDDEV(innings_runs),2) consistency
	FROM player_runs_each_innings
	GROUP BY batsman)

SELECT *
FROM batting;


=========================================================
--View : 7
--Description : Venue statistics
=========================================================

CREATE OR REPLACE VIEW venue_summary AS

WITH innings AS
		(SELECT DISTINCT mid,
		venue,
		total,
		wickets
		FROM ipl_matches),

	wickets_cte AS
		(SELECT mid, venue,
		MAX(wickets) wickets_lost
		FROM innings
		GROUP BY mid, venue)

SELECT i.venue,
	COUNT(DISTINCT i.mid) matches,
	ROUND(AVG(i.total),2) average_score,
	MAX(i.total) highest_score,
	COUNT(*) FILTER(WHERE i.total>=200) score_200_plus,
	ROUND(AVG(w.wickets_lost),2) average_wickets

FROM innings i
JOIN wickets_cte w
ON i.mid=w.mid

GROUP BY i.venue;



=========================================================
--View : 8
--Description : Season level statistics
=========================================================
CREATE OR REPLACE VIEW season_summary AS

WITH innings AS
(
    SELECT DISTINCT
        mid,
        EXTRACT(YEAR FROM date) AS season,
        total
    FROM ipl_matches
),

wickets_cte AS
(
    SELECT
        mid,
        EXTRACT(YEAR FROM date) AS season,
        MAX(wickets) AS wickets_lost
    FROM ipl_matches
    GROUP BY mid, EXTRACT(YEAR FROM date)
),

season_data AS
(
    SELECT
        i.season,
        COUNT(*) AS matches,
        SUM(i.total) AS total_runs,
        ROUND(AVG(i.total),2) AS average_score,
        MAX(i.total) AS highest_score,
        ROUND(AVG(w.wickets_lost),2) AS average_wickets,
        COUNT(*) FILTER (WHERE i.total >= 200) AS score_200_plus
    FROM innings i
    JOIN wickets_cte w
      ON i.mid = w.mid
    GROUP BY i.season
)

SELECT *, ROUND( 100.0 * ( (total_runs - LAG(total_runs) OVER(ORDER BY season))::numeric
/
LAG(total_runs) OVER(ORDER BY season) ), 2) AS growth_percentage

FROM season_data;


=========================================================
--View : 9
=========================================================

CREATE OR REPLACE VIEW team_score_distribution AS

WITH innings AS
		(SELECT DISTINCT
		mid,
		bat_team,
		total
		FROM ipl_matches)
SELECT bat_team,
	CASE
		WHEN total<100 THEN 'Below 100'
		WHEN total BETWEEN 100 AND 149 THEN '100-149'
		WHEN total BETWEEN 150 AND 199 THEN '150-199'
		ELSE '200+'
	END AS score_range,
	COUNT(*) innings
FROM innings
GROUP BY bat_team, score_range;


=========================================================
-- View : 10
Reduced to one-row=one-innings
=========================================================
CREATE OR REPLACE VIEW innings_summary AS
(
 SELECT DISTINCT mid,
    date,
    venue,
    bat_team,
    bowl_team,
    total
   FROM ipl_matches)

select * from innings_summary;


=========================================================
View : 11
Season-wise batting statistics and ranks
=========================================================

CREATE OR REPLACE VIEW season_batting_summary AS

WITH batting AS
(
    SELECT
        season,
        batsman,
        SUM(innings_runs) AS total_runs,
        COUNT(*) AS innings,
        ROUND(AVG(innings_runs),2) AS average_runs,
        MAX(innings_runs) AS highest_score,
        COUNT(*) FILTER (WHERE innings_runs >= 50) AS fifties,
        COUNT(*) FILTER (WHERE innings_runs >= 100) AS hundreds
    FROM runs_per_ings_dated
    GROUP BY season,batsman
)

SELECT
    *,
    RANK() OVER
    (
        PARTITION BY season
        ORDER BY total_runs DESC
    ) AS run_rank
FROM batting;


=========================================================
View : 12
Season-wise bowling statistics with ranks
=========================================================

CREATE OR REPLACE VIEW season_bowling_summary AS

WITH wicket_counter AS
(
    SELECT
        mid,
        EXTRACT(YEAR FROM date) AS season,
        bowler,
        wickets -
        LAG(wickets,1,0)
        OVER(PARTITION BY mid ORDER BY overs) AS wicket_on_ball
    FROM ipl_matches
),

bowling AS
(
    SELECT
        season,
        bowler,
        SUM(wicket_on_ball) AS total_wickets
    FROM wicket_counter
    WHERE wicket_on_ball>0
    GROUP BY season,bowler
)

SELECT
    *,
    RANK() OVER
    (
        PARTITION BY season
        ORDER BY total_wickets DESC
    ) AS wicket_rank
FROM bowling;



=========================================================
View : 13
Team-wise statistics comparision and collection by season
=========================================================
CREATE OR REPLACE VIEW season_team_summary AS

WITH innings AS
(
    SELECT DISTINCT
        mid,
        EXTRACT(YEAR FROM date) AS season,
        bat_team,
        total
    FROM ipl_matches
),

score_summary AS
(
    SELECT
        mid,
        EXTRACT(YEAR FROM date) AS season,
        bat_team,
        MAX(wickets) AS wickets_lost
    FROM ipl_matches
    GROUP BY mid, EXTRACT(YEAR FROM date), bat_team
)

SELECT
    i.season,
    i.bat_team,
    SUM(i.total) AS total_runs,
    ROUND(AVG(i.total),2) AS average_score,
    MAX(i.total) AS highest_score,
    ROUND(STDDEV(i.total),2) AS consistency,
    SUM(CASE WHEN i.total>=200 THEN 1 ELSE 0 END) AS score_200_plus,
    SUM(CASE WHEN i.total<100 THEN 1 ELSE 0 END) AS score_below_100,
    COUNT(*) AS innings
FROM innings i
GROUP BY
    i.season,
    i.bat_team
ORDER BY
    season,
    total_runs DESC;




=========================================================
View : 14
Team-wise scores comparision and collection by season
=========================================================

CREATE OR REPLACE VIEW season_team_score_distribution AS

WITH innings AS
(
    SELECT DISTINCT
        mid,
        EXTRACT(YEAR FROM date) AS season,
        bat_team,
        total
    FROM ipl_matches
)

SELECT
    season,
    bat_team,

    CASE
        WHEN total<100 THEN 'Below 100'
        WHEN total BETWEEN 100 AND 149 THEN '100-149'
        WHEN total BETWEEN 150 AND 199 THEN '150-199'
        ELSE '200+'
    END AS score_range,

    COUNT(*) AS innings

FROM innings

GROUP BY
    season,
    bat_team,
    score_range

ORDER BY
    season,
    bat_team;




=========================================================
View : 15
Venue-wise scores comparision and collection by season
=========================================================

CREATE OR REPLACE VIEW season_venue_summary AS

WITH innings AS
(
    SELECT DISTINCT
        mid,
        EXTRACT(YEAR FROM date) AS season,
        venue,
        total
    FROM ipl_matches
),

wickets_cte AS
(
    SELECT
        mid,
        EXTRACT(YEAR FROM date) AS season,
        venue,
        MAX(wickets) AS wickets_lost
    FROM ipl_matches
    GROUP BY
        mid,
        EXTRACT(YEAR FROM date),
        venue
)

SELECT
    i.season,
    i.venue,
    COUNT(DISTINCT i.mid) AS matches,
    ROUND(AVG(i.total),2) AS average_score,
    MAX(i.total) AS highest_score,
    COUNT(*) FILTER(WHERE i.total>=200) AS score_200_plus,
    ROUND(AVG(w.wickets_lost),2) AS average_wickets
FROM innings i
JOIN wickets_cte w
ON i.mid=w.mid
GROUP BY
    i.season,
    i.venue
ORDER BY
    season,
    matches DESC;

