// ============================================
// LUXE GUEST WEB - About Page
// ============================================

'use client';

import React, { useEffect, useState } from 'react';
import {
  Container,
  Typography,
  Box,
  Card,
  CardContent,
  Button,
  useTheme,
  useMediaQuery,
  Divider,
  CircularProgress,
  Alert,
} from '@mui/material';
import {
  Phone,
  Email,
  LocationOn,
  Star,
  Groups,
  EmojiEvents,
  Hotel as HotelIcon,
  Public,
} from '@mui/icons-material';
import Link from 'next/link';
import { HOTEL_CHAIN, HOTELS } from '@/lib/mockData';
import { getHotelChainStats, getAllCities } from '@/lib/hotelHelpers';
import TopPad from '@/components/layout/TopPad';
import BackendHotelCard from '@/components/hotels/BackendHotelCard';
import { fetchHotels, type BackendHotel } from '@/lib/api';

export default function AboutPage() {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  
  const stats = getHotelChainStats();
  const cities = getAllCities();

  // State for backend hotels
  const [hotels, setHotels] = useState<BackendHotel[]>([]);
  const [loading, setLoading] = useState(true);
  const [error, setError] = useState<string | null>(null);

  // Fetch hotels from backend
  useEffect(() => {
    const loadHotels = async () => {
      try {
        setLoading(true);
        setError(null);
        const data = await fetchHotels();
        setHotels(data);
      } catch (err) {
        console.error('Error loading hotels:', err);
        setError('Không thể tải danh sách khách sạn. Vui lòng thử lại sau.');
      } finally {
        setLoading(false);
      }
    };

    loadHotels();
  }, []);

  return (
    <Box>
      <TopPad color="#5079a2" />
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
            {HOTEL_CHAIN.name}
          </Typography>
          <Typography variant={isMobile ? 'body1' : 'h6'}>
            {HOTEL_CHAIN.tagline}
          </Typography>
        </Container>
      </Box>

      {/* About Content */}
      <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
        {/* Hotel Chain Info */}
        <Box sx={{ display: 'flex', flexDirection: { xs: 'column', md: 'row' }, gap: 4, mb: 6 }}>
          {/* Image */}
          <Box
            sx={{
              flex: { md: 1 },
              height: { xs: 250, md: 400 },
              borderRadius: 2,
              overflow: 'hidden',
              position: 'relative',
              bgcolor: 'grey.200',
            }}
          >
            <Box
              component="img"
              src="/images/call-center.jpg"
              alt={HOTEL_CHAIN.name}
              sx={{ width: '100%', height: '100%', objectFit: 'cover' }}
            />
          </Box>

          {/* Content */}
          <Box sx={{ flex: { md: 1 } }}>
            <Typography variant="h4" gutterBottom fontWeight={600}>
              Câu chuyện của chúng tôi
            </Typography>
            <Typography variant="body1" color="text.secondary" paragraph>
              {HOTEL_CHAIN.description}
            </Typography>
            <Typography variant="body1" color="text.secondary" paragraph>
              Được thành lập vào năm {HOTEL_CHAIN.founded}, {HOTEL_CHAIN.name} đã phát triển từ một khách sạn boutique đơn lẻ tại Hà Nội thành một bộ sưu tập uy tín gồm {stats.activeHotels} tài sản cao cấp trải dài trên các điểm đến được săn đón nhất của Việt Nam. Mỗi khách sạn đều được thiết kế cẩn thận để phản ánh đặc trưng độc đáo của địa điểm trong khi duy trì các tiêu chuẩn xuất sắc đặc trưng của chúng tôi.
            </Typography>
            <Typography variant="body1" color="text.secondary" paragraph>
              Sứ mệnh của chúng tôi là tạo ra những trải nghiệm khó quên bằng cách kết hợp sự hiếu khách đích thực của Việt Nam với các tiện ích đẳng cấp thế giới, dịch vụ xuất sắc và sự chú ý đến từng chi tiết. Từ các thành phố sôi động đến những bãi biển yên bình, chúng tôi mời bạn khám phá những điều tốt nhất của Việt Nam cùng {HOTEL_CHAIN.name}.
            </Typography>

            {/* Stats */}
            <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 4, mt: 4, justifyContent: { xs: 'center', md: 'flex-start' } }}>
              <Box>
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                  <HotelIcon sx={{ color: 'secondary.main' }} />
                  <Typography variant="h5" fontWeight={700} color="primary">
                    {stats.activeHotels}
                  </Typography>
                </Box>
                <Typography variant="body2" color="text.secondary">
                  Khách sạn cao cấp
                </Typography>
              </Box>
              <Box>
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                  <LocationOn sx={{ color: 'secondary.main' }} />
                  <Typography variant="h5" fontWeight={700} color="primary">
                    {cities.length}
                  </Typography>
                </Box>
                <Typography variant="body2" color="text.secondary">
                  Điểm đến
                </Typography>
              </Box>
              <Box>
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                  <Star sx={{ color: 'secondary.main' }} />
                  <Typography variant="h5" fontWeight={700} color="primary">
                    {stats.averageRating.toFixed(1)}
                  </Typography>
                </Box>
                <Typography variant="body2" color="text.secondary">
                  Đánh giá trung bình
                </Typography>
              </Box>
              <Box>
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 1 }}>
                  <Groups sx={{ color: 'secondary.main' }} />
                  <Typography variant="h5" fontWeight={700} color="primary">
                    {(stats.totalReviews / 1000).toFixed(0)}K+
                  </Typography>
                </Box>
                <Typography variant="body2" color="text.secondary">
                  Đánh giá của khách
                </Typography>
              </Box>
            </Box>
          </Box>
        </Box>

        <Divider sx={{ my: 6 }} />

        {/* Our Locations */}
        <Box sx={{ mb: 6 }}>
          <Typography variant="h4" gutterBottom fontWeight={600} textAlign="center">
            Các địa điểm của chúng tôi
          </Typography>
          <Typography variant="body1" color="text.secondary" textAlign="center" sx={{ mb: 4 }}>
            Khám phá sự sang trọng tại các điểm đến tuyệt đẹp nhất của Việt Nam
          </Typography>

          {/* Loading State */}
          {loading && (
            <Box sx={{ display: 'flex', justifyContent: 'center', py: 8 }}>
              <CircularProgress />
            </Box>
          )}

          {/* Error State */}
          {error && (
            <Alert severity="error" sx={{ mb: 3 }}>
              {error}
            </Alert>
          )}

          {/* Hotels Grid */}
          {!loading && !error && (
            <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: '1fr 1fr', md: '1fr 1fr 1fr' }, gap: 3 }}>
              {hotels.map((hotel) => (
                <BackendHotelCard key={hotel.id} hotel={hotel} />
              ))}
            </Box>
          )}

          {/* Empty State */}
          {!loading && !error && hotels.length === 0 && (
            <Box sx={{ textAlign: 'center', py: 8 }}>
              <Typography variant="h6" color="text.secondary">
                Chưa có khách sạn nào
              </Typography>
            </Box>
          )}
        </Box>

        <Divider sx={{ my: 6 }} />

        {/* Contact Information */}
        <Box sx={{ mb: 6 }}>
          <Typography variant="h4" gutterBottom fontWeight={600} textAlign="center">
            Liên hệ với chúng tôi
          </Typography>
          <Typography variant="body1" color="text.secondary" textAlign="center" sx={{ mb: 4 }}>
            Đội ngũ của chúng tôi luôn sẵn sàng hỗ trợ bạn
          </Typography>

          <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 3, justifyContent: 'center' }}>
            {/* Headquarters */}
            <Box
              sx={{
                flex: {
                  xs: '1 1 100%',
                  md: '1 1 calc(33.333% - 16px)',
                },
                minWidth: { xs: '100%', md: '250px' },
              }}
            >
              <Card sx={{ height: '100%', textAlign: 'center' }}>
                <CardContent>
                  <Box
                    sx={{
                      width: 60,
                      height: 60,
                      borderRadius: '50%',
                      bgcolor: 'primary.main',
                      color: 'white',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      margin: '0 auto',
                      mb: 2,
                    }}
                  >
                    <LocationOn fontSize="large" />
                  </Box>
                  <Typography variant="h6" gutterBottom fontWeight={600}>
                    Trụ sở chính
                  </Typography>
                  <Typography variant="body2" color="text.secondary">
                    {HOTEL_CHAIN.headquarters}
                  </Typography>
                </CardContent>
              </Card>
            </Box>

            {/* Website */}
            <Box
              sx={{
                flex: {
                  xs: '1 1 100%',
                  md: '1 1 calc(33.333% - 16px)',
                },
                minWidth: { xs: '100%', md: '250px' },
              }}
            >
              <Card sx={{ height: '100%', textAlign: 'center' }}>
                <CardContent>
                  <Box
                    sx={{
                      width: 60,
                      height: 60,
                      borderRadius: '50%',
                      bgcolor: 'primary.main',
                      color: 'white',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      margin: '0 auto',
                      mb: 2,
                    }}
                  >
                    <Public fontSize="large" />
                  </Box>
                  <Typography variant="h6" gutterBottom fontWeight={600}>
                    Trang web
                  </Typography>
                  <Typography variant="body2" color="text.secondary">
                    {HOTEL_CHAIN.website}
                  </Typography>
                </CardContent>
              </Card>
            </Box>

            {/* Email */}
            <Box
              sx={{
                flex: {
                  xs: '1 1 100%',
                  md: '1 1 calc(33.333% - 16px)',
                },
                minWidth: { xs: '100%', md: '250px' },
              }}
            >
              <Card sx={{ height: '100%', textAlign: 'center' }}>
                <CardContent>
                  <Box
                    sx={{
                      width: 60,
                      height: 60,
                      borderRadius: '50%',
                      bgcolor: 'primary.main',
                      color: 'white',
                      display: 'flex',
                      alignItems: 'center',
                      justifyContent: 'center',
                      margin: '0 auto',
                      mb: 2,
                    }}
                  >
                    <Email fontSize="large" />
                  </Box>
                  <Typography variant="h6" gutterBottom fontWeight={600}>
                    Email
                  </Typography>
                  <Typography variant="body2" color="text.secondary">
                    info@luxehotels.vn
                  </Typography>
                </CardContent>
              </Card>
            </Box>
          </Box>
        </Box>

        {/* CTA Section */}
        <Card sx={{ bgcolor: 'primary.main', color: 'white', textAlign: 'center' }}>
          <CardContent sx={{ py: 4 }}>
            <Typography variant="h4" gutterBottom fontWeight={600}>
              Sẵn sàng trải nghiệm sự sang trọng?
            </Typography>
            <Typography variant="body1" sx={{ mb: 3 }}>
              Đặt phòng tại bất kỳ {stats.activeHotels} tài sản đặc biệt nào của chúng tôi
            </Typography>
            <Box sx={{ display: 'flex', gap: 2, justifyContent: 'center', flexWrap: 'wrap' }}>
              <Button
                variant="contained"
                size="large"
                component={Link}
                href="/hotels"
                sx={{
                  bgcolor: 'white',
                  color: 'primary.main',
                  '&:hover': {
                    bgcolor: 'grey.100',
                  },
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
                  borderColor: 'white',
                  color: 'white',
                  '&:hover': {
                    borderColor: 'white',
                    bgcolor: 'rgba(255,255,255,0.1)',
                  },
                }}
              >
                Duyệt phòng
              </Button>
            </Box>
          </CardContent>
        </Card>
      </Container>
    </Box>
  );
}
