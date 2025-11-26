// ============================================
// LUXE GUEST WEB - Payment API
// ============================================
// API client for VNPay payment operations

const isServer = typeof window === 'undefined';
const API_BASE_URL = isServer 
  ? (process.env.BACKEND_API_URL || 'http://localhost:8088/api')
  : (process.env.NEXT_PUBLIC_API_BASE_URL || '/api/proxy');

// ============================================
// Types
// ============================================

export interface PaymentResponse {
  status: string;
  message: string;
  paymentUrl: string;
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
 * Create VNPay payment URL
 * Tạo URL thanh toán VNPay
 * 
 * @param amount - Số tiền (VND)
 * @param orderInfo - Thông tin đơn hàng (holdId)
 * @returns Payment URL to redirect user
 */
export async function createPayment(
  amount: number,
  orderInfo: string
): Promise<string> {
  try {
    const params = new URLSearchParams({
      amount: amount.toString(),
      orderInfo: orderInfo,
    });

    const url = `${API_BASE_URL}/public/payment/create-payment?${params}`;
    
    const response = await fetch(url, {
      method: 'POST',
      headers: {
        'Content-Type': 'application/json',
      },
    });

    if (!response.ok) {
      const errorData = await response.json().catch(() => ({}));
      throw new Error(errorData.message || `HTTP error! status: ${response.status}`);
    }

    const data: ApiResponse<string> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to create payment');
    }

    return data.result;
  } catch (error) {
    console.error('Error creating payment:', error);
    throw error;
  }
}

/**
 * Handle VNPay callback
 * Xử lý callback từ VNPay sau khi thanh toán
 * 
 * This is typically called by backend, but we expose it for reference
 */
export async function handlePaymentCallback(
  callbackParams: URLSearchParams
): Promise<PaymentResponse> {
  try {
    const url = `${API_BASE_URL}/public/payment/callback?${callbackParams}`;
    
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

    const data: ApiResponse<PaymentResponse> = await response.json();

    if (data.status !== 200) {
      throw new Error(data.message || 'Failed to process payment callback');
    }

    return data.result;
  } catch (error) {
    console.error('Error handling payment callback:', error);
    throw error;
  }
}

/**
 * Parse VNPay callback parameters from URL
 */
export function parseCallbackParams(url: string): {
  success: boolean;
  responseCode: string;
  transactionNo?: string;
  amount?: number;
  orderInfo?: string;
} {
  const urlObj = new URL(url);
  const params = urlObj.searchParams;

  const responseCode = params.get('vnp_ResponseCode') || '';
  const success = responseCode === '00';

  return {
    success,
    responseCode,
    transactionNo: params.get('vnp_TransactionNo') || undefined,
    amount: params.get('vnp_Amount') ? parseInt(params.get('vnp_Amount')!) / 100 : undefined,
    orderInfo: params.get('vnp_OrderInfo') || undefined,
  };
}
