USE hotel_db;

-- 1. Add a new guest
INSERT INTO guests (full_name, email, phone, city)
VALUES ('James Brown', 'james.brown@example.com', '+491510000011', 'Berlin');

-- 2. Book a room for that guest at the current price
INSERT INTO bookings (guest_id, room_id, check_in, check_out, rate_per_night)
SELECT g.guest_id, r.room_id, '2027-01-10', '2027-01-13', rt.price_per_night
FROM guests g
JOIN rooms r ON r.room_number = '203'
JOIN room_types rt ON rt.room_type_id = r.room_type_id
WHERE g.email = 'james.brown@example.com';

-- 3. Check out a guest
UPDATE bookings
SET status = 'Checked-out'
WHERE booking_id = 10;

-- 4. Remove cancelled bookings that have no payments
SET SQL_SAFE_UPDATES = 0;

DELETE FROM bookings
WHERE status = 'Cancelled'
  AND booking_id NOT IN (SELECT booking_id FROM payments);

SET SQL_SAFE_UPDATES = 1;

-- 5. All bookings with guest and room details
SELECT b.booking_id, g.full_name, r.room_number, rt.type_name,
       b.check_in, b.check_out, b.status
FROM bookings b
JOIN guests g ON g.guest_id = b.guest_id
JOIN rooms r ON r.room_id = b.room_id
JOIN room_types rt ON rt.room_type_id = r.room_type_id
ORDER BY b.check_in;

-- 6. Rooms available between two dates
SELECT r.room_number, rt.type_name, rt.price_per_night
FROM rooms r
JOIN room_types rt ON rt.room_type_id = r.room_type_id
WHERE r.status = 'Available'
  AND NOT EXISTS (
      SELECT 1 FROM bookings b
      WHERE b.room_id = r.room_id
        AND b.status <> 'Cancelled'
        AND b.check_in < '2026-12-27'
        AND b.check_out > '2026-12-23'
  )
ORDER BY r.room_number;

-- 7. Guests currently staying
SELECT g.full_name, r.room_number, b.check_out
FROM bookings b
JOIN guests g ON g.guest_id = b.guest_id
JOIN rooms r ON r.room_id = b.room_id
WHERE b.status = 'Checked-in';

-- 8. Revenue by room type
SELECT rt.type_name, SUM(p.amount) AS revenue
FROM payments p
JOIN bookings b ON b.booking_id = p.booking_id
JOIN rooms r ON r.room_id = b.room_id
JOIN room_types rt ON rt.room_type_id = r.room_type_id
GROUP BY rt.type_name
ORDER BY revenue DESC;

-- 9. Monthly revenue
SELECT DATE_FORMAT(paid_on, '%Y-%m') AS payment_month, SUM(amount) AS revenue
FROM payments
GROUP BY payment_month
ORDER BY payment_month;

-- 10. Bookings with money still to be paid
SELECT b.booking_id, g.full_name,
       DATEDIFF(b.check_out, b.check_in) * b.rate_per_night AS total,
       COALESCE(SUM(p.amount), 0) AS paid,
       DATEDIFF(b.check_out, b.check_in) * b.rate_per_night
           - COALESCE(SUM(p.amount), 0) AS balance
FROM bookings b
JOIN guests g ON g.guest_id = b.guest_id
LEFT JOIN payments p ON p.booking_id = b.booking_id
WHERE b.status <> 'Cancelled'
GROUP BY b.booking_id, g.full_name
HAVING balance > 0;

-- 11. Repeat guests
SELECT g.full_name, COUNT(*) AS total_bookings
FROM guests g
JOIN bookings b ON b.guest_id = g.guest_id
GROUP BY g.guest_id, g.full_name
HAVING COUNT(*) > 1;

-- 12. Guests who have never booked
SELECT g.full_name, g.email
FROM guests g
LEFT JOIN bookings b ON b.guest_id = g.guest_id
WHERE b.booking_id IS NULL;

-- 13. Rank room types by number of bookings
SELECT rt.type_name, COUNT(b.booking_id) AS total_bookings,
       RANK() OVER (ORDER BY COUNT(b.booking_id) DESC) AS popularity_rank
FROM room_types rt
JOIN rooms r ON r.room_type_id = rt.room_type_id
LEFT JOIN bookings b ON b.room_id = r.room_id AND b.status <> 'Cancelled'
GROUP BY rt.room_type_id, rt.type_name;

-- 14. Guests who paid more than the average guest
WITH guest_spend AS (
    SELECT b.guest_id, SUM(p.amount) AS total_spent
    FROM bookings b
    JOIN payments p ON p.booking_id = b.booking_id
    GROUP BY b.guest_id
)
SELECT g.full_name, s.total_spent
FROM guest_spend s
JOIN guests g ON g.guest_id = s.guest_id
WHERE s.total_spent > (SELECT AVG(total_spent) FROM guest_spend)
ORDER BY s.total_spent DESC;

-- 15. Check that the index is used
EXPLAIN SELECT * FROM bookings
WHERE room_id = 4 AND check_in >= '2026-12-01';

-- The double-booking trigger
INSERT INTO bookings (guest_id, room_id, check_in, check_out, rate_per_night)
VALUES (2, 5, '2026-12-25', '2026-12-27', 90);