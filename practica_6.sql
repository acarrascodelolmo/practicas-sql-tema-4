-- Práctica 6 · SQLite
-- Ejecutar cada ejercicio por separado en la base indicada.

-- Nivel 1 · Básico

-- Ejercicio 1 · world.db · Países europeos por población.
SELECT name, population
FROM country
WHERE continent = 'Europe'
ORDER BY population DESC;

-- Ejercicio 2 · world.db · Regiones de África sin repetir.
SELECT DISTINCT region
FROM country
WHERE continent = 'Africa'
ORDER BY region;

-- Ejercicio 3 · moviebig.db · Películas de 90 a 100 minutos con nota superior a 8.
SELECT title, runtime, vote_average
FROM movies
WHERE runtime BETWEEN 90 AND 100 AND vote_average > 8
ORDER BY runtime DESC, title ASC;

-- Ejercicio 4 · moviebig.db · Presupuestos superiores a 50 millones.
SELECT title, original_language, budget
FROM movies
WHERE original_language NOT IN ('en', 'fr', 'es')
  AND budget > 50000000
ORDER BY budget DESC;

-- Ejercicio 5 · crash.db · Operadores que empiezan por Air.
SELECT operator, fatalities, location
FROM crash
WHERE operator LIKE 'Air%' AND fatalities >= 100
ORDER BY fatalities DESC;

-- Ejercicio 6 · world.db · Países de Oceanía sin año de independencia.
SELECT name, continent
FROM country
WHERE continent = 'Oceania' AND indepyear IS NULL
ORDER BY name;

-- Nivel 2 · Intermedio

-- Ejercicio 7 · moviebig.db · Fichas de las dos sagas en orden de estreno.
-- En SQLite se puede concatenar texto con ||.
SELECT UPPER(title) || ' (' || SUBSTR(release_date, 1, 4) || ')' AS ficha,
       vote_average
FROM movies
WHERE title LIKE 'The Lord of the Rings%' OR title LIKE 'The Hobbit%'
ORDER BY release_date;

-- Ejercicio 8 · crash.db · El año ocupa los últimos cuatro caracteres de la fecha.
SELECT SUBSTR(datecrash, -4) AS anio, COUNT(*) AS accidentes, SUM(fatalities) AS muertos
FROM crash
GROUP BY anio
HAVING COUNT(*) >= 80
ORDER BY accidentes DESC;

-- Ejercicio 9 · world.db · Países con más de 100 ciudades registradas.
SELECT countrycode, COUNT(*) AS ciudades, SUM(population) AS poblacion_total
FROM city
GROUP BY countrycode
HAVING COUNT(*) > 100
ORDER BY ciudades DESC;

-- Ejercicio 10 · world.db · Ciudades de más de ocho millones de habitantes.
SELECT c.name AS ciudad, p.name AS pais, c.population
FROM city AS c
INNER JOIN country AS p ON c.countrycode = p.code
WHERE c.population > 8000000
ORDER BY c.population DESC;

-- Ejercicio 11 · moviebig.db · Número de películas por duración.
WITH duraciones AS (
    SELECT CASE
               WHEN runtime < 90 THEN 'Corta'
               WHEN runtime <= 120 THEN 'Normal'
               ELSE 'Larga'
           END AS tipo
    FROM movies
    WHERE runtime IS NOT NULL
)
SELECT tipo, COUNT(*) AS peliculas
FROM duraciones
GROUP BY tipo
ORDER BY peliculas DESC;

-- Ejercicio 12 · crash.db · COUNT(flight_number) omite los valores nulos.
SELECT COUNT(*) AS accidentes,
       COUNT(flight_number) AS con_vuelo,
       COUNT(*) - COUNT(flight_number) AS sin_vuelo
FROM crash;

-- Ejercicio 13 · world.db · Idiomas oficiales en al menos cinco países.
SELECT language, COUNT(DISTINCT countrycode) AS paises
FROM countrylanguage
WHERE isofficial = 'T'
GROUP BY language
HAVING COUNT(DISTINCT countrycode) >= 5
ORDER BY paises DESC, language ASC;

-- Nivel 3 · Avanzado

-- Ejercicio 14 · world.db · Países por encima de la población media.
SELECT name, population
FROM country
WHERE population > (SELECT AVG(population) FROM country)
ORDER BY population DESC;

-- Ejercicio 15 · world.db · Comparación con la media africana ya redondeada.
WITH medias AS (
    SELECT continent, ROUND(AVG(lifeexpectancy), 1) AS esperanza_media
    FROM country
    WHERE continent = 'Africa'
    GROUP BY continent
)
SELECT p.name, p.continent, p.lifeexpectancy, m.esperanza_media
FROM country AS p
JOIN medias AS m ON p.continent = m.continent
WHERE p.lifeexpectancy > m.esperanza_media
ORDER BY p.lifeexpectancy DESC;

-- Ejercicio 16 · world.db · Contar por separado evita multiplicar ciudades por idiomas.
WITH ciudades AS (
    SELECT countrycode, COUNT(*) AS num_ciudades
    FROM city
    GROUP BY countrycode
),
idiomas AS (
    SELECT countrycode, COUNT(*) AS num_idiomas
    FROM countrylanguage
    GROUP BY countrycode
)
SELECT p.name, c.num_ciudades, i.num_idiomas
FROM country AS p
JOIN ciudades AS c ON p.code = c.countrycode
JOIN idiomas AS i ON p.code = i.countrycode
WHERE p.continent = 'South America'
ORDER BY c.num_ciudades DESC;

-- Ejercicio 17 · crash.db · Clasificación según los supervivientes a bordo.
SELECT categoria, COUNT(*) AS accidentes
FROM (
    SELECT CASE
               WHEN aboard IS NULL OR aboard = 0 THEN 'Sin datos'
               WHEN fatalities = aboard THEN 'Sin supervivientes'
               ELSE 'Con supervivientes'
           END AS categoria
    FROM crash
) AS clasificacion
GROUP BY categoria
ORDER BY accidentes DESC;

-- Ejercicio 18 · crash.db · Media de fallecidos por operador con al menos 30 accidentes.
SELECT operator, COUNT(*) AS accidentes, ROUND(AVG(fatalities), 1) AS media_muertos
FROM crash
WHERE operator IS NOT NULL
GROUP BY operator
HAVING COUNT(*) >= 30
ORDER BY media_muertos DESC;

-- Ejercicio 19 · moviebig.db · Idiomas que superan la nota media global.
SELECT original_language, COUNT(*) AS peliculas, ROUND(AVG(vote_average), 2) AS nota
FROM movies
GROUP BY original_language
HAVING COUNT(*) >= 20
   AND AVG(vote_average) > (SELECT AVG(vote_average) FROM movies)
ORDER BY nota DESC;

-- Ejercicio 20 · moviebig.db · Corrección de la consulta.
-- 1. Sobra title porque cada grupo reúne varios títulos y se pide una fila por idioma.
-- 2. runtime = NULL no comprueba los nulos. IS NOT NULL exige una duración conocida.
-- 3. Faltaba descartar las duraciones de cero minutos o negativas con runtime > 0.
-- 4. WHERE filtra filas antes de calcular la media. La condición sobre AVG va en HAVING.
-- 5. Faltaba exigir al menos 20 películas por idioma tras filtrar las duraciones.
SELECT original_language, AVG(vote_average) AS media
FROM movies
WHERE runtime IS NOT NULL AND runtime > 0
GROUP BY original_language
HAVING AVG(vote_average) > 6 AND COUNT(*) >= 20
ORDER BY media DESC;
