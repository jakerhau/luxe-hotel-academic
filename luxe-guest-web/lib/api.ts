// ============================================
// LUXE GUEST WEB - API Client
// ============================================

// Use proxy route in development to avoid CORS issues
// In production with backend CORS enabled, can use direct backend URL
// For server-side rendering, use full URL to backend
const isServer = typeof window === 'undefined';
const API_BASE_URL = isServer 
  ? (process.env.BACKEND_API_URL || 'http://localhost:8088/api')
  : (process.env.NEXT_PUBLIC_API_BASE_URL || '/api/proxy');

// ============================================
// API Response Types
// ============================================

export interface ApiResponse<T> {
  status: number;
  message: string;
  result: T;
}

export interface BackendHotel {
  id: number;
  name: string;
  city: string;
  timezone: string;
  currency: string;
  hotelDescription: string;
  amenities: string[];
  coverImage: string | null;
  galleryImages: string[];
  taxConfigJson: {
    vat: number;
    serviceTax: number;
  };
  pricingRange: {
    minPrice: number;
    maxPrice: number;
    currency: string;
  };
  totalRooms: number;
}

export interface BackendRoomType {
  id: number;
  code: string;
  name: string;
  capacity: number;
  description: string;
  amenities: string[];
  coverImage: string | null;
  galleryImages: string[];
  hotelId: number;
  isActive: boolean;
  pricingRange?: {
    minPrice: number;
    maxPrice: number;
    currency: string;
  };
}

export interface BackendRoomTypeDetail {
  id: number;
  code: string;
  name: string;
  capacity: number;
  description: string;
  amenities: string[];
  coverImage: string | null;
  galleryImages: string[];
  pricingRange: {
    minPrice: number;
    maxPrice: number;
    currency: string;
  };
  ratePlans: Array<{
    id: number;
    code: string;
    name: string;
    policyJson: string;
  }>;
  totalRooms: number;
  availableRooms: number;
  packages: Array<{
    id: number;
    code: string;
    name: string;
    description: string;
    pricingModel: string;
    coverImage?: string;
    price?: number;
    maxCapacity?: number;
  }>;
  hotel: {
    id: number;
    name: string;
    city: string;
    address: string;
    contactPhone: string;
    contactEmail: string;
    coverImage?: string;
    amenities?: string[];
    services?: Array<{
      id: number;
      name: string;
      description?: string;
      coverImage?: string;
      status?: string;
      price?: number;
      pricingModel?: string;
      maxCapacity?: number;
      bookingDiscount?: number;
    }>;
  };
}

export interface BackendHotelDetail {
  hotel: {
    id: number;
    name: string;
    city: string;
    address: string;
    contactPhone: string;
    contactEmail: string;
    timezone: string;
    currency: string;
    hotelDescription: string;
    amenities: string[];
    coverImage: string | null;
    galleryImages: string[];
    taxConfigJson: {
      vat: number;
      serviceTax: number;
    };
  };
  roomTypes: Array<{
    id: number;
    code: string;
    name: string;
    capacity: number;
    description: string;
    amenities: string[];
    coverImage: string | null;
    galleryImages: string[];
    pricingRange: {
      minPrice: number;
      maxPrice: number;
      currency: string;
    };
    ratePlans: Array<{
      id: number;
      code: string;
      name: string;
      policyJson: string;
    }>;
  }>;
  hotelServices: Array<{
    id: number;
    hotelId: number;
    name: string;
    description: string | null;
    coverImage: string | null;
    status: string; // AVAILABLE, FULL, DISABLED
    price: number;
    pricingModel: string; // PER_PERSON, PER_BOOKING, BUNDLE
    maxCapacity: number | null;
    bookingDiscount: number | null;
    isActive: boolean;
  }>;
}

// ============================================
// API Functions
// ============================================

/**
 * Fetch all hotels from backend
 */
export async function fetchHotels(): Promise<BackendHotel[]> {
  try {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 10000); // 10s timeout

    const response = await fetch(`${API_BASE_URL}/hotels`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      cache: 'no-store',
      signal: controller.signal,
    });

    clearTimeout(timeoutId);

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<BackendHotel[]> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to fetch hotels');
    }

    return data.result || [];
  } catch (error) {
    if (error instanceof Error) {
      if (error.name === 'AbortError') {
        throw new Error('Request timeout - Backend không phản hồi');
      }
      console.error('Error fetching hotels:', error);
    }
    throw error;
  }
}

/**
 * Fetch single hotel by ID
 */
export async function fetchHotelById(id: number): Promise<BackendHotel | null> {
  try {
    // Use proxy route for hotel by ID
    const proxyUrl = API_BASE_URL.startsWith('/') 
      ? `${API_BASE_URL}/hotels/${id}`
      : `${API_BASE_URL}/hotels/${id}`;
    
    const response = await fetch(proxyUrl, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
      },
      cache: 'no-store',
    });

    if (!response.ok) {
      if (response.status === 404) {
        return null;
      }
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<BackendHotel> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to fetch hotel');
    }

    return data.result;
  } catch (error) {
    console.error(`Error fetching hotel ${id}:`, error);
    throw error;
  }
}

/**
 * Fetch hotel detail with room types and packages
 */
export async function fetchHotelDetail(id: number): Promise<BackendHotelDetail | null> {
  try {
    const proxyUrl = API_BASE_URL.startsWith('/') 
      ? `${API_BASE_URL}/hotels/${id}/detail`
      : `${API_BASE_URL}/hotels/${id}/detail`;
    
    const response = await fetch(proxyUrl, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
      },
      cache: 'no-store',
    });

    if (!response.ok) {
      if (response.status === 404) {
        return null;
      }
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<BackendHotelDetail> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to fetch hotel detail');
    }

    return data.result;
  } catch (error) {
    console.error(`Error fetching hotel detail ${id}:`, error);
    throw error;
  }
}

/**
 * Fetch room type detail with pricing, rate plans, and packages
 */
export async function fetchRoomTypeDetail(hotelId: number, roomTypeId: number): Promise<BackendRoomTypeDetail | null> {
  try {
    const proxyUrl = API_BASE_URL.startsWith('/') 
      ? `${API_BASE_URL}/hotels/${hotelId}/room-types/${roomTypeId}/detail`
      : `${API_BASE_URL}/hotels/${hotelId}/room-types/${roomTypeId}/detail`;
    
    const response = await fetch(proxyUrl, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
      },
      cache: 'no-store',
    });

    if (!response.ok) {
      if (response.status === 404) {
        return null;
      }
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<BackendRoomTypeDetail> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to fetch room type detail');
    }

    return data.result;
  } catch (error) {
    console.error(`Error fetching room type detail (hotel: ${hotelId}, roomType: ${roomTypeId}):`, error);
    throw error;
  }
}

/**
 * Fetch all room types from all hotels
 */
export async function fetchAllRoomTypes(): Promise<BackendRoomType[]> {
  try {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 10000); // 10s timeout

    const response = await fetch(`${API_BASE_URL}/room-types`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      cache: 'no-store',
      signal: controller.signal,
    });

    clearTimeout(timeoutId);

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<BackendRoomType[]> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to fetch room types');
    }

    return data.result || [];
  } catch (error) {
    if (error instanceof Error) {
      if (error.name === 'AbortError') {
        throw new Error('Request timeout - Backend không phản hồi');
      }
      console.error('Error fetching room types:', error);
    }
    throw error;
  }
}

/**
 * Fetch featured room types (3 most recent)
 */
export async function fetchFeaturedRoomTypes(): Promise<BackendRoomType[]> {
  try {
    const controller = new AbortController();
    const timeoutId = setTimeout(() => controller.abort(), 10000); // 10s timeout

    const response = await fetch(`${API_BASE_URL}/room-types/featured`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      cache: 'no-store',
      signal: controller.signal,
    });

    clearTimeout(timeoutId);

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<BackendRoomType[]> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to fetch featured room types');
    }

    return data.result || [];
  } catch (error) {
    if (error instanceof Error) {
      if (error.name === 'AbortError') {
        throw new Error('Request timeout - Backend không phản hồi');
      }
      console.error('Error fetching featured room types:', error);
    }
    throw error;
  }
}

/**
 * Search available rooms response type
 */
export interface AvailableRoomTypeResponse {
  roomTypeId: number;
  roomTypeName: string;
  description: string;
  price: number;
  currency: string;
  capacity: number;
  amenities: string[];
  imageUrls: string[];
  ratePlan: {
    id: number;
    code: string;
    name: string;
    policyJson: string;
  };
  availableRooms: number;
  totalRooms: number;
  isAvailable: boolean;
  checkinDate: string;
  checkoutDate: string;
  nights: number;
  totalPrice: number;
}

/**
 * Search rooms by city and dates
 */
export async function searchAvailableRooms(params: {
  city: string;
  checkinDate: string;
  checkoutDate: string;
  adults: number;
  children?: number;
}): Promise<AvailableRoomTypeResponse[]> {
  try {
    // First, get hotels in the city
    const hotelsResponse = await fetch(`${API_BASE_URL}/hotels/city/${params.city}`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
      },
      cache: 'no-store',
    });

    if (!hotelsResponse.ok) {
      throw new Error(`HTTP error! status: ${hotelsResponse.status}`);
    }

    const hotelsData: ApiResponse<BackendHotel[]> = await hotelsResponse.json();
    
    if (hotelsData.status !== 200 || !hotelsData.result || hotelsData.result.length === 0) {
      return [];
    }

    // Search available rooms for each hotel
    const allRooms: AvailableRoomTypeResponse[] = [];
    
    for (const hotel of hotelsData.result) {
      try {
        const searchParams = new URLSearchParams({
          checkin_date: params.checkinDate,
          checkout_date: params.checkoutDate,
          adults: params.adults.toString(),
          children: (params.children || 0).toString(),
        });

        const roomsResponse = await fetch(
          `${API_BASE_URL}/public/hotels/${hotel.id}/availability?${searchParams}`,
          {
            method: 'GET',
            headers: {
              'Content-Type': 'application/json',
            },
            cache: 'no-store',
          }
        );

        if (roomsResponse.ok) {
          const roomsData: ApiResponse<AvailableRoomTypeResponse[]> = await roomsResponse.json();
          if (roomsData.status === 200 && roomsData.result) {
            allRooms.push(...roomsData.result);
          }
        }
      } catch (error) {
        console.error(`Error fetching rooms for hotel ${hotel.id}:`, error);
        // Continue with other hotels
      }
    }

    return allRooms;
  } catch (error) {
    console.error('Error searching available rooms:', error);
    throw error;
  }
}

/**
 * Get hotels by city
 */
export async function fetchHotelsByCity(city: string): Promise<BackendHotel[]> {
  try {
    const response = await fetch(`${API_BASE_URL}/hotels/city/${city}`, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
      },
      cache: 'no-store',
    });

    if (!response.ok) {
      throw new Error(`HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<BackendHotel[]> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to fetch hotels by city');
    }

    return data.result || [];
  } catch (error) {
    console.error(`Error fetching hotels for city ${city}:`, error);
    throw error;
  }
}
