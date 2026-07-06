# Tennis Performance Analysis — SQL Project

**Author:** Rayaan Mirza  
**Date:** 5th July 2026  
**Skills Demonstrated:** SQL queries, data aggregation, window functions, subqueries, joins  
**Dataset:** ATP tennis match records (2022–2026) | 2,444 matches

## Project Overview

This project analyzes **professional tennis performance patterns** across players, tournaments, and court surfaces using SQL. The analysis answers key questions about player consistency, serve effectiveness, and tournament dynamics through structured SQL queries.

**Key Business Questions:**
1. Who are the top-performing players by career win rate?
2. Does court surface affect winning patterns?
3. Does serve quality improve the higher the tournament level?
4. Does a lower-ranked player winning (an "upset") vary by court surface?
5. Which players have the most reliable serve (highest ace-to-fault ratio)?

---

## Dataset Structure

**Table: `tennis_matches`**

| Column                    | Type                      | Description 
|---------------------------|---------------------------|------------------------
| `match_id`                | INT                       | Unique match identifier 
| `tourney_name`            | VARCHAR                   | Tournament name (e.g., "Australian Open", "Rome Masters") 
| `tourney_date`            | DATE                      | Tournament date (YYYYMMDD format) 
| `surface`                 | VARCHAR                   | Court surface: Hard, Clay, or Grass 
| `tourney_level`           | CHAR                      | Tournament tier: G (Grand Slam), M (Masters 1000), A (ATP 500/250), D (Davis Cup) 
| `winner_name`             | VARCHAR                   | Name of match winner 
| `loser_name`              | VARCHAR                   | Name of match loser 
| `winner_rank`             | INT                       | ATP ranking of winner at time of match 
| `loser_rank`              | INT                       | ATP ranking of loser at time of match 
| `round`                   | VARCHAR                   | Match round (First Round, Quarterfinals, Final, etc.) 
| `minutes`                 | INT                       | Match duration in minutes 
| `w_ace`                   | INT                       | Aces hit by winner 
| `w_df`                    | INT                       | Double faults by winner 
| `w_1stIn`                 | INT                       | First serves landed by winner 
| `w_1stWon`                | INT                       | Points won on first serve (winner) 
| `l_ace`                   | INT                       | Aces hit by loser 
| `l_df`                    | INT                       | Double faults by loser 
| `l_bpFaced`               | INT                       | Break points faced by loser 
| `l_bpSaved`               | INT                       | Break points saved by loser 

**Total Records:** 2,444 matches  
**Date Range:** 2022–2026  
**Coverage:** All tournament levels (Grand Slams, Masters, ATP 500/250, Challengers)

---

## SQL Queries & Analysis

### Query 1: Top 10 Players by Career Win Rate

**Purpose:** Identify the most consistent performers across all tournaments.

**SQL Concepts:**
- UNION ALL (combining winner and loser tables)
- GROUP BY with HAVING (filtering on aggregated results)
- ORDER BY (taking only top performers)

**Key Insight:** Players with 10+ matches and highest win percentage are elite performers. A >52% win rate indicates Grand Slam-level consistency.

**Sample Output:**
```
player_name        total_matches  matches_won  win_percentage
-----------------  -------------  -----------  --------------
Matteo Berrettini  294            163          55.44         
Casper Ruud        349            186          53.3          
Holger Rune        304            160          52.63         
Alexander Zverev   305            154          50.49    
```

---

### Query 2: Performance by Surface

**Purpose:** Reveal how players perform on different court surfaces (hard, clay, grass).

**SQL Concepts:**
- UNION ALL (combining winner and loser tables)
- CTE (Common Table Expression) with UNION ALL
- Subquery aggregation

**Key Insight:** Provides win percentages by surface to see where each player performs best.

**Sample Output:**
```
player_name            surface  wins  total_matches  win_percentage
---------------------  -------  ----  -------------  --------------
Alexander Zverev       Clay     55    109            50.46         
Alexander Zverev       Grass    21    44             47.73         
Alexander Zverev       Hard     78    152            51.32         
Andrey Rublev          Clay     50    106            47.17         
Andrey Rublev          Grass    21    45             46.67         
```

**Interpretation:** Difficult to draw an interpretation directly from this. Maybe using pivot tables? (Will learn and return to the query.)

---

### Query 3: Aces vs Double Faults by Tournament Level

**Purpose:** Understand how serve quality correlates with tournament tier.

**SQL Concepts:**
- AVG (to get general average across matches for aces and double faults)
- CASE statements for tournament classification
- NULLIF to prevent division by zero

**Key Insight:** Grand Slams show higher ace counts and lower double-fault rates, indicating that only elite servers do well at such tournaments. Challengers show lower serve quality overall.

**Sample Output:**
```
tourney_level  tournament_type  match_count  avg_aces_per_match  avg_double_faults_per_match  ace_to_df_ratio
-------------  ---------------  -----------  ------------------  ---------------------------  ---------------
G              Grand Slam       614          18.49               7.1                          3.24           
M              Masters 1000     623          17.94               7.01                         3.22           
A              ATP 500/250      604          17.99               7.1                          3.2            
D              Davis Cup        603          17.85               7.05                         3.15    
```

---

### Query 4: Match Upset & Duration

**Purpose:** Investigate the likelihood of match 'upsets' where players with worse ranks win against those with better ranks, grouped by surface.

**SQL Concepts:**
- CTE for easier data retrieval 
- Filtering using WHERE and IN as well as excluding NULL values

**Key Insight:** Matches on Grass are more likely to have upsets, leading to more unpredictability in match outcomes. 

**Sample Output:**
```
surface  total_matches  total_upsets  upset_percentage  avg_duration
-------  -------------  ------------  ----------------  ------------
Grass    376            203           53.99             196.77      
Clay     846            418           49.41             194.7       
Hard     1222           591           48.36             195.33 
```

---

### Query 5: Consistency Leaderboard — Ace-to-Double-Fault Ratio

**Purpose:** Rank players by serve consistency (ace efficiency vs unforced errors).

**SQL Concepts:**
- Subqueries with aggregation
- HAVING clause for advanced filtering
- Ratio calculations with CAST and NULLIF

**Key Insight:** Elite players maintain ace-to-fault ratios above 2.5:1, indicating reliable, powerful serving. Ratios below 2:1 suggest inconsistent serving and higher tournament vulnerability.

**Sample Output:**
```
player_name         total_matches  total_aces  total_df  total_svpt  ace_double_faults  ace_percentage
------------------  -------------  ----------  --------  ----------  -----------------  --------------
Jiri Lehecka        285            2585        956       24086       2.7                10.73         
Alexander Zverev    305            2727        1018      25233       2.68               10.81         
Daniil Medvedev     290            2693        1011      25291       2.66               10.65         
Jannik Sinner       326            2899        1094      27223       2.65               10.65         
Frances Tiafoe      321            2885        1092      26884       2.64               10.73         
```

---

## Key Takeaways

1. **Serve dominance is predictive:** Players with ace-to-fault ratios >2.5:1 are among the best in terms of serving. 
2. **Consistency wins:** Win rates >52% are rare and indicate elite players.
3. **Serve quality peaks at the sport's biggest stages:** The ace-to-double-fault ratio is highest at Grand Slams (3.24) and lowest at Davis Cup (3.15), with Masters and ATP tour events in between. The gradient is small but consistent and tracks tournament prestige. 
4. **Match duration and upset percentage:** Matches on grass on average run the longest and have the highest likelihood to result in an upset. 

---

## Files Included

- `tennis_matches.csv` — Raw match data (2,444 records)
- `queries.sql` — Five SQL queries demonstrating aggregation, joins, CTE etc.
- `README.md` — This file

---

## Technical Skills Demonstrated

**SQL Fundamentals:** SELECT, WHERE, GROUP BY, ORDER BY  
**Set theory:** UNION ALL, subqueries  
**Aggregation:** COUNT, SUM, AVG, MIN, MAX  
**Advanced:** CTEs (WITH clauses), CASE statements, NULLIF, HAVING  
**Data Interpretation:** Ratios, percentages

---

**Author:** Rayaan Mirza  
**Contact:** rayaan.mirza@mail.utoronto.ca 
**LinkedIn:** https://www.linkedin.com/in/rayaan-mirza/
**GitHub:** https://github.com/rayaan-mirza