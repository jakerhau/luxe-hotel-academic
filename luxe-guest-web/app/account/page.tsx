// ============================================
// LUXE GUEST WEB - Account Page
// ============================================

'use client';

import React, { useState, useEffect } from 'react';
import {
  Container,
  Typography,
  Box,
  Card,
  CardContent,
  Button,
  Tabs,
  Tab,
  Avatar,
  Badge,
  Tooltip,
  Chip,
  Divider,
  IconButton,
  useTheme,
  useMediaQuery,
  Alert,
  CircularProgress,
} from '@mui/material';
import {
  Person,
  CalendarMonth,
  ShoppingCart,
  Edit,
  Delete,
  ShoppingCartCheckout,
  LocalOffer,
  Logout as LogoutIcon,
  Lock,
  Security,
  Notifications,
  Language,
  Palette,
  Email,
  Phone,
  CalendarToday,
  Hotel,
  People,
  Bedtime,
} from '@mui/icons-material';
import Link from 'next/link';
import { useCartStore } from '@/store/cartStore';
import { useAuthStore } from '@/store/authStore';
import { format } from 'date-fns';
import { useRouter } from 'next/navigation';
import TopPad from '@/components/layout/TopPad';
import * as bookingApi from '@/lib/api/bookingApi';

interface TabPanelProps {
  children?: React.ReactNode;
  index: number;
  value: number;
}

function TabPanel(props: TabPanelProps) {
  const { children, value, index, ...other } = props;

  return (
    <div
      role="tabpanel"
      hidden={value !== index}
      id={`tabpanel-${index}`}
      aria-labelledby={`tab-${index}`}
      {...other}
    >
      {value === index && <Box sx={{ py: 3 }}>{children}</Box>}
    </div>
  );
}

// Remove mock user data - will use auth store instead

export default function AccountPage() {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const [tabValue, setTabValue] = useState(0);
  const [bookings, setBookings] = useState<bookingApi.BookingListItem[]>([]);
  const [loadingBookings, setLoadingBookings] = useState(true);
  const [bookingError, setBookingError] = useState('');

  const { items, discount, removeFromCart, applyDiscount, removeDiscount, getSubtotal, getTotal } = useCartStore();
  const cartCount = items.reduce((sum, item) => sum + item.quantity, 0);
  const { user, clearAuth, isAuthenticated } = useAuthStore();
  const router = useRouter();

  // Check authentication and redirect if not authenticated
  React.useEffect(() => {
    if (!isAuthenticated() || !user) {
      router.push('/login');
    }
  }, [isAuthenticated, user, router]);

  // Fetch bookings when user is available
  useEffect(() => {
    const fetchBookings = async () => {
      if (!user?.id) return;
      
      try {
        setLoadingBookings(true);
        setBookingError('');
        const data = await bookingApi.getBookingsByUserId(user.id);
        setBookings(data);
      } catch (err: any) {
        console.error('Error fetching bookings:', err);
        setBookingError(err.message || 'Không thể tải danh sách booking');
      } finally {
        setLoadingBookings(false);
      }
    };

    fetchBookings();
  }, [user?.id]);

  const handleTabChange = (event: React.SyntheticEvent, newValue: number) => {
    setTabValue(newValue);
  };

  return (
    <Container maxWidth="lg" sx={{ py: { xs: 2, md: 6 } }}>
      <TopPad />
      {/* Header */}
      {user && (
        <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'space-between', mb: { xs: 2, md: 4 } }}>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1.5 }}>
            <Avatar
              sx={{
                width: { xs: 48, md: 64 },
                height: { xs: 48, md: 64 },
                bgcolor: 'primary.main',
                fontSize: { xs: 20, md: 28 },
              }}
            >
              {user.fullName?.charAt(0).toUpperCase() || 'U'}
            </Avatar>
            <Box>
              <Typography variant={isMobile ? 'h6' : 'h4'} fontWeight={700}>
                {user.fullName}
              </Typography>
              <Typography variant="body2" color="text.secondary">
                Thành viên từ {new Date(user.createdAt || new Date()).getFullYear()}
              </Typography>
            </Box>
          </Box>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            {isMobile ? (
              <Tooltip title="Đăng xuất" placement="bottom">
                <IconButton color="error" aria-label="logout" onClick={() => { clearAuth(); router.push('/login'); }}>
                  <LogoutIcon />
                </IconButton>
              </Tooltip>
            ) : (
              <Button size="small" variant="contained" color="error" startIcon={<LogoutIcon />} onClick={() => { clearAuth(); router.push('/login'); }}>
                Đăng xuất
              </Button>
            )}
          </Box>
        </Box>
      )}
      {!user && (
        <Box sx={{ textAlign: 'center', py: 4 }}>
          <Typography variant="h6" color="text.secondary">
            Đang tải thông tin...
          </Typography>
        </Box>
      )}

      {/* Tabs */}
      <Box sx={{ borderBottom: 1, borderColor: 'divider', mb: { xs: 1, md: 2 } }}>
        <Tabs
          value={tabValue}
          onChange={handleTabChange}
          variant={isMobile ? 'fullWidth' : 'standard'}
          sx={{ minHeight: 60 }}
        >
          <Tab 
            icon={<CalendarMonth />} 
            iconPosition="start" 
            label="Đặt phòng" 
            sx={{ minHeight: 60, py: 1 }}
          />
          <Tab 
            icon={<Person />} 
            iconPosition="start" 
            label="Hồ sơ" 
            sx={{ minHeight: 60, py: 1 }}
          />
        </Tabs>
      </Box>

      {/* Bookings Tab */}
      <TabPanel value={tabValue} index={0}>
        {loadingBookings ? (
          <Box sx={{ textAlign: 'center', py: 6 }}>
            <CircularProgress />
            <Typography variant="body2" color="text.secondary" sx={{ mt: 2 }}>
              Đang tải danh sách booking...
            </Typography>
          </Box>
        ) : bookingError ? (
          <Alert severity="error" sx={{ mb: 2 }}>
            {bookingError}
          </Alert>
        ) : bookings.length === 0 ? (
          <Card>
            <CardContent sx={{ textAlign: 'center', py: 6 }}>
              <CalendarMonth sx={{ fontSize: 60, color: 'text.secondary', mb: 2 }} />
              <Typography variant="h6" gutterBottom>
                Chưa có đặt phòng nào
              </Typography>
              <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
                Bắt đầu lên kế hoạch cho chuyến đi tiếp theo
              </Typography>
              <Button variant="contained" component={Link} href="/rooms">
                Duyệt phòng
              </Button>
            </CardContent>
          </Card>
        ) : (
          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
            {bookings.map((booking) => {
              const getStatusColor = (status: string) => {
                switch (status) {
                  case 'CONFIRMED': return 'info';
                  case 'IN_HOUSE': return 'success';
                  case 'CHECKED_OUT': return 'default';
                  case 'CANCELLED': return 'error';
                  default: return 'warning';
                }
              };

              const getStatusLabel = (status: string) => {
                switch (status) {
                  case 'CONFIRMED': return 'Đã xác nhận';
                  case 'IN_HOUSE': return 'Đang lưu trú';
                  case 'CHECKED_OUT': return 'Đã trả phòng';
                  case 'CANCELLED': return 'Đã hủy';
                  default: return status;
                }
              };

              const getPaymentStatusColor = (status: string) => {
                switch (status) {
                  case 'PAID': return 'success';
                  case 'COMPLETED': return 'default';
                  case 'REFUNDED': return 'warning';
                  default: return 'default';
                }
              };

              return (
                <Card key={booking.id} sx={{ '&:hover': { boxShadow: 3 }, transition: 'box-shadow 0.3s' }}>
                  <CardContent>
                    <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'start', mb: 2, flexWrap: 'wrap', gap: 1 }}>
                      <Box sx={{ flex: 1 }}>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 0.5 }}>
                          <Hotel fontSize="small" color="primary" />
                          <Typography variant="h6" fontWeight={600}>
                            {booking.roomTypeName}
                          </Typography>
                        </Box>
                        <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mb: 1 }}>
                          Mã: {booking.bookingCode}
                        </Typography>
                        <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap' }}>
                          <Chip
                            label={getStatusLabel(booking.status)}
                            color={getStatusColor(booking.status)}
                            size="small"
                          />
                          <Chip
                            label={booking.paymentStatus}
                            color={getPaymentStatusColor(booking.paymentStatus)}
                            size="small"
                            variant="outlined"
                          />
                        </Box>
                      </Box>
                      <Box sx={{ textAlign: 'right' }}>
                        <Typography variant="h5" color="primary" fontWeight={700}>
                          {booking.totalAmount.toLocaleString('vi-VN')}₫
                        </Typography>
                        <Typography variant="caption" color="text.secondary">
                          {booking.hotelName}
                        </Typography>
                      </Box>
                    </Box>

                    <Divider sx={{ my: 2 }} />

                    <Box sx={{ display: 'grid', gridTemplateColumns: { xs: 'repeat(2, 1fr)', sm: 'repeat(4, 1fr)' }, gap: 2, mb: 2 }}>
                      <Box>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 0.5 }}>
                          <CalendarToday fontSize="small" color="action" />
                          <Typography variant="caption" color="text.secondary" fontWeight={600}>
                            Nhận phòng
                          </Typography>
                        </Box>
                        <Typography variant="body2" fontWeight={500}>
                          {format(new Date(booking.checkInDate), 'dd/MM/yyyy')}
                        </Typography>
                      </Box>
                      <Box>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 0.5 }}>
                          <CalendarToday fontSize="small" color="action" />
                          <Typography variant="caption" color="text.secondary" fontWeight={600}>
                            Trả phòng
                          </Typography>
                        </Box>
                        <Typography variant="body2" fontWeight={500}>
                          {format(new Date(booking.checkOutDate), 'dd/MM/yyyy')}
                        </Typography>
                      </Box>
                      <Box>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 0.5 }}>
                          <Bedtime fontSize="small" color="action" />
                          <Typography variant="caption" color="text.secondary" fontWeight={600}>
                            Số đêm
                          </Typography>
                        </Box>
                        <Typography variant="body2" fontWeight={500}>{booking.numberOfNights} đêm</Typography>
                      </Box>
                      <Box>
                        <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5, mb: 0.5 }}>
                          <People fontSize="small" color="action" />
                          <Typography variant="caption" color="text.secondary" fontWeight={600}>
                            Khách
                          </Typography>
                        </Box>
                        <Typography variant="body2" fontWeight={500}>{booking.numberOfGuests} người</Typography>
                      </Box>
                    </Box>

                    <Box sx={{ display: 'flex', gap: 1, flexWrap: 'wrap' }}>
                      {booking.bookingCode ? (
                        <Button 
                          variant="outlined" 
                          size="small"
                          component={Link}
                          href={`/bookings/${booking.bookingCode}`}
                        >
                          Xem chi tiết
                        </Button>
                      ) : (
                        <Button 
                          variant="outlined" 
                          size="small"
                          disabled
                        >
                          Xem chi tiết
                        </Button>
                      )}
                      {booking.status === 'CONFIRMED' && (
                        <Button variant="outlined" size="small" color="error">
                          Yêu cầu hủy
                        </Button>
                      )}
                    </Box>
                  </CardContent>
                </Card>
              );
            })}
          </Box>
        )}
      </TabPanel>

      {/* Profile Tab */}
      <TabPanel value={tabValue} index={1}>
        {/* Personal Information Card */}
        <Card sx={{ mb: 3 }}>
          <CardContent>
            <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center', mb: 3 }}>
              <Typography variant="h6" fontWeight={600}>
                Thông tin cá nhân
              </Typography>
              <Button 
                startIcon={<Edit />} 
                size="small"
                variant="outlined"
                sx={{ borderRadius: 2 }}
              >
                Chỉnh sửa
              </Button>
            </Box>

            <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', md: '1fr 1fr' }, gap: 1.5 }}>
              <Box sx={{ 
                p: 1.5, 
                border: '1px solid', 
                borderColor: 'grey.200', 
                borderRadius: 1,
                bgcolor: 'grey.50',
                display: 'flex',
                alignItems: 'center',
                gap: 1.5
              }}>
                <Person sx={{ color: 'primary.main', fontSize: 20 }} />
                <Box sx={{ flex: 1 }}>
                  <Typography variant="caption" color="text.secondary" sx={{ fontWeight: 600, fontSize: '0.7rem' }}>
                    Họ và tên
                  </Typography>
                  <Typography variant="body2" sx={{ fontWeight: 500, fontSize: '0.875rem' }}>
                    {user?.fullName}
                  </Typography>
                </Box>
              </Box>
              
              <Box sx={{ 
                p: 1.5, 
                border: '1px solid', 
                borderColor: 'grey.200', 
                borderRadius: 1,
                bgcolor: 'grey.50',
                display: 'flex',
                alignItems: 'center',
                gap: 1.5
              }}>
                <Email sx={{ color: 'primary.main', fontSize: 20 }} />
                <Box sx={{ flex: 1 }}>
                  <Typography variant="caption" color="text.secondary" sx={{ fontWeight: 600, fontSize: '0.7rem' }}>
                    Email
                  </Typography>
                  <Typography variant="body2" sx={{ fontWeight: 500, fontSize: '0.875rem' }}>
                    {user?.email}
                  </Typography>
                </Box>
              </Box>
              
              <Box sx={{ 
                p: 1.5, 
                border: '1px solid', 
                borderColor: 'grey.200', 
                borderRadius: 1,
                bgcolor: 'grey.50',
                display: 'flex',
                alignItems: 'center',
                gap: 1.5
              }}>
                <Phone sx={{ color: 'primary.main', fontSize: 20 }} />
                <Box sx={{ flex: 1 }}>
                  <Typography variant="caption" color="text.secondary" sx={{ fontWeight: 600, fontSize: '0.7rem' }}>
                    Số điện thoại
                  </Typography>
                  <Typography variant="body2" sx={{ fontWeight: 500, fontSize: '0.875rem' }}>
                    {user?.phone}
                  </Typography>
                </Box>
              </Box>
              
              <Box sx={{ 
                p: 1.5, 
                border: '1px solid', 
                borderColor: 'grey.200', 
                borderRadius: 1,
                bgcolor: 'grey.50',
                display: 'flex',
                alignItems: 'center',
                gap: 1.5
              }}>
                <CalendarToday sx={{ color: 'primary.main', fontSize: 20 }} />
                <Box sx={{ flex: 1 }}>
                  <Typography variant="caption" color="text.secondary" sx={{ fontWeight: 600, fontSize: '0.7rem' }}>
                    Thành viên từ
                  </Typography>
                  <Typography variant="body2" sx={{ fontWeight: 500, fontSize: '0.875rem' }}>
                    {new Date(user?.createdAt || new Date()).getFullYear()}
                  </Typography>
                </Box>
              </Box>
            </Box>
          </CardContent>
        </Card>

        {/* Account Settings Card */}
        <Card sx={{ mb: 3 }}>
          <CardContent>
            <Typography variant="h6" fontWeight={600} sx={{ mb: 3 }}>
              Cài đặt tài khoản
            </Typography>

            <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', md: '1fr 1fr' }, gap: 2 }}>
              <Button
                variant="outlined"
                startIcon={<Lock />}
                sx={{ 
                  justifyContent: 'flex-start',
                  py: 1.5,
                  borderRadius: 2,
                  borderColor: 'primary.main',
                  color: 'primary.main',
                  '&:hover': {
                    bgcolor: 'primary.50',
                    borderColor: 'primary.dark',
                  }
                }}
              >
                <Box sx={{ textAlign: 'left', flex: 1 }}>
                  <Typography variant="body1" fontWeight={600}>
                    Đổi mật khẩu
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    Cập nhật mật khẩu để bảo mật tài khoản
                  </Typography>
                </Box>
              </Button>

              <Button
                variant="outlined"
                startIcon={<Notifications />}
                sx={{ 
                  justifyContent: 'flex-start',
                  py: 1.5,
                  borderRadius: 2,
                  borderColor: 'primary.main',
                  color: 'primary.main',
                  '&:hover': {
                    bgcolor: 'primary.50',
                    borderColor: 'primary.dark',
                  }
                }}
              >
                <Box sx={{ textAlign: 'left', flex: 1 }}>
                  <Typography variant="body1" fontWeight={600}>
                    Thông báo
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    Quản lý cài đặt thông báo
                  </Typography>
                </Box>
              </Button>

              <Button
                variant="outlined"
                startIcon={<Language />}
                sx={{ 
                  justifyContent: 'flex-start',
                  py: 1.5,
                  borderRadius: 2,
                  borderColor: 'primary.main',
                  color: 'primary.main',
                  '&:hover': {
                    bgcolor: 'primary.50',
                    borderColor: 'primary.dark',
                  }
                }}
              >
                <Box sx={{ textAlign: 'left', flex: 1 }}>
                  <Typography variant="body1" fontWeight={600}>
                    Ngôn ngữ
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    Thay đổi ngôn ngữ hiển thị
                  </Typography>
                </Box>
              </Button>

              <Button
                variant="outlined"
                startIcon={<Palette />}
                sx={{ 
                  justifyContent: 'flex-start',
                  py: 1.5,
                  borderRadius: 2,
                  borderColor: 'primary.main',
                  color: 'primary.main',
                  '&:hover': {
                    bgcolor: 'primary.50',
                    borderColor: 'primary.dark',
                  }
                }}
              >
                <Box sx={{ textAlign: 'left', flex: 1 }}>
                  <Typography variant="body1" fontWeight={600}>
                    Giao diện
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    Tùy chỉnh giao diện ứng dụng
                  </Typography>
                </Box>
              </Button>
            </Box>
          </CardContent>
        </Card>

        {/* Privacy & Data Card */}
        <Card>
          <CardContent>
            <Typography variant="h6" fontWeight={600} sx={{ mb: 3 }}>
              Quyền riêng tư & Dữ liệu
            </Typography>

            <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', md: '1fr 1fr' }, gap: 2 }}>
              <Button
                variant="outlined"
                color="warning"
                startIcon={<Delete />}
                sx={{ 
                  justifyContent: 'flex-start',
                  py: 1.5,
                  borderRadius: 2,
                  '&:hover': {
                    bgcolor: 'warning.50',
                  }
                }}
              >
                <Box sx={{ textAlign: 'left', flex: 1 }}>
                  <Typography variant="body1" fontWeight={600}>
                    Xóa tài khoản
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    Xóa vĩnh viễn tài khoản và dữ liệu
                  </Typography>
                </Box>
              </Button>

              <Button
                variant="outlined"
                color="info"
                startIcon={<Security />}
                sx={{ 
                  justifyContent: 'flex-start',
                  py: 1.5,
                  borderRadius: 2,
                  '&:hover': {
                    bgcolor: 'info.50',
                  }
                }}
              >
                <Box sx={{ textAlign: 'left', flex: 1 }}>
                  <Typography variant="body1" fontWeight={600}>
                    Tải xuống dữ liệu
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    Xuất dữ liệu cá nhân của bạn
                  </Typography>
                </Box>
              </Button>
            </Box>
          </CardContent>
        </Card>
      </TabPanel>

      {/* Mobile cart tab removed; use header cart icon to navigate to /cart */}
    </Container>
  );
}
