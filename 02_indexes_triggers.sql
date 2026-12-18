USE hotel_db;

-- speeds up room availability checks
CREATE INDEX idx_bookings_room_dates ON bookings(room_id, check_in, check_out);

-- speeds up searching bookings by arrival date
CREATE INDEX idx_bookings_check_in ON bookings(check_in);

-- stop the same room being booked twice for overlapping dates
DELIMITER $$

CREATE TRIGGER prevent_double_booking
BEFORE INSERT ON bookings
FOR EACH ROW
BEGIN
    IF NEW.status <> 'Cancelled' AND EXISTS (
        SELECT 1 FROM bookings
        WHERE room_id = NEW.room_id
          AND status <> 'Cancelled'
          AND NEW.check_in < check_out
          AND NEW.check_out > check_in
    ) THEN
        SIGNAL SQLSTATE '45000'
        SET MESSAGE_TEXT = 'Room is already booked for these dates';
    END IF;
END$$

DELIMITER ;