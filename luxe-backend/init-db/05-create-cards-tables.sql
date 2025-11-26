-- Create cards table for magnetic card management
CREATE TABLE IF NOT EXISTS cards (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hotel_id BIGINT NOT NULL,
    card_code VARCHAR(255) NOT NULL,
    entry_code VARCHAR(255),
    expired DATETIME,
    state VARCHAR(50) NOT NULL DEFAULT 'INACTIVE',
    created_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    updated_at DATETIME,
    note TEXT,
    CONSTRAINT fk_cards_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE,
    CONSTRAINT uk_hotel_card_code UNIQUE (hotel_id, card_code)
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create card_assignments table for tracking card-booking relationships
CREATE TABLE IF NOT EXISTS card_assignments (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hotel_id BIGINT NOT NULL,
    card_id BIGINT NOT NULL,
    booking_id BIGINT,
    room_id BIGINT,
    customer_id BIGINT,
    assigned_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    expires_at DATETIME,
    returned_at DATETIME,
    state VARCHAR(50) NOT NULL DEFAULT 'ASSIGNED',
    note TEXT,
    CONSTRAINT fk_card_assignments_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE,
    CONSTRAINT fk_card_assignments_card FOREIGN KEY (card_id) REFERENCES cards(id) ON DELETE CASCADE,
    CONSTRAINT fk_card_assignments_booking FOREIGN KEY (booking_id) REFERENCES bookings(id) ON DELETE SET NULL,
    CONSTRAINT fk_card_assignments_room FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE SET NULL,
    CONSTRAINT fk_card_assignments_customer FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Create card_usage_logs table for audit trail
CREATE TABLE IF NOT EXISTS card_usage_logs (
    id BIGINT AUTO_INCREMENT PRIMARY KEY,
    hotel_id BIGINT NOT NULL,
    card_id BIGINT NOT NULL,
    room_id BIGINT,
    used_at DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    action VARCHAR(50) NOT NULL,
    success BOOLEAN NOT NULL DEFAULT TRUE,
    note TEXT,
    CONSTRAINT fk_card_usage_logs_hotel FOREIGN KEY (hotel_id) REFERENCES hotels(id) ON DELETE CASCADE,
    CONSTRAINT fk_card_usage_logs_card FOREIGN KEY (card_id) REFERENCES cards(id) ON DELETE CASCADE,
    CONSTRAINT fk_card_usage_logs_room FOREIGN KEY (room_id) REFERENCES rooms(id) ON DELETE SET NULL
) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;

-- Add indexes for better performance
CREATE INDEX idx_cards_state ON cards(state);
CREATE INDEX idx_cards_hotel_id ON cards(hotel_id);
CREATE INDEX idx_card_assignments_booking_id ON card_assignments(booking_id);
CREATE INDEX idx_card_assignments_card_id ON card_assignments(card_id);
CREATE INDEX idx_card_assignments_state ON card_assignments(state);
CREATE INDEX idx_card_usage_logs_card_id ON card_usage_logs(card_id);
CREATE INDEX idx_card_usage_logs_used_at ON card_usage_logs(used_at);
