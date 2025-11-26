// ============================================
// LUXE GUEST WEB - Booking API
// ============================================
// API client for booking operations

const isServer = typeof window === 'undefined';
const API_BASE_URL = isServer 
  ? (process.env.BACKEND_API_URL || 'http://localhost:8088/api')
  : (process.env.NEXT_PUBLIC_API_BASE_URL || '/api/proxy');

// ============================================
// Types
// ============================================

export interface GuestInfo {
  firstName: string;
  lastName: string;
  email: string;
  phone: string;
  city: string;
  country: string;
  notes?: string;
}

export interface BookingRequest {
  holdId: number;
  guest: GuestInfo;
}

export interface BookingResponse {
  id: number;
  code: string;
  hotelName: string;
  hotelContactPhone: string;
  hotelContactEmail: string;
  roomTypeName: string;
  ratePlanName: string;
  packageName: string | null;
  qty: number;
  state: string;
  currency: string;
  totalPrice: number;
  checkinDate: string;
  checkoutDate: string;
  service?: {
    id: number;
    name: string;
    description: string;
    coverImage: string;
    price: number;
    category: string;
  };
}

export interface BookingListItem {
  id: number;
  bookingCode: string;
  status: string;
  roomTypeName: string;
  roomTypeCode: string;
  hotelName: string;
  checkInDate: string;
  checkOutDate: string;
  numberOfNights: number;
  numberOfGuests: number;
  totalAmount: number;
  paymentStatus: string;
  createdAt: string;
}

export interface BookingDetails {
  id: number;
  bookingCode: string;
  status: string;
  checkInDate: string;
  checkOutDate: string;
  numberOfNights: number;
  totalAmount: number;
  currency: string;
  createdAt: string;
  room: {
    id: number;
    name: string;
    code: string;
    capacity: number;
    pricePerNight: number;
    coverImage: string;
    amenities: string[];
  } | null;
  hotel: {
    id: number;
    name: string;
    address: string;
    city: string;
    contactPhone: string;
    contactEmail: string;
  } | null;
  guests: Array<{
    id: number;
    fullName: string;
    role: string;
    note: string;
  }>;
  folioLines: Array<{
    id: number;
    lineType: string;
    date: string;
    description: string;
    quantity: number;
    unitPrice: number;
    amount: number;
  }>;
  assignedRoomNumber: string | null;
  service: {
    id: number;
    name: string;
    description: string;
    price: number;
    category: string;
    coverImage: string;
  } | null;
}

export interface ApiResponse<T> {
  status: number;
  message: string;
  result: T;
}

// ============================================
// API Functions
// ============================================

/**
 * Create booking from hold
 * Tạo booking từ hold sau khi thanh toán thành công
 */
export async function createBooking(
  request: BookingRequest
): Promise<BookingResponse> {
  try {
    const url = `${API_BASE_URL}/public/bookings`;
    
    const response = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
      body: JSON.stringify(request),
    });

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}));
      throw new Error(errorData.message || `HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<BookingResponse> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to create booking');
    }

    return data.result;
  } catch (error) {
    console.error('Error creating booking:', error);
    throw error;
  }
}

/**
 * Get booking by code
 * Lấy thông tin booking theo mã
 */
export async function getBookingByCode(
  bookingCode: string
): Promise<BookingResponse> {
  try {
    const url = `${API_BASE_URL}/public/bookings/${bookingCode}`;
    
    const response = await fetch(url, {
      method: 'GET',
      headers: {
        'Content-Type': 'application/json',
      },
    });

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}));
      throw new Error(errorData.message || `HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<BookingResponse> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to get booking');
    }

    return data.result;
  } catch (error) {
    console.error('Error getting booking:', error);
    throw error;
  }
}

/**
 * Format booking dates for display
 */
export function formatBookingDates(booking: BookingResponse): {
  checkIn: string;
  checkOut: string;
  nights: number;
} {
  const checkIn = new Date(booking.checkinDate);
  const checkOut = new Date(booking.checkoutDate);
  
  const nights = Math.ceil(
    (checkOut.getTime() - checkIn.getTime()) / (1000 * 60 * 60 * 24)
  );

  const formatDate = (date: Date) => {
    return date.toLocaleDateString('vi-VN', {
      day: '2-digit',
      month: '2-digit',
      year: 'numeric',
    });
  };

  return {
    checkIn: formatDate(checkIn),
    checkOut: formatDate(checkOut),
    nights,
  };
}

/**
 * Format price for display
 */
export function formatPrice(price: number, currency: string = 'VND'): string {
  return new Intl.NumberFormat('vi-VN', {
    style: 'currency',
    currency: currency,
  }).format(price);
}

/**
 * Get bookings by user ID
 */
export async function getBookingsByUserId(userId: number): Promise<BookingListItem[]> {
  try {
    const response = await fetch(`${API_BASE_URL}/public/bookings/user/${userId}`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      cache: 'no-store',
    });

    if (!response.ok) {
      const error = await response.json().catch(() => ({ message: 'Không thể tải danh sách booking' }));
      throw new Error(error.message || 'Không thể tải danh sách booking');
    }

    const data: ApiResponse<BookingListItem[]> = await response.json();
    return data.result;
  } catch (err: any) {
    console.error('[Get Bookings Error]', err);
    throw new Error(err.message || 'Không thể tải danh sách booking');
  }
}

/**
 * Get detailed booking information by booking code
 */
export async function getBookingDetails(bookingCode: string): Promise<BookingDetails> {
  try {
    const response = await fetch(`${API_BASE_URL}/public/bookings/${bookingCode}/details`, {
      method: 'GET',
      headers: { 
        'Content-Type': 'application/json',
        'Accept': 'application/json',
      },
      cache: 'no-store',
    });

    if (!response.ok) {
      const error = await response.json().catch(() => ({ message: 'Không thể tải thông tin booking' }));
      throw new Error(error.message || 'Không thể tải thông tin booking');
    }

    const data: ApiResponse<BookingDetails> = await response.json();
    return data.result;
  } catch (err: any) {
    console.error('[Get Booking Details Error]', err);
    throw new Error(err.message || 'Không thể tải thông tin booking');
  }
}
