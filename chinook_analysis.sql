-- IT Hunar Data Analyst Internship - Week 3: Chinook music store analysis
-- Name: __Samreen Liaqat__________________    Date: _30 Dec,2026_________
-- Database: Chinook SQLite (https://github.com/lerocha/chinook-database -> Releases -> Chinook_Sqlite.sqlite)
-- Open it in https://sqliteonline.com (File > Open DB) or DB Browser for SQLite.
-- Key tables: Customer, Invoice, InvoiceLine, Track, Album, Artist, Genre, Employee, MediaType, Playlist, PlaylistTrack
-- Joins you will need:
--   Invoice.CustomerId = Customer.CustomerId
--   InvoiceLine.InvoiceId = Invoice.InvoiceIdm
--   InvoiceLine.TrackId = Track.TrackId
--   Track.AlbumId = Album.AlbumId, Album.ArtistId = Artist.ArtistId, Track.GenreId = Genre.GenreId
--   Customer.SupportRepId = Employee.EmployeeId

-- Q1. Top 10 countries by total invoice revenue
-- (hint: GROUP BY Invoice.BillingCountry, SUM(Total))
-- Grouped invoices by billing country and summed Total. USA is the top market with 523.06.
SELECT BillingCountry, sum(Total) AS Revenue
 FROM Invoice
 GROUP BY BillingCountry
 ORDER BY Revenue DESC
 LIMIT 10;

-- Q2. Top 5 customers by lifetime spend, with their country
-- Joined Customer with Invoice on CustomerId to get names with spend. Helena Holy spent the most,49.62.
SELECT Customer.FirstName, Customer.LastName, Customer.Country, sum(Invoice.Total) AS LifetimeSPend
 FROM Customer
 JOIN Invoice ON Customer.CustomerId=Invoice.CustomerId
 GROUP BY Customer.CustomerId 
ORDER BY LifetimeSpend
 DESC LIMIT 5;

-- Q3. Revenue by genre, highest first
-- (hint: revenue per line = UnitPrice * Quantity)
-- Joined Genre with ->  Track -> InvoiceLine,revenue per line is UnitPrice*Quantity. Rock earns 826.65, more than double the next genre
SELECT Genre.Name AS Genre,sum(InvoiceLine.UnitPrice*InvoiceLine.Quantity) AS Revenue
 From Genre 
JOIN Track ON Track.GenreId=Genre.GenreId
 JOIN InvoiceLine ON InvoiceLine.TrackId=Track.TrackId
 GROUP BY Genre.Name
 ORDER BY Revenue DESC;

-- Q4. Top 10 artists by number of tracks sold
-- Joined Artist -> Album -> Track -> InvoiceLine and summed Quantity.Iron Maiden solds the most tracks, 140.
SELECT Artist.Name AS Artist, sum(InvoiceLine.Quantity) AS TracksSold
 FROM Artist JOIN Album ON Album.ArtistId=Artist.ArtistId
 JOIN Track ON Track.AlbumId=Album.AlbumId 
JOIN InvoiceLine ON InvoiceLine.TrackId=Track.TrackId 
GROUP BY Artist.Name
 ORDER BY TracksSold DESC
 LIMIT 10;

-- Q5. Monthly revenue trend (year-month, total)
-- (hint: strftime('%Y-%m', InvoiceDate))
-- Used strftime to extract year-month from invoice date then summed total per month in chronological order.
SELECT strftime('%Y-%m',InvoiceDate) AS Month, sum(Total) AS Revenue
 FROM Invoice
 GROUP BY Month
 ORDER BY Month;

-- Q6. Each sales support agent's total sales from their customers
--Joined Employee to Customer on SupportReptId,then to Invoice,and summed Total per agent.Jane Peacock has the highest total sales (833.04).
SELECT Employee.FirstName,
Employee.LastName,
sum(Invoice.Total) AS TotalSales
 FROM Employee
 JOIN Customer ON Customer.SupportRepId=Employee.EmployeeId
 JOIN Invoice ON Invoice.CustomerId=Customer.CustomerId
 GROUP BY Employee.EmployeeId
 ORDER BY totalSales DESC;

-- Q7. Customers who have never bought a Rock track
-- (hint: NOT EXISTS or NOT IN with a subquery)
--Used NOT EXISTS with a subquery joining invoice ,invoiceline,track and genre to find customers with no rock purchase;result was 0 rows.
SELECT Customer.FirstName,Customer.LastName,Customer.Country
 FROM Customer
 WHERE NOT EXISTS(SELECT 1 FROM Invoice JOIN InvoiceLine ON InvoiceLine.InvoiceId=Invoice.InvoiceId 
JOIN Track ON Track.TrackId=InvoiceLine.TrackId
 JOIN Genre ON Genre.GenreId=Track.GenreId
 WHERE Invoice.CustomerId=Customer.CustomerId AND Genre.Name='Rock');

-- Q8. For each country, the top genre by revenue (CTE + RANK() OVER (PARTITION BY ...))
--Used a CTE to calculate revenue per country and Genre,then Rank( ) OVER (PARTITION BY COUNTRY)to keep only the top genre in each country.
 WITH GenreRevenue AS
 (SELECT Customer.Country,
Genre.Name AS GenreName,
sum(InvoiceLine.UnitPrice*InvoiceLine.Quantity) AS Revenue 
FROM Customer
 JOIN Invoice ON Invoice.CustomerId=Customer.CustomerId
 JOIN InvoiceLine ON InvoiceLine.InvoiceId=Invoice.InvoiceId
 JOIN Track ON Track.TrackId=InvoiceLine.TrackId 
JOIN Genre ON Genre.GenreId=Track.GenreId 
GROUP BY Customer.Country,Genre.Name),
Ranked AS (
SELECT Country,
GenreName,
Revenue,
rank() OVER ( PARTITION BY Country ORDER BY Revenue DESC) AS rnk
 FROM GenreRevenue)
 SELECT Country,GenreName,Revenue
 FROM Ranked
 WHERE rnk=1
 ORDER BY Country;
