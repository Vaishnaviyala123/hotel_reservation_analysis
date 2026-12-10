CREATE DATABASE hotel_reservation_analytics;

USE hotel_reservation_analytics;

CREATE TABLE guests (
    guest_id VARCHAR(5) PRIMARY KEY,
    guest_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    guest_type VARCHAR(20) NOT NULL,
    preferred_room_type VARCHAR(30) NOT NULL,
    loyalty_tier VARCHAR(20),
    account_since VARCHAR(10) NOT NULL
);

CREATE TABLE hotels (
    hotel_id VARCHAR(4) PRIMARY KEY,
    hotel_name VARCHAR(100) NOT NULL,
    city VARCHAR(50) NOT NULL,
    star_rating INT NOT NULL,
    total_rooms INT NOT NULL,
    opened_date DATE NOT NULL
);

CREATE TABLE staff (
    staff_id VARCHAR(4) PRIMARY KEY,
    staff_name VARCHAR(100) NOT NULL,
    hire_date DATE NOT NULL,
    rating DECIMAL(3,2),
    department VARCHAR(50) NOT NULL,
    is_active VARCHAR(3) NOT NULL
);

CREATE TABLE rooms (
    room_id VARCHAR(6) PRIMARY KEY,
    hotel_id VARCHAR(4) NOT NULL,
    room_type VARCHAR(30) NOT NULL,
    floor_number INT,
    max_occupancy INT,
    price_per_night DECIMAL(10,2),
    is_active VARCHAR(3),

    FOREIGN KEY (hotel_id)
    REFERENCES hotels(hotel_id)
);

CREATE TABLE bookings (
    booking_id VARCHAR(6) PRIMARY KEY,
    guest_id VARCHAR(5) NOT NULL,
    hotel_id VARCHAR(4) NOT NULL,
    booking_date VARCHAR(10) NOT NULL,
    room_type_requested VARCHAR(30),
    booking_channel VARCHAR(30),
    nights_booked INT,
    total_amount DECIMAL(12,2),

    FOREIGN KEY (guest_id)
    REFERENCES guests(guest_id),

    FOREIGN KEY (hotel_id)
    REFERENCES hotels(hotel_id)
);

CREATE TABLE stays (
    stay_id VARCHAR(7) PRIMARY KEY,
    booking_id VARCHAR(6) NOT NULL,
    room_id VARCHAR(6) NOT NULL,
    staff_id VARCHAR(4) NOT NULL,
    check_in_date DATE,
    check_out_date DATE,
    status VARCHAR(20),
    nights_stayed INT,
    service_requests INT,
    stay_duration_hrs INT,

    FOREIGN KEY (booking_id)
    REFERENCES bookings(booking_id),

    FOREIGN KEY (room_id)
    REFERENCES rooms(room_id),

    FOREIGN KEY (staff_id)
    REFERENCES staff(staff_id)
);

show tables;

SELECT COUNT(*) FROM guests;
SELECT COUNT(*) FROM hotels;
SELECT COUNT(*) FROM staff;
SELECT COUNT(*) FROM rooms;
SELECT COUNT(*) FROM bookings;
SELECT COUNT(*) FROM stays;

USE hotel_reservation_analytics;

SELECT 'guests' AS table_name, COUNT(*) AS total_records FROM guests
UNION ALL
SELECT 'hotels', COUNT(*) FROM hotels
UNION ALL
SELECT 'staff', COUNT(*) FROM staff
UNION ALL
SELECT 'rooms', COUNT(*) FROM rooms
UNION ALL
SELECT 'bookings', COUNT(*) FROM bookings
UNION ALL
SELECT 'stays', COUNT(*) FROM stays;

SELECT SUM(total_amount) AS total_booking_revenue
FROM bookings;

SELECT AVG(total_amount) AS average_booking_amount
FROM bookings;

SELECT
    booking_channel,
    COUNT(*) AS total_bookings
FROM bookings
GROUP BY booking_channel
ORDER BY total_bookings DESC;

SELECT DISTINCT room_type
FROM rooms
ORDER BY room_type;

SELECT DISTINCT is_active
FROM staff;

SELECT COUNT(*) AS active_staff
FROM staff
WHERE is_active = 'Yes';

SELECT
    ROUND(AVG(nights_booked), 2) AS average_booking_nights
FROM bookings;

SELECT
    h.hotel_id,
    h.hotel_name,
    COUNT(b.booking_id) AS total_bookings
FROM hotels h
LEFT JOIN bookings b
    ON h.hotel_id = b.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY total_bookings DESC;

SELECT
    g.guest_id,
    g.guest_name,
    COUNT(b.booking_id) AS total_bookings
FROM guests g
JOIN bookings b
    ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.guest_name
ORDER BY total_bookings DESC
LIMIT 10;

SELECT
    room_type_requested,
    COUNT(*) AS total_requests
FROM bookings
GROUP BY room_type_requested
ORDER BY total_requests DESC;

SELECT
    status,
    COUNT(*) AS total_stays
FROM stays
GROUP BY status
ORDER BY total_stays DESC;

SELECT
    ROUND(AVG(nights_stayed), 2) AS average_actual_nights
FROM stays;

SELECT
    h.hotel_name,
    SUM(b.total_amount) AS total_revenue
FROM hotels h
JOIN bookings b
    ON h.hotel_id = b.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY total_revenue DESC;

SELECT booking_date
FROM bookings
LIMIT 10;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(booking_date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS booking_month,
    COUNT(*) AS total_bookings
FROM bookings
GROUP BY booking_month
ORDER BY booking_month;

SELECT
    h.hotel_name,
    ROUND(AVG(r.price_per_night), 2) AS avg_room_price
FROM hotels h
JOIN rooms r
    ON h.hotel_id = r.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY avg_room_price DESC
LIMIT 5;

SELECT
    h.hotel_name,
    COUNT(r.room_id) AS total_rooms
FROM hotels h
LEFT JOIN rooms r
    ON h.hotel_id = r.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY total_rooms DESC;

SELECT
    department,
    COUNT(*) AS total_staff
FROM staff
GROUP BY department
ORDER BY total_staff DESC;

SELECT
    department,
    ROUND(AVG(rating), 2) AS average_rating
FROM staff
GROUP BY department
ORDER BY average_rating DESC;

SELECT
    ROUND(AVG(stay_duration_hrs), 2) AS average_stay_duration_hours
FROM stays;

SELECT
    SUM(service_requests) AS total_service_requests
FROM stays;

SELECT
    h.city,
    COUNT(b.booking_id) AS total_bookings
FROM hotels h
JOIN bookings b
    ON h.hotel_id = b.hotel_id
GROUP BY h.city
ORDER BY total_bookings DESC;

SELECT
    booking_channel,
    SUM(total_amount) AS total_revenue
FROM bookings
GROUP BY booking_channel
ORDER BY total_revenue DESC;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(booking_date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS booking_month,
    SUM(total_amount) AS monthly_revenue
FROM bookings
GROUP BY booking_month
ORDER BY booking_month;

SELECT
    g.guest_type,
    COUNT(b.booking_id) AS total_bookings
FROM guests g
JOIN bookings b
    ON g.guest_id = b.guest_id
GROUP BY g.guest_type
ORDER BY total_bookings DESC;

SELECT
    g.loyalty_tier,
    COUNT(b.booking_id) AS total_bookings,
    ROUND(AVG(b.total_amount), 2) AS average_booking_amount
FROM guests g
JOIN bookings b
    ON g.guest_id = b.guest_id
GROUP BY g.loyalty_tier
ORDER BY total_bookings DESC;

SELECT
    g.guest_id,
    g.guest_name,
    SUM(b.total_amount) AS total_spending
FROM guests g
JOIN bookings b
    ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.guest_name
ORDER BY total_spending DESC
LIMIT 10;

SELECT
    status,
    COUNT(*) AS total_stays
FROM stays
GROUP BY status
ORDER BY total_stays DESC;

SELECT
    h.hotel_name,
    ROUND(AVG(s.nights_stayed), 2) AS average_nights
FROM hotels h
JOIN bookings b
    ON h.hotel_id = b.hotel_id
JOIN stays s
    ON b.booking_id = s.booking_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY average_nights DESC;

SELECT
    h.hotel_name,
    SUM(s.service_requests) AS total_service_requests
FROM hotels h
JOIN rooms r
    ON h.hotel_id = r.hotel_id
JOIN stays s
    ON r.room_id = s.room_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY total_service_requests DESC;

SELECT
    st.staff_id,
    st.staff_name,
    COUNT(s.stay_id) AS total_stays_handled
FROM staff st
LEFT JOIN stays s
    ON st.staff_id = s.staff_id
GROUP BY st.staff_id, st.staff_name
ORDER BY total_stays_handled DESC;

SELECT
    r.room_id,
    r.room_type,
    COUNT(s.stay_id) AS total_stays
FROM rooms r
LEFT JOIN stays s
    ON r.room_id = s.room_id
GROUP BY r.room_id, r.room_type
ORDER BY total_stays DESC
LIMIT 10;

SELECT
    room_type,
    ROUND(AVG(price_per_night), 2) AS average_price
FROM rooms
GROUP BY room_type
ORDER BY average_price DESC;

SELECT
    b.booking_id,
    b.guest_id,
    b.booking_date,
    b.total_amount
FROM bookings b
LEFT JOIN stays s
    ON b.booking_id = s.booking_id
WHERE s.booking_id IS NULL;

SELECT
    s.stay_id,
    s.booking_id,
    s.status
FROM stays s
LEFT JOIN bookings b
    ON s.booking_id = b.booking_id
WHERE b.booking_id IS NULL;

SELECT
    b.booking_id,
    b.nights_booked,
    s.nights_stayed,
    (s.nights_stayed - b.nights_booked) AS night_difference
FROM bookings b
JOIN stays s
    ON b.booking_id = s.booking_id
WHERE s.nights_stayed <> b.nights_booked;

SELECT CURRENT_USER();

USE hotel_reservation_analytics;

SELECT
    h.hotel_name,
    COUNT(b.booking_id) AS total_bookings
FROM bookings b
JOIN hotels h
    ON b.hotel_id = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY total_bookings DESC;

SELECT
    booking_channel,
    COUNT(booking_id) AS total_bookings
FROM bookings
GROUP BY booking_channel
ORDER BY total_bookings DESC;

SELECT
    room_type_requested,
    COUNT(booking_id) AS total_bookings
FROM bookings
GROUP BY room_type_requested
ORDER BY total_bookings DESC;

SELECT
    DATE_FORMAT(
        STR_TO_DATE(booking_date, '%d-%m-%Y'),
        '%Y-%m'
    ) AS booking_month,
    COUNT(booking_id) AS total_bookings
FROM bookings
GROUP BY booking_month
ORDER BY booking_month;

SELECT
    booking_channel,
    COUNT(booking_id) AS total_bookings,
    SUM(total_amount) AS total_revenue,
    ROUND(AVG(total_amount), 2) AS average_booking_amount
FROM bookings
GROUP BY booking_channel
ORDER BY total_revenue DESC;

SELECT
    g.guest_id,
    g.guest_name,
    COUNT(b.booking_id) AS total_bookings
FROM guests g
JOIN bookings b
    ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.guest_name
ORDER BY total_bookings DESC
LIMIT 10;

SELECT
    booking_frequency,
    COUNT(*) AS total_guests
FROM (
    SELECT
        guest_id,
        COUNT(booking_id) AS booking_frequency
    FROM bookings
    GROUP BY guest_id
) AS guest_bookings
GROUP BY booking_frequency
ORDER BY booking_frequency;

SELECT
    g.guest_id,
    g.guest_name,
    COUNT(b.booking_id) AS total_bookings,
    ROUND(SUM(b.total_amount), 2) AS total_revenue
FROM guests g
JOIN bookings b
    ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.guest_name
ORDER BY total_revenue DESC
LIMIT 10;

SELECT
    g.guest_id,
    g.guest_name,
    COUNT(b.booking_id) AS total_bookings,
    ROUND(AVG(b.total_amount), 2) AS average_booking_amount
FROM guests g
JOIN bookings b
    ON g.guest_id = b.guest_id
GROUP BY g.guest_id, g.guest_name
ORDER BY average_booking_amount DESC
LIMIT 10;

SELECT
    CASE
        WHEN guest_booking_count = 1
            THEN 'One-Time Guest'
        ELSE 'Repeat Guest'
    END AS guest_category,
    COUNT(*) AS total_guests,
    SUM(guest_booking_count) AS total_bookings,
    ROUND(SUM(guest_revenue), 2) AS total_revenue,
    ROUND(AVG(guest_revenue), 2) AS average_revenue_per_guest
FROM (
    SELECT
        guest_id,
        COUNT(booking_id) AS guest_booking_count,
        SUM(total_amount) AS guest_revenue
    FROM bookings
    GROUP BY guest_id
) AS guest_summary
GROUP BY guest_category;

SELECT
    COUNT(*) AS total_guests,
    COUNT(DISTINCT b.guest_id) AS guests_with_bookings
FROM guests g
LEFT JOIN bookings b
    ON g.guest_id = b.guest_id;
    
SELECT
    COUNT(DISTINCT g.guest_id) AS total_guests,
    COUNT(DISTINCT b.guest_id) AS guests_with_bookings,
    COUNT(DISTINCT g.guest_id) -
    COUNT(DISTINCT b.guest_id) AS guests_without_bookings
FROM guests g
LEFT JOIN bookings b
    ON g.guest_id = b.guest_id;

SELECT
    booking_frequency,
    COUNT(*) AS total_guests
FROM (
    SELECT
        guest_id,
        COUNT(booking_id) AS booking_frequency
    FROM bookings
    GROUP BY guest_id
) AS guest_bookings
GROUP BY booking_frequency
ORDER BY booking_frequency;

SELECT
    COUNT(*) AS total_frequency_groups,
    SUM(guest_count) AS total_guests
FROM (
    SELECT
        guest_id,
        COUNT(booking_id) AS booking_frequency,
        1 AS guest_count
    FROM bookings
    GROUP BY guest_id
) AS frequency_summary;

SELECT COUNT(DISTINCT guest_id) AS unique_guests
FROM bookings;

SELECT
    COUNT(*) AS total_guests,
    SUM(booking_frequency) AS total_bookings
FROM (
    SELECT
        guest_id,
        COUNT(booking_id) AS booking_frequency
    FROM bookings
    GROUP BY guest_id
) AS guest_summary;

SELECT
    h.hotel_name,
    COUNT(s.stay_id) AS total_stays
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
JOIN hotels h
    ON b.hotel_id = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY total_stays DESC;

DESCRIBE stays;

SELECT
    h.hotel_name,
    COUNT(s.stay_id) AS total_stays,
    ROUND(AVG(s.nights_stayed), 2) AS average_nights
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
JOIN hotels h
    ON b.hotel_id = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY average_nights DESC;

SELECT
    status,
    COUNT(stay_id) AS total_stays,
    ROUND(
        COUNT(stay_id) * 100.0 /
        (SELECT COUNT(*) FROM stays), 2
    ) AS percentage
FROM stays
GROUP BY status
ORDER BY total_stays DESC;

SELECT
    h.hotel_name,
    COUNT(s.stay_id) AS total_stays,
    ROUND(AVG(s.stay_duration_hrs), 2) AS average_duration_hours
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
JOIN hotels h
    ON b.hotel_id = h.hotel_id
WHERE s.status = 'Checked-out'
GROUP BY h.hotel_id, h.hotel_name
ORDER BY average_duration_hours DESC;

SELECT
    h.hotel_name,
    COUNT(s.stay_id) AS total_stays,
    SUM(s.service_requests) AS total_service_requests,
    ROUND(AVG(s.service_requests), 2) AS average_requests
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
JOIN hotels h
    ON b.hotel_id = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY average_requests DESC;

SELECT
    status,
    COUNT(stay_id) AS total_stays,
    SUM(service_requests) AS total_service_requests,
    ROUND(AVG(service_requests), 2) AS average_requests
FROM stays
GROUP BY status
ORDER BY average_requests DESC;

SELECT
    r.room_id,
    r.room_type,
    COUNT(s.stay_id) AS total_stays
FROM rooms r
LEFT JOIN stays s
    ON r.room_id = s.room_id
GROUP BY r.room_id, r.room_type
ORDER BY total_stays DESC
LIMIT 10;

SELECT
    r.room_type,
    COUNT(s.stay_id) AS total_stays,
    ROUND(AVG(s.nights_stayed), 2) AS average_nights,
    SUM(s.service_requests) AS total_service_requests
FROM rooms r
JOIN stays s
    ON r.room_id = s.room_id
GROUP BY r.room_type
ORDER BY total_stays DESC;

SELECT
    r.room_type,
    COUNT(DISTINCT r.room_id) AS total_rooms,
    COUNT(DISTINCT s.room_id) AS rooms_used,
    ROUND(
        COUNT(DISTINCT s.room_id) * 100.0 /
        COUNT(DISTINCT r.room_id), 2
    ) AS utilization_percentage
FROM rooms r
LEFT JOIN stays s
    ON r.room_id = s.room_id
GROUP BY r.room_type
ORDER BY utilization_percentage DESC;

DESCRIBE staff;


SELECT
    department,
    COUNT(*) AS total_staff,
    SUM(CASE
        WHEN is_active = 'Yes' THEN 1
        ELSE 0
    END) AS active_staff
FROM staff
GROUP BY department
ORDER BY active_staff DESC;


SELECT
    department,
    COUNT(*) AS total_staff,
    ROUND(AVG(rating), 2) AS average_rating,
    MIN(rating) AS lowest_rating,
    MAX(rating) AS highest_rating
FROM staff
GROUP BY department
ORDER BY average_rating DESC;


SELECT
    staff_id,
    staff_name,
    department,
    rating,
    is_active
FROM staff
ORDER BY rating DESC
LIMIT 10;


SELECT
    is_active,
    COUNT(*) AS total_staff,
    ROUND(AVG(rating), 2) AS average_rating,
    MIN(rating) AS lowest_rating,
    MAX(rating) AS highest_rating
FROM staff
GROUP BY is_active;


SELECT
    department,
    COUNT(*) AS total_staff,
    ROUND(
        AVG(DATEDIFF('2026-12-08', hire_date) / 365.25),
        2
    ) AS average_years_experience
FROM staff
GROUP BY department
ORDER BY average_years_experience DESC;


SELECT
    department,
    is_active,
    COUNT(*) AS staff_count
FROM staff
GROUP BY department, is_active
ORDER BY department, is_active;


SELECT
    department,
    is_active,
    COUNT(*) AS staff_count,
    ROUND(AVG(rating), 2) AS average_rating
FROM staff
GROUP BY department, is_active
ORDER BY department, is_active;


SELECT
    staff_id,
    staff_name,
    department,
    hire_date,
    ROUND(
        DATEDIFF('2026-12-08', hire_date) / 365.25,
        2
    ) AS years_of_experience
FROM staff
ORDER BY hire_date ASC
LIMIT 5;

SELECT
    status,
    COUNT(*) AS total_stays,
    ROUND(
        COUNT(*) * 100.0 / (SELECT COUNT(*) FROM stays),
        2
    ) AS percentage
FROM stays
GROUP BY status
ORDER BY total_stays DESC;


SELECT
    h.hotel_name,
    s.status,
    COUNT(*) AS total_records
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
JOIN hotels h
    ON b.hotel_id = h.hotel_id
WHERE s.status IN ('No-show', 'Cancelled')
GROUP BY h.hotel_name, s.status
ORDER BY total_records DESC;

SELECT
    status,
    COUNT(*) AS total_stays
FROM stays
WHERE status IN ('Cancelled', 'No-show')
GROUP BY status;

SELECT
    h.hotel_id,
    h.hotel_name,
    s.status,
    COUNT(DISTINCT s.stay_id) AS total_stays
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
JOIN hotels h
    ON b.hotel_id = h.hotel_id
WHERE s.status IN ('No-show', 'Cancelled')
GROUP BY
    h.hotel_id,
    h.hotel_name,
    s.status
ORDER BY total_stays DESC;

SELECT
    s.status,
    COUNT(DISTINCT s.stay_id) AS total_stays
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
JOIN hotels h
    ON b.hotel_id = h.hotel_id
WHERE s.status IN ('No-show', 'Cancelled')
GROUP BY s.status;

SELECT
    COUNT(*) AS total_bookings,
    COUNT(h.hotel_id) AS matched_hotel_bookings,
    COUNT(*) - COUNT(h.hotel_id) AS unmatched_bookings
FROM bookings b
LEFT JOIN hotels h
    ON b.hotel_id = h.hotel_id;
    
    SELECT
    COUNT(*) AS total_stays,
    COUNT(DISTINCT s.stay_id) AS unique_stays,
    COUNT(h.hotel_id) AS matched_hotel_records,
    COUNT(*) - COUNT(h.hotel_id) AS unmatched_stays
FROM stays s
LEFT JOIN bookings b
    ON s.booking_id = b.booking_id
LEFT JOIN hotels h
    ON b.hotel_id = h.hotel_id;

SELECT
    COUNT(*) AS total_bookings,
    COUNT(s.booking_id) AS bookings_with_stay,
    COUNT(*) - COUNT(s.booking_id) AS bookings_without_stay
FROM bookings b
LEFT JOIN stays s
    ON b.booking_id = s.booking_id;

SELECT
    COUNT(DISTINCT b.booking_id) AS total_bookings,
    COUNT(DISTINCT s.booking_id) AS bookings_with_stay,
    COUNT(DISTINCT CASE
        WHEN s.booking_id IS NULL THEN b.booking_id
    END) AS bookings_without_stay
FROM bookings b
LEFT JOIN stays s
    ON b.booking_id = s.booking_id;
DESCRIBE bookings;

SELECT
    COUNT(*) AS total_stays,
    ROUND(AVG(b.nights_booked), 2) AS average_booked_nights,
    ROUND(AVG(s.nights_stayed), 2) AS average_actual_nights
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
WHERE s.status = 'Checked-out';

SELECT
    h.hotel_name,
    COUNT(*) AS total_stays,
    ROUND(AVG(s.nights_stayed), 2) AS average_nights
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
JOIN hotels h
    ON b.hotel_id = h.hotel_id
WHERE s.status = 'Checked-out'
GROUP BY h.hotel_id, h.hotel_name
ORDER BY average_nights DESC;

SELECT
    h.hotel_name,
    COUNT(*) AS total_stays,
    SUM(CASE WHEN s.status = 'Cancelled'
        THEN 1 ELSE 0 END) AS cancelled_stays,
    SUM(CASE WHEN s.status = 'No-show'
        THEN 1 ELSE 0 END) AS no_show_stays,
    ROUND(
        SUM(CASE WHEN s.status IN ('Cancelled', 'No-show')
            THEN 1 ELSE 0 END) * 100.0 / COUNT(*),
        2
    ) AS problem_rate
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
JOIN hotels h
    ON b.hotel_id = h.hotel_id
GROUP BY h.hotel_id, h.hotel_name
ORDER BY problem_rate DESC;


SELECT
    CASE
        WHEN s.nights_stayed > b.nights_booked
            THEN 'Stayed Longer'
        WHEN s.nights_stayed < b.nights_booked
            THEN 'Stayed Fewer Nights'
        ELSE 'Same Nights'
    END AS stay_comparison,
    COUNT(*) AS total_stays
FROM stays s
JOIN bookings b
    ON s.booking_id = b.booking_id
WHERE s.status = 'Checked-out'
GROUP BY stay_comparison
ORDER BY total_stays DESC;


SELECT
    booking_id,
    COUNT(*) AS stay_records
FROM stays
GROUP BY booking_id
HAVING COUNT(*) > 1
ORDER BY stay_records DESC;

SELECT
    COUNT(*) AS bookings_with_multiple_stays,
    SUM(stay_records) AS total_related_stay_records,
    MAX(stay_records) AS maximum_stays_per_booking
FROM (
    SELECT
        booking_id,
        COUNT(*) AS stay_records
    FROM stays
    GROUP BY booking_id
    HAVING COUNT(*) > 1
) AS multiple_stays;

SELECT
    (SELECT COUNT(*) FROM bookings) AS total_bookings,
    (SELECT COUNT(*) FROM stays) AS total_stays,
    (SELECT COUNT(DISTINCT booking_id) FROM stays) AS bookings_with_stays,
    (SELECT COUNT(*) FROM stays
        WHERE status = 'Checked-out') AS checked_out,
    (SELECT COUNT(*) FROM stays
        WHERE status = 'Cancelled') AS cancelled,
    (SELECT COUNT(*) FROM stays
        WHERE status = 'No-show') AS no_show;

SELECT SUM(total_amount) AS total_booking_amount
FROM bookings;


