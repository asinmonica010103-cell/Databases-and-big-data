# Hotel Reservation System (SQL)

A relational database for managing hotel rooms, guests, bookings and payments, built with MySQL 8 as the individual project for the Gisma University of Applied Sciences module.

## Objective

Design and implement a normalized relational database that supports the daily operations of a small hotel: storing room and guest data, creating and updating bookings, recording payments, and producing reports.

## Database Design

![ER Diagram](ERD.png)

| Table | Purpose |
|---|---|
| `room_types` | Room categories with current price and capacity |
| `rooms` | Individual rooms linked to a room type |
| `guests` | Guest contact details |
| `bookings` | Stays linking a guest to a room, with dates, status and agreed rate |
| `payments` | Payments made towards a booking |

### Design decisions

- **Normalization:** all tables are in Third Normal Form. Room type details are stored once and referenced by ID, and guest details are not repeated in bookings.
- **Agreed rate:** `bookings.rate_per_night` keeps the price agreed at booking time, so later price changes do not affect existing bookings.
- **Calculated values:** totals and balances are calculated in queries instead of being stored, so they cannot become out of date.
- **Constraints:** primary keys, foreign keys, `UNIQUE` on room number and guest email, `NOT NULL`, and `CHECK` constraints for positive prices and amounts, valid statuses, and `check_out > check_in`.
- **Indexes:** a composite index on `bookings(room_id, check_in, check_out)` for availability checks, and an index on `bookings(check_in)` for date searches.
- **Trigger:** `prevent_double_booking` rejects a booking if the room is already booked for overlapping dates.

## Repository Structure

```
.
├── 01_schema.sql           Database and table creation
├── 02_indexes_triggers.sql Indexes and double-booking trigger
├── 03_sample_data.sql      Sample data
├── 04_queries.sql          Queries used in the report
├── ERD.png                 Entity relationship diagram
└── README.md
```

## Setup

Requirements: MySQL 8.0 or later (MySQL Workbench or the command line client).

Run the files in this order:

```bash
mysql -u root -p < 01_schema.sql
mysql -u root -p < 02_indexes_triggers.sql
mysql -u root -p < 03_sample_data.sql
mysql -u root -p < 04_queries.sql
```

In MySQL Workbench, open each file and run it with the lightning bolt button, in the same order.

`01_schema.sql` drops and recreates the `hotel_db` database, so running it again resets everything.

Query 4 turns off safe update mode for the session so the delete can run, then turns it back on.

## Queries

| # | Description | Type |
|---|---|---|
| 1 | Add a new guest | INSERT |
| 2 | Book a room at the current price | INSERT ... SELECT |
| 3 | Check out a guest | UPDATE |
| 4 | Remove cancelled bookings with no payments | DELETE |
| 5 | All bookings with guest and room details | Multi-table JOIN |
| 6 | Rooms available between two dates | NOT EXISTS |
| 7 | Guests currently staying | JOIN with filter |
| 8 | Revenue by room type | Aggregation |
| 9 | Monthly revenue | Aggregation |
| 10 | Bookings with money still to be paid | LEFT JOIN, HAVING |
| 11 | Repeat guests | GROUP BY, HAVING |
| 12 | Guests who have never booked | LEFT JOIN, IS NULL |
| 13 | Rank room types by number of bookings | Window function |
| 14 | Guests who paid more than the average | CTE, subquery |
| 15 | Check that the index is used | EXPLAIN |

## Testing the Double Booking Trigger

Room 202 is already booked from 24 to 28 December 2026, so this insert should fail with the error "Room is already booked for these dates":

```sql
INSERT INTO bookings (guest_id, room_id, check_in, check_out, rate_per_night)
VALUES (2, 5, '2026-12-25', '2026-12-27', 90);
```

## Future Improvements

- Staff and housekeeping tables
- Room amenities and seasonal pricing
- A view for daily occupancy
- Stored procedures for booking and cancellation
