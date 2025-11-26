// ============================================
// LUXE GUEST WEB - Zustand Store
// ============================================
// Shopping cart and booking state management
// ============================================

import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import type { CartItem, Room, Addon, Discount, Service } from '@/types';

interface CartStore {
  items: CartItem[];
  discount: Discount | null;
  selectedItemId: string | null; // Selected cart item for checkout (only 1 allowed)
  
  // Hold-related state
  holdToken: string | null;
  holdId: number | null;
  holdData: any | null;
  guestInfo: any | null;
  
  // Actions
  addToCart: (room: Room, checkIn: Date, checkOut: Date, hotelId: number) => void;
  selectItem: (roomId: string) => void;
  removeFromCart: (roomId: string) => void;
  updateQuantity: (roomId: string, quantity: number) => void;
  updateNights: (roomId: string, nights: number) => void;
  updateDates: (roomId: string, checkIn: Date, checkOut: Date) => void;
  addAddon: (roomId: string, addon: Addon) => void;
  removeAddon: (roomId: string, addonId: string) => void;
  addService: (roomId: string, service: Service) => void;
  removeService: (roomId: string, serviceId: string) => void;
  applyDiscount: (code: string) => Promise<boolean>;
  removeDiscount: () => void;
  clearCart: () => void;
  
  // Hold actions
  setHoldData: (token: string, holdId: number, data: any) => void;
  clearHoldData: () => void;
  setGuestInfo: (info: any) => void;
  
  // Computed values
  getSubtotal: () => number;
  getTotal: () => number;
  getTotalNights: () => number;
}

// Calculate nights between dates
const calculateNights = (checkIn: Date, checkOut: Date): number => {
  const diffTime = Math.abs(checkOut.getTime() - checkIn.getTime());
  return Math.ceil(diffTime / (1000 * 60 * 60 * 24));
};

// Mock discount codes
const DISCOUNT_CODES: Record<string, Discount> = {
  'WELCOME10': { code: 'WELCOME10', percentage: 10 },
  'SUMMER20': { code: 'SUMMER20', percentage: 20 },
  'VIP25': { code: 'VIP25', percentage: 25 },
};

export const useCartStore = create<CartStore>()(
  persist(
    (set, get) => ({
      items: [],
      discount: null,
      selectedItemId: null,
      holdToken: null,
      holdId: null,
      holdData: null,
      guestInfo: null,

      addToCart: (room, checkIn, checkOut, hotelId = 1) => {
        const nights = calculateNights(checkIn, checkOut);
        const existingItem = get().items.find(item => item.room.id === room.id);

        if (existingItem) {
          // Update existing item
          set({
            items: get().items.map(item =>
              item.room.id === room.id
                ? { ...item, quantity: item.quantity + 1, hotelId }
                : item
            ),
          });
        } else {
          // Add new item
          const newItem: CartItem = {
            room,
            quantity: 1,
            checkIn,
            checkOut,
            nights,
            addons: [],
            services: [],
            hotelId,
          };
          set({
            items: [...get().items, newItem],
            // Auto-select first item if none selected
            selectedItemId: get().selectedItemId || room.id,
          });
        }
      },

      selectItem: (roomId) => {
        set({ selectedItemId: roomId });
      },

      removeFromCart: (roomId) => {
        const { items, selectedItemId } = get();
        const newItems = items.filter(item => item.room.id !== roomId);
        
        // If removed item was selected, select first remaining item
        const newSelectedId = selectedItemId === roomId 
          ? (newItems.length > 0 ? newItems[0].room.id : null)
          : selectedItemId;
        
        set({
          items: newItems,
          selectedItemId: newSelectedId,
        });
      },

      updateQuantity: (roomId, quantity) => {
        if (quantity <= 0) {
          get().removeFromCart(roomId);
          return;
        }

        set({
          items: get().items.map(item =>
            item.room.id === roomId ? { ...item, quantity } : item
          ),
        });
      },

      updateNights: (roomId, nights) => {
        if (nights <= 0) {
          nights = 1;
        }
        set({
          items: get().items.map(item => {
            if (item.room.id !== roomId) return item;
            const newCheckOut = new Date(item.checkIn);
            newCheckOut.setDate(newCheckOut.getDate() + nights);
            return { ...item, nights, checkOut: newCheckOut };
          }),
        });
      },

      updateDates: (roomId, checkIn, checkOut) => {
        set({
          items: get().items.map(item => {
            if (item.room.id !== roomId) return item;
            const nights = calculateNights(checkIn, checkOut);
            return { ...item, checkIn, checkOut, nights };
          }),
        });
      },

      addAddon: (roomId, addon) => {
        set({
          items: get().items.map(item =>
            item.room.id === roomId
              ? { ...item, addons: [...item.addons, { ...addon, selected: true }] }
              : item
          ),
        });
      },

      removeAddon: (roomId, addonId) => {
        set({
          items: get().items.map(item =>
            item.room.id === roomId
              ? {
                  ...item,
                  addons: item.addons.filter(addon => addon.id !== addonId),
                }
              : item
          ),
        });
      },

      addService: (roomId, service) => {
        set({
          items: get().items.map(item =>
            item.room.id === roomId
              ? { ...item, services: [...(item.services || []), service] }
              : item
          ),
        });
      },

      removeService: (roomId, serviceId) => {
        set({
          items: get().items.map(item =>
            item.room.id === roomId
              ? {
                  ...item,
                  services: (item.services || []).filter(service => service.id !== serviceId),
                }
              : item
          ),
        });
      },

      applyDiscount: async (code) => {
        // Simulate API call
        await new Promise(resolve => setTimeout(resolve, 500));
        
        const discount = DISCOUNT_CODES[code.toUpperCase()];
        if (discount) {
          set({ discount });
          return true;
        }
        return false;
      },

      removeDiscount: () => {
        set({ discount: null });
      },

      clearCart: () => {
        set({ 
          items: [], 
          discount: null,
          selectedItemId: null,
          holdToken: null,
          holdId: null,
          holdData: null,
          guestInfo: null,
        });
      },

      setHoldData: (token, holdId, data) => {
        set({ holdToken: token, holdId, holdData: data });
      },

      clearHoldData: () => {
        set({ holdToken: null, holdId: null, holdData: null });
      },

      setGuestInfo: (info) => {
        set({ guestInfo: info });
      },

      getSubtotal: () => {
        return get().items.reduce((total, item) => {
          // Room price is already in VND - no need to multiply by 25000
          const roomTotal = item.room.price * item.quantity * item.nights;
          
          const addonsTotal = item.addons.reduce(
            (sum, addon) => sum + addon.price * item.nights * 25000, // Convert USD to VND
            0
          );
          
          // Calculate services total: price / người / ngày
          const servicesTotal = (item.services || []).reduce(
            (sum, service) => {
              const discount = (service as any).bookingDiscount || 0;
              const finalPrice = service.price * (1 - discount / 100);
              // Tính: giá × số người (maxGuests) × số đêm
              const numPeople = item.room.maxGuests || 1;
              return sum + finalPrice * numPeople * item.nights;
            },
            0
          );
          
          return total + roomTotal + addonsTotal + servicesTotal;
        }, 0);
      },

      getTotal: () => {
        const subtotal = get().getSubtotal();
        const discount = get().discount;
        
        if (discount) {
          return subtotal * (1 - discount.percentage / 100);
        }
        return subtotal;
      },

      getTotalNights: () => {
        return get().items.reduce((total, item) => total + item.nights, 0);
      },
    }),
    {
      name: 'luxe-cart-storage',
      migrate: (persistedState: any, version: number) => {
        // Migrate cart items to include services array and hotelId
        if (persistedState.items) {
          persistedState.items = persistedState.items.map((item: any) => ({
            ...item,
            services: item.services || [],
            hotelId: item.hotelId || 1, // Default to 1 if not set
          }));
        }
        return persistedState;
      },
    }
  )
);
