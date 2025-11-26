// ============================================
// LUXE GUEST WEB - Booking API Client
// ============================================

const isServer = typeof window === 'undefined';
const API_BASE_URL = isServer 
  ? (process.env.BACKEND_API_URL || 'http://localhost:8088/api')
  : (process.env.NEXT_PUBLIC_API_BASE_URL || '/api/proxy');

// ============================================
// Booking Types
// ============================================

export interface Room {
  id: number;
  name: string;
  capacity: number;
  pricePerNight: number;
  coverImage?: string;
  amenities?: string[];
}

export interface Hotel {
  id: number;
  name: string;
  address: string;
  city: string;
  contactPhone: string;
  contactEmail: string;
}

export interface Guest {
  id: number;
  fullName: string;
  role: string;
  note?: string;
}

export interface FolioLine {
  id: number;
  description: string;
  date: string;
  quantity: number;
  unitPrice: number;
  amount: number;
  lineType: 'CHARGE' | 'PAYMENT' | 'DISCOUNT' | 'TAX';
}

export interface Service {
  id: number;
  name: string;
  description: string;
  price: number;
  category: string;
  coverImage?: string;
}

export interface BookingDetails {
  id: number;
  bookingCode: string;
  checkInDate: string;
  checkOutDate: string;
  numberOfNights: number;
  totalAmount: number;
  status: 'PENDING' | 'CONFIRMED' | 'RESERVED' | 'IN_HOUSE' | 'CHECKED_OUT' | 'CANCELLED';
  room: Room;
  hotel: Hotel;
  guests: Guest[];
  folioLines: FolioLine[];
  service?: Service;
  assignedRoomNumber?: string;
  createdAt: string;
  updatedAt: string;
}

export interface ApiResponse<T> {
  status: number;
  message: string;
  result: T;
}

// ============================================
// API Functions
// ============================================

export async function getBookingDetails(bookingCode: string): Promise<BookingDetails> {
  try {
    const response = await fetch(
      `${API_BASE_URL}/public/bookings/${encodeURIComponent(bookingCode)}/details`,
      {
        method: 'GET',
        headers: {
          'Content-Type': 'application/json',
        },
        credentials: 'include',
      }
    );

    if (!response.ok) {
      if (response.status === 404) {
        throw new Error('Không tìm thấy thông tin đặt phòng');
      }
      throw new Error('Lỗi khi tải dữ liệu đặt phòng');
    }

    const data: ApiResponse<BookingDetails> = await response.json();
    
    if (data.status !== 200) {
      throw new Error(data.message || 'Lỗi không xác định');
    }

    return data.result;
  } catch (error) {
    if (error instanceof Error) {
      throw error;
    }
    throw new Error('Lỗi kết nối đến server');
  }
}

export async function downloadBookingInvoice(bookingCode: string): Promise<Blob> {
  try {
    const response = await fetch(
      `${API_BASE_URL}/public/bookings/${encodeURIComponent(bookingCode)}/invoice`,
      {
        method: 'GET',
        headers: {
          'Content-Type': 'application/pdf',
        },
        credentials: 'include',
      }
    );

    if (!response.ok) {
      throw new Error('Lỗi khi tải hóa đơn');
    }

    return await response.blob();
  } catch (error) {
    if (error instanceof Error) {
      throw error;
    }
    throw new Error('Lỗi kết nối đến server');
  }
}
