-- Add total_rooms column to room_types table
-- This allows auto-creation of inventory with proper allotment

ALTER TABLE room_types
ADD COLUMN total_rooms INTEGER NOT NULL DEFAULT 10;
