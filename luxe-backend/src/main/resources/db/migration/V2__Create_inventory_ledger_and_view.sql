-- Create inventory_ledger table to track hold/book deltas
CREATE TABLE inventory_ledger (
    id BIGSERIAL PRIMARY KEY,
    hotel_id BIGINT NOT NULL,
    room_type_id BIGINT NOT NULL,
    hold_id BIGINT,
    date DATE NOT NULL,
    hold_delta INTEGER DEFAULT 0,
    book_delta INTEGER DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    
    FOREIGN KEY (hotel_id) REFERENCES hotels(id),
    FOREIGN KEY (room_type_id) REFERENCES room_types(id),
    FOREIGN KEY (hold_id) REFERENCES holds(id),
);

-- Create view v_room_type_availability
CREATE VIEW v_room_type_availability AS
SELECT 
    i.hotel_id,
    i.room_type_id,
    i.date,
    rt.name as room_type_name,
    rt.capacity,
    rt.amenities,
    rt.description,
    i.allotment as total_inventory,
    COALESCE(il.hold_delta, 0) as hold_delta,
    COALESCE(il.book_delta, 0) as book_delta,
    (i.allotment - COALESCE(il.hold_delta, 0) - COALESCE(il.book_delta, 0)) as available_rooms,
    r.price,
    r.rate_plan_id,
    rp.name as rate_plan_name,
    rp.code as rate_plan_code,
    res.min_los,
    res.max_los,
    res.cta,
    res.ctd,
    res.stop_sell_direct,
    res.stop_sell_ota
FROM inventory i
JOIN room_types rt ON i.room_type_id = rt.id
LEFT JOIN inventory_ledger il ON i.hotel_id = il.hotel_id 
    AND i.room_type_id = il.room_type_id 
    AND i.date = il.date
LEFT JOIN rates r ON i.hotel_id = r.hotel_id 
    AND i.room_type_id = r.room_type_id 
    AND i.date = r.date
LEFT JOIN rate_plans rp ON r.rate_plan_id = rp.id
LEFT JOIN restrictions res ON i.hotel_id = res.hotel_id 
    AND i.room_type_id = res.room_type_id 
    AND i.date = res.date
WHERE i.allotment > 0;
