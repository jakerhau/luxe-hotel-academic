'use client';

// ============================================
// LUXE GUEST WEB - Booking Details Page
// ============================================

import React from 'react';
import { useParams } from 'next/navigation';
import {
  Container,
  Typography,
  Box,
  Card,
  CardContent,
  Button,
  Chip,
  Divider,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
  useTheme,
  useMediaQuery,
  Grid,
} from '@mui/material';
import {
  ArrowBack,
  CalendarToday,
  Person,
  Bed,
  AttachMoney,
  RoomService,
  Restaurant,
  Spa,
  LocalLaundryService,
  CheckCircle,
  Schedule,
  AccessTime,
  Print,
  Share,
  Download,
  Cancel,
  Phone,
  Email,
  Visibility,
} from '@mui/icons-material';
import Link from 'next/link';
import { format } from 'date-fns';
import TopPad from '@/components/layout/TopPad';

export default function BookingDetailsClient() {
  const params = useParams();
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  
  const bookingId = params?.bookingId as string;

  // Mock booking data - in real app, this would come from API
  const mockBooking = {
    id: bookingId,
    room: {
      id: 'hanoi-deluxe-1',
      name: 'Deluxe Hà Nội',
      type: 'Deluxe',
      bedType: '1 Giường King',
      maxGuests: 2,
      size: 35,
      price: 180,
      images: ['/images/rooms/hanoi/deluxe-1.jpg'],
      facilities: [
        { id: 'wifi', name: 'Wi-Fi miễn phí' },
        { id: 'ac', name: 'Điều hòa' },
        { id: 'tv', name: 'TV màn hình phẳng' },
        { id: 'minibar', name: 'Minibar' },
      ]
    },
    hotel: {
      id: 'hanoi-heritage',
      name: 'Luxe Hà Nội Di Sản',
      shortName: 'Hà Nội Di Sản',
      location: {
        address: '123 Phố Cổ, Hoàn Kiếm, Hà Nội',
        city: 'Hà Nội'
      },
      contact: {
        phone: '+84 24 3825 1234',
        email: 'hanoi@luxehotels.com'
      },
      rating: 4.8,
      reviews: 1247
    },
    checkIn: new Date('2024-01-15'),
    checkOut: new Date('2024-01-17'),
    nights: 2,
    guests: 2,
    totalAmount: 9000000, // VND
    services: [
      {
        id: 'breakfast',
        name: 'Bữa sáng buffet',
        price: 625000,
        currency: 'VND',
        date: new Date('2024-01-16'),
        icon: <Restaurant />
      },
      {
        id: 'spa',
        name: 'Massage thư giãn',
        price: 1250000,
        currency: 'VND',
        date: new Date('2024-01-16'),
        icon: <Spa />
      }
    ],
    status: 'completed',
    bookingDate: new Date('2024-01-10'),
    confirmationNumber: 'LXH-2024-001234'
  };

  const formatCurrency = (amount: number) => {
    return amount.toLocaleString('vi-VN') + '₫';
  };

  const getStatusColor = (status: string) => {
    switch (status) {
      case 'completed': return 'success';
      case 'upcoming': return 'info';
      case 'cancelled': return 'error';
      default: return 'default';
    }
  };

  const getStatusText = (status: string) => {
    switch (status) {
      case 'completed': return 'Hoàn thành';
      case 'upcoming': return 'Sắp tới';
      case 'cancelled': return 'Đã hủy';
      default: return 'Không xác định';
    }
  };

  return (
    <>
      <TopPad />
      <Container maxWidth="lg" sx={{ py: { xs: 2, md: 4 }, px: { xs: 2, md: 3 } }}>
        {/* Header */}
        <Box sx={{ mb: 4 }}>
          <Button
            component={Link}
            href="/account"
            startIcon={<ArrowBack />}
            variant="outlined"
            sx={{ mb: 2 }}
          >
            Quay lại
          </Button>
          
          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', flexWrap: 'wrap', gap: 2 }}>
            <Box>
              <Typography variant="h4" fontWeight="bold" gutterBottom>
                Chi tiết đặt phòng
              </Typography>
              <Typography variant="body1" color="text.secondary">
                Mã đặt phòng: {mockBooking.confirmationNumber}
              </Typography>
            </Box>
            
            <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap' }}>
              <Chip
                label={getStatusText(mockBooking.status)}
                color={getStatusColor(mockBooking.status) as 'success' | 'info' | 'error' | 'default'}
                variant="filled"
              />
              <Button
                variant="outlined"
                startIcon={<Print />}
                size="small"
              >
                In
              </Button>
              <Button
                variant="outlined"
                startIcon={<Share />}
                size="small"
              >
                Chia sẻ
              </Button>
            </Box>
          </Box>
        </Box>

        {/* Main Content */}
        <Box sx={{
          display: 'grid',
          gridTemplateColumns: { xs: '1fr', lg: '2fr 1fr' },
          gap: 4,
          mb: 4
        }}>
          {/* Left Column - Booking Details */}
          <Box>
            {/* Room Information */}
            <Card sx={{ mb: 3 }}>
              <CardContent>
                <Typography variant="h6" fontWeight="bold" gutterBottom>
                  Thông tin phòng
                </Typography>
                
                <Box sx={{ display: 'flex', gap: 2, mb: 2 }}>
                  <Box sx={{
                    width: { xs: 80, md: 120 },
                    height: { xs: 60, md: 90 },
                    borderRadius: 1,
                    overflow: 'hidden',
                    bgcolor: 'grey.200'
                  }}>
                    <Box
                      component="img"
                      src={mockBooking.room.images?.[0] || '/images/placeholder.jpg'}
                      alt={mockBooking.room.name}
                      sx={{
                        width: '100%',
                        height: '100%',
                        objectFit: 'cover'
                      }}
                    />
                  </Box>
                  
                  <Box sx={{ flex: 1 }}>
                    <Typography variant="h6" fontWeight="bold" gutterBottom>
                      {mockBooking.room.name}
                    </Typography>
                    <Typography variant="body2" color="text.secondary" sx={{ mb: 1 }}>
                      {mockBooking.room.bedType} • {mockBooking.room.maxGuests} khách • {mockBooking.room.size}m²
                    </Typography>
                    <Typography variant="h6" color="primary" fontWeight="bold">
                      {formatCurrency(mockBooking.room.price * 25000)} / đêm
                    </Typography>
                  </Box>
                </Box>

                <Divider sx={{ my: 2 }} />

                <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: '1fr 1fr' }, gap: 2 }}>
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <CalendarToday color="primary" fontSize="small" />
                    <Box>
                      <Typography variant="caption" color="text.secondary">
                        Nhận phòng
                      </Typography>
                      <Typography variant="body2" fontWeight="bold">
                        {format(mockBooking.checkIn, 'dd/MM/yyyy')}
                      </Typography>
                    </Box>
                  </Box>
                  
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <CalendarToday color="primary" fontSize="small" />
                    <Box>
                      <Typography variant="caption" color="text.secondary">
                        Trả phòng
                      </Typography>
                      <Typography variant="body2" fontWeight="bold">
                        {format(mockBooking.checkOut, 'dd/MM/yyyy')}
                      </Typography>
                    </Box>
                  </Box>
                  
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <Bed color="primary" fontSize="small" />
                    <Box>
                      <Typography variant="caption" color="text.secondary">
                        Số đêm
                      </Typography>
                      <Typography variant="body2" fontWeight="bold">
                        {mockBooking.nights} đêm
                      </Typography>
                    </Box>
                  </Box>
                  
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <Person color="primary" fontSize="small" />
                    <Box>
                      <Typography variant="caption" color="text.secondary">
                        Số khách
                      </Typography>
                      <Typography variant="body2" fontWeight="bold">
                        {mockBooking.guests} khách
                      </Typography>
                    </Box>
                  </Box>
                </Box>
              </CardContent>
            </Card>

            {/* Services Used */}
            <Card sx={{ mb: 3 }}>
              <CardContent>
                <Typography variant="h6" fontWeight="bold" gutterBottom>
                  Dịch vụ đã sử dụng
                </Typography>
                
                {mockBooking.services.map((service) => (
                  <Box key={service.id} sx={{ mb: 2 }}>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, mb: 1 }}>
                      <Box sx={{ color: 'primary.main' }}>
                        {service.icon}
                      </Box>
                      <Box sx={{ flex: 1 }}>
                        <Typography variant="body1" fontWeight="bold">
                          {service.name}
                        </Typography>
                        <Typography variant="caption" color="text.secondary">
                          Ngày sử dụng: {format(service.date, 'dd/MM/yyyy')}
                        </Typography>
                      </Box>
                      <Typography variant="h6" color="primary" fontWeight="bold">
                        {formatCurrency(service.price)}
                      </Typography>
                    </Box>
                    <Divider />
                  </Box>
                ))}
              </CardContent>
            </Card>

            {/* Hotel Information */}
            <Card>
              <CardContent>
                <Typography variant="h6" fontWeight="bold" gutterBottom>
                  Thông tin khách sạn
                </Typography>
                
                <Box sx={{ mb: 2 }}>
                  <Typography variant="h5" fontWeight="bold" color="primary" gutterBottom>
                    {mockBooking.hotel.name}
                  </Typography>
                  <Typography variant="body2" color="text.secondary" sx={{ mb: 1 }}>
                    {mockBooking.hotel.location.city}
                  </Typography>
                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <Typography variant="body2" color="text.secondary">
                      {mockBooking.hotel.rating}/5 ({mockBooking.hotel.reviews} đánh giá)
                    </Typography>
                  </Box>
                </Box>

                <List dense>
                  <ListItem sx={{ py: 0.5 }}>
                    <ListItemIcon sx={{ minWidth: 40 }}>
                      <Phone color="primary" fontSize="small" />
                    </ListItemIcon>
                    <ListItemText
                      primary="Điện thoại"
                      secondary={mockBooking.hotel.contact.phone}
                      primaryTypographyProps={{ fontWeight: 'bold', variant: 'body2' }}
                      secondaryTypographyProps={{ variant: 'body2' }}
                    />
                  </ListItem>
                  <ListItem sx={{ py: 0.5 }}>
                    <ListItemIcon sx={{ minWidth: 40 }}>
                      <Email color="primary" fontSize="small" />
                    </ListItemIcon>
                    <ListItemText
                      primary="Email"
                      secondary={mockBooking.hotel.contact.email}
                      primaryTypographyProps={{ fontWeight: 'bold', variant: 'body2' }}
                      secondaryTypographyProps={{ variant: 'body2' }}
                    />
                  </ListItem>
                </List>
              </CardContent>
            </Card>
          </Box>

          {/* Right Column - Booking Summary */}
          <Box>
            <Card sx={{ position: { lg: 'sticky' }, top: { lg: 100 } }}>
              <CardContent>
                <Typography variant="h6" fontWeight="bold" gutterBottom>
                  Tóm tắt đặt phòng
                </Typography>
                
                <Box sx={{ mb: 2 }}>
                  <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                    <Typography variant="body2">
                      Phòng ({mockBooking.nights} đêm)
                    </Typography>
                    <Typography variant="body2" fontWeight="bold">
                      {formatCurrency(mockBooking.room.price * 25000 * mockBooking.nights)}
                    </Typography>
                  </Box>
                  
                  {mockBooking.services.map((service) => (
                    <Box key={service.id} sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                      <Typography variant="body2">
                        {service.name}
                      </Typography>
                      <Typography variant="body2" fontWeight="bold">
                        {formatCurrency(service.price)}
                      </Typography>
                    </Box>
                  ))}
                  
                  <Divider sx={{ my: 2 }} />
                  
                  <Box sx={{ display: 'flex', justifyContent: 'space-between' }}>
                    <Typography variant="h6" fontWeight="bold">
                      Tổng cộng
                    </Typography>
                    <Typography variant="h6" color="primary" fontWeight="bold">
                      {formatCurrency(mockBooking.totalAmount)}
                    </Typography>
                  </Box>
                </Box>

                <Typography variant="caption" color="text.secondary" sx={{ mb: 2, display: 'block' }}>
                  Đặt phòng ngày: {format(mockBooking.bookingDate, 'dd/MM/yyyy')}
                </Typography>

                <Button
                  variant="contained"
                  fullWidth
                  startIcon={<Visibility />}
                  component={Link}
                  href={`/hotels/${mockBooking.hotel.id}`}
                  sx={{ mb: 1 }}
                >
                  Xem khách sạn
                </Button>
                
                <Button
                  variant="outlined"
                  fullWidth
                  startIcon={<Download />}
                  sx={{ mb: 1 }}
                >
                  Tải hóa đơn
                </Button>
              </CardContent>
            </Card>
          </Box>
        </Box>
      </Container>
    </>
  );
}
