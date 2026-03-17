-- TABLE CREATION OF MUSIC STORE ANALYSIS

-- TABLE album
CREATE TABLE album(
album_id INTEGER PRIMARY KEY,
title TEXT NOT NULL,
artist_id INTEGER NOT NULL);

-- TABLE artist
CREATE TABLE artist(
artist_id INTEGER PRIMARY KEY,
name TEXT NOT NULL);

-- TABLE customer
CREATE TABLE customer(
customer_id INTEGER PRIMARY KEY,
first_name TEXT NOT NULL,
last_name TEXT,
company TEXT,
address TEXT,
city TEXT,
state TEXT,
country TEXT NOT NULL,
postal_code TEXT,
phone TEXT,
fax TEXT,
email TEXT NOT NULL,
support_rep_id INTEGER);

-- TABLE employee
CREATE TABLE employee(
employee_id INTEGER PRIMARY KEY,
first_name TEXT NOT NULL,
last_name TEXT NOT NULL,
title TEXT NOT NULL,
reports_to INTEGER,
levels TEXT NOT NULL,
birthdate TIMESTAMP NOT NULL,
hire_date TIMESTAMP NOT NULL,
address TEXT,
city TEXT,
state TEXT,
country TEXT NOT NULL,
postal_code TEXT,
phone TEXT,
fax TEXT,
email TEXT NOT NULL);

-- TABLE genre
CREATE TABLE genre(
genre_id INTEGER PRIMARY KEY,
name TEXT);

-- TABLE invoice
CREATE TABLE invoice(
invoice_id INTEGER PRIMARY KEY,
customer_id INTEGER NOT NULL,
invoice_date TIMESTAMP NOT NULL,
billing_address TEXT NOT NULL,
billing_city TEXT NULL NULL,
billing_state TEXT,
billing_country TEXT NOT NULL,
billing_postal TEXT,
total FLOAT8);

-- TABLE invoice_line
CREATE TABLE invoice_line(
invoice_line_id INTEGER PRIMARY KEY,
invoice_id INTEGER NOT NULL,
track_id INTEGER NOT NULL,
unit_price NUMERIC(10,2) NOT NULL,
quantity INTEGER NOT NULL);

-- TABLE media_type
CREATE TABLE media_type(
media_type_id INTEGER PRIMARY KEY,
name TEXT);

-- TABLE playlist
CREATE TABLE playlist(
playlist_id INTEGER PRIMARY KEY,
name TEXT NOT NULL);

-- TABLE playlist_track
CREATE TABLE playlist_track(
playlist_id INTEGER NOT NULL,
track_id INTEGER NOT NULL);

-- TABLE track
CREATE TABLE track(
track_id INTEGER PRIMARY KEY,
name VARCHAR(200),
album_id INTEGER NOT NULL,
media_type_id INTEGER NOT NULL,
genre_id INTEGER NOT NULL,
composer TEXT,
milliseconds INTEGER NOT NULL,
bytes INTEGER NOT NULL,
unit_price NUMERIC(10,2) NOT NULL);