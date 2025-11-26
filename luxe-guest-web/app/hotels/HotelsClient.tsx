'use client';

// ============================================
// HOTELS CLIENT COMPONENT
// Handle client-side filtering and sorting
// ============================================

import { useState, useMemo } from 'react';
import {
  Container,
  Typography,
  Box,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  TextField,
  InputAdornment,
  Chip,
  useTheme,
  useMediaQuery,
  Button,
} from '@mui/material';
import {
  Search as SearchIcon,
  FilterList as FilterIcon,
  Sort as SortIcon,
} from '@mui/icons-material';
import { sortHotels } from '@/lib/hotelHelpers';
import UnifiedHotelCard from '@/components/hotels/UnifiedHotelCard';
import type { Hotel } from '@/types';

interface HotelsClientProps {
  initialHotels: Hotel[];
  cities: string[];
}

export default function HotelsClient({ initialHotels, cities }: HotelsClientProps) {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));

  // Filter and sort states
  const [searchQuery, setSearchQuery] = useState('');
  const [selectedCity, setSelectedCity] = useState('');
  const [sortBy, setSortBy] = useState<'price-low' | 'price-high' | 'name'>('price-low');

  // Filtered and sorted hotels
  const filteredHotels = useMemo(() => {
    let filtered = initialHotels;

    // Search filter
    if (searchQuery) {
      const query = searchQuery.toLowerCase();
      filtered = filtered.filter(
        (hotel) =>
          hotel.name.toLowerCase().includes(query) ||
          hotel.location.city.toLowerCase().includes(query) ||
          hotel.description.toLowerCase().includes(query)
      );
    }

    // City filter
    if (selectedCity) {
      filtered = filtered.filter((hotel) => hotel.location.city === selectedCity);
    }

    // Sort
    return sortHotels(filtered, sortBy);
  }, [initialHotels, searchQuery, selectedCity, sortBy]);

  const clearFilters = () => {
    setSearchQuery('');
    setSelectedCity('');
  };

  const activeFilterCount = [searchQuery, selectedCity].filter(Boolean).length;

  return (
    <>
      {/* Hero Section */}
      <Box
        sx={{
          backgroundImage:
            'linear-gradient(135deg, rgba(25,118,210,0.5) 0%, rgba(21,101,192,0.8) 100%), url(/images/hero.jpg)',
          backgroundSize: 'cover',
          backgroundPosition: 'center',
          backgroundRepeat: 'no-repeat',
          color: 'white',
          py: { xs: 6, md: 10 },
          textAlign: 'center',
        }}
      >
        <Container maxWidth="md">
          <Typography variant={isMobile ? 'h3' : 'h2'} gutterBottom fontWeight={700}>
            Khách sạn của chúng tôi
          </Typography>
          <Typography variant={isMobile ? 'body1' : 'h6'}>
            Khám phá sự sang trọng tại {cities.length} điểm đến tuyệt đẹp khắp Việt Nam
          </Typography>
        </Container>
      </Box>

      {/* Hotels Content */}
      <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
        {/* Filters Section */}
        <Box
          sx={{
            mb: 4,
            p: 3,
            bgcolor: 'background.paper',
            borderRadius: 2,
            boxShadow: 1,
          }}
        >
          <Box
            sx={{
              display: 'flex',
              alignItems: 'center',
              justifyContent: 'space-between',
              mb: 2,
            }}
          >
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
              <FilterIcon color="primary" />
              <Typography variant="h6" fontWeight="bold">
                Bộ lọc
              </Typography>
              {activeFilterCount > 0 && (
                <Chip label={`${activeFilterCount} đang áp dụng`} size="small" color="primary" />
              )}
            </Box>
            {activeFilterCount > 0 && (
              <Button size="small" onClick={clearFilters}>
                Xóa tất cả
              </Button>
            )}
          </Box>

          <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 2, alignItems: 'end' }}>
            {/* Search */}
            <Box sx={{ flex: { xs: '1 1 100%', md: '1 1 300px' }, minWidth: '200px' }}>
              <TextField
                fullWidth
                label="Tìm kiếm khách sạn"
                placeholder="Tên khách sạn hoặc thành phố..."
                value={searchQuery}
                onChange={(e) => setSearchQuery(e.target.value)}
                InputProps={{
                  startAdornment: (
                    <InputAdornment position="start">
                      <SearchIcon />
                    </InputAdornment>
                  ),
                }}
              />
            </Box>

            {/* City Filter */}
            <Box sx={{ flex: { xs: '1 1 calc(50% - 4px)', md: '0 0 200px' } }}>
              <FormControl fullWidth>
                <InputLabel>Địa điểm</InputLabel>
                <Select
                  value={selectedCity}
                  label="Địa điểm"
                  onChange={(e) => setSelectedCity(e.target.value)}
                >
                  <MenuItem value="">
                    <em>Tất cả thành phố</em>
                  </MenuItem>
                  {cities.map((city) => (
                    <MenuItem key={city} value={city}>
                      {city}
                    </MenuItem>
                  ))}
                </Select>
              </FormControl>
            </Box>

            {/* Sort */}
            <Box sx={{ flex: { xs: '1 1 100%', md: '0 0 200px' } }}>
              <FormControl fullWidth>
                <InputLabel>Sắp xếp theo</InputLabel>
                <Select
                  value={sortBy}
                  label="Sắp xếp theo"
                  onChange={(e) => setSortBy(e.target.value as 'price-low' | 'price-high' | 'name')}
                  startAdornment={<SortIcon sx={{ mr: 1, color: 'action.active' }} />}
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
          <Typography variant="body1" color="text.secondary">
            Hiển thị {filteredHotels.length} trong {initialHotels.length} khách sạn
          </Typography>
        </Box>

        {/* Hotels Grid */}
        {filteredHotels.length > 0 ? (
          <Box
            sx={{
              display: 'grid',
              gridTemplateColumns: {
                xs: '1fr',
                sm: 'repeat(2, 1fr)',
                md: 'repeat(3, 1fr)',
              },
              gap: 3,
            }}
          >
            {filteredHotels.map((hotel) => (
              <UnifiedHotelCard key={hotel.id} hotel={hotel} />
            ))}
          </Box>
        ) : (
          <Box
            sx={{
              textAlign: 'center',
              py: 8,
              bgcolor: 'background.paper',
              borderRadius: 2,
            }}
          >
            <Typography variant="h6" gutterBottom>
              Không tìm thấy khách sạn
            </Typography>
            <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
              Hãy thử điều chỉnh bộ lọc hoặc tiêu chí tìm kiếm
            </Typography>
            <Button variant="outlined" onClick={clearFilters}>
              Xóa bộ lọc
            </Button>
          </Box>
        )}

        {/* Empty State (No hotels at all) */}
        {initialHotels.length === 0 && (
          <Box
            sx={{
              textAlign: 'center',
              py: 8,
              bgcolor: 'background.paper',
              borderRadius: 2,
            }}
          >
            <Typography variant="h6" gutterBottom>
              Không có khách sạn nào
            </Typography>
            <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
              Hiện tại chưa có khách sạn trong hệ thống.
            </Typography>
          </Box>
        )}
      </Container>
    </>
  );
}
