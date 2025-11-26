'use client';

// ============================================
// BACKEND HOTEL CARD COMPONENT
// Display hotel information from backend API in card format
// ============================================

import {
  Card,
  CardContent,
  Box,
  Typography,
} from '@mui/material';
import {
  LocationOn as LocationIcon,
  Star as StarIcon,
} from '@mui/icons-material';
import { useRouter } from 'next/navigation';
import type { BackendHotel } from '@/lib/api';

interface BackendHotelCardProps {
  hotel: BackendHotel;
}

export default function BackendHotelCard({ hotel }: BackendHotelCardProps) {
  const router = useRouter();

  const handleClick = () => {
    router.push(`/hotels/${hotel.id}`);
  };

  // Calculate average rating (mock for now - can be updated when backend provides rating)
  const rating = 4.5; // Default rating

  return (
    <Card 
      sx={{ 
        height: '100%',
        cursor: 'pointer',
        transition: 'transform 0.2s',
        '&:hover': {
          transform: 'translateY(-4px)',
        },
      }}
      onClick={handleClick}
    >
      <Box
        sx={{
          height: 200,
          backgroundImage: `url(${hotel.coverImage || '/images/placeholder-hotel.jpg'})`,
          backgroundSize: 'cover',
          backgroundPosition: 'center',
        }}
      />
      <CardContent>
        <Typography variant="h6" gutterBottom fontWeight={600}>
          {hotel.name}
        </Typography>
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 1 }}>
          <LocationIcon fontSize="small" color="action" />
          <Typography variant="body2" color="text.secondary">
            {hotel.city}
          </Typography>
        </Box>
        <Typography 
          variant="body2" 
          color="text.secondary" 
          sx={{ 
            mb: 1,
            overflow: 'hidden',
            textOverflow: 'ellipsis',
            display: '-webkit-box',
            WebkitLineClamp: 2,
            WebkitBoxOrient: 'vertical',
          }}
        >
          {hotel.hotelDescription}
        </Typography>
        <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between' }}>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <StarIcon fontSize="small" sx={{ color: 'secondary.main' }} />
            <Typography variant="body2" fontWeight={600}>
              {rating}
            </Typography>
          </Box>
          <Typography variant="body2" color="text.secondary">
            {hotel.totalRooms} phòng
          </Typography>
        </Box>
        {hotel.pricingRange && (
          <Box sx={{ mt: 1, pt: 1, borderTop: '1px solid', borderColor: 'divider' }}>
            <Typography variant="caption" color="text.secondary">
              Từ{' '}
            </Typography>
            <Typography variant="h6" component="span" color="primary" fontWeight={600}>
              {hotel.pricingRange.minPrice.toLocaleString('vi-VN')}₫
            </Typography>
            <Typography variant="caption" color="text.secondary">
              {' '}/ đêm
            </Typography>
          </Box>
        )}
      </CardContent>
    </Card>
  );
}
