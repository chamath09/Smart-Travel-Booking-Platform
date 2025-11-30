-- ============================================
-- Smart Travel Booking Platform
-- PostgreSQL Database Creation Script
-- ============================================

-- Connect to PostgreSQL as postgres user
-- Username: postgres
-- Password: 1234

-- ============================================
-- Create Databases for Each Microservice
-- ============================================

-- User Service Database
CREATE DATABASE user_service_db
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    CONNECTION LIMIT = -1;

COMMENT ON DATABASE user_service_db IS 'Database for User Service - Manages user accounts and profiles';

-- Flight Service Database
CREATE DATABASE flight_service_db
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    CONNECTION LIMIT = -1;

COMMENT ON DATABASE flight_service_db IS 'Database for Flight Service - Manages flight information and availability';

-- Hotel Service Database
CREATE DATABASE hotel_service_db
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    CONNECTION LIMIT = -1;

COMMENT ON DATABASE hotel_service_db IS 'Database for Hotel Service - Manages hotel information and room availability';

-- Booking Service Database
CREATE DATABASE booking_service_db
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    CONNECTION LIMIT = -1;

COMMENT ON DATABASE booking_service_db IS 'Database for Booking Service - Manages travel bookings and reservations';

-- Payment Service Database
CREATE DATABASE payment_service_db
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    CONNECTION LIMIT = -1;

COMMENT ON DATABASE payment_service_db IS 'Database for Payment Service - Manages payment transactions and refunds';

-- Notification Service Database
CREATE DATABASE notification_service_db
    WITH
    OWNER = postgres
    ENCODING = 'UTF8'
    CONNECTION LIMIT = -1;

COMMENT ON DATABASE notification_service_db IS 'Database for Notification Service - Manages user notifications';

-- ============================================
-- Verify Database Creation
-- ============================================

-- List all databases
SELECT datname, pg_encoding_to_char(encoding) AS encoding, datcollate, datctype
FROM pg_database
WHERE datname LIKE '%service_db'
ORDER BY datname;

-- ============================================
-- Connection Information
-- ============================================

/*
User Service:
  jdbc:postgresql://localhost:5432/user_service_db

Flight Service:
  jdbc:postgresql://localhost:5432/flight_service_db

Hotel Service:
  jdbc:postgresql://localhost:5432/hotel_service_db

Booking Service:
  jdbc:postgresql://localhost:5432/booking_service_db

Payment Service:
  jdbc:postgresql://localhost:5432/payment_service_db

Notification Service:
  jdbc:postgresql://localhost:5432/notification_service_db

All databases use:
  Username: postgres
  Password: 1234
*/

-- ============================================
-- Optional: Drop Databases (Use with caution!)
-- ============================================

/*
-- Uncomment these lines if you need to drop and recreate databases

DROP DATABASE IF EXISTS user_service_db;
DROP DATABASE IF EXISTS flight_service_db;
DROP DATABASE IF EXISTS hotel_service_db;
DROP DATABASE IF EXISTS booking_service_db;
DROP DATABASE IF EXISTS payment_service_db;
DROP DATABASE IF EXISTS notification_service_db;
*/

