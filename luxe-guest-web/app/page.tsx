// ============================================
// LUXE GUEST WEB - Home Page (Server Component)
// ============================================

import { fetchHotels, fetchFeaturedRoomTypes } from '@/lib/api';
import HomeClient from './HomeClient';

export default async function HomePage() {
  // Fetch data on server side
  const [hotels, featuredRooms] = await Promise.all([
    fetchHotels().catch(() => []),
    fetchFeaturedRoomTypes().catch(() => []),
  ]);

  return <HomeClient initialHotels={hotels} initialFeaturedRooms={featuredRooms} />;
}
