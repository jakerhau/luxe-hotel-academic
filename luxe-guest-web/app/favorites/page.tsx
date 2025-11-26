'use client';

import { useState } from 'react';
import {
  Box,
  Container,
  Typography,
  Card,
  CardMedia,
  Button,
  Chip,
  Rating,
  Grid,
  IconButton,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import {
  Favorite as FavoriteIcon,
  FavoriteBorder as FavoriteBorderIcon,
  Person,
  SquareFoot,
  LocationOn,
  AddShoppingCart
} from '@mui/icons-material';
import Link from 'next/link';
import TopPad from '@/components/layout/TopPad';
import { useFavoriteStore } from '@/lib/store/favoriteStore';
import { useCartStore } from '@/store/cartStore';
import { getHotelForRoom } from '@/lib/hotelHelpers';
import { ROOMS } from '@/lib/mockData';
import { Room } from '@/types';
import HotRoomsSection from '@/components/rooms/HotRoomsSection';

export default function FavoritesPage() {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const { favoriteRooms, isFavorite, toggleFavorite } = useFavoriteStore();
  const addToCart = useCartStore(state => state.addToCart);

  const handleAddToCart = (room: Room) => {
    const today = new Date();
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);
    
    // Get hotelId from room.hotelId or default to 1
    const hotelId = room.hotelId ? parseInt(room.hotelId) : 1;
    
    addToCart(room, today, tomorrow, hotelId);
  };

  if (favoriteRooms.length === 0) {
    return (
      <>
        <TopPad />
        <Container maxWidth="lg" sx={{ py: { xs: 2, md: 4 }, px: { xs: 2, md: 3 } }}>
          <Box sx={{ textAlign: 'center', py: 8 }}>
            <FavoriteBorderIcon sx={{ fontSize: 80, color: 'grey.400', mb: 2 }} />
            <Typography variant="h4" fontWeight="bold" gutterBottom>
              Chưa có phòng yêu thích
            </Typography>
            <Typography variant="body1" color="text.secondary" sx={{ mb: 4 }}>
              Hãy khám phá và thêm các phòng bạn yêu thích vào danh sách này
            </Typography>
            <Button
              component={Link}
              href="/rooms"
              variant="contained"
              size="large"
            >
              Khám phá phòng
            </Button>
          </Box>

          {/* Hot Rooms Section - Show even when no favorites */}
          <HotRoomsSection 
            rooms={ROOMS}
            excludeRoomIds={[]}
          />
        </Container>
      </>
    );
  }

  return (
    <>
      <TopPad />
      <Container maxWidth="lg" sx={{ py: { xs: 2, md: 4 }, px: { xs: 2, md: 3 } }}>
        <Typography variant="h4" fontWeight="bold" gutterBottom sx={{ mb: 4 }}>
          Danh sách phòng yêu thích ({favoriteRooms.length})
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
          {favoriteRooms.map((room) => {
            const hotel = getHotelForRoom(room);
            
            return (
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
                  
                  {/* Favorite Button */}
                  <IconButton
                    sx={{
                      position: 'absolute',
                      top: 8,
                      right: 8,
                      bgcolor: 'rgba(255,255,255,0.9)',
                      '&:hover': { bgcolor: 'white' },
                    }}
                    size="small"
                    onClick={() => toggleFavorite(room)}
                  >
                    <FavoriteIcon color="error" fontSize="small" />
                  </IconButton>

                  {/* Available Rooms Badge */}
                  {room.availableRooms <= 3 && (
                    <Chip
                      label={`Chỉ còn ${room.availableRooms} phòng!`}
                      color="error"
                      size="small"
                      sx={{
                        position: 'absolute',
                        top: 8,
                        left: 8,
                        fontWeight: 'bold',
                      }}
                    />
                  )}

                  {/* Room Type Badge */}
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
                  {/* Hotel Info */}
                  {hotel && (
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 1 }}>
                      <LocationOn fontSize="small" color="action" />
                      <Typography variant="caption" color="text.secondary" sx={{ fontSize: { xs: '0.7rem', md: '0.75rem' } }}>
                        {hotel.shortName} • {hotel.location.city}
                      </Typography>
                    </Box>
                  )}

                  {/* Room Name */}
                  <Typography variant="h6" fontWeight="bold" gutterBottom sx={{ fontSize: { xs: '1rem', md: '1.25rem' } }}>
                    {room.name}
                  </Typography>

                  {/* Rating */}
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                    <Rating value={room.rating} precision={0.1} readOnly size="small" />
                    <Typography variant="caption" color="text.secondary" sx={{ fontSize: { xs: '0.7rem', md: '0.75rem' } }}>
                      {room.rating} ({room.reviews} đánh giá)
                    </Typography>
                  </Box>

                  {/* Capacity & Size */}
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, mb: 2 }}>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                      <Person fontSize="small" color="action" />
                      <Typography variant="caption" color="text.secondary" sx={{ fontSize: { xs: '0.7rem', md: '0.75rem' } }}>
                        {room.maxGuests} khách
                      </Typography>
                    </Box>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                      <SquareFoot fontSize="small" color="action" />
                      <Typography variant="caption" color="text.secondary" sx={{ fontSize: { xs: '0.7rem', md: '0.75rem' } }}>
                        {room.size}m²
                      </Typography>
                    </Box>
                  </Box>

                  {/* Price */}
                  <Typography variant="h6" color="primary" fontWeight="bold" sx={{ mb: 2, fontSize: { xs: '1rem', md: '1.25rem' } }}>
                    {(room.price * 25000).toLocaleString('vi-VN')}₫ / đêm
                  </Typography>

                  {/* Action Buttons */}
                  <Box sx={{ display: 'flex', gap: 1 }}>
                    <Button
                      component={Link}
                      href={`/rooms/${room.id}`}
                      variant="contained"
                      size="small"
                      sx={{ flex: 1 }}
                    >
                      Xem chi tiết
                    </Button>
                    <Button
                      variant="outlined"
                      size="small"
                      startIcon={<AddShoppingCart />}
                      onClick={() => handleAddToCart(room)}
                      sx={{ flex: 1 }}
                    >
                      Thêm vào giỏ
                    </Button>
                  </Box>
                </Box>
              </Card>
            );
          })}
        </Box>

        {/* Hot Rooms Section */}
        <HotRoomsSection 
          rooms={ROOMS}
          excludeRoomIds={favoriteRooms.map(room => room.id)}
        />
      </Container>
    </>
  );
}
