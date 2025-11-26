// ============================================
// LUXE GUEST WEB - Hotel Helper Functions
// ============================================

import { HOTELS, ROOMS } from './mockData';
import type { Hotel, Room } from '@/types';

// ============================================
// HOTEL QUERIES
// ============================================

/**
 * Get all active hotels
 */
export function getAllHotels(): Hotel[] {
  return HOTELS.filter((hotel) => hotel.status === 'active');
}

/**
 * Get featured hotels for homepage
 */
export function getFeaturedHotels(): Hotel[] {
  return HOTELS.filter((hotel) => hotel.featured && hotel.status === 'active');
}

/**
 * Get hotel by ID
 */
export function getHotelById(id: string): Hotel | undefined {
  return HOTELS.find((hotel) => hotel.id === id);
}

/**
 * Get hotel by slug
 */
export function getHotelBySlug(slug: string): Hotel | undefined {
  return HOTELS.find((hotel) => hotel.slug === slug);
}

/**
 * Get hotels by city
 */
export function getHotelsByCity(city: string): Hotel[] {
  return HOTELS.filter(
    (hotel) =>
      hotel.location.city.toLowerCase() === city.toLowerCase() &&
      hotel.status === 'active'
  );
}

/**
 * Get all unique cities where hotels are located
 */
export function getAllCities(): string[] {
  const cities = HOTELS.map((hotel) => hotel.location.city);
  return Array.from(new Set(cities)).sort();
}

/**
 * Filter hotels by price range
 */
export function filterHotelsByPrice(
  minPrice: number,
  maxPrice: number
): Hotel[] {
  return HOTELS.filter(
    (hotel) =>
      hotel.priceRange.min >= minPrice &&
      hotel.priceRange.max <= maxPrice &&
      hotel.status === 'active'
  );
}

/**
 * Sort hotels by various criteria
 */
export function sortHotels(
  hotels: Hotel[],
  sortBy: 'price-low' | 'price-high' | 'name'
): Hotel[] {
  const sorted = [...hotels];

  switch (sortBy) {
    case 'price-low':
      return sorted.sort((a, b) => a.priceRange.min - b.priceRange.min);
    case 'price-high':
      return sorted.sort((a, b) => b.priceRange.max - a.priceRange.max);
    case 'name':
      return sorted.sort((a, b) => a.name.localeCompare(b.name));
    default:
      return sorted;
  }
}

// ============================================
// ROOM QUERIES
// ============================================

/**
 * Get all rooms for a specific hotel
 */
export function getRoomsByHotelId(hotelId: string): Room[] {
  return ROOMS.filter((room) => room.hotelId === hotelId);
}

/**
 * Get all rooms across all hotels
 */
export function getAllRooms(): Room[] {
  return ROOMS;
}

/**
 * Get room by ID
 */
export function getRoomById(id: string): Room | undefined {
  return ROOMS.find((room) => room.id === id);
}

/**
 * Get available rooms (with stock > 0)
 */
export function getAvailableRooms(): Room[] {
  return ROOMS.filter((room) => room.availableRooms > 0);
}

/**
 * Get available rooms for a specific hotel
 */
export function getAvailableRoomsByHotelId(hotelId: string): Room[] {
  return ROOMS.filter(
    (room) => room.hotelId === hotelId && room.availableRooms > 0
  );
}

/**
 * Filter rooms by price range
 */
export function filterRoomsByPrice(minPrice: number, maxPrice: number): Room[] {
  return ROOMS.filter((room) => room.price >= minPrice && room.price <= maxPrice);
}

/**
 * Filter rooms by guest capacity
 */
export function filterRoomsByGuests(guests: number): Room[] {
  return ROOMS.filter((room) => room.maxGuests >= guests);
}

/**
 * Filter rooms by hotel city
 */
export function filterRoomsByCity(city: string): Room[] {
  const hotelsInCity = getHotelsByCity(city);
  const hotelIds = hotelsInCity.map((hotel) => hotel.id);
  return ROOMS.filter((room) => hotelIds.includes(room.hotelId));
}

/**
 * Search rooms by name or type
 */
export function searchRooms(query: string): Room[] {
  const lowerQuery = query.toLowerCase();
  return ROOMS.filter(
    (room) =>
      room.name.toLowerCase().includes(lowerQuery) ||
      room.type.toLowerCase().includes(lowerQuery) ||
      room.description.toLowerCase().includes(lowerQuery)
  );
}

/**
 * Sort rooms by various criteria
 */
export function sortRooms(
  rooms: Room[],
  sortBy: 'price-low' | 'price-high' | 'rating' | 'name'
): Room[] {
  const sorted = [...rooms];

  switch (sortBy) {
    case 'price-low':
      return sorted.sort((a, b) => a.price - b.price);
    case 'price-high':
      return sorted.sort((a, b) => b.price - a.price);
    case 'rating':
      return sorted.sort((a, b) => b.rating - a.rating);
    case 'name':
      return sorted.sort((a, b) => a.name.localeCompare(b.name));
    default:
      return sorted;
  }
}

/**
 * Get hotel info for a room
 */
export function getHotelForRoom(room: Room): Hotel | undefined {
  return getHotelById(room.hotelId);
}

// ============================================
// COMBINED QUERIES
// ============================================

/**
 * Get rooms with hotel information
 */
export function getRoomsWithHotelInfo(): Array<Room & { hotel: Hotel }> {
  return ROOMS.map((room) => {
    const hotel = getHotelById(room.hotelId);
    if (!hotel) {
      throw new Error(`Hotel not found for room ${room.id}`);
    }
    return { ...room, hotel };
  });
}

/**
 * Search across hotels and rooms
 */
export function globalSearch(query: string): {
  hotels: Hotel[];
  rooms: Room[];
} {
  const lowerQuery = query.toLowerCase();

  const hotels = HOTELS.filter(
    (hotel) =>
      hotel.name.toLowerCase().includes(lowerQuery) ||
      hotel.description.toLowerCase().includes(lowerQuery) ||
      hotel.location.city.toLowerCase().includes(lowerQuery)
  );

  const rooms = searchRooms(query);

  return { hotels, rooms };
}

/**
 * Get statistics for dashboard
 */
export function getHotelChainStats() {
  return {
    totalHotels: HOTELS.length,
    activeHotels: HOTELS.filter((h) => h.status === 'active').length,
    totalRooms: ROOMS.length,
    availableRooms: ROOMS.filter((r) => r.availableRooms > 0).length,
    cities: getAllCities(),
    averageRating:
      HOTELS.reduce((sum, h) => sum + h.rating, 0) / HOTELS.length,
    totalReviews: HOTELS.reduce((sum, h) => sum + h.reviews, 0),
  };
}
