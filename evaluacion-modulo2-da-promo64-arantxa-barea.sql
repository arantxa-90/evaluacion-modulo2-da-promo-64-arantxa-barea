/* EVALUACIÓN MÓDULO 2: EXTRAER INFORMACIÓN DE LA WEB Y BASES DE DATOS

**Base de Datos Sakila:**

Para este ejercicio utilizaremos la bases de datos Sakila que hemos estado utilizando durante el repaso de SQL. Es una base de datos de ejemplo que simula una tienda de alquiler de películas. 
Contiene tablas como `film` (películas), `actor` (actores), `customer` (clientes), `rental` (alquileres), `category` (categorías), entre otras. Estas tablas contienen información sobre películas, 
actores, clientes, alquileres y más, y se utilizan para realizar consultas y análisis de datos en el contexto de una tienda de alquiler de películas. */

USE sakila; 

/* 
TABLAS UTILIZADAS EN LA EVALUACIÓN MÓDULO 2:

- film: contiene información de las películas.
- actor: contiene información de los actores.
- customer: contiene información de los clientes.
- rental: contiene información de los alquileres realizados.
- category: contiene las categorías de las películas.
- film_actor: relación de qué actores participan en qué películas.
- film_category: relación de qué películas pertenecen a qué categorías.
- inventory: inventario de copias de películas disponibles para alquiler.
*/

SELECT * FROM film;
SELECT * FROM actor;
SELECT * FROM customer;
SELECT * FROM rental;
SELECT * FROM category;
SELECT * FROM film_actor;
SELECT * FROM film_category;
SELECT * FROM inventory; 

----------------------------------------------------------------------------------------------------------------------------------------
-- 1. Selecciona todos los nombres de las películas sin que aparezcan duplicados.
#DISTINCT: Claúsula que devuelve valores únicos.
#AS: Operador de alias para renombrar tablas y columnas.
SELECT DISTINCT title AS titulo_peliculas
FROM film;

----------------------------------------------------------------------------------------------------------------------------------------
-- 2. Muestra los nombres de todas las películas que tengan una clasificación de "PG-13".
#WHERE: Cláusula de filtrado de filas según la condición definida.
SELECT title AS titulo_peliculas
FROM film
WHERE rating = 'PG-13';

----------------------------------------------------------------------------------------------------------------------------------------
-- 3. Encuentra el título y la descripción de todas las películas que contengan la cadena de caracteres "amazing" en su descripción.
#LIKE: operador para búsqueda de patrones sencillos en cadenas de caracteres.
SELECT 
	title AS titulo_peliculas, 
    description AS descripcion
FROM film
WHERE description LIKE '%amazing%';

----------------------------------------------------------------------------------------------------------------------------------------
-- 4. Encuentra el título de todas las películas que tengan una duración mayor a 120 minutos.
SELECT title AS titulo_peliculas
FROM film
WHERE length > 120;

----------------------------------------------------------------------------------------------------------------------------------------
-- 5. Recupera los nombres y apellidos de todos los actores.
#CONCAT: Función para unir/combinar valores de varias columnas. Usado para mejorar la legibilidad de los resultados.
SELECT CONCAT(first_name, ' ', last_name) AS nombre_completo_actores
FROM actor;

----------------------------------------------------------------------------------------------------------------------------------------
-- 6. Encuentra el nombre y apellidos de los actores que tengan "Gibson" en su apellido.
SELECT CONCAT(first_name, ' ', last_name) AS nombre_completo_actores
FROM actor
WHERE last_name = 'Gibson';

----------------------------------------------------------------------------------------------------------------------------------------
-- 7. Encuentra los nombres y apellidos de los actores que tengan un actor_id entre 10 y 20.
#BETWEEN: Operador para filtrar entre un rango (extremos incluidos).
SELECT CONCAT(first_name, ' ', last_name) AS nombre_completo_actores
FROM actor
WHERE actor_id BETWEEN 10 AND 20;

----------------------------------------------------------------------------------------------------------------------------------------
-- 8. Encuentra el título de las películas en la tabla `film` que no sean ni "R" ni "PG-13" en cuanto a su clasificación.
#NOT IN: Operador para verificar que el valor no pertenece a una lista dada.
SELECT title AS titulo_peliculas
FROM film
WHERE rating NOT IN ('R', 'PG-13');

----------------------------------------------------------------------------------------------------------------------------------------
-- 9. Encuentra la cantidad total de películas en cada clasificación de la tabla `film` y muestra la clasificación junto con el recuento.
#GROUP BY: Cláusula que agrupa filas según una o más columnas.
#ORDER BY: Cláusula que ordena el resultado según una o más columnas.
#COUNT(): Función de agregación que cuenta filas o valores. Al usar (*) cuenta todas las filas, como en la tabla film el film_id es único, no hay repetidos.
SELECT 
	rating AS clasificacion,
    COUNT(*) AS total_peliculas
FROM film
GROUP BY clasificacion
ORDER BY COUNT(*) DESC;

----------------------------------------------------------------------------------------------------------------------------------------
-- 10. Encuentra la cantidad total de películas alquiladas por cada cliente y muestra el ID del cliente, su nombre y apellido junto con la cantidad de películas alquiladas.
#COUNT(DISTINCT()): Función de agregación que cuenta solo valores distintos.
#LEFT JOIN: JOIN que conserva todas las filas de la tabla izquierda (la que se define en el FROM).
#ON: Especifica la condición de unión entre tablas en un JOIN
#Tablas a unir:
SELECT * FROM customer;
SELECT * FROM rental; 

SELECT
	c.customer_id AS identificador_cliente,
    CONCAT(c.first_name, ' ', c.last_name) AS nombre_completo_clientes,
    COUNT(DISTINCT r.rental_id) AS total_alquileres
FROM customer AS c
LEFT JOIN rental AS r
	ON c.customer_id = r.customer_id
GROUP BY 
	identificador_cliente, 
    nombre_completo_clientes
ORDER BY total_alquileres DESC;

----------------------------------------------------------------------------------------------------------------------------------------
-- 11. Encuentra la cantidad total de películas alquiladas por categoría y muestra el nombre de la categoría junto con el recuento de alquileres. 
#JOIN/INNER JOIN: JOIN que devuelve solo filas coincidentes en ambas tablas.
#Tablas a unir:
SELECT * FROM category;
SELECT * FROM film_category;
SELECT * FROM inventory;
SELECT * FROM rental;

SELECT 
    ca.name AS categoria,
    COUNT(*) AS total_alquileres
FROM category AS ca
JOIN film_category AS fc
    ON ca.category_id = fc.category_id
JOIN inventory AS i 
    ON i.film_id = fc.film_id
JOIN rental r
    ON r.inventory_id = i.inventory_id
GROUP BY 
    categoria
ORDER BY 
    total_alquileres DESC;

----------------------------------------------------------------------------------------------------------------------------------------
-- 12. Encuentra el promedio de duración de las películas para cada clasificación de la tabla `film` y muestra la clasificación junto con el promedio de duración.
#AVG(): Función de agregación que calcula promedio.
#ROUND(): Función para redondear valores numéricos a un número específico de decimales.
SELECT 
	rating AS clasificacion,
    ROUND(AVG(length), 2) AS media_duracion 
FROM film
GROUP BY rating
ORDER BY media_duracion DESC;

----------------------------------------------------------------------------------------------------------------------------------------
-- 13. Encuentra el nombre y apellido de los actores que aparecen en la película con title "Indian Love".
#Tablas a unir:
SELECT * FROM actor;
SELECT * FROM film_actor;
SELECT * FROM film;

SELECT CONCAT(a.first_name, ' ', a.last_name) AS nombre_completo_actores
FROM actor AS a
JOIN film_actor AS fa
	ON a.actor_id = fa.actor_id
JOIN film AS f
	ON f.film_id = fa.film_id
WHERE f.title = 'Indian Love';

----------------------------------------------------------------------------------------------------------------------------------------
-- 14. Muestra el título de todas las películas que contengan la cadena de caracteres "dog" o "cat" en su descripción.
#REGEXP: Operador que permite buscar expresiones regulares o patrones en cadenas de texto más complejas que LIKE.
SELECT title AS titulo_peliculas 
FROM film
WHERE description REGEXP 'dog|cat';

----------------------------------------------------------------------------------------------------------------------------------------
-- 15. Hay algún actor o actriz que no aparezca en ninguna película en la tabla `film_actor`.
#IS NULL: Operador que verifica si un valor es nulo (no tiene dato registrado).
#Tablas a unir:
SELECT * FROM actor;
SELECT * FROM film_actor;

SELECT 
	a.actor_id AS identificador_actor, 
	CONCAT(a.first_name, ' ', a.last_name) AS nombre_completo_actores
FROM actor AS a
LEFT JOIN film_actor AS fa
	ON a.actor_id = fa.actor_id
WHERE fa.actor_id IS NULL;

----------------------------------------------------------------------------------------------------------------------------------------
-- 16. Encuentra el título de todas las películas que fueron lanzadas entre el año 2005 y 2010.
SELECT title AS titulo_peliculas 
FROM film
WHERE release_year BETWEEN 2005 AND 2010;

----------------------------------------------------------------------------------------------------------------------------------------
-- 17. Encuentra el título de todas las películas que son de la misma categoría que "Family".
#Subconsulta: Consulta SQL dentro de otra consulta, usada para filtrar en este contexto.
#Tablas a unir:
SELECT * FROM film;
SELECT * FROM film_category;
SELECT * FROM category;

SELECT f.title AS titulo_peliculas  
FROM film AS f
JOIN film_category AS fc
	ON f.film_id = fc.film_id
WHERE fc.category_id = (
	SELECT category_id
	FROM category
	WHERE name = 'family'
);

----------------------------------------------------------------------------------------------------------------------------------------
-- 18. Muestra el nombre y apellido de los actores que aparecen en más de 10 películas.
#HAVING: Cláusula que filtra los grupos creados por GROUP BY según una condición.
#Tablas a unir:
SELECT * FROM actor;
SELECT * FROM film_actor;
SELECT * FROM film;

SELECT CONCAT(a.first_name, ' ', a.last_name) AS nombre_completo_actores
FROM actor AS a
JOIN film_actor AS fa
	ON a.actor_id = fa.actor_id
JOIN film AS f
	ON f.film_id = fa.film_id
GROUP BY 
	a.actor_id, 
    nombre_completo_actores
HAVING COUNT(DISTINCT f.film_id) > 10
ORDER BY 
	COUNT(DISTINCT f.film_id) DESC, 
    nombre_completo_actores;

----------------------------------------------------------------------------------------------------------------------------------------
-- 19. Encuentra el título de todas las películas que son "R" y tienen una duración mayor a 2 horas en la tabla `film`.
#AND: Operador lógico que permite combinar varias condiciones, se deben cumplir todas las definidas con AND.
SELECT title AS titulo_peliculas
FROM film
WHERE 
	rating = 'R'
    AND length > 120;

----------------------------------------------------------------------------------------------------------------------------------------
-- 20. Encuentra las categorías de películas que tienen un promedio de duración superior a 120 minutos y muestra el nombre de la categoría junto con el promedio de duración. 
#Tablas a unir:
SELECT * FROM film;
SELECT * FROM film_category;
SELECT * FROM category;

SELECT 
	c.name AS categorias,
    ROUND(AVG(f.length), 2) AS media_duracion
FROM film AS f
JOIN film_category AS fc
	ON f.film_id = fc.film_id
JOIN category AS c
	ON c.category_id = fc.category_id
GROUP BY categorias
HAVING media_duracion > 120
ORDER BY media_duracion DESC;
        
----------------------------------------------------------------------------------------------------------------------------------------   
-- 21. Encuentra los actores que han actuado en al menos 5 películas y muestra el nombre del actor junto con la cantidad de películas en las que han actuado.
#Tablas a unir:
SELECT * FROM actor;
SELECT * FROM film_actor;
SELECT * FROM film;

SELECT 
	CONCAT(a.first_name, ' ', a.last_name) AS nombre_completo_actores,
    COUNT(DISTINCT f.film_id) AS total_peliculas
FROM actor AS a
JOIN film_actor AS fa
	ON a.actor_id = fa.actor_id
JOIN film AS f
	ON f.film_id = fa.film_id
GROUP BY 
	a.actor_id, 
    nombre_completo_actores
HAVING total_peliculas >= 5
ORDER BY 
	total_peliculas DESC, 
    nombre_completo_actores; 

----------------------------------------------------------------------------------------------------------------------------------------
/* 22. Encuentra el título de todas las películas que fueron alquiladas por más de 5 días. Utiliza una subconsulta para encontrar los rental_ids con una duración superior a 5 días y 
luego selecciona las películas correspondientes. PISTA = Infórmate de cómo funciona DATEDIFF */
#DATEDIFF: Devuelve la diferencia en días entre dos fechas: Sintaxis básica DATEDIFF(fecha_final, fecha_inicial). 
#Para calcular los días de alquiler en la BD sakila: DATEDIFF(return_date, rental_date)
#Tablas a unir:
SELECT * FROM film;
SELECT * FROM inventory;
SELECT * FROM rental;

SELECT DISTINCT
	f.title AS titulo_peliculas
FROM film AS f
JOIN inventory AS i
	ON f.film_id = i.film_id
JOIN rental AS r
	ON r.inventory_id = i.inventory_id
WHERE r.rental_id IN (
	SELECT rental_id
	FROM rental
	WHERE DATEDIFF(return_date, rental_date) > 5
);

----------------------------------------------------------------------------------------------------------------------------------------
/* 23. Encuentra el nombre y apellido de los actores que no han actuado en ninguna película de la categoría "Horror". Utiliza una subconsulta para encontrar los actores 
que han actuado en películas de la categoría "Horror" y luego exclúyelos de la lista de actores. */
#Subconsulta correlacionada: subconsulta que depende de la consulta principal. Se ejecuta una vez por cada fila de la consulta principal.
#NOT EXISTS: Verifica que no exista ninguna fila que cumpla la condición de una subconsulta.
##Tablas a unir:
SELECT * FROM actor;
SELECT * FROM film_actor;
SELECT * FROM film_category;
SELECT * FROM category;

SELECT
    CONCAT(a.first_name, ' ', a.last_name) AS nombre_completo_actores
FROM actor AS a
WHERE NOT EXISTS (
    SELECT 1
    FROM film_actor AS fa
    JOIN film_category AS fc
        ON fa.film_id = fc.film_id
    JOIN category AS c
        ON fc.category_id = c.category_id
    WHERE fa.actor_id = a.actor_id
      AND c.name = 'Horror'
);

----------------------------------------------------------------------------------------------------------------------------------------
-- 24. Encuentra el título de las películas que son comedias y tienen una duración mayor a 180 minutos en la tabla `film`.
##Tablas a unir:
SELECT * FROM film;
SELECT * FROM film_category;
SELECT * FROM category;

SELECT f.title AS titulo_peliculas 
FROM film AS f
JOIN film_category AS fc
	ON f.film_id = fc.film_id
JOIN category AS c
    ON fc.category_id = c.category_id
WHERE 
    c.name = 'Comedy'
    AND f.length > 180;