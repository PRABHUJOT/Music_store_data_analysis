--QUESTION SET: 1 (EASY)

--Question 1: Who is the senior most emmployee based on job title ?
SELECT * FROM employee
ORDER BY levels DESC
LIMIT 1;


--Question 2: Which countries have most invoices ?
SELECT billing_country, COUNT(*) AS c FROM invoice
GROUP BY billing_country
ORDER BY c DESC;


--Question 3: What are top 3 values of total invoice & their countries ?
SELECT billing_country, total FROM invoice 
ORDER BY total DESC
LIMIT 3;


/* Question 4: Which city has the best customers ? 
   We would like to throw a promotional music festival in the city we made the most money. 
   Write a query that returns that one city that has the highest sum if invoices totals. 
   Return both the city name & sum of all invoices totals.
*/
SELECT billing_city, SUM(total) AS "invoice_total" FROM invoice
GROUP BY billing_city
ORDER BY invoice_total DESC
LIMIT 1;


/* Question 5: Who is the best customer ?
   The customer who has spent the most money will be declared the best customer.
   Write a query that returns the person who has spent the most money.
*/
SELECT c.customer_id, c.first_name, c.last_name, SUM(i.total) AS "total_spent" FROM customer AS c
JOIN invoice AS "i" 
ON c.customer_id=i.customer_id
GROUP BY c.customer_id
ORDER BY total_spent DESC
LIMIT 1;



--Question SET: 2 (MODERATE)

/* Question 1: Write query to return the email, first name, last name & genre of all rock music listeners.
   Return your list ordered alphabetically by email starting with "a".
*/
--METHOD 1: Optimized Way (Less number of joins)
SELECT DISTINCT first_name, last_name, email FROM customer
JOIN invoice ON customer.customer_id=invoice.customer_id
JOIN invoice_line ON invoice.invoice_id=invoice_line.invoice_id
WHERE track_id IN ( SELECT track.track_id FROM track
                    JOIN genre ON track.genre_id = genre.genre_id
					WHERE genre.name = 'Rock'  
)
ORDER BY email;
--Use "LIKE" or "="

--METHOD 2: Unoptimized Way (High number of joins)
SELECT DISTINCT first_name, last_name, email FROM customer
JOIN invoice ON customer.customer_id=invoice.customer_id
JOIN invoice_line ON invoice.invoice_id=invoice_line.invoice_id
JOIN track ON invoice_line.track_id=track.track_id                   
JOIN genre ON track.genre_id = genre.genre_id
WHERE genre.name LIKE 'Rock'
ORDER BY email;


/* Question 2: Let's invite the artist who have written the most rock music in our dataset.
   Writ a query that returns the artist id, artist name & total track count of the top 10 rock bands.
*/
SELECT artist.artist_id, artist.name, COUNT(artist.artist_id) AS number_of_songs FROM track
JOIN album ON track.album_id = album.album_id
JOIN artist ON album.artist_id = artist.artist_id
JOIN genre ON track.genre_id = genre.genre_id
WHERE genre.name LIKE 'Rock'
GROUP BY artist.artist_id
ORDER BY number_of_songs DESC
LIMIT 10;


/* Question 3: Return all the track names that have a song length longer than the average song length.
   Return the names & milliseconds for each track.
   Order by the song length with the longest songs listed first.
*/
SELECT name AS track_name, milliseconds AS track_length FROM track
WHERE track.milliseconds > ( SELECT AVG(milliseconds) FROM track)
ORDER BY track_length DESC;



-- QUESTION SET: 3 (ADVANCE)

/* Question 1: Find how much amount spent by each customer on artist.
   Write a query to return customer name, artist name & total spent.
*/
WITH best_selling_artist AS(
	SELECT artist.artist_id AS artist_id, artist.name AS artist_name,
	SUM(invoice_line.unit_price*invoice_line.quantity) AS total_sales FROM invoice_line
	JOIN track ON invoice_line.track_id=track.track_id
	JOIN album ON track.album_id=album.album_id
	JOIN artist ON album.artist_id=artist.artist_id
	GROUP BY 1
	ORDER BY 3 DESC
	LIMIT 1
)
--Here SELECT(artist_id, artist_name, total_sales) are respectively 1,2,3 for GROUP BY & ORDER BY
SELECT c.customer_id, c.first_name, c.last_name, bsa.artist_name, 
SUM(il.unit_price*il.quantity) AS amount_spent FROM customer c
JOIN invoice i ON c.customer_id=i.customer_id
JOIN invoice_line il ON i.invoice_id=il.invoice_id
JOIN track t ON il.track_id=t.track_id
JOIN album a ON t.album_id=a.album_id
JOIN best_selling_artist bsa ON a.artist_id=bsa.artist_id
GROUP BY 1,2,3,4
ORDER BY 5 DESC;
--Here 1,2,3,4,5 are customer_id,first_name,last_name,artist_name,amount_spent respectively


/* Question 2: We want to find out the 10 most popular music genre for each country.
   We determine tge most popular genre as the genre with the highest amount of purchase.
   Write a query that returns each country along with the top genre.
   For countries, where the maximum number of purchase is shared return all genres.
*/
--METHOD 1: Using CTE
WITH popular_genre AS(
	SELECT COUNT(invoice_line.quantity) AS purchases, customer.country, genre.name AS genre_name, genre.genre_id,
	ROW_NUMBER() OVER(PARTITION BY customer.country ORDER BY COUNT(invoice_line.quantity) DESC) AS row_no FROM customer
	JOIN invoice ON customer.customer_id=invoice.customer_id
	JOIN invoice_line ON invoice.invoice_id=invoice_line.invoice_id
	JOIN track ON invoice_line.track_id=track.track_id
	JOIN genre ON track.genre_id=genre.genre_id
	GROUP BY 2,3,4
	ORDER BY 2 ASC, 1 DESC
)
SELECT * FROM popular_genre WHERE row_no<=1 LIMIT 10;

--METHOD 2: Using Recursive CTE
WITH RECURSIVE sales_per_country AS(
	SELECT COUNT(*) as purchase_per_genre, customer.country, genre.name AS genre_name, genre.genre_id FROM customer
	JOIN invoice ON customer.customer_id=invoice.customer_id
	JOIN invoice_line ON invoice.invoice_id=invoice_line.invoice_id
	JOIN track ON invoice_line.track_id=track.track_id
	JOIN genre ON track.genre_id=genre.genre_id
	GROUP BY 2,3,4
	ORDER BY 2 ASC, 1 DESC
),
max_genre_per_country AS (SELECT MAX(purchase_per_genre) AS max_genre_number, country FROM sales_per_country GROUP BY 2 ORDER BY 2)

SELECT sales_per_country.* FROM sales_per_country
JOIN max_genre_per_country ON sales_per_country.country=max_genre_per_country.country
WHERE sales_per_country.purchase_per_genre=max_genre_per_country.max_genre_number;


/* Question 3: Write a query that determines the customer that has spent the most on music for each country.
   Write a query that returns the country along with the top customer and how much they spent.
   For countries, where the top amount is shared, provide all customers who spent this amount.
*/
--METHOD 1: Using CTE
WITH customer_with_country AS(
	SELECT c.customer_id, c.first_name, c.last_name, i.billing_country, SUM(i.total) AS total_spending,
	ROW_NUMBER() OVER(PARTITION BY i.billing_country ORDER BY SUM(i.total) DESC) AS row_no FROM customer AS c
	JOIN invoice i ON c.customer_id=i.customer_id
	GROUP BY 1,2,3,4
	ORDER BY 4 ASC, 5 DESC
)
SELECT customer_id, first_name, last_name, total_spending, billing_country FROM customer_with_country WHERE row_no<=1;

--METHOD 2: Using Recursive CTE
WITH RECURSIVE customer_with_country AS(
	SELECT c.customer_id, c.first_name, c.last_name, i.billing_country,
	SUM(i.total) AS total_spending FROM customer AS c
	JOIN invoice i ON c.customer_id=i.customer_id
	GROUP BY 1,2,3,4
	ORDER BY 1,5 DESC
),
country_max_spending AS(
	SELECT billing_country, MAX(total_spending) AS max_spending FROM customer_with_country
	GROUP BY billing_country
)

SELECT cc.customer_id, cc.first_name, cc.last_name, cc.total_spending, cs.billing_country FROM customer_with_country AS cc
JOIN country_max_spending cs ON cc.billing_country=cs.billing_country;