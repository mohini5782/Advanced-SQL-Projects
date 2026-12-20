USE rsvp_movie_analytics;

-- Q1. Exact row counts
SELECT 'movie' AS table_name, COUNT(*) AS row_count FROM movie
UNION ALL SELECT 'ratings', COUNT(*) FROM ratings
UNION ALL SELECT 'genre', COUNT(*) FROM genre
UNION ALL SELECT 'names', COUNT(*) FROM names
UNION ALL SELECT 'role_mapping', COUNT(*) FROM role_mapping
UNION ALL SELECT 'director_mapping', COUNT(*) FROM director_mapping;

-- Q2. Missing movie fields
SELECT COUNT(*)-COUNT(title) AS titles, COUNT(*)-COUNT(year) AS years_missing,
 COUNT(*)-COUNT(date_published) AS dates_missing, COUNT(*)-COUNT(duration) AS durations,
 COUNT(*)-COUNT(country) AS countries, COUNT(*)-COUNT(worlwide_gross_income) AS gross_missing,
 COUNT(*)-COUNT(languages) AS languages_missing, COUNT(*)-COUNT(production_company) AS studios
FROM movie;

-- Q3. Releases by year and calendar month
SELECT year, COUNT(*) AS films FROM movie GROUP BY year ORDER BY year;
SELECT SUBSTR(date_published,6,2) AS calendar_month, COUNT(*) AS films
FROM movie GROUP BY SUBSTR(date_published,6,2) ORDER BY films DESC;

-- Q4. US or Indian releases in 2019
SELECT COUNT(*) AS films FROM movie WHERE year=2019 AND (country LIKE '%USA%' OR country LIKE '%India%');

-- Q5. Genre directory
SELECT DISTINCT genre FROM genre ORDER BY genre;

-- Q6. Genre volumes
SELECT genre, COUNT(*) AS films FROM genre GROUP BY genre ORDER BY films DESC, genre;

-- Q7. Single-genre films
SELECT COUNT(*) AS films FROM (SELECT movie_id FROM genre GROUP BY movie_id HAVING COUNT(*)=1) AS singles;

-- Q8. Duration by genre
SELECT genre, ROUND(AVG(duration),2) AS minutes FROM genre JOIN movie ON movie.id=genre.movie_id
GROUP BY genre ORDER BY minutes DESC;

-- Q9. Thriller rank
WITH ranked AS (SELECT genre, COUNT(*) AS films, DENSE_RANK() OVER (ORDER BY COUNT(*) DESC) AS genre_rank
FROM genre GROUP BY genre)
SELECT * FROM ranked WHERE genre='Thriller';

-- Q10. Rating and vote ranges
SELECT MIN(avg_rating), MAX(avg_rating), MIN(total_votes), MAX(total_votes),
 MIN(median_rating), MAX(median_rating) FROM ratings;

-- Q11. Highest average ratings, ties broken by votes
SELECT title, avg_rating, total_votes FROM movie JOIN ratings ON id=movie_id
ORDER BY avg_rating DESC,total_votes DESC,id LIMIT 10;

-- Q12. Median score distribution
SELECT median_rating,COUNT(*) AS films FROM ratings GROUP BY median_rating ORDER BY median_rating;

-- Q13. Studio leaders above 8
SELECT production_company,COUNT(*) AS hits FROM movie JOIN ratings ON id=movie_id
WHERE avg_rating>8 AND production_company IS NOT NULL GROUP BY production_company ORDER BY hits DESC,production_company;

-- Q14. March 2017 US releases with over 1,000 votes
SELECT genre,COUNT(*) AS films FROM genre g JOIN movie m ON m.id=g.movie_id JOIN ratings r ON r.movie_id=m.id
WHERE country LIKE '%USA%' AND date_published BETWEEN '2017-03-01' AND '2017-03-31' AND total_votes>1000
GROUP BY genre ORDER BY films DESC;

-- Q15. Titles beginning with The
SELECT title,genre,avg_rating FROM movie m JOIN ratings r ON m.id=r.movie_id JOIN genre g ON g.movie_id=m.id
WHERE title LIKE 'The %' AND avg_rating>8 ORDER BY avg_rating DESC,title;

-- Q16. Median score of 8 in the specified period
SELECT COUNT(*) AS films FROM movie JOIN ratings ON id=movie_id
WHERE median_rating=8 AND date_published BETWEEN '2018-04-01' AND '2019-04-01';

-- Q17. German and Italian language films, including multilingual titles
SELECT SUM(CASE WHEN languages LIKE '%German%' THEN total_votes ELSE 0 END) AS german_votes,
 SUM(CASE WHEN languages LIKE '%Italian%' THEN total_votes ELSE 0 END) AS italian_votes
FROM movie JOIN ratings ON id=movie_id;

-- Q18. Missing person attributes
SELECT COUNT(*)-COUNT(name) AS names_missing, COUNT(*)-COUNT(height) AS heights_missing,
 COUNT(*)-COUNT(date_of_birth) AS birth_dates_missing, COUNT(*)-COUNT(known_for_movies) AS credits_missing FROM names;

-- Q19. Directors with highly rated films across three leading high-rating genres
WITH top_genres AS (SELECT genre FROM genre JOIN ratings USING(movie_id)
WHERE avg_rating>8 GROUP BY genre ORDER BY COUNT(*) DESC,genre LIMIT 3)
SELECT n.name,COUNT(DISTINCT d.movie_id) AS films FROM director_mapping d
JOIN names n ON n.id=d.name_id JOIN genre g ON g.movie_id=d.movie_id
JOIN top_genres t ON t.genre=g.genre JOIN ratings r ON r.movie_id=d.movie_id
WHERE avg_rating>8 GROUP BY n.id,n.name ORDER BY films DESC,n.name LIMIT 3;

-- Q20. Actors with most median scores of at least 8
SELECT n.name, COUNT(*) AS films FROM role_mapping a JOIN names n ON n.id=a.name_id
JOIN ratings r ON r.movie_id=a.movie_id WHERE category='actor' AND median_rating>=8
GROUP BY n.id,n.name ORDER BY films DESC,n.name LIMIT 2;

-- Q21. Studio vote totals
SELECT production_company,SUM(total_votes) AS votes FROM movie JOIN ratings ON id=movie_id
WHERE production_company IS NOT NULL GROUP BY production_company ORDER BY votes DESC LIMIT 3;

-- Q22. Vote-weighted actor ratings for Indian films
WITH credits AS (
 SELECT n.id,n.name, COUNT(*) AS films,SUM(total_votes) AS votes,
 SUM(total_votes*avg_rating)/NULLIF(SUM(total_votes),0) AS score
 FROM role_mapping a JOIN names n ON n.id=a.name_id JOIN ratings r ON r.movie_id=a.movie_id
 JOIN movie m ON m.id=a.movie_id WHERE category='actor' AND country LIKE '%India%' 
 GROUP BY n.id,n.name HAVING COUNT(*)>=5)
SELECT name,films,votes,ROUND(score,2) AS weighted_rating,
 RANK() OVER (ORDER BY score DESC,votes DESC) AS performer_rank FROM credits ORDER BY performer_rank;

-- Q23. Vote-weighted actress ratings for Indian films
WITH credits AS (
 SELECT n.id,n.name, COUNT(*) AS films,SUM(total_votes) AS votes,
 SUM(total_votes*avg_rating)/NULLIF(SUM(total_votes),0) AS score
 FROM role_mapping a JOIN names n ON n.id=a.name_id JOIN ratings r ON r.movie_id=a.movie_id
 JOIN movie m ON m.id=a.movie_id WHERE category='actress' AND country LIKE '%India%' AND languages LIKE '%Hindi%'
 GROUP BY n.id,n.name HAVING COUNT(*)>=3)
SELECT name,films,votes,ROUND(score,2) AS weighted_rating,
 RANK() OVER (ORDER BY score DESC,votes DESC) AS performer_rank FROM credits ORDER BY performer_rank LIMIT 5;

-- Q24. Thriller rating bands
SELECT title,avg_rating,CASE WHEN avg_rating>8 THEN 'Superhit' WHEN avg_rating>=7 THEN 'Hit'
 WHEN avg_rating>=5 THEN 'One-time watch' ELSE 'Flop' END AS band
FROM movie m JOIN genre g ON m.id=g.movie_id JOIN ratings r ON m.id=r.movie_id WHERE genre='Thriller';

-- Q25. Cumulative duration statistics in alphabetical genre order
WITH lengths AS (SELECT genre,AVG(duration) AS minutes FROM movie JOIN genre ON id=movie_id GROUP BY genre)
SELECT genre,ROUND(minutes,2) AS avg_minutes, ROUND(SUM(minutes) OVER (ORDER BY genre),2) AS running_total,
 ROUND(AVG(minutes) OVER (ORDER BY genre),2) AS running_average FROM lengths ORDER BY genre;

-- Q26. Highest reported USD grosses in the three largest genres, one row per title
WITH top_genres AS (SELECT genre FROM genre GROUP BY genre ORDER BY COUNT(*) DESC,genre LIMIT 3),
eligible AS (SELECT id,title,year,CAST(TRIM(SUBSTR(worlwide_gross_income,2)) AS DECIMAL(18,2)) AS usd
 FROM movie WHERE worlwide_gross_income LIKE '$%' AND id IN
 (SELECT movie_id FROM genre JOIN top_genres USING(genre))),
ranked AS (SELECT *,ROW_NUMBER() OVER (PARTITION BY year ORDER BY usd DESC,id) AS position_in_year FROM eligible)
SELECT * FROM ranked WHERE position_in_year<=5 ORDER BY year,position_in_year;

-- Q27. Multilingual studio hits
SELECT production_company,COUNT(*) AS hits FROM movie JOIN ratings ON id=movie_id
WHERE languages LIKE '%,%' AND median_rating>=8 AND production_company IS NOT NULL
GROUP BY production_company ORDER BY hits DESC,production_company LIMIT 2;

-- Q28. Actresses in highly rated dramas
SELECT n.name,COUNT(*) AS films,SUM(total_votes) AS votes FROM names n JOIN role_mapping a ON a.name_id=n.id
JOIN genre g ON g.movie_id=a.movie_id JOIN ratings r ON r.movie_id=a.movie_id
WHERE category='actress' AND genre='Drama' AND avg_rating>8
GROUP BY n.id,n.name ORDER BY films DESC,votes DESC LIMIT 3;

-- Q29. Director release intervals, duration and vote-weighted ratings
WITH releases AS (
 SELECT d.name_id,m.id,m.duration,m.date_published,r.avg_rating,r.total_votes,
 LEAD(m.date_published) OVER (PARTITION BY d.name_id ORDER BY m.date_published,m.id) AS next_date
 FROM director_mapping d JOIN movie m ON m.id=d.movie_id JOIN ratings r ON r.movie_id=m.id)
SELECT n.id,n.name,COUNT(*) AS films,ROUND(AVG(DATEDIFF(next_date,date_published)),1) AS mean_gap_days,
 ROUND(SUM(avg_rating*total_votes)/NULLIF(SUM(total_votes),0),2) AS weighted_rating,
 SUM(total_votes) AS votes,MIN(avg_rating) AS minimum_rating,MAX(avg_rating) AS maximum_rating,SUM(duration) AS minutes
FROM releases a JOIN names n ON a.name_id=n.id GROUP BY n.id,n.name ORDER BY films DESC,n.id LIMIT 9;
