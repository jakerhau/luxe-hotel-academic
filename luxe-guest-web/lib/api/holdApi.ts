// ============================================
// LUXE GUEST WEB - Hold API
// ============================================
// API client for room hold operations

const isServer = typeof window === 'undefined';
const API_BASE_URL = isServer 
  ? (process.env.BACKEND_API_URL || 'http://localhost:8088/api')
  : (process.env.NEXT_PUBLIC_API_BASE_URL || '/api/proxy');

// ============================================
// Types
// ============================================

export interface HoldRequest {
  roomTypeId: number;
  ratePlanId: number;
  checkinDate: string; // YYYY-MM-DD
  checkoutDate: string; // YYYY-MM-DD
  qty: number;
  packageId?: number;
}

export interface HoldResponse {
  holdId: number;
  token: string;
  roomTypeName: string;
  ratePlanName: string;
  checkinDate: string;
  checkoutDate: string;
  packageName: string | null;
  qty: number;
  expiresAt: string;
  hotelId: number;
  hotelName: string;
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
 * Create a room hold
 * Tạm thời giữ phòng cho 15 phút
 */
export async function createHold(
  hotelId: number,
  request: HoldRequest
): Promise<HoldResponse> {
  try {
    const url = `${API_BASE_URL}/public/hotels/${hotelId}/hold`;
    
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

    const data: ApiResponse<HoldResponse> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to create hold');
    }

    return data.result;
  } catch (error) {
    console.error('Error creating hold:', error);
    throw error;
  }
}

/**
 * Get hold by token
 * Lấy thông tin hold theo token
 */
export async function getHoldByToken(
  hotelId: number,
  token: string
): Promise<HoldResponse> {
  try {
    const url = `${API_BASE_URL}/public/hotels/${hotelId}/hold/${token}`;
    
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

    const data: ApiResponse<HoldResponse> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to get hold');
    }

    return data.result;
  } catch (error) {
    console.error('Error getting hold:', error);
    throw error;
  }
}

/**
 * Release hold (cancel)
 * Hủy hold
 */
export async function releaseHold(
  hotelId: number,
  token: string
): Promise<void> {
  try {
    const url = `${API_BASE_URL}/public/hotels/${hotelId}/hold/${token}`;
    
    const response = await fetch(url, {
      method: 'DELETE',
      headers: {
        'Content-Type': 'application/json',
      },
    });

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}));
      throw new Error(errorData.message || `HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<void> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to release hold');
    }
  } catch (error) {
    console.error('Error releasing hold:', error);
    throw error;
  }
}

/**
 * Check if hold is still valid (not expired)
 */
export function isHoldValid(hold: HoldResponse): boolean {
  if (!hold || !hold.expiresAt) return false;
  
  const expiresAt = new Date(hold.expiresAt);
  const now = new Date();
  
  return expiresAt > now;
}

/**
 * Get remaining time in seconds
 */
export function getHoldRemainingSeconds(hold: HoldResponse): number {
  if (!hold || !hold.expiresAt) return 0;
  
  const expiresAt = new Date(hold.expiresAt);
  const now = new Date();
  
  const remainingMs = expiresAt.getTime() - now.getTime();
  return Math.max(0, Math.floor(remainingMs / 1000));
}
