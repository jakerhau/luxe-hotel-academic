// ============================================
// LUXE GUEST WEB - Room Card Component
// ============================================

'use client';

import React, { useState, useEffect } from 'react';
import ReactDOM from 'react-dom';
import {
  Card,
  CardMedia,
  CardContent,
  Typography,
  Box,
  Chip,
  Button,
  IconButton,
} from '@mui/material';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import {
  Favorite,
  FavoriteBorder,
  Person,
  LocationOn,
  ArrowForward,
  ShoppingCart,
} from '@mui/icons-material';
import type { BackendRoomType, BackendHotel } from '@/lib/api';
import { useFavoriteStore } from '@/lib/store/favoriteStore';
import { useCartStore } from '@/store/cartStore';
import Toast from '@/components/ui/Toast';
import type { Room } from '@/types';

interface RoomCardProps {
  roomType: BackendRoomType;
  hotel?: BackendHotel;
}

export default function RoomCard({ roomType, hotel }: RoomCardProps) {
  const router = useRouter();
  const { isFavorite, toggleFavorite } = useFavoriteStore();
  const addToCart = useCartStore(state => state.addToCart);
  const [mounted, setMounted] = useState(false);
  const [showToast, setShowToast] = useState(false);

  // Fix hydration mismatch by only showing favorite state after mount
  useEffect(() => {
    setMounted(true);
  }, []);

  // Use coverImage or first gallery image or placeholder
  const roomImage = roomType.coverImage || 
                   (roomType.galleryImages && roomType.galleryImages[0]) || 
                   '/images/placeholder.jpg';

  // Convert BackendRoomType to Room type for cart
  const convertToRoom = (): Room => {
    return {
      id: roomType.id.toString(),
      hotelId: hotel?.id.toString() || '',
      name: roomType.name,
      type: 'Standard', // Default type
      description: roomType.description || '',
      price: roomType.pricingRange?.minPrice || 0,
      images: roomType.galleryImages && roomType.galleryImages.length > 0 
        ? roomType.galleryImages 
        : [roomType.coverImage || '/images/placeholder.jpg'],
      facilities: (roomType.amenities || []).map((name, index) => ({
        id: `facility-${index}`,
        name: name,
        icon: 'CheckCircle',
      })),
      availableRooms: 1, // BackendRoomType doesn't have availableRooms
      maxGuests: roomType.capacity,
      size: 0, // Not available in BackendRoomType
      bedType: '', // Not available in BackendRoomType
      rating: 0, // Not available in BackendRoomType
      reviews: 0, // Not available in BackendRoomType
    };
  };

  const handleAddToCart = (e: React.MouseEvent) => {
    e.preventDefault();
    e.stopPropagation();
    
    const room = convertToRoom();
    const today = new Date();
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);
    
    addToCart(room, today, tomorrow);
    setShowToast(true);
  };

  return (
    <Card
      component={Link}
      href={`/rooms/${roomType.id}`}
      sx={{
        display: 'flex',
        flexDirection: 'column',
        cursor: 'pointer',
        transition: 'transform 0.2s',
        textDecoration: 'none',
        '&:hover': {
          transform: 'translateY(-4px)',
        },
      }}
    >
      {/* Image */}
      <Box sx={{ 
        position: 'relative', 
        aspectRatio: '16 / 9',
        width: '100%',
        overflow: 'hidden'
      }}>
        <CardMedia
          component="img"
          image={roomImage}
          alt={roomType.name}
          sx={{ 
            position: 'absolute',
            top: 0,
            left: 0,
            width: '100%',
            height: '100%',
            objectFit: 'cover',
            objectPosition: 'center'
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
          onClick={(e) => {
            e.preventDefault();
            e.stopPropagation();
            toggleFavorite({ id: roomType.id.toString(), name: roomType.name } as any);
          }}
        >
          {mounted && isFavorite(roomType.id.toString()) ? (
            <Favorite color="error" fontSize="small" />
          ) : (
            <FavoriteBorder fontSize="small" />
          )}
        </IconButton>
      </Box>

      <CardContent sx={{ flexGrow: 1, display: 'flex', flexDirection: 'column' }}>
        {/* Hotel Info - Show location if hotel is provided */}
        {hotel && (
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 1 }}>
            <LocationOn fontSize="small" color="action" />
            <Typography variant="caption" color="text.secondary">
              {hotel.name} • {hotel.city}
            </Typography>
          </Box>
        )}

        {/* Room Name */}
        <Typography variant="h6" component="h3" gutterBottom fontWeight={600}>
          {roomType.name}
        </Typography>

        {/* Description */}
        <Typography 
          variant="body2" 
          color="text.secondary" 
          sx={{ 
            mb: 2,
            overflow: 'hidden',
            textOverflow: 'ellipsis',
            display: '-webkit-box',
            WebkitLineClamp: 2,
            WebkitBoxOrient: 'vertical',
          }}
        >
          {roomType.description}
        </Typography>

        {/* Amenities */}
        {roomType.amenities && roomType.amenities.length > 0 && (
          <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap', mb: 2 }}>
            {roomType.amenities.slice(0, 3).map((amenity, idx) => (
              <Chip
                key={idx}
                label={amenity}
                size="small"
                variant="outlined"
                sx={{ fontSize: '0.75rem' }}
              />
            ))}
            {roomType.amenities.length > 3 && (
              <Chip
                label={`+${roomType.amenities.length - 3}`}
                size="small"
                variant="outlined"
              />
            )}
          </Box>
        )}

        {/* Price and Actions */}
        <Box
          sx={{
            mt: 'auto',
            display: 'flex',
            flexDirection: 'column',
            gap: 1.5,
          }}
        >
          <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', width: '100%' }}>
            {roomType.pricingRange && (
              <Box sx={{ ml: 0.5 }}>
                <Typography variant="h5" color="primary" fontWeight={700} component="span">
                  {roomType.pricingRange.minPrice.toLocaleString('vi-VN')}₫
                </Typography>
                <Typography variant="body2" color="text.secondary" component="span" sx={{ ml: 0.5 }}>
                  / đêm
                </Typography>
              </Box>
            )}

            {/* Guest Count */}
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mr: 1 }}>
              <Person fontSize="small" color="action" />
              <Typography variant="body2" color="text.secondary">
                {roomType.capacity} khách
              </Typography>
            </Box>
          </Box>

          {/* Action Buttons */}
          <Box sx={{ display: 'flex', gap: 1, alignItems: 'center' }}>
            <IconButton
              color="primary"
              sx={{ 
                border: 1, 
                borderColor: 'primary.main',
                '&:hover': {
                  bgcolor: 'primary.main',
                  color: 'white',
                }
              }}
              onClick={handleAddToCart}
            >
              <ShoppingCart />
            </IconButton>
            
            <Button
              variant="contained"
              endIcon={<ArrowForward />}
              fullWidth
              sx={{ borderRadius: 2 }}
            >
              Xem chi tiết
            </Button>
          </Box>
        </Box>
      </CardContent>

      {/* Toast Notification - Rendered via Portal to avoid container boundaries */}
      {mounted && showToast && ReactDOM.createPortal(
        <Toast
          open={showToast}
          onClose={() => setShowToast(false)}
          type="success"
          title="Đã thêm vào giỏ hàng!"
          message={`${roomType.name} đã được thêm vào giỏ hàng của bạn.`}
          duration={3}
          autoClose={false}
          showCountdown={true}
          actions={{
            primary: {
              label: 'Xem giỏ hàng',
              onClick: () => {
                setShowToast(false);
                router.push('/cart');
              },
            },
            secondary: {
              label: 'Đóng',
              onClick: () => setShowToast(false),
            },
          }}
        />,
        document.body
      )}
    </Card>
  );
}
