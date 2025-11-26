// ============================================
// LUXE GUEST WEB - Rooms Listing Page (SSR)
// ============================================

import React from 'react';
import { Container, Typography, Box } from '@mui/material';
import { fetchAllRoomTypes, fetchHotels } from '@/lib/api';
import TopPad from '@/components/layout/TopPad';
import RoomsClient from './RoomsClient';

export default async function RoomsPage() {
  // Fetch data on server
  let roomTypes = [];
  let hotels = [];
  let error = null;

  try {
    [roomTypes, hotels] = await Promise.all([
      fetchAllRoomTypes(),
      fetchHotels()
    ]);
  } catch (err) {
    console.error('Error fetching data:', err);
    error = 'Không thể tải dữ liệu phòng. Vui lòng thử lại sau.';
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
  return <RoomsClient initialRoomTypes={roomTypes} initialHotels={hotels} />;
}
