// ============================================
// LUXE GUEST WEB - Hotel Data Transformers
// Transform backend hotel data to frontend format
// ============================================

import type { Hotel, Facility } from '@/types';
import type { BackendHotel } from './api';
import { HOTEL_FACILITIES } from './mockData';

/**
 * Generate slug from hotel name
 */
function generateSlug(name: string): string {
  return name
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, '-')
    .replace(/^-+|-+$/g, '');
}

/**
 * Generate short name from full hotel name
 * E.g., "Luxe Hà Nội Di Sản" -> "Hà Nội"
 */
function generateShortName(name: string, city: string): string {
  // Try to extract city name from hotel name
  const cityPattern = new RegExp(city, 'i');
  if (cityPattern.test(name)) {
    return city;
  }
  
  // Fallback: extract last meaningful word(s)
  const words = name.split(/\s+/);
  if (words.length > 1) {
    return words.slice(1).join(' ');
  }
  return city;
}

/**
 * Convert backend hotel to frontend Hotel format
 */
export function transformBackendHotel(backendHotel: BackendHotel): Hotel {
  const slug = generateSlug(backendHotel.name);
  const shortName = generateShortName(backendHotel.name, backendHotel.city);
  
  // Transform amenities array to Facility[] format
  const facilities: Facility[] = backendHotel.amenities.map((amenity, index) => ({
    id: `hotel-${backendHotel.id}-facility-${index}`,
    name: amenity,
    icon: getIconForAmenity(amenity),
  }));

  // Merge with default hotel facilities if needed
  const allFacilities = [...facilities, ...HOTEL_FACILITIES.slice(0, 5)];

  // Prepare images
  const coverImage = backendHotel.coverImage || '/images/hotels/default-cover.jpg';
  const galleryImages = backendHotel.galleryImages.length > 0 
    ? backendHotel.galleryImages 
    : [coverImage];

  return {
    id: backendHotel.id.toString(),
    slug,
    name: backendHotel.name,
    shortName,
    description: backendHotel.hotelDescription || `${backendHotel.name} - Khách sạn cao cấp tại ${backendHotel.city}`,
    longDescription: backendHotel.hotelDescription || 
      `Trải nghiệm sự sang trọng tại ${backendHotel.name}, một khách sạn cao cấp nằm ở trung tâm ${backendHotel.city}. Với các tiện ích hiện đại và dịch vụ chuyên nghiệp, chúng tôi cam kết mang đến cho bạn trải nghiệm nghỉ dưỡng đáng nhớ nhất.`,
    location: {
      city: backendHotel.city,
      country: 'Vietnam',
      address: `${backendHotel.city}, Vietnam`, // Backend doesn't provide address, using city as fallback
      coordinates: {
        lat: 0, // Default, should be fetched from backend or geocoding
        lng: 0,
      },
    },
    contact: {
      phone: '+84 XX XXXX XXXX', // Default, backend doesn't provide
      email: `contact@${slug}.luxehotels.vn`,
      website: `www.luxehotels.vn/${slug}`,
    },
    rating: 4.5, // Default, backend doesn't provide
    reviews: 0, // Default, backend doesn't provide
    priceRange: {
      min: backendHotel.pricingRange.minPrice,
      max: backendHotel.pricingRange.maxPrice,
      currency: backendHotel.pricingRange.currency,
    },
    images: {
      hero: coverImage,
      gallery: galleryImages,
      thumbnail: galleryImages[0] || coverImage,
    },
    facilities: allFacilities,
    services: [], // Default, backend doesn't provide hotel services
    amenities: backendHotel.amenities,
    roomCount: backendHotel.totalRooms,
    established: undefined,
    checkInTime: '14:00', // Default
    checkOutTime: '12:00', // Default
    cancellationPolicy: 'Hủy miễn phí đến 48 giờ trước khi nhận phòng',
    featured: false, // Default
    status: 'active',
  };
}

/**
 * Get icon name for amenity
 */
function getIconForAmenity(amenity: string): string {
  const amenityLower = amenity.toLowerCase();
  
  // Map common amenities to Material-UI icons
  const iconMap: Record<string, string> = {
    'wifi': 'wifi',
    'free wifi': 'wifi',
    'swimming pool': 'pool',
    'pool': 'pool',
    'gym': 'fitness_center',
    'fitness': 'fitness_center',
    'spa': 'spa',
    'restaurant': 'restaurant',
    'parking': 'local_parking',
    'beach': 'beach_access',
    'private beach': 'beach_access',
    'bar': 'local_bar',
    'room service': 'room_service',
    'laundry': 'local_laundry_service',
    'business': 'business_center',
    'meeting': 'meeting_room',
    'airport': 'airport_shuttle',
    'shuttle': 'airport_shuttle',
  };

  for (const [key, icon] of Object.entries(iconMap)) {
    if (amenityLower.includes(key)) {
      return icon;
    }
  }

  return 'hotel'; // Default icon
}

/**
 * Transform multiple backend hotels
 */
export function transformBackendHotels(backendHotels: BackendHotel[]): Hotel[] {
  return backendHotels.map(transformBackendHotel);
}

