'use client';

// ============================================
// HOTEL CARD COMPONENT
// Display hotel information in card format
// ============================================

import {
  Card,
  CardContent,
  CardMedia,
  Typography,
  Box,
  Chip,
  Button,
  useTheme,
} from '@mui/material';
import {
  LocationOn as LocationIcon,
  Star as StarIcon,
  ArrowForward as ArrowIcon,
} from '@mui/icons-material';
import { useRouter } from 'next/navigation';
import type { Hotel } from '@/types';

interface HotelCardProps {
  hotel: Hotel;
  featured?: boolean;
}

export default function HotelCard({ hotel, featured = false }: HotelCardProps) {
  const theme = useTheme();
  const router = useRouter();

  // Extract numeric ID from hotel.id (format: "hotel-123" -> "123")
  const hotelId = hotel.id;

  const handleViewHotel = () => {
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
      onClick={handleViewHotel}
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
          image={hotel.images.thumbnail}
          alt={hotel.name}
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
            icon={<StarIcon />}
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
        {hotel.status !== 'active' && (
          <Chip
            label={hotel.status === 'coming-soon' ? 'Sắp mở' : 'Bảo trì'}
            color={hotel.status === 'coming-soon' ? 'info' : 'default'}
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
          label={`${hotel.roomCount} Phòng`}
          color="primary"
          variant="outlined"
          sx={{
            position: 'absolute',
            top: hotel.status !== 'active' ? 60 : 12,
            left: 12,
            fontWeight: 'bold',
            zIndex: 1,
            bgcolor: 'rgba(255,255,255,0.9)',
            '&:hover': { bgcolor: 'white' },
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
          {hotel.name}
        </Typography>

        {/* Location */}
        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 1 }}>
          <LocationIcon fontSize="small" color="action" />
          <Typography variant="body2" color="text.secondary">
            {hotel.location.city}, {hotel.location.country}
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
          }}
        >
          {hotel.description}
        </Typography>

        {/* Room Count & Price Range */}
        <Box sx={{ mb: 1.5 }}>
          <Typography variant="body2" color="text.secondary" sx={{ mb: 0.5 }}>
            {hotel.roomCount} phòng có sẵn
          </Typography>
          <Box sx={{ display: 'flex', alignItems: 'baseline', gap: 1 }}>
            <Typography variant="caption" color="text.secondary">
              Từ
            </Typography>
            <Typography variant="h6" fontWeight="bold" color="primary">
              {hotel.priceRange.min.toLocaleString('vi-VN')}₫
            </Typography>
            <Typography variant="caption" color="text.secondary">
              mỗi đêm
            </Typography>
          </Box>
        </Box>

        {/* View Button */}
        <Button
          variant="contained"
          fullWidth
          endIcon={<ArrowIcon />}
          onClick={handleViewHotel}
          sx={{
            py: 0.75,
            fontWeight: 'bold',
            fontSize: '0.9rem',
          }}
        >
          Xem khách sạn
        </Button>
      </CardContent>
    </Card>
  );
}
