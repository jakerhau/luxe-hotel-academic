// ============================================
// LUXE GUEST WEB - Booking Success Page (SSR)
// ============================================

import React from 'react';
import {
  Container,
  Typography,
  Box,
  Button,
  Card,
  CardContent,
  Divider,
  Alert,
  Chip,
} from '@mui/material';
import {
  CheckCircle,
  CalendarToday,
  LocationOn,
  Home,
  RoomService,
} from '@mui/icons-material';
import Link from 'next/link';
import TopPad from '@/components/layout/TopPad';
import { getBookingByCode, formatBookingDates, formatPrice, type BookingResponse } from '@/lib/api/bookingApi';

type PageProps = {
  searchParams: Promise<{ code?: string }>;
};

export default async function BookingSuccessPage({ searchParams }: PageProps) {
  const params = await searchParams;
  const bookingCode = params.code;

  let booking: BookingResponse | null = null;
  let error = '';

  if (!bookingCode) {
    error = 'Không tìm thấy mã đặt phòng';
  } else {
    try {
      // Fetch booking server-side - use direct backend URL
      const backendUrl = process.env.BACKEND_API_URL || 'http://localhost:8088/api';
      const response = await fetch(`${backendUrl}/public/bookings/${bookingCode}`, {
        cache: 'no-store',
      });

      if (!response.ok) {
        throw new Error('Không tìm thấy booking');
      }

      const data = await response.json();
      booking = data.result;
    } catch (err: any) {
      console.error('Error fetching booking:', err);
      error = err.message || 'Không thể tải thông tin đặt phòng';
    }
  }

  if (error || !booking) {
    return (
      <Container maxWidth="md" sx={{ py: { xs: 4, md: 8 } }}>
        <TopPad />
        <Box sx={{ textAlign: 'center', py: 8 }}>
          <Alert severity="error" sx={{ mb: 3 }}>
            {error || 'Không tìm thấy thông tin đặt phòng'}
          </Alert>
          <Button variant="contained" size="large" component={Link} href="/">
            Về trang chủ
          </Button>
        </Box>
      </Container>
    );
  }

  const dates = formatBookingDates(booking);

  return (
    <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
      <TopPad />
      
      {/* Success Header */}
      <Box sx={{ textAlign: 'center', mb: 6 }}>
        <Box
          sx={{
            width: 80,
            height: 80,
            borderRadius: '50%',
            bgcolor: 'success.main',
            display: 'flex',
            alignItems: 'center',
            justifyContent: 'center',
            mx: 'auto',
            mb: 3,
          }}
        >
          <CheckCircle sx={{ fontSize: 40, color: 'white' }} />
        </Box>
        
        <Typography variant="h3" fontWeight={700} gutterBottom sx={{ fontSize: { xs: '1.75rem', md: '2.5rem' } }}>
          Đặt phòng thành công!
        </Typography>
        <Typography variant="body1" color="text.secondary" sx={{ mb: 2, maxWidth: 600, mx: 'auto' }}>
          Cảm ơn bạn đã chọn Luxe Hotels. Chúng tôi đã gửi thông tin đặt phòng đến email của bạn.
        </Typography>
        <Typography variant="h6" fontWeight={600} color="primary">
          Mã đặt phòng: {booking.code}
        </Typography>
      </Box>

      {/* Main Content - Desktop Layout */}
      <Box sx={{ display: { xs: 'block', md: 'flex' }, gap: 4, mb: 4 }}>
        {/* Left Column - Booking Details */}
        <Box sx={{ flex: 1 }}>
          <Card sx={{ mb: 3 }}>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom sx={{ mb: 3 }}>
                Chi tiết đặt phòng
              </Typography>
              
              <Box sx={{ display: 'grid', gap: 2 }}>
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                  <CalendarToday color="primary" />
                  <Box>
                    <Typography variant="body2" color="text.secondary">
                      Ngày nhận phòng
                    </Typography>
                    <Typography variant="body1" fontWeight={600}>
                      {dates.checkIn} - 12:00
                    </Typography>
                  </Box>
                </Box>
                
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                  <CalendarToday color="primary" />
                  <Box>
                    <Typography variant="body2" color="text.secondary">
                      Ngày trả phòng
                    </Typography>
                    <Typography variant="body1" fontWeight={600}>
                      {dates.checkOut} - 11:00
                    </Typography>
                  </Box>
                </Box>
                
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                  <LocationOn color="primary" />
                  <Box>
                    <Typography variant="body2" color="text.secondary">
                      Khách sạn
                    </Typography>
                    <Typography variant="body1" fontWeight={600}>
                      {booking.hotelName}
                    </Typography>
                  </Box>
                </Box>
                
                <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                  <Home color="primary" />
                  <Box>
                    <Typography variant="body2" color="text.secondary">
                      Loại phòng
                    </Typography>
                    <Typography variant="body1" fontWeight={600}>
                      {booking.roomTypeName}
                    </Typography>
                  </Box>
                </Box>

                <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                  <Home color="primary" />
                  <Box>
                    <Typography variant="body2" color="text.secondary">
                      Số lượng phòng
                    </Typography>
                    <Typography variant="body1" fontWeight={600}>
                      {booking.qty} phòng × {dates.nights} đêm
                    </Typography>
                  </Box>
                </Box>
              </Box>

              {/* Hotel Service (if exists) */}
              {booking.service && (
                <>
                  <Divider sx={{ my: 3 }} />
                  <Box>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2 }}>
                      <RoomService color="primary" />
                      <Typography variant="h6" fontWeight={600}>
                        Dịch vụ khách sạn đính kèm
                      </Typography>
                    </Box>
                    <Card variant="outlined" sx={{ bgcolor: 'background.default' }}>
                      <Box sx={{ display: 'flex' }}>
                        {booking.service.coverImage && (
                          <Box
                            component="img"
                            src={booking.service.coverImage}
                            alt={booking.service.name}
                            sx={{
                              width: 150,
                              height: 150,
                              minWidth: 150,
                              objectFit: 'cover',
                            }}
                          />
                        )}
                        <CardContent sx={{ flex: 1 }}>
                          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', mb: 1 }}>
                            <Box sx={{ flex: 1 }}>
                              <Typography variant="subtitle1" fontWeight={600}>
                                {booking.service.name}
                              </Typography>
                            </Box>
                            <Typography variant="subtitle1" fontWeight={600} color="primary" sx={{ ml: 2 }}>
                              {formatPrice(Number(booking.service.price), booking.currency)}
                            </Typography>
                          </Box>
                          {booking.service.description && (
                            <Typography variant="body2" color="text.secondary" sx={{ mt: 1 }}>
                              {booking.service.description}
                            </Typography>
                          )}
                        </CardContent>
                      </Box>
                    </Card>
                  </Box>
                </>
              )}

              <Divider sx={{ my: 3 }} />

              <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                <Typography variant="h6" fontWeight={600}>
                  Tổng thanh toán
                </Typography>
                <Typography variant="h5" fontWeight={700} color="primary">
                  {formatPrice(Number(booking.totalPrice), booking.currency)}
                </Typography>
              </Box>
            </CardContent>
          </Card>

          {/* Contact Information */}
          <Card sx={{ mb: 3 }}>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom sx={{ mb: 3 }}>
                Thông tin liên hệ khách sạn
              </Typography>
              
              <Box sx={{ display: 'grid', gap: 2 }}>
                {booking.hotelContactEmail && (
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                    <Typography variant="body2" color="text.secondary" sx={{ minWidth: 100 }}>
                      Email:
                    </Typography>
                    <Typography variant="body2" component="a" href={`mailto:${booking.hotelContactEmail}`} sx={{ color: 'primary.main', textDecoration: 'none', '&:hover': { textDecoration: 'underline' } }}>
                      {booking.hotelContactEmail}
                    </Typography>
                  </Box>
                )}
                {booking.hotelContactPhone && (
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 2 }}>
                    <Typography variant="body2" color="text.secondary" sx={{ minWidth: 100 }}>
                      Số điện thoại:
                    </Typography>
                    <Typography variant="body2" component="a" href={`tel:${booking.hotelContactPhone}`} sx={{ color: 'primary.main', textDecoration: 'none', '&:hover': { textDecoration: 'underline' } }}>
                      {booking.hotelContactPhone}
                    </Typography>
                  </Box>
                )}
              </Box>
              
              <Typography variant="body2" color="text.secondary" sx={{ mt: 3 }}>
                Thông tin xác nhận đã được gửi đến email và số điện thoại của bạn.
              </Typography>
            </CardContent>
          </Card>
        </Box>

        {/* Right Column - Important Notes & Actions */}
        <Box sx={{ width: { xs: '100%', md: 400 } }}>
          {/* Important Notes */}
          <Card sx={{ mb: 3, bgcolor: 'info.light', color: 'info.contrastText' }}>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom>
                Lưu ý quan trọng
              </Typography>
              <Box component="ul" sx={{ pl: 2, m: 0 }}>
                <Typography component="li" variant="body2" sx={{ mb: 1 }}>
                  Vui lòng mang theo CMND/CCCD khi nhận phòng
                </Typography>
                <Typography component="li" variant="body2" sx={{ mb: 1 }}>
                  Giờ nhận phòng: 12:00 - Giờ trả phòng: 11:00
                </Typography>
                <Typography component="li" variant="body2" sx={{ mb: 1 }}>
                  Nếu có thay đổi, vui lòng liên hệ trước 24h
                </Typography>
                <Typography component="li" variant="body2">
                  Chính sách hủy: Miễn phí trước 24h, phí 50% trong 24h
                </Typography>
              </Box>
            </CardContent>
          </Card>

          {/* Action Buttons */}
          <Card>
            <CardContent>
              <Typography variant="h6" fontWeight={600} gutterBottom sx={{ mb: 3 }}>
                Tiếp theo bạn muốn làm gì?
              </Typography>
              <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
                <Button
                  variant="contained"
                  size="large"
                  component={Link}
                  href="/"
                  startIcon={<Home />}
                  fullWidth
                >
                  Về trang chủ
                </Button>
                <Button
                  variant="outlined"
                  size="large"
                  component={Link}
                  href="/rooms"
                  fullWidth
                >
                  Đặt thêm phòng
                </Button>
                <Button
                  variant="text"
                  size="large"
                  component={Link}
                  href="/hotels"
                  fullWidth
                >
                  Khám phá khách sạn
                </Button>
              </Box>
            </CardContent>
          </Card>
        </Box>
      </Box>
    </Container>
  );
}
