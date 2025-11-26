// ============================================
// LUXE GUEST WEB - Auth API Client
// ============================================

const isServer = typeof window === 'undefined';
const API_BASE_URL = isServer 
  ? (process.env.BACKEND_API_URL || 'http://localhost:8088/api')
  : (process.env.NEXT_PUBLIC_API_BASE_URL || '/api/proxy');

// ============================================
// Types
// ============================================

export interface LoginRequest {
  email: string;
  password: string;
}

export interface RegisterRequest {
  fullName: string;
  email: string;
  password: string;
  phone: string;
}

export interface ResetPasswordRequest {
  email: string;
  newPassword: string;
  verificationCode: string;
}

export interface ForgotPasswordRequest {
  email: string;
}

export interface UserResponse {
  id: number;
  hotelId: number;
  hotelName: string;
  roleCode: string;
  roleName: string;
  citizenId: string;
  fullName: string;
  email: string;
  phone: string;
  isActive: boolean;
  createdAt: string;
}

export interface AuthResponse {
  token: string;
  expires: string;
  user: UserResponse;
}

export interface ApiResponse<T> {
  status: number;
  message?: string;
  result: T;
}

// ============================================
// API Functions
// ============================================

export async function login(request: LoginRequest): Promise<AuthResponse> {
  try {
    const response = await fetch(`${API_BASE_URL}/auth/login`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(request),
    });

    if (!response.ok) {
      throw new Error('Tài khoản hoặc mật khẩu không chính xác');
    }

    const data: ApiResponse<AuthResponse> = await response.json();
    return data.result;
  } catch (err: any) {
    throw new Error(err.message || 'Tài khoản hoặc mật khẩu không chính xác');
  }
}

export async function register(request: RegisterRequest): Promise<AuthResponse> {
  try {
    const response = await fetch(`${API_BASE_URL}/auth/register`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(request),
    });

    if (!response.ok) {
      const error = await response.json().catch(() => ({}));
      throw new Error(error.message || 'Đăng ký thất bại');
    }

    const data: ApiResponse<AuthResponse> = await response.json();
    return data.result;
  } catch (err: any) {
    throw new Error(err.message || 'Đăng ký thất bại');
  }
}

export async function resetPassword(request: ResetPasswordRequest): Promise<boolean> {
  try {
    const response = await fetch(`${API_BASE_URL}/auth/reset-password`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(request),
    });

    if (!response.ok) {
      const error = await response.json().catch(() => ({ message: 'Đổi mật khẩu thất bại' }));
      throw new Error(error.message || error.description || 'Đổi mật khẩu thất bại');
    }

    const data: ApiResponse<boolean> = await response.json();
    return data.result;
  } catch (err: any) {
    console.error('[Reset Password Error]', err);
    throw new Error(err.message || 'Đổi mật khẩu thất bại');
  }
}

export async function logout(token: string): Promise<boolean> {
  try {
    const response = await fetch(`${API_BASE_URL}/auth/logout`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify({ token }),
    });

    if (!response.ok) {
      const error = await response.json().catch(() => ({}));
      throw new Error(error.message || 'Đăng xuất thất bại');
    }

    const data: ApiResponse<boolean> = await response.json();
    return data.result;
  } catch (err: any) {
    throw new Error(err.message || 'Đăng xuất thất bại');
  }
}

export async function forgotPassword(request: ForgotPasswordRequest): Promise<boolean> {
  try {
    const response = await fetch(`${API_BASE_URL}/auth/forgot-password`, {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(request),
    });

    if (!response.ok) {
      const error = await response.json().catch(() => ({ message: 'Không thể gửi mã xác thực' }));
      throw new Error(error.message || error.description || 'Không thể gửi mã xác thực');
    }

    const data: ApiResponse<boolean> = await response.json();
    return data.result;
  } catch (err: any) {
    console.error('[Forgot Password Error]', err);
    throw new Error(err.message || 'Không thể gửi mã xác thực');
  }
}
