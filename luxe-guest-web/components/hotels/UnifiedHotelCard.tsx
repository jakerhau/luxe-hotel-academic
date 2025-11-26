'use client';

// ============================================
// UNIFIED HOTEL CARD COMPONENT
// Display hotel information from both backend API and transformed data
// ============================================

import {
  Card,
  CardContent,
  CardMedia,
  Typography,
  Box,
  Chip,
  useTheme,
} from '@mui/material';
import {
  LocationOn as LocationIcon,
  Bed as BedIcon,
} from '@mui/icons-material';
import { useRouter } from 'next/navigation';
import type { BackendHotel } from '@/lib/api';
import type { Hotel } from '@/types';

interface UnifiedHotelCardProps {
  hotel: BackendHotel | Hotel;
  featured?: boolean;
}

// Type guard to check if hotel is BackendHotel
function isBackendHotel(hotel: BackendHotel | Hotel): hotel is BackendHotel {
  return 'hotelDescription' in hotel;
}

export default function UnifiedHotelCard({ hotel, featured = false }: UnifiedHotelCardProps) {
  const theme = useTheme();
  const router = useRouter();

  // Extract data based on hotel type
  const hotelId = isBackendHotel(hotel) ? hotel.id : hotel.id;
  const hotelName = isBackendHotel(hotel) ? hotel.name : hotel.name;
  const hotelImage = isBackendHotel(hotel) 
    ? (hotel.coverImage || '/images/placeholder-hotel.jpg')
    : hotel.images.thumbnail;
  const hotelCity = isBackendHotel(hotel) ? hotel.city : hotel.location.city;
  const hotelDescription = isBackendHotel(hotel) ? hotel.hotelDescription : hotel.description;
  const roomCount = isBackendHotel(hotel) ? hotel.totalRooms : hotel.roomCount;
  const minPrice = isBackendHotel(hotel) 
    ? (hotel.pricingRange?.minPrice || 0)
    : hotel.priceRange.min;
  const status = isBackendHotel(hotel) ? 'active' : hotel.status;

  const handleClick = () => {
    router.push(`/hotels/${hotelId}`);
  };

  return (
    <Card
      sx={{
        height: '100%',
        display: 'flex',
        flexDirection: 'column',
        transition: 'all 0.3s',
        cursor: 'pointer',
        '&:hover': {
          transform: 'translateY(-8px)',
          boxShadow: theme.shadows[12],
        },
      }}
      onClick={handleClick}
    >
      {/* Hotel Image */}
      <Box sx={{ 
        position: 'relative', 
        aspectRatio: '16 / 9',
        width: '100%',
        overflow: 'hidden'
      }}>
        <CardMedia
          component="img"
          image={hotelImage}
          alt={hotelName}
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

        {/* Featured Badge */}
        {featured && (
          <Chip
            label="Nổi bật"
            color="warning"
            sx={{
              position: 'absolute',
              top: 12,
              right: 12,
              fontWeight: 'bold',
              zIndex: 1,
            }}
          />
        )}

        {/* Status Badge */}
        {status !== 'active' && (
          <Chip
            label={status === 'coming-soon' ? 'Sắp mở' : 'Bảo trì'}
            color={status === 'coming-soon' ? 'info' : 'default'}
            sx={{
              position: 'absolute',
              top: 12,
              left: 12,
              fontWeight: 'bold',
              zIndex: 1,
            }}
          />
        )}

        {/* Room Count Badge */}
        <Chip
          icon={<BedIcon fontSize="small" />}
          label={`${roomCount} phòng`}
          size="small"
          sx={{
            position: 'absolute',
            bottom: 12,
            left: 12,
            fontWeight: 'bold',
            zIndex: 1,
            bgcolor: 'rgba(255,255,255,0.95)',
            backdropFilter: 'blur(4px)',
          }}
        />
      </Box>

      {/* Hotel Info */}
      <CardContent sx={{ flexGrow: 1, display: 'flex', flexDirection: 'column' }}>
        {/* Hotel Name */}
        <Typography
          variant="h6"
          component="h3"
          fontWeight="bold"
          gutterBottom
          sx={{
            overflow: 'hidden',
            textOverflow: 'ellipsis',
            display: '-webkit-box',
            WebkitLineClamp: 1,
            WebkitBoxOrient: 'vertical',
          }}
        >
          {hotelName}
        </Typography>

        {/* Location */}
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 1 }}>
          <LocationIcon fontSize="small" color="action" />
          <Typography variant="body2" color="text.secondary">
            {hotelCity}
          </Typography>
        </Box>

        {/* Description */}
        <Typography
          variant="body2"
          color="text.secondary"
          sx={{
            mb: 1.5,
            flexGrow: 1,
            overflow: 'hidden',
            textOverflow: 'ellipsis',
            display: '-webkit-box',
            WebkitLineClamp: 2,
            WebkitBoxOrient: 'vertical',
            minHeight: '2.8em',
          }}
        >
          {hotelDescription}
        </Typography>

        {/* Price */}
        {minPrice > 0 && (
          <Box sx={{ mb: 1.5 }}>
            <Typography variant="caption" color="text.secondary" display="block" sx={{ mb: 0.5 }}>
              Từ
            </Typography>
            <Box sx={{ display: 'flex', alignItems: 'baseline', gap: 0.5 }}>
              <Typography variant="h6" fontWeight="bold" color="primary">
                {minPrice.toLocaleString('vi-VN')}₫
              </Typography>
              <Typography variant="caption" color="text.secondary">
                / đêm
              </Typography>
            </Box>
          </Box>
        )}
      </CardContent>
    </Card>
  );
}
