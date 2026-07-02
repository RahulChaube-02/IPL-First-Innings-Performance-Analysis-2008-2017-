=========================================================
Project  : IPL Performance Analysis (2008–2017)
Module   : 02_Team_Analysis
Author   : Rahul Chaube
Database : PostgreSQL

Description:
This script analyses team performance of IPL(2008-2017).
It provides insights into team scoring patterns, 
consistency, average scores, highest innings, 200+ totals,
low-scoring innings, score distribution, and
run rate comparisons. 
==========================================================

----------------------------------------------------------
--Business Question 1
--Which team has scored the most runs?
----------------------------------------------------------
With innings as 
	(
	select distinct mid, date, venue, bat_team, bowl_team, total 
	FROM ipl_matches
	)
select	bat_team, 
		sum(total) as total_runs 
from    innings
group by bat_team 
order by sum(total) desc limit 1;
==========================================================

--Business Question 2
--Which team has the highest average innings score?
----------------------------------------------------------
With innings as 
	(
	select distinct mid, date, venue, bat_team, bowl_team, total 
	FROM ipl_matches
	)
select  bat_team, 
		ROUND(AVG(total),2) as Avg_total
from innings 
group by bat_team
order by AVG(total) desc limit 1; 
==========================================================

--Business Question 3
--Which team has the highest single innings score?
----------------------------------------------------------
SELECT bat_team, mid as Match_number, 
	max(total) as score 
from ipl_matches 
group by bat_team, mid
order by max(total) desc;
==========================================================

--Business Question 4
--Which team is the most consistent?
----------------------------------------------------------
WITH innings AS
		(
		SELECT DISTINCT mid, bat_team,total 
		FROM ipl_matches
		)
SELECT
bat_team, ROUND(AVG(total),2), ROUND(STDDEV(total),2)
FROM innings
GROUP BY bat_team
ORDER BY 3;
==========================================================

--Business Question 5
--How many 200+ scores has each team made?
----------------------------------------------------------
with innings as 
	(
	select distinct mid, date, venue, bat_team, bowl_team, total 
	FROM ipl_matches
	)
select bat_team, count(*) as "200+ Scores)" 
from innings 
where total>=200 
group by bat_team;
==========================================================

--Business Question 6
--How many innings below 100?
----------------------------------------------------------
with innings as 
	(
	select distinct mid, date, venue, bat_team, bowl_team, total 
	FROM ipl_matches
	)
select bat_team, count(*) as "<100 Scores)" 
from innings 
where total<100 
group by bat_team;
==========================================================

--Business Question 7
--Team Score Distribution
----------------------------------------------------------
with inning as 
	(select distinct mid, bat_team, total from ipl_matches)
select bat_team, 
case
	when total<100 then 'Below 100'
	when total between 100 and 149 then '100-149'
	when total between 150 and 199 then '150-199'
	else '200+'
end as Score_Range,
count(*) as innings
from inning 
group by bat_team, score_range
order by bat_team;
==========================================================

--Business Question 8
--Highest run rate team
----------------------------------------------------------
with inning as 
	(select distinct mid, bat_team, total from ipl_matches)
select bat_team, round((avg(total)/20),2) as Run_rate
from inning group by bat_team order by 2 desc;
==========================================================