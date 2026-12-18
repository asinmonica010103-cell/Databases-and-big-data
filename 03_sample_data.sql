USE hotel_db;

INSERT INTO room_types (type_name, price_per_night, capacity) VALUES
('Single', 60, 1),
('Double', 90, 2),
('Deluxe', 130, 3),
('Suite', 220, 4);

INSERT INTO rooms (room_number, room_type_id, status) VALUES
('101', 1, 'Available'),
('102', 1, 'Available'),
('103', 1, 'Available'),
('201', 2, 'Available'),
('202', 2, 'Available'),
('203', 2, 'Available'),
('301', 3, 'Available'),
('302', 3, 'Available'),
('401', 4, 'Available'),
('402', 4, 'Maintenance');

INSERT INTO guests (full_name, email, phone, city) VALUES
('Anna Schmidt', 'anna.schmidt@example.com', '+491510000001', 'Berlin'),
('Rahul Mehta', 'rahul.mehta@example.com', '+491510000002', 'Hamburg'),
('Sara Khan', 'sara.khan@example.com', '+491510000003', 'Munich'),
('Lukas Weber', 'lukas.weber@example.com', '+491510000004', 'Cologne'),
('Maria Rossi', 'maria.rossi@example.com', '+491510000005', 'Frankfurt'),
('John Carter', 'john.carter@example.com', '+491510000006', 'Berlin'),
('Li Wei', 'li.wei@example.com', '+491510000007', 'Leipzig'),
('Fatima Noor', 'fatima.noor@example.com', '+491510000008', 'Dresden'),
('David Muller', 'david.muller@example.com', '+491510000009', 'Stuttgart'),
('Priya Sharma', 'priya.sharma@example.com', '+491510000010', 'Potsdam');

INSERT INTO bookings (guest_id, room_id, check_in, check_out, status, rate_per_night) VALUES
(1, 1, '2026-10-05', '2026-10-08', 'Checked-out', 60),
(2, 4, '2026-10-12', '2026-10-15', 'Checked-out', 90),
(3, 7, '2026-10-20', '2026-10-22', 'Checked-out', 130),
(4, 9, '2026-11-01', '2026-11-05', 'Checked-out', 220),
(5, 2, '2026-11-10', '2026-11-12', 'Cancelled', 60),
(1, 5, '2026-11-14', '2026-11-18', 'Checked-out', 90),
(6, 8, '2026-11-25', '2026-11-28', 'Checked-out', 130),
(7, 3, '2026-12-02', '2026-12-04', 'Checked-out', 60),
(2, 9, '2026-12-10', '2026-12-13', 'Checked-out', 220),
(8, 4, '2026-12-16', '2026-12-20', 'Checked-in', 90),
(9, 7, '2026-12-17', '2026-12-21', 'Checked-in', 130),
(10, 1, '2026-12-22', '2026-12-26', 'Booked', 60),
(3, 5, '2026-12-24', '2026-12-28', 'Booked', 90),
(1, 9, '2026-12-30', '2027-01-02', 'Booked', 220);

INSERT INTO payments (booking_id, amount, method, paid_on) VALUES
(1, 180, 'Card', '2026-10-08'),
(2, 270, 'Cash', '2026-10-15'),
(3, 260, 'Card', '2026-10-22'),
(4, 880, 'Bank Transfer', '2026-11-05'),
(6, 360, 'Card', '2026-11-18'),
(7, 390, 'Card', '2026-11-28'),
(8, 120, 'Cash', '2026-12-04'),
(9, 660, 'Card', '2026-12-13'),
(10, 200, 'Card', '2026-12-16'),
(11, 520, 'Card', '2026-12-17'),
(12, 100, 'Bank Transfer', '2026-12-15');