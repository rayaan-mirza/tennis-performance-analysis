-- ============================================
-- TENNIS PERFORMANCE ANALYSIS
-- SQL Project: Rayaan Mirza
-- Focus: Player performance patterns across surfaces and tournaments
-- ============================================
.quite

-- QUERY 1: Top 10 Players by Win Rate
-- Shows: Career win % for players with 10+ matches
-- Skills: UNION ALL, GROUP BY, aggregation, SUM(), HAVING, ORDER BY
-- Logic: Stack all winners (with wins=1) and losers (with wins=0) into one table,
--        then group by player and calculate win percentage
SELECT
    player_name,
    COUNT(wins) AS total_matches,
    SUM(wins) AS matches_won,
    ROUND(100.0 * SUM(wins) / COUNT(wins), 2) AS win_percentage
FROM (
    SELECT 
        winner_name AS player_name, 
        match_id, 
        1 AS wins
    FROM tennis_matches
    UNION ALL
    SELECT 
        loser_name AS player_name, 
        match_id, 
        0 AS wins
    FROM tennis_matches
	)
GROUP BY 
    player_name
HAVING 
    COUNT(DISTINCT match_id) >= 10
ORDER BY 
    win_percentage DESC
LIMIT 10;

-- QUERY 2: Performance by Surface (Clay vs Hard vs Grass)
-- Shows: Win rates broken down by court surface, only for players who played on all
--      three surfaces. This helps identify surface specialists vs all-rounders.
-- Skills: CTE, UNION ALL, subqueries
WITH all_player_matches AS (
    SELECT
        winner_name AS player_name,
        surface,
        1 AS is_win
    FROM tennis_matches
    UNION ALL
    SELECT
        loser_name AS player_name,
        surface,
        0 AS is_win
    FROM tennis_matches
),
player_surface_stats AS (
    SELECT
        player_name,
        surface,
        SUM(is_win) AS wins,
        COUNT(*) AS total_matches,
        ROUND(100.0 * SUM(is_win) / COUNT(*), 2) AS win_percentage
    FROM all_player_matches
    GROUP BY player_name, surface
),
players_all_surfaces AS (
    SELECT
        player_name
    FROM player_surface_stats
    GROUP BY player_name
    HAVING COUNT(DISTINCT surface) = 3
)
SELECT
    s.player_name,
    s.surface,
    s.wins,
    s.total_matches,
    s.win_percentage
FROM player_surface_stats s
WHERE s.player_name IN (SELECT player_name FROM players_all_surfaces)
ORDER BY s.player_name, s.surface;

-- QUERY 3: Aces vs Double Faults Analysis by Tournament Level
-- Shows: Correlation between serve quality and tournament tier
-- Skills: AVG, GROUP BY, CASE in SELECT and ORDER BY
SELECT 
	tourney_level,
    CASE
        WHEN tourney_level = 'G' THEN 'Grand Slam'
        WHEN tourney_level = 'M' THEN 'Masters 1000'
        WHEN tourney_level = 'A' THEN 'ATP 500/250'
        WHEN tourney_level = 'D' THEN 'Davis Cup'
        ELSE 'Other'
        END AS tournament_type,
    COUNT(DISTINCT match_id) AS match_count,
    ROUND(AVG(w_ace + l_ace), 2) AS avg_aces_per_match,
    ROUND(AVG(w_df + l_df), 2) AS avg_double_faults_per_match,
    ROUND(AVG((w_ace + l_ace) / NULLIF((w_df + l_df), 0)), 2) AS ace_to_df_ratio
FROM tennis_matches
WHERE tourney_level IN ('G', 'M', 'A', 'D')
GROUP BY tourney_level
ORDER BY
    CASE
        WHEN tourney_level = 'G' THEN 1
        WHEN tourney_level = 'M' THEN 2
        WHEN tourney_level = 'A' THEN 3
        ELSE 4
    END;

-- QUERY 4: Upset Analysis by Surface (Ranking-Based)
-- Shows: How often does the lower-ranked player win, and does this vary by surface?
-- Skills: CTEs, CASE statements, conditional aggregation, GROUP BY, filtering via WHERE
WITH match_upset_info AS (
    SELECT 
        match_id, 
        surface, 
        minutes,
        CASE WHEN CAST(winner_rank AS INT) > CAST(loser_rank AS INT) THEN 1 ELSE 0 END AS is_upset
    FROM tennis_matches
    WHERE surface IN ('Clay', 'Hard', 'Grass') AND winner_rank IS NOT NULL AND loser_rank IS NOT NULL
)
SELECT
    surface, 
    COUNT(*) AS total_matches, 
    SUM(is_upset) AS total_upsets,
    ROUND(100.0 * SUM(is_upset) / COUNT(*), 2) AS upset_percentage,
    ROUND(AVG(minutes), 2) AS avg_duration
FROM match_upset_info
GROUP BY surface
ORDER BY upset_percentage DESC;

-- QUERY 5: Consistency Leaderboard - Ace Ratio Leaders
-- Shows: Which players have the highest ace-to-double-fault ratio (consistency metric)
-- Skills: CTE, GROUP BY, HAVING, aggregations
WITH player_match_stats AS (
	SELECT 
		winner_name as player_name, 
		w_ace as player_aces, 
		w_df as player_df, 
		w_svpt as player_svpt
	FROM tennis_matches
	UNION ALL
	SELECT
		loser_name as player_name, 
		l_ace as player_aces, 
		l_df as player_df, 
		l_svpt as player_svpt
	FROM tennis_matches
)
SELECT 
	player_name, 
	COUNT(*) AS total_matches, 
	SUM(player_aces) AS total_aces, 
	SUM(player_df) AS total_df, 
	SUM(player_svpt) AS total_svpt,
	ROUND(CAST(SUM(player_aces) AS FLOAT)/ NULLIF(SUM(player_df), 0), 2) AS ace_double_faults,
	ROUND(100 * CAST(SUM(player_aces) AS FLOAT)/ NULLIF(SUM(player_svpt), 0), 2) as ace_percentage
FROM player_match_stats  
GROUP BY player_name
HAVING total_matches >= 5
ORDER BY ace_double_faults DESC
LIMIT 15;
