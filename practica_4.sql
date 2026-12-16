-- Práctica 4 · SQLite · moviebig.db

-- Ejercicio 1. Películas con el presupuesto máximo, incluidos posibles empates.
SELECT title, budget, revenue, release_date, vote_average
FROM movies
WHERE budget = (SELECT MAX(budget) FROM movies);

-- Ejercicio 2. Número de películas por calificación.
-- El enunciado deja el 7 sin asignar. Se incluye en regular porque buena exige más de 7.
WITH clasificadas AS (
    SELECT CASE
               WHEN vote_average < 5 THEN 'mala'
               WHEN vote_average <= 7 THEN 'regular'
               ELSE 'buena'
           END AS calificacion
    FROM movies
    WHERE vote_average IS NOT NULL
)
SELECT calificacion, COUNT(*) AS peliculas
FROM clasificadas
GROUP BY calificacion;

-- Ejercicio 3. Películas que superan la nota media de su idioma original.
WITH medias AS (
    SELECT original_language, AVG(vote_average) AS promedio_idioma
    FROM movies
    GROUP BY original_language
)
SELECT m.title, m.original_language, m.vote_average, p.promedio_idioma
FROM movies AS m
JOIN medias AS p ON m.original_language = p.original_language
WHERE m.vote_average > p.promedio_idioma
ORDER BY m.vote_average DESC, m.title;
