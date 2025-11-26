// ============================================
// LUXE GUEST WEB - Rooms Client Component
// ============================================

'use client';

import React, { useState } from 'react';
import {
  Container,
  Typography,
  Box,
  TextField,
  Select,
  MenuItem,
  FormControl,
  InputLabel,
  useTheme,
  useMediaQuery,
  InputAdornment,
} from '@mui/material';
import { Search, LocationOn } from '@mui/icons-material';
import type { BackendRoomType, BackendHotel } from '@/lib/api';
import RoomCard from '@/components/rooms/RoomCard';
import TopPad from '@/components/layout/TopPad';

interface RoomsClientProps {
  initialRoomTypes: BackendRoomType[];
  initialHotels: BackendHotel[];
}

export default function RoomsClient({ initialRoomTypes, initialHotels }: RoomsClientProps) {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  
  const [searchQuery, setSearchQuery] = useState('');
  const [sortBy, setSortBy] = useState<'price-low' | 'price-high' | 'name'>('price-low');
  const [filterCity, setFilterCity] = useState('all');

  // Get unique cities from hotels
  const cities = Array.from(new Set(initialHotels.map(h => h.city)));

  // Filter and sort rooms
  const filteredRooms = initialRoomTypes
    .filter(room => {
      const matchesSearch = room.name.toLowerCase().includes(searchQuery.toLowerCase()) ||
                           room.description.toLowerCase().includes(searchQuery.toLowerCase());
      
      // Filter by city
      if (filterCity !== 'all') {
        const hotel = initialHotels.find(h => h.id === room.hotelId);
        return matchesSearch && hotel?.city === filterCity;
      }
      
      return matchesSearch;
    })
    .sort((a, b) => {
      switch (sortBy) {
        case 'price-low':
          const priceA = a.pricingRange?.minPrice || 0;
          const priceB = b.pricingRange?.minPrice || 0;
          return priceA - priceB;
        case 'price-high':
          const priceAHigh = a.pricingRange?.maxPrice || 0;
          const priceBHigh = b.pricingRange?.maxPrice || 0;
          return priceBHigh - priceAHigh;
        case 'name':
          return a.name.localeCompare(b.name);
        default:
          return 0;
      }
    });

  return (
    <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
      <TopPad />
      {/* Header */}
      <Box sx={{ mb: 4 }}>
        <Typography variant={isMobile ? 'h4' : 'h3'} gutterBottom fontWeight={700}>
          Phòng của chúng tôi
        </Typography>
        <Typography variant="body1" color="text.secondary">
          Khám phá nơi lưu trú lý tưởng từ bộ sưu tập {initialRoomTypes.length} phòng cao cấp tại {cities.length} điểm đến
        </Typography>
      </Box>

      {/* Search and Filters */}
      <Box sx={{ mb: 4 }}>
        <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 2 }}>
          {/* Search */}
          <Box sx={{ flex: { xs: '1 1 100%', md: '2' }, minWidth: '0' }}>
            <TextField
              fullWidth
              placeholder="Tìm kiếm phòng..."
              value={searchQuery}
              onChange={(e) => setSearchQuery(e.target.value)}
              InputProps={{
                startAdornment: (
                  <InputAdornment position="start">
                    <Search />
                  </InputAdornment>
                ),
              }}
            />
          </Box>

          {/* Location Filter */}
          <Box sx={{ flex: { xs: '1 1 100%', md: '1' }, minWidth: '0' }}>
            <FormControl fullWidth>
              <InputLabel>Địa điểm</InputLabel>
              <Select
                value={filterCity}
                onChange={(e) => setFilterCity(e.target.value)}
                label="Địa điểm"
                startAdornment={
                  <InputAdornment position="start">
                    <LocationOn sx={{ ml: 1, color: 'action.active' }} />
                  </InputAdornment>
                }
              >
                <MenuItem value="all">Tất cả thành phố</MenuItem>
                {cities.map(city => (
                  <MenuItem key={city} value={city}>
                    {city}
                  </MenuItem>
                ))}
              </Select>
            </FormControl>
          </Box>

          {/* Sort */}
          <Box sx={{ flex: { xs: '1 1 100%', md: '1' }, minWidth: '0' }}>
            <FormControl fullWidth>
              <InputLabel>Sắp xếp theo</InputLabel>
              <Select
                value={sortBy}
                onChange={(e) => setSortBy(e.target.value as 'price-low' | 'price-high' | 'name')}
                label="Sắp xếp theo"
              >
                <MenuItem value="price-low">Giá: Thấp đến cao</MenuItem>
                <MenuItem value="price-high">Giá: Cao đến thấp</MenuItem>
                <MenuItem value="name">Tên (A-Z)</MenuItem>
              </Select>
            </FormControl>
          </Box>
        </Box>
      </Box>

      {/* Results Count */}
      <Box sx={{ mb: 3 }}>
        <Typography variant="body2" color="text.secondary">
          Hiển thị {filteredRooms.length} {filteredRooms.length === 1 ? 'phòng' : 'phòng'}
        </Typography>
      </Box>

      {/* Rooms Grid */}
      {filteredRooms.length > 0 ? (
        <Box
          sx={{
            display: 'grid',
            gridTemplateColumns: {
              xs: '1fr',
              sm: 'repeat(2, 1fr)',
              lg: 'repeat(3, 1fr)',
            },
            gap: 3,
          }}
        >
          {filteredRooms.map((room) => {
            const hotel = initialHotels.find(h => h.id === room.hotelId);
            return (
              <RoomCard key={room.id} roomType={room} hotel={hotel} />
            );
          })}
        </Box>
      ) : (
        <Box
          sx={{
            textAlign: 'center',
            py: 8,
          }}
        >
          <Typography variant="h6" color="text.secondary" gutterBottom>
            Không tìm thấy phòng
          </Typography>
          <Typography variant="body2" color="text.secondary">
            Hãy thử điều chỉnh tìm kiếm hoặc bộ lọc
          </Typography>
        </Box>
      )}
    </Container>
  );
}
