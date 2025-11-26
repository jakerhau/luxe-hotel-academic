// ============================================
// HOTELS LISTING PAGE - Server Side Rendered
// Browse all hotels with filters and search
// ============================================

import { Suspense } from 'react';
import {
  Container,
  Typography,
  Box,
  CircularProgress,
} from '@mui/material';
import TopPad from '@/components/layout/TopPad';
import { fetchHotels } from '@/lib/api';
import { transformBackendHotels } from '@/lib/hotelTransformers';
import HotelsClient from './HotelsClient';

// Fetch hotels on server side
async function getHotels() {
  try {
    const backendHotels = await fetchHotels();
    return transformBackendHotels(backendHotels);
  } catch (error) {
    console.error('Failed to fetch hotels:', error);
    return [];
  }
}

export default async function HotelsPage() {
  // Server-side data fetching
  const hotels = await getHotels();

  // Get unique cities
  const cities = Array.from(new Set(hotels.map(hotel => hotel.location.city))).sort();

  return (
    <Box>
      <TopPad color="#5079a2" />
      <HotelsClient initialHotels={hotels} cities={cities} />
    </Box>
  );
}
