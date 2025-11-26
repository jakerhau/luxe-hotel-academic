-- Migration: Replace Package system with HotelService
-- Drop old package tables and create new hotel_services table
-- Update foreign keys in bookings, holds, and service_tickets

-- Step 1: Drop old package-related tables
DROP TABLE IF EXISTS package_items CASCADE;
DROP TABLE IF EXISTS packages CASCADE;

-- Step 2: Create hotel_services table
CREATE TABLE hotel_services (
    id BIGSERIAL PRIMARY KEY,
    hotel_id BIGINT NOT NULL REFERENCES hotels(id) ON DELETE CASCADE,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    cover_image VARCHAR(500),
    status VARCHAR(20) NOT NULL DEFAULT 'AVAILABLE' CHECK (status IN ('AVAILABLE', 'FULL', 'DISABLED')),
    price NUMERIC(14, 2) NOT NULL DEFAULT 0.00,
    pricing_model VARCHAR(20) NOT NULL DEFAULT 'PER_PERSON' CHECK (pricing_model IN ('PER_PERSON', 'PER_BOOKING', 'BUNDLE')),
    max_capacity INTEGER,
    booking_discount NUMERIC(5, 2) DEFAULT 0.00 CHECK (booking_discount >= 0 AND booking_discount <= 100),
    is_active BOOLEAN NOT NULL DEFAULT TRUE
);

CREATE INDEX idx_hotel_services_hotel_id ON hotel_services(hotel_id);
CREATE INDEX idx_hotel_services_status ON hotel_services(status);
CREATE INDEX idx_hotel_services_is_active ON hotel_services(is_active);

-- Step 3: Update bookings table - rename package_id to hotel_service_id
ALTER TABLE bookings DROP COLUMN IF EXISTS package_id CASCADE;
ALTER TABLE bookings ADD COLUMN IF NOT EXISTS hotel_service_id BIGINT REFERENCES hotel_services(id) ON DELETE SET NULL;

-- Step 4: Update holds table - rename package_id to hotel_service_id
ALTER TABLE holds DROP COLUMN IF EXISTS package_id CASCADE;
ALTER TABLE holds ADD COLUMN IF NOT EXISTS hotel_service_id BIGINT REFERENCES hotel_services(id) ON DELETE SET NULL;

-- Step 5: Update service_tickets table - replace item_type with hotel_service_id
ALTER TABLE service_tickets DROP COLUMN IF EXISTS item_type CASCADE;
ALTER TABLE service_tickets ADD COLUMN IF NOT EXISTS hotel_service_id BIGINT NOT NULL REFERENCES hotel_services(id) ON DELETE CASCADE;

CREATE INDEX idx_service_tickets_hotel_service ON service_tickets(hotel_service_id);

-- Comments
COMMENT ON TABLE hotel_services IS 'Hotel services (spa, buffet, tours, etc.) available for booking';
COMMENT ON COLUMN hotel_services.status IS 'Service availability: AVAILABLE, FULL, DISABLED';
COMMENT ON COLUMN hotel_services.pricing_model IS 'How the service is priced: PER_PERSON, PER_BOOKING, BUNDLE';
COMMENT ON COLUMN hotel_services.booking_discount IS 'Discount percentage (0-100) when booked with room';
COMMENT ON COLUMN hotel_services.is_active IS 'Soft delete flag';
