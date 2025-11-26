// ============================================
// LUXE GUEST WEB - Hot Rooms Section Component
// ============================================

'use client';

import React from 'react';
import {
  Box,
  Typography,
  Card,
  CardMedia,
  Button,
  Chip,
} from '@mui/material';
import { Star as StarIcon } from '@mui/icons-material';
import Link from 'next/link';
import type { Room } from '@/types';

interface HotRoomsSectionProps {
  rooms: Room[];
  title?: string;
  excludeRoomIds?: string[];
}

export default function HotRoomsSection({ 
  rooms, 
  title = "Phòng nổi bật",
  excludeRoomIds = []
}: HotRoomsSectionProps) {
  // Filter out excluded rooms and limit to 3
  const hotRooms = rooms
    .filter(room => !excludeRoomIds.includes(room.id))
    .slice(0, 3);

  if (hotRooms.length === 0) {
    return null;
  }

  return (
    <Box sx={{ mt: { xs: 3, md: 4 } }}>
      <Typography 
        variant="h4" 
        fontWeight="bold" 
        gutterBottom
      >
        {title}
      </Typography>
      <Box sx={{
        display: 'grid',
        gridTemplateColumns: {
          xs: '1fr',
          sm: 'repeat(2, 1fr)',
          lg: 'repeat(3, 1fr)'
        },
        gap: { xs: 2, md: 3 }
      }}>
        {hotRooms.map((room) => (
          <Card key={room.id} sx={{ overflow: 'hidden' }}>
            <Box sx={{
              position: 'relative',
              aspectRatio: '16/9',
              overflow: 'hidden'
            }}>
              <CardMedia
                component="img"
                image={room.images?.[0] || '/images/placeholder.jpg'}
                alt={room.name}
                sx={{
                  position: 'absolute',
                  top: 0,
                  left: 0,
                  width: '100%',
                  height: '100%',
                  objectFit: 'cover',
                  objectPosition: 'center',
                }}
              />
              <Chip
                icon={<StarIcon />}
                label="Nổi bật"
                color="warning"
                sx={{
                  position: 'absolute',
                  top: 8,
                  right: 8,
                  fontWeight: 'bold',
                }}
              />
              <Chip
                label={room.type}
                size="small"
                color="secondary"
                sx={{
                  position: 'absolute',
                  bottom: 8,
                  right: 8,
                  bgcolor: 'rgba(255,255,255,0.9)',
                  '&:hover': { bgcolor: 'white' },
                }}
              />
            </Box>
            <Box sx={{ p: { xs: 1.5, md: 2 } }}>
              <Typography 
                variant="h6" 
                fontWeight="bold" 
                gutterBottom 
                sx={{ fontSize: { xs: '1rem', md: '1.25rem' } }}
              >
                {room.name}
              </Typography>
              <Typography 
                variant="body2" 
                color="text.secondary" 
                sx={{ mb: 1, fontSize: { xs: '0.75rem', md: '0.875rem' } }}
              >
                {room.bedType} • {room.maxGuests} khách
              </Typography>
              <Typography 
                variant="h6" 
                color="primary" 
                fontWeight="bold" 
                sx={{ fontSize: { xs: '1rem', md: '1.25rem' } }}
              >
                {(room.price * 25000).toLocaleString('vi-VN')}₫ / đêm
              </Typography>
              <Button
                component={Link}
                href={`/rooms/${room.id}`}
                variant="outlined"
                fullWidth
                size="small"
                sx={{ mt: 2 }}
              >
                Xem chi tiết
              </Button>
            </Box>
          </Card>
        ))}
      </Box>
    </Box>
  );
}
