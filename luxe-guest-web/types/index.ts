// ============================================
// LUXE GUEST WEB - TypeScript Types
// ============================================

export interface Room {
  id: string;
  hotelId: string; // Reference to which hotel this room belongs to
  name: string;
  type: string;
  description: string;
  price: number;
  images: string[];
  facilities: Facility[];
  availableRooms: number;
  maxGuests: number;
  size: number; // in square meters
  bedType: string;
  rating: number;
  reviews: number;
}

export interface Facility {
  id: string;
  name: string;
  icon: string;
}

export interface Service {
  id: string;
  name: string;
  description: string;
  price: number;
  currency: string;
  image: string;
  operatingHours: string; // Changed from object to string
  category: 'Ẩm thực' | 'Sức khỏe' | 'Giải trí' | 'Kinh doanh' | 'Vận chuyển';
  icon: string;
}

export interface CartItem {
  room: Room;
  quantity: number;
  checkIn: Date;
  checkOut: Date;
  nights: number;
  addons: Addon[];
  services: Service[]; // Added services
  hotelId: number; // Backend hotel ID for API calls
}

export interface Addon {
  id: string;
  name: string;
  description: string;
  price: number;
  icon: string;
  selected?: boolean;
}

export interface Discount {
  code: string;
  percentage: number;
  amount?: number;
}

export interface BookingDetails {
  guestInfo: GuestInfo;
  paymentMethod: 'reserve' | 'full';
  totalAmount: number;
  discountApplied?: Discount;
}

export interface GuestInfo {
  firstName: string;
  lastName: string;
  email: string;
  phone: string;
  specialRequests?: string;
}

export interface HotelInfo {
  name: string;
  description: string;
  address: string;
  phone: string;
  email: string;
  rating: number;
  reviews: number;
  images: string[];
  facilities: Facility[];
}

// ============================================
// HOTEL CHAIN TYPES
// ============================================

export interface Hotel {
  id: string;
  slug: string; // URL-friendly identifier (e.g., "luxe-hanoi")
  name: string;
  shortName: string; // E.g., "Hanoi" from "Luxe Hanoi"
  description: string;
  longDescription: string;
  location: {
    city: string;
    country: string;
    address: string;
    coordinates: {
      lat: number;
      lng: number;
    };
  };
  contact: {
    phone: string;
    email: string;
    website?: string;
  };
  rating: number;
  reviews: number;
  priceRange: {
    min: number;
    max: number;
    currency: string;
  };
  images: {
    hero: string;
    gallery: string[];
    thumbnail: string;
  };
  facilities: Facility[];
  services: Service[]; // Hotel services with pricing and operating hours
  amenities: string[]; // Special features: "Beach Access", "Mountain View", etc.
  roomCount: number; // Total number of rooms
  established?: string; // Year established
  checkInTime: string; // E.g., "14:00"
  checkOutTime: string; // E.g., "12:00"
  cancellationPolicy: string;
  featured: boolean; // Show on homepage
  status: 'active' | 'coming-soon' | 'maintenance';
}

export interface HotelChain {
  name: string;
  tagline: string;
  description: string;
  logo: string;
  founded: string;
  headquarters: string;
  totalHotels: number;
  totalRooms: number;
  countries: string[];
  website: string;
  socialMedia: {
    facebook?: string;
    instagram?: string;
    twitter?: string;
  };
}

