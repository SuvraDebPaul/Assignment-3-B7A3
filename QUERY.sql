DROP TABLE IF EXISTS Bookings;

DROP TABLE IF EXISTS Matches;

DROP TABLE IF EXISTS Users;

-- =========================================================================
-- 1. CREATE USERS TABLE
-- =========================================================================
CREATE TYPE user_role AS enum('Ticket Manager', 'Football Fan');

CREATE TABLE Users (
    user_id int PRIMARY KEY,
    full_name varchar(100) NOT NULL,
    email varchar(100) UNIQUE NOT NULL,
    role user_role NOT NULL DEFAULT 'Football Fan',
    phone_number varchar(20)
);

-- =========================================================================
-- 2. CREATE MATCHES TABLE
-- =========================================================================
CREATE TYPE match_status_enum AS enum(
    'Available',
    'Selling Fast',
    'Sold Out',
    'Postponed'
);

CREATE TABLE Matches (
    match_id int PRIMARY KEY,
    fixture text NOT NULL,
    tournament_category varchar(100),
    base_ticket_price decimal NOT NULL CHECK (base_ticket_price > 0),
    match_status match_status_enum NOT NULL DEFAULT 'Available'
);

-- =========================================================================
-- 3. CREATE BOOKINGS TABLE
-- =========================================================================
CREATE TYPE booking_payment_status AS enum('Pending', 'Confirmed', 'Cancelled', 'Refunded');

CREATE TABLE Bookings (
    booking_id int PRIMARY KEY,
    user_id int NOT NULL REFERENCES Users (user_id),
    match_id int NOT NULL REFERENCES Matches (match_id),
    seat_number varchar(10),
    payment_status booking_payment_status,
    total_cost decimal NOT NULL CHECK (total_cost > 0)
);

-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO USERS
-- =========================================================================
INSERT INTO
    Users (user_id, full_name, email, role, phone_number)
VALUES
    (
        1,
        'Tanvir Rahman',
        'tanvir@mail.com',
        'Football Fan',
        '+8801711111111'
    ),
    (
        2,
        'Asif Haque',
        'asif@mail.com',
        'Football Fan',
        '+8801722222222'
    ),
    (
        3,
        'Sajjad Rahman',
        'sajjad@mail.com',
        'Ticket Manager',
        '+8801733333333'
    ),
    (
        4,
        'Jannat Ara',
        'jannat@mail.com',
        'Football Fan',
        NULL
    );

-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO MATCHES
-- =========================================================================
INSERT INTO
    Matches (
        match_id,
        fixture,
        tournament_category,
        base_ticket_price,
        match_status
    )
VALUES
    (
        101,
        'Real Madrid vs Barcelona',
        'Champions League',
        150.00,
        'Available'
    ),
    (
        102,
        'Man City vs Liverpool',
        'Premier League',
        120.00,
        'Selling Fast'
    ),
    (
        103,
        'Bayern Munich vs PSG',
        'Champions League',
        130.00,
        'Available'
    ),
    (
        104,
        'AC Milan vs Inter Milan',
        'Serie A',
        90.00,
        'Sold Out'
    ),
    (
        105,
        'Juventus vs Roma',
        'Serie A',
        80.00,
        'Available'
    );

-- =========================================================================
-- DATA SEEDING: INSERT SAMPLE DATA INTO BOOKINGS
-- =========================================================================
INSERT INTO
    Bookings (
        booking_id,
        user_id,
        match_id,
        seat_number,
        payment_status,
        total_cost
    )
VALUES
    (501, 1, 101, 'A-12', 'Confirmed', 150.00),
    (502, 1, 102, 'B-04', 'Confirmed', 120.00),
    (503, 2, 101, 'A-13', 'Confirmed', 150.00),
    (504, 2, 101, NULL, NULL, 150.00),
    (505, 3, 102, 'C-20', 'Pending', 120.00);

-- ==========================================================================================================================
-- Query 1: Retrieve all upcoming football matches belonging to the 'Champions League' where the match status is 'Available'.
-- ==========================================================================================================================
SELECT
    *
FROM
    matches
WHERE
    tournament_category = 'Champions League'
    AND match_status = 'Available'
  
-- ====================================================================================================================
-- Query 2: Search for all users whose full names start with 'Tanvir' or contain the phrase 'Haque' (case-insensitive).
-- ====================================================================================================================

SELECT
    *
FROM
    users
WHERE
    full_name ILIKE 'Tanvir%'
    OR full_name ILIKE '%Haque%'
  
-- ====================================================================================================================================
-- Query 3: Retrieve all booking records where the payment status is missing (NULL), replacing the empty result with 'Action Required'
-- ====================================================================================================================================

SELECT
    booking_id,
    user_id,
    match_id,
    coalesce(payment_status::text, 'Action Required') AS payment_status
FROM
    bookings
WHERE
    payment_status IS NULL
    
-- =============================================================================================================
-- Query 4: Retrieve match booking details along with the User's full name and the scheduled Match fixture teams
-- =============================================================================================================

SELECT
    b.booking_id,
    u.full_name,
    m.fixture,
    b.total_cost
FROM
    bookings b
    JOIN users u ON b.user_id = u.user_id
    JOIN Matches m ON b.match_id = m.match_id;

-- =============================================================================================================
-- Query 5: Display a comprehensive list of all users and their booking IDs, ensuring that fans who have never bought a ticket are still listed.
-- =============================================================================================================

SELECT
    u.user_id,
    u.full_name,
    b.booking_id
FROM
    users AS u
    LEFT JOIN bookings AS b ON b.user_id = u.user_id
    
-- =============================================================================================================
-- Query 6: Find all ticket bookings where the total cost is strictly higher than the average cost of all ticket bookings.
-- =============================================================================================================

SELECT
    booking_id,
    match_id,
    total_cost
FROM
    bookings
WHERE
    total_cost > (
        SELECT
            avg(total_cost)
        FROM
            bookings
    )
  
-- =============================================================================================================
-- Query 7: Retrieve the top 2 most expensive matches sorted by base ticket price, skipping the absolute highest premium match.
-- =============================================================================================================

SELECT
    *
FROM
    Matches
ORDER BY
    base_ticket_price DESC
OFFSET
    1
LIMIT
    2;