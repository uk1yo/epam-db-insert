/*
-----------------------------------------------------------------------------
Task 1: Which staff members made the highest revenue for each store and 
          deserve a bonus for the year 2017?
-----------------------------------------------------------------------------
*/

-- Decision 1.1:

SELECT DISTINCT ON (s.store_id)
    s.store_id,
    st.first_name,
    st.last_name,
    SUM(p.amount) AS total_revenue
FROM payment p
JOIN staff st ON p.staff_id = st.staff_id
JOIN store s ON st.store_id = s.store_id
WHERE EXTRACT(YEAR FROM p.payment_date) = 2017
GROUP BY s.store_id, st.staff_id, st.first_name, st.last_name
ORDER BY s.store_id, total_revenue DESC;


-- Decision 1.2:

WITH StaffRevenue AS (
    SELECT 
        st.store_id,
        st.first_name,
        st.last_name,
        SUM(p.amount) AS total_revenue,
        RANK() OVER(PARTITION BY st.store_id ORDER BY SUM(p.amount) DESC) as rank_in_store
    FROM payment p
    JOIN staff st ON p.staff_id = st.staff_id
    WHERE EXTRACT(YEAR FROM p.payment_date) = 2017
    GROUP BY st.store_id, st.staff_id, st.first_name, st.last_name
)
SELECT 
    store_id, 
    first_name, 
    last_name, 
    total_revenue
FROM StaffRevenue
WHERE rank_in_store = 1;



/*
-----------------------------------------------------------------------------
Task 2: Which five movies were rented more than the others, and what is the
          expected age of the audience for these movies?
-----------------------------------------------------------------------------
*/

-- Decision 2.1:

SELECT 
    f.title,
    COUNT(r.rental_id) AS rental_count,
    CASE f.rating
        WHEN 'G' THEN 'All ages (0+)'
        WHEN 'PG' THEN 'Parental Guidance (7+)'
        WHEN 'PG-13' THEN 'Teens (13+)'
        WHEN 'R' THEN 'Restricted (17+)'
        WHEN 'NC-17' THEN 'Adults Only (18+)'
        ELSE 'Unknown'
    END AS expected_audience_age
FROM film f
JOIN inventory i ON f.film_id = i.film_id
JOIN rental r ON i.inventory_id = r.inventory_id
GROUP BY f.film_id, f.title, f.rating
ORDER BY rental_count DESC
LIMIT 5;


-- Decision 2.2:

WITH TopMovies AS (
    SELECT 
        f.title,
        f.rating,
        COUNT(r.rental_id) AS rental_count,
        ROW_NUMBER() OVER(ORDER BY COUNT(r.rental_id) DESC, f.title ASC) as popularity_rank
    FROM film f
    JOIN inventory i ON f.film_id = i.film_id
    JOIN rental r ON i.inventory_id = r.inventory_id
    GROUP BY f.film_id, f.title, f.rating
)
SELECT 
    title,
    rental_count,
    CASE rating
        WHEN 'G' THEN 'All ages (0+)'
        WHEN 'PG' THEN 'Parental Guidance (7+)'
        WHEN 'PG-13' THEN 'Teens (13+)'
        WHEN 'R' THEN 'Restricted (17+)'
        WHEN 'NC-17' THEN 'Adults Only (18+)'
        ELSE 'Unknown'
    END AS expected_audience_age
FROM TopMovies
WHERE popularity_rank <= 5;



/* 
-----------------------------------------------------------------------------
Task 3: Which actors/actresses didn't act for a longer period of time than the others?
-----------------------------------------------------------------------------
*/

-- Decision 3.1:

WITH ActorLastRole AS (
    SELECT 
        a.actor_id,
        a.first_name,
        a.last_name,
        MAX(f.release_year) as last_movie_year
    FROM actor a
    JOIN film_actor fa ON a.actor_id = fa.actor_id
    JOIN film f ON fa.film_id = f.film_id
    GROUP BY a.actor_id, a.first_name, a.last_name
)
SELECT 
    first_name,
    last_name,
    last_movie_year,
    (EXTRACT(YEAR FROM CURRENT_DATE) - last_movie_year) AS years_inactive
FROM ActorLastRole
ORDER BY years_inactive DESC;


-- Decision 3.2:

WITH ActorMovieYears AS (
    SELECT DISTINCT 
        a.actor_id,
        a.first_name,
        a.last_name,
        f.release_year
    FROM actor a
    JOIN film_actor fa ON a.actor_id = fa.actor_id
    JOIN film f ON fa.film_id = f.film_id
),
CareerGaps AS (
    SELECT 
        first_name,
        last_name,
        release_year,
        release_year - LAG(release_year) OVER(PARTITION BY actor_id ORDER BY release_year) AS gap_in_years
    FROM ActorMovieYears
)
SELECT 
    first_name,
    last_name,
    MAX(gap_in_years) AS longest_career_break_years
FROM CareerGaps
GROUP BY first_name, last_name
HAVING MAX(gap_in_years) IS NOT NULL
ORDER BY longest_career_break_years DESC;