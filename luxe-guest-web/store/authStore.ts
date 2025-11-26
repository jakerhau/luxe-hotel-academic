// ============================================
// LUXE GUEST WEB - Auth Store with JWT
// ============================================

'use client';

import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import type { UserResponse } from '@/lib/api/authApi';

export interface AuthState {
  token: string | null;
  user: UserResponse | null;
  expires: string | null;
}

interface AuthStore extends AuthState {
  setAuth: (token: string, user: UserResponse, expires: string) => void;
  clearAuth: () => void;
  isAuthenticated: () => boolean;
}

export const useAuthStore = create<AuthStore>()(
  persist(
    (set, get) => ({
      token: null,
      user: null,
      expires: null,
      
      setAuth: (token, user, expires) => set({ token, user, expires }),
      
      clearAuth: () => set({ token: null, user: null, expires: null }),
      
      isAuthenticated: () => {
        const { token, expires } = get();
        if (!token || !expires) return false;
        
        // Check if token has expired
        const expirationDate = new Date(expires);
        return expirationDate > new Date();
      },
    }),
    { name: 'luxe-auth-storage' }
  )
);

