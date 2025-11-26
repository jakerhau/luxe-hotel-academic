// ============================================
// HOTEL DETAIL PAGE - Server Side Rendered
// Display individual hotel information with rooms
// ============================================

import { notFound } from 'next/navigation';
import { fetchHotelDetail } from '@/lib/api';
import HotelDetailClient from './HotelDetailClient';

interface PageProps {
  params: {
    id: string;
  };
}

// Fetch hotel detail on server side
async function getHotelDetail(id: number) {
  try {
    const hotelDetail = await fetchHotelDetail(id);
    return hotelDetail;
  } catch (error) {
    console.error('Failed to fetch hotel detail:', error);
    return null;
  }
}

export default async function HotelDetailPage({ params }: PageProps) {
  const hotelId = parseInt(params.id, 10);

  if (isNaN(hotelId)) {
    notFound();
  }

  const hotelDetail = await getHotelDetail(hotelId);

  if (!hotelDetail) {
    notFound();
  }

  return <HotelDetailClient hotelDetail={hotelDetail} />;
}
