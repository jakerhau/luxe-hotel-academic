'use client';

// ============================================
// LUXE GUEST WEB - Home Client Component
// ============================================

import React, { useState } from 'react';
import {
  Container,
  Typography,
  Box,
  Button,
  Card,
  useTheme,
  useMediaQuery,
  CircularProgress,
  Alert,
} from '@mui/material';
import {
  ArrowForward,
  KeyboardArrowDown,
  Hotel as HotelIcon,
  LocationCity as LocationIcon,
  Bed as BedIcon,
  Star as StarIcon,
} from '@mui/icons-material';
import Link from 'next/link';
import { HOTEL_CHAIN } from '@/lib/mockData';
import { getHotelChainStats } from '@/lib/hotelHelpers';
import RoomCard from '@/components/rooms/RoomCard';
import UnifiedHotelCard from '@/components/hotels/UnifiedHotelCard';
import QuickSearch from '@/components/search/QuickSearch';
import type { BackendHotel, BackendRoomType, AvailableRoomTypeResponse } from '@/lib/api';
import { searchAvailableRooms } from '@/lib/api';

interface HomeClientProps {
  initialHotels: BackendHotel[];
  initialFeaturedRooms: BackendRoomType[];
}

export default function HomeClient({ initialHotels, initialFeaturedRooms }: HomeClientProps) {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const stats = getHotelChainStats();
  
  // Extract unique cities from hotels
  const cities = React.useMemo(() => {
    const citySet = new Set(initialHotels.map(hotel => hotel.city).filter(Boolean));
    return Array.from(citySet).sort();
  }, [initialHotels]);

  // State for search
  const [searchResults, setSearchResults] = useState<AvailableRoomTypeResponse[]>([]);
  const [searching, setSearching] = useState(false);
  const [searchError, setSearchError] = useState<string | null>(null);
  const [hasSearched, setHasSearched] = useState(false);

  // Handle search
  const handleSearch = async (searchParams: {
    city: string;
    checkinDate: string;
    checkoutDate: string;
    guests: number;
  }) => {
    try {
      setSearching(true);
      setSearchError(null);
      setHasSearched(true);

      const results = await searchAvailableRooms({
        city: searchParams.city,
        checkinDate: searchParams.checkinDate,
        checkoutDate: searchParams.checkoutDate,
        adults: searchParams.guests,
        children: 0,
      });

      setSearchResults(results);
    } catch (error) {
      console.error('Search error:', error);
      setSearchError('Không thể tìm kiếm phòng. Vui lòng thử lại sau.');
    } finally {
      setSearching(false);
    }
  };

  return (
    <>
      {/* Hero Section */}
      <Box
        sx={{
          position: 'relative',
          height: { xs: '55vh', md: '110vh' },
          backgroundImage:
            'linear-gradient(135deg, rgba(102,126,234,0.75) 0%, rgba(118,75,162,0.75) 100%), url(/images/hero.jpg)',
          backgroundSize: 'cover',
          backgroundPosition: 'center',
          display: 'flex',
          alignItems: 'center',
          justifyContent: 'center',
          color: 'white',
          textAlign: 'center',
          '@keyframes bounce': {
            '0%, 100%': { transform: 'translateY(-2px)' },
            '50%': { transform: 'translateY(2px)' },
          },
        }}
      >
        <Container maxWidth="lg" sx={{ position: 'relative', zIndex: 1 }}>
          <Typography
            variant={isMobile ? 'h3' : 'h1'}
            gutterBottom
            fontWeight={700}
          >
            {HOTEL_CHAIN.name}
          </Typography>
          <Typography
            variant={isMobile ? 'h6' : 'h5'}
            sx={{ mb: 1 }}
          >
            {HOTEL_CHAIN.tagline}
          </Typography>
          <Typography
            variant="body1"
            sx={{ mb: 4, maxWidth: 600, mx: 'auto', opacity: 0.95 }}
          >
            Khám phá sự sang trọng tại {cities.length} điểm đến tuyệt đẹp khắp Việt Nam
          </Typography>
          <Box sx={{ display: 'flex', gap: 2, justifyContent: 'center', flexWrap: 'wrap' }}>
            <Button
              variant="contained"
              size="large"
              component={Link}
              href="/hotels"
              endIcon={<ArrowForward />}
              sx={{
                py: 1.5,
                px: 4,
                fontSize: '1.1rem',
                bgcolor: 'secondary.main',
                color: 'black',
                '&:hover': { bgcolor: 'secondary.light' },
              }}
            >
              Khám phá khách sạn
            </Button>
            <Button
              variant="outlined"
              size="large"
              component={Link}
              href="/rooms"
              sx={{
                py: 1.5,
                px: 4,
                fontSize: '1.1rem',
                color: 'white',
                borderColor: 'white',
                '&:hover': {
                  borderColor: 'white',
                  backgroundColor: 'rgba(255,255,255,0.1)',
                },
              }}
            >
              Xem tất cả phòng
            </Button>
          </Box>
        </Container>
        {/* Scroll hint */}
        <Box
          sx={{
            position: 'absolute',
            bottom: '12vh',
            left: 0,
            right: 0,
            display: { xs: 'none', sm: 'flex' },
            justifyContent: 'center',
          }}
        >
          <Box
            component={Link}
            href="#main"
            sx={{
              display: 'flex',
              alignItems: 'center',
              gap: 1,
              color: 'inherit',
              textDecoration: 'none',
              px: 1.5,
              py: 0.75,
              borderRadius: 999,
              bgcolor: 'rgba(0,0,0,0.25)',
              backdropFilter: 'blur(4px)',
              transition: 'background-color 0.2s ease',
              '&:hover': { bgcolor: 'rgba(0,0,0,0.35)' },
            }}
          >
            <Typography variant="body2" sx={{ letterSpacing: 0.4 }}>
              Cuộn để xem thêm
            </Typography>
            <KeyboardArrowDown sx={{ animation: 'bounce 1.6s ease-in-out infinite' }} />
          </Box>
        </Box>
      </Box>

      {/* Quick Search Section */}
      <Container id="main" maxWidth="lg" sx={{ py: { xs: 4, md: 6 }, mt: { xs: -8, md: -12 } }}>
        <QuickSearch cities={cities} onSearch={handleSearch} />
      </Container>

      {/* Search Results Section */}
      {hasSearched && (
        <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
          <Typography
            variant={isMobile ? 'h4' : 'h3'}
            align="center"
            gutterBottom
            fontWeight={700}
          >
            Kết quả tìm kiếm
          </Typography>

          {searching && (
            <Box sx={{ display: 'flex', justifyContent: 'center', py: 8 }}>
              <CircularProgress />
            </Box>
          )}

          {searchError && (
            <Alert severity="error" sx={{ mb: 3 }}>
              {searchError}
            </Alert>
          )}

          {!searching && !searchError && searchResults.length === 0 && (
            <Box sx={{ textAlign: 'center', py: 8 }}>
              <Typography variant="h6" color="text.secondary" gutterBottom>
                Không tìm thấy phòng phù hợp
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Vui lòng thử lại với các tiêu chí khác
              </Typography>
            </Box>
          )}

          {!searching && !searchError && searchResults.length > 0 && (
            <Box sx={{ 
              display: 'grid', 
              gridTemplateColumns: { 
                xs: '1fr', 
                sm: 'repeat(2, 1fr)', 
                lg: 'repeat(3, 1fr)' 
              }, 
              gap: 3,
              mb: 4
            }}>
              {searchResults.map((room) => (
                <Card key={`${room.roomTypeId}-${room.checkinDate}`} sx={{ p: 2 }}>
                  <Typography variant="h6" gutterBottom>
                    {room.roomTypeName}
                  </Typography>
                  <Typography variant="body2" color="text.secondary" sx={{ mb: 1 }}>
                    {room.description}
                  </Typography>
                  <Box sx={{ mb: 1 }}>
                    <Typography variant="caption" color="text.secondary">
                      {room.nights} đêm
                    </Typography>
                    <Typography variant="h5" color="primary" fontWeight={600}>
                      {room.totalPrice.toLocaleString('vi-VN')}₫
                    </Typography>
                  </Box>
                  <Typography variant="body2" color="text.secondary">
                    {room.availableRooms} phòng còn trống
                  </Typography>
                </Card>
              ))}
            </Box>
          )}
        </Container>
      )}

      {/* Hotel Chain Stats */}
      <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
        <Box
          sx={{
            display: 'grid',
            gridTemplateColumns: { xs: '1fr 1fr', md: 'repeat(4, 1fr)' },
            gap: 3,
            textAlign: 'center',
          }}
        >
            {[
            { label: 'Khách sạn', value: initialHotels.length, icon: <HotelIcon /> },
            { label: 'Điểm đến', value: cities.length, icon: <LocationIcon /> },
            { label: 'Phòng', value: stats.totalRooms, icon: <BedIcon /> },
            { label: 'Điểm đánh giá TB', value: stats.averageRating.toFixed(1), icon: <StarIcon /> },
          ].map((stat, index) => (
            <Card key={index} sx={{ p: 3, textAlign: 'center' }}>
              <Box sx={{ 
                display: 'flex', 
                alignItems: 'center', 
                justifyContent: 'center',
                gap: 1,
                mb: 1
              }}>
                <Box sx={{ color: 'primary.main' }}>
                  {stat.icon}
                </Box>
                <Typography variant="h3" fontWeight="bold" color="primary">
                  {stat.value}
                </Typography>
              </Box>
              <Typography variant="body1" color="text.secondary">
                {stat.label}
              </Typography>
            </Card>
          ))}
        </Box>
      </Container>

      {/* Featured Hotels */}
      <Box sx={{ bgcolor: 'background.default', py: { xs: 6, md: 10 } }}>
        <Container maxWidth="lg">
          <Typography
            variant={isMobile ? 'h4' : 'h3'}
            align="center"
            gutterBottom
            fontWeight={700}
          >
            Khách sạn nổi bật
          </Typography>
          <Typography
            variant="body1"
            align="center"
            color="text.secondary"
            sx={{ mb: 6 }}
          >
            Bộ sưu tập khách sạn cao cấp được tuyển chọn khắp Việt Nam
          </Typography>

          <Box sx={{ 
            display: 'grid', 
            gridTemplateColumns: { 
              xs: '1fr', 
              sm: 'repeat(2, 1fr)', 
              lg: 'repeat(3, 1fr)' 
            }, 
            gap: 3 
          }}>
            {initialHotels.slice(0, 3).map((hotel) => (
              <UnifiedHotelCard key={hotel.id} hotel={hotel} featured />
            ))}
          </Box>

          <Box sx={{ display: 'flex', justifyContent: 'center', mt: 4 }}>
            <Button
              variant="outlined"
              size="large"
              component={Link}
              href="/hotels"
              endIcon={<ArrowForward />}
            >
              Xem tất cả khách sạn
            </Button>
          </Box>
        </Container>
      </Box>

      {/* About Section */}
      <Container maxWidth="lg" sx={{ py: { xs: 6, md: 10 } }}>
        <Box sx={{ textAlign: 'center', maxWidth: 800, mx: 'auto' }}>
          <Typography variant={isMobile ? 'h4' : 'h3'} gutterBottom fontWeight={700}>
            Khách Sạn Nghỉ Dưỡng Luxe
          </Typography>
          <Typography variant="body1" color="text.secondary" paragraph>
            Được thành lập vào năm {HOTEL_CHAIN.founded}, {HOTEL_CHAIN.name} đã phát triển thành một bộ sưu tập uy tín gồm {initialHotels.length} tài sản cao cấp trải dài trên các điểm đến được săn đón nhất của Việt Nam.
          </Typography>
          <Box sx={{ mt: 4 }}>
            <Button
              variant="outlined"
              size="large"
              component={Link}
              href="/about"
              endIcon={<ArrowForward />}
              sx={{ mt: 2 }}
            >
              Câu chuyện của chúng tôi
            </Button>
          </Box>
        </Box>
      </Container>

      {/* Featured Rooms */}
      <Container maxWidth="lg" sx={{ py: { xs: 6, md: 10 } }}>
        <Typography
          variant={isMobile ? 'h4' : 'h3'}
          align="center"
          gutterBottom
          fontWeight={700}
        >
          Phòng nổi bật
        </Typography>
        <Typography
          variant="body1"
          align="center"
          color="text.secondary"
          sx={{ mb: 6 }}
        >
          Lựa chọn từ các hạng phòng cao cấp của chúng tôi
        </Typography>

        <Box sx={{ 
          display: 'grid', 
          gridTemplateColumns: { 
            xs: '1fr', 
            sm: 'repeat(2, 1fr)', 
            lg: 'repeat(3, 1fr)' 
          }, 
          gap: 3 
        }}>
          {initialFeaturedRooms.map((room) => (
            <RoomCard key={room.id} roomType={room} />
          ))}
        </Box>

        <Box sx={{ display: 'flex', justifyContent: 'center', mt: 4 }}>
          <Button
            variant="contained"
            size="large"
            component={Link}
            href="/rooms"
            endIcon={<ArrowForward />}
          >
            Xem tất cả phòng
          </Button>
        </Box>
      </Container>

      {/* CTA Section */}
      <Box
        sx={{
          backgroundImage:
            'linear-gradient(135deg, rgba(25,118,210,0.9) 0%, rgba(21,101,192,0.9) 100%), url(/images/cta-bg.jpg)',
          backgroundSize: 'cover',
          backgroundPosition: 'center',
          color: 'white',
          py: { xs: 8, md: 12 },
        }}
      >
        <Container maxWidth="md" sx={{ textAlign: 'center' }}>
          <Typography variant={isMobile ? 'h4' : 'h3'} gutterBottom fontWeight={700}>
            Sẵn sàng cho kỳ nghỉ hoàn hảo?
          </Typography>
          <Typography variant="h6" sx={{ mb: 4, opacity: 0.95 }}>
            Đặt phòng ngay hôm nay và trải nghiệm sự sang trọng
          </Typography>
          <Button
            variant="contained"
            size="large"
            component={Link}
            href="/rooms"
            sx={{
              bgcolor: 'secondary.main',
              color: 'black',
              py: 1.5,
              px: 4,
              fontSize: '1.1rem',
              '&:hover': { bgcolor: 'secondary.light' },
            }}
          >
            Đặt phòng ngay
          </Button>
        </Container>
      </Box>
    </>
  );
}
