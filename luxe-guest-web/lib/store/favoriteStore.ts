import { create } from 'zustand';
import { persist } from 'zustand/middleware';
import type { Room } from '@/types';

interface FavoriteStore {
  favoriteRooms: Room[];
  addToFavorites: (room: Room) => void;
  removeFromFavorites: (roomId: string) => void;
  isFavorite: (roomId: string) => boolean;
  toggleFavorite: (room: Room) => void;
}

export const useFavoriteStore = create<FavoriteStore>()(
  persist(
    (set, get) => ({
      favoriteRooms: [],
      
      addToFavorites: (room: Room) => {
        const { favoriteRooms } = get();
        if (!favoriteRooms.find(r => r.id === room.id)) {
          set({ favoriteRooms: [...favoriteRooms, room] });
        }
      },
      
      removeFromFavorites: (roomId: string) => {
        const { favoriteRooms } = get();
        set({ favoriteRooms: favoriteRooms.filter(r => r.id !== roomId) });
      },
      
      isFavorite: (roomId: string) => {
        const { favoriteRooms } = get();
        return favoriteRooms.some(r => r.id === roomId);
      },
      
      toggleFavorite: (room: Room) => {
        const { favoriteRooms, isFavorite } = get();
        if (isFavorite(room.id)) {
          get().removeFromFavorites(room.id);
        } else {
          get().addToFavorites(room);
        }
      },
    }),
    {
      name: 'favorite-rooms-storage',
    }
  )
);
