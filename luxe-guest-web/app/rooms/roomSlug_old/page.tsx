import { ROOMS } from '@/lib/mockData';
import RoomDetailClient from './RoomDetailClient';

export async function generateStaticParams() {
  return ROOMS.map((room) => ({
    roomSlug: room.id,
  }));
}

export default function RoomDetailPage() {
  return <RoomDetailClient />;
}