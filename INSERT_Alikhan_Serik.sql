WITH new_film AS (
    INSERT INTO film (title, description, release_year, language_id, rental_duration, rental_rate)
    VALUES (
        'AMAZING SPIDERMAN 2',
        'Peter Parker runs the gauntlet as the mysterious company Oscorp sends up a slew of supervillains against him.',
        2014,
        1,
        14,
        4.99
    )
    RETURNING film_id
),
new_actors AS (
    INSERT INTO actor (first_name, last_name)
    VALUES
        ('ANDREW', 'GARFIELD'),
        ('BRAD', 'PITT'),
        ('ROBERT', 'DOWNEY JR')
    RETURNING actor_id
),
film_actor_inserts AS (
    INSERT INTO film_actor (actor_id, film_id)
    SELECT a.actor_id, f.film_id
    FROM new_actors a
    CROSS JOIN new_film f
    RETURNING *
)

INSERT INTO inventory (film_id, store_id)
SELECT film_id, 1
FROM new_film;
