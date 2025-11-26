// ============================================
// LUXE GUEST WEB - Room Type Detail Page (SSR)
// ============================================

import React from 'react';
import { Container, Typography, Box } from '@mui/material';
import { fetchAllRoomTypes, fetchRoomTypeDetail } from '@/lib/api';
import TopPad from '@/components/layout/TopPad';
import RoomDetailClient from './RoomDetailClient';
import { notFound } from 'next/navigation';

interface RoomDetailPageProps {
  params: {
    id: string;
  };
}

export default async function RoomDetailPage({ params }: RoomDetailPageProps) {
  const roomTypeId = parseInt(params.id);

  if (isNaN(roomTypeId)) {
    notFound();
  }

  // First, get all room types to find the hotelId
  let roomDetail = null;
  let error = null;

  try {
    const allRoomTypes = await fetchAllRoomTypes();
    const roomType = allRoomTypes.find(rt => rt.id === roomTypeId);

    if (!roomType) {
      notFound();
    }

    // Now fetch the full detail with hotelId
    roomDetail = await fetchRoomTypeDetail(roomType.hotelId, roomTypeId);

    if (!roomDetail) {
      notFound();
    }
  } catch (err) {
    console.error('Error fetching room detail:', err);
    error = 'Không thể tải thông tin phòng. Vui lòng thử lại sau.';
  }

  if (error) {
    return (
      <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
        <TopPad color="white" />
        <Box sx={{ textAlign: 'center', py: 8 }}>
          <Typography variant="h6" color="error" gutterBottom>
            {error}
          </Typography>
        </Box>
      </Container>
    );
  }

  // Pass data to client component
  return <RoomDetailClient roomDetail={roomDetail!} />;
}
