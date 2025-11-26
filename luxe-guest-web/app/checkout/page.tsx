// ============================================
// LUXE GUEST WEB - Checkout Page
// ============================================

'use client';

import React, { useState, useEffect } from 'react';
import {
  Container,
  Typography,
  Box,
  Button,
  Card,
  CardContent,
  TextField,
  Grid,
  Divider,
  Alert,
  useTheme,
  useMediaQuery,
  Radio,
  RadioGroup,
  FormControlLabel,
  FormControl,
  FormLabel,
  CircularProgress,
} from '@mui/material';
import {
  ArrowBack,
  CreditCard,
  Person,
  LocationOn,
  Phone,
  Email,
  CheckCircle,
  QrCode,
  AccessTime,
} from '@mui/icons-material';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useCartStore } from '@/store/cartStore';
import { getHotelForRoom } from '@/lib/hotelHelpers';
import TopPad from '@/components/layout/TopPad';
import { getHoldByToken, isHoldValid, getHoldRemainingSeconds } from '@/lib/api/holdApi';
import { createPayment } from '@/lib/api/paymentApi';

export default function CheckoutPage() {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const router = useRouter();
  
  const { items, discount, holdToken, holdId, holdData, setGuestInfo, getSubtotal, getTotal } = useCartStore();
  
  // States
  const [loading, setLoading] = useState(true);
  const [holdInfo, setHoldInfo] = useState<any>(null);
  const [remainingSeconds, setRemainingSeconds] = useState(0);
  const [holdExpired, setHoldExpired] = useState(false);
  
  // Form states
  const [formData, setFormData] = useState({
    firstName: '',
    lastName: '',
    email: '',
    phone: '',
    address: '',
    city: '',
    country: 'Việt Nam',
    paymentMethod: 'pay_now', // 'pay_now' or 'pay_later'
    cardNumber: '',
    expiryDate: '',
    cvv: '',
    cardName: '',
    notes: '',
  });

  const [isSubmitting, setIsSubmitting] = useState(false);
  const [error, setError] = useState('');

  // Validate hold on mount
  useEffect(() => {
    const validateHold = async () => {
      if (!holdToken || !holdId || !items[0]) {
        router.push('/cart');
        return;
      }

      try {
        // TODO: Hardcode hotelId = 1 vì mock data dùng string ID
        const hotelId = 1;

        // Get hold from backend
        const hold = await getHoldByToken(hotelId, holdToken);
        
        if (!isHoldValid(hold)) {
          setHoldExpired(true);
          setError('Hold đã hết hạn. Vui lòng quay lại giỏ hàng và thử lại.');
          return;
        }

        setHoldInfo(hold);
        setRemainingSeconds(getHoldRemainingSeconds(hold));
      } catch (err: any) {
        console.error('Error validating hold:', err);
        setError(err.message || 'Có lỗi xảy ra khi kiểm tra giữ chỗ');
      } finally {
        setLoading(false);
      }
    };

    validateHold();
  }, [holdToken, holdId, items, router]);

  // Countdown timer
  useEffect(() => {
    if (remainingSeconds <= 0 || holdExpired) return;

    const timer = setInterval(() => {
      setRemainingSeconds(prev => {
        const newValue = prev - 1;
        if (newValue <= 0) {
          setHoldExpired(true);
          setError('Hold đã hết hạn. Vui lòng quay lại giỏ hàng và thử lại.');
          return 0;
        }
        return newValue;
      });
    }, 1000);

    return () => clearInterval(timer);
  }, [remainingSeconds, holdExpired]);

  // Format countdown display
  const formatCountdown = (seconds: number) => {
    const minutes = Math.floor(seconds / 60);
    const secs = seconds % 60;
    return `${minutes}:${secs.toString().padStart(2, '0')}`;
  };

  const handleInputChange = (field: string) => (e: React.ChangeEvent<HTMLInputElement>) => {
    setFormData(prev => ({ ...prev, [field]: e.target.value }));
  };

  const handleSubmit = async (e: React.FormEvent) => {
    e.preventDefault();
    
    if (holdExpired) {
      setError('Hold đã hết hạn');
      return;
    }

    setIsSubmitting(true);
    setError('');
    
    try {
      // Lưu guest info
      setGuestInfo(formData);

      if (formData.paymentMethod === 'pay_now') {
        // Tạo payment URL với VNPay
        const amount = Math.round(getTotal());
        const orderInfo = holdId?.toString() || '';
        
        const paymentUrl = await createPayment(amount, orderInfo);
        
        // Redirect đến VNPay
        window.location.href = paymentUrl;
      } else {
        // Pay later - redirect to success (giả lập)
        router.push('/booking-success');
      }
    } catch (err: any) {
      console.error('Error processing checkout:', err);
      setError(err.message || 'Có lỗi xảy ra khi xử lý thanh toán');
      setIsSubmitting(false);
    }
  };

  if (loading) {
    return (
      <Container maxWidth="md" sx={{ py: { xs: 4, md: 8 } }}>
        <TopPad />
        <Box sx={{ textAlign: 'center', py: 8 }}>
          <CircularProgress />
          <Typography variant="body1" sx={{ mt: 2 }}>Đang kiểm tra giữ chỗ...</Typography>
        </Box>
      </Container>
    );
  }

  if (holdExpired || error) {
    return (
      <Container maxWidth="md" sx={{ py: { xs: 4, md: 8 } }}>
        <TopPad />
        <Box sx={{ textAlign: 'center', py: 8 }}>
          <Alert severity="error" sx={{ mb: 3 }}>
            {error || 'Hold đã hết hạn'}
          </Alert>
          <Button variant="contained" size="large" component={Link} href="/cart">
            Quay lại giỏ hàng
          </Button>
        </Box>
      </Container>
    );
  }

  if (items.length === 0) {
    return (
      <Container maxWidth="md" sx={{ py: { xs: 4, md: 8 } }}>
        <TopPad />
        <Box sx={{ textAlign: 'center', py: 8 }}>
          <Typography variant="h4" fontWeight={700} gutterBottom>
            Giỏ hàng trống
          </Typography>
          <Typography variant="body1" color="text.secondary" sx={{ mb: 4 }}>
            Bạn cần có sản phẩm trong giỏ hàng để thanh toán.
          </Typography>
          <Button variant="contained" size="large" component={Link} href="/cart">
            Quay lại giỏ hàng
          </Button>
        </Box>
      </Container>
    );
  }

  return (
    <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
      <TopPad />
      
      {/* Header */}
      <Box sx={{ mb: 4 }}>
        <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', mb: 2 }}>
          <Box sx={{ flex: 1 }}>
            <Typography variant={isMobile ? 'h4' : 'h3'} gutterBottom fontWeight={700}>
              Đặt phòng
            </Typography>
            <Typography variant="body1" color="text.secondary">
              Vui lòng điền đầy đủ thông tin để hoàn tất đặt phòng
            </Typography>
          </Box>
          <Button
            component={Link}
            href="/cart"
            startIcon={<ArrowBack />}
            variant="outlined"
          >
            Quay lại giỏ hàng
          </Button>
        </Box>

        {/* Countdown timer */}
        {remainingSeconds > 0 && (
          <Alert 
            severity={remainingSeconds < 180 ? 'warning' : 'info'} 
            icon={<AccessTime />}
            sx={{ mt: 2 }}
          >
            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
              <Typography variant="body2">
                Giữ chỗ sẽ hết hạn sau: <strong>{formatCountdown(remainingSeconds)}</strong>
              </Typography>
            </Box>
          </Alert>
        )}

        {error && (
          <Alert severity="error" sx={{ mt: 2 }}>
            {error}
          </Alert>
        )}
      </Box>

      <form onSubmit={handleSubmit}>
        <Box sx={{ display: 'flex', flexDirection: { xs: 'column', md: 'row' }, gap: 4 }}>
          {/* Left Column - Form */}
          <Box sx={{ flex: 1 }}>
            {/* Customer Information */}
            <Card sx={{ mb: 3 }}>
              <CardContent sx={{ p: 4 }}>
                <Typography variant="h6" gutterBottom fontWeight={600} sx={{ mb: 4, pb: 2, borderBottom: '2px solid', borderColor: 'primary.main' }}>
                  Thông tin khách hàng
                </Typography>
                
                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 3 }}>
                  {/* Họ và Tên */}
                  <Box sx={{ display: 'flex', gap: 2 }}>
                    <TextField
                      fullWidth
                      label="Họ"
                      value={formData.firstName}
                      onChange={handleInputChange('firstName')}
                      required
                      variant="outlined"
                      sx={{
                        '& .MuiOutlinedInput-root': {
                          borderRadius: 1,
                        },
                      }}
                    />
                    <TextField
                      fullWidth
                      label="Tên"
                      value={formData.lastName}
                      onChange={handleInputChange('lastName')}
                      required
                      variant="outlined"
                      sx={{
                        '& .MuiOutlinedInput-root': {
                          borderRadius: 1,
                        },
                      }}
                    />
                  </Box>

                  {/* Email và Số điện thoại */}
                  <Box sx={{ display: 'flex', gap: 2 }}>
                    <TextField
                      fullWidth
                      label="Email"
                      type="email"
                      value={formData.email}
                      onChange={handleInputChange('email')}
                      required
                      variant="outlined"
                      sx={{
                        '& .MuiOutlinedInput-root': {
                          borderRadius: 1,
                        },
                      }}
                    />
                    <TextField
                      fullWidth
                      label="Số điện thoại"
                      value={formData.phone}
                      onChange={handleInputChange('phone')}
                      required
                      variant="outlined"
                      sx={{
                        '& .MuiOutlinedInput-root': {
                          borderRadius: 1,
                        },
                      }}
                    />
                  </Box>

                  {/* Địa chỉ */}
                  <TextField
                    fullWidth
                    label="Địa chỉ"
                    value={formData.address}
                    onChange={handleInputChange('address')}
                    required
                    variant="outlined"
                    sx={{
                      '& .MuiOutlinedInput-root': {
                        borderRadius: 1,
                      },
                    }}
                  />

                  {/* Thành phố và Quốc gia */}
                  <Box sx={{ display: 'flex', gap: 2 }}>
                    <TextField
                      fullWidth
                      label="Thành phố"
                      value={formData.city}
                      onChange={handleInputChange('city')}
                      required
                      variant="outlined"
                      sx={{
                        '& .MuiOutlinedInput-root': {
                          borderRadius: 1,
                        },
                      }}
                    />
                    <TextField
                      fullWidth
                      label="Quốc gia"
                      value={formData.country}
                      onChange={handleInputChange('country')}
                      required
                      variant="outlined"
                      sx={{
                        '& .MuiOutlinedInput-root': {
                          borderRadius: 1,
                        },
                      }}
                    />
                  </Box>

                  {/* Ghi chú */}
                  <TextField
                    fullWidth
                    label="Ghi chú đặc biệt (tùy chọn)"
                    multiline
                    rows={3}
                    value={formData.notes}
                    onChange={handleInputChange('notes')}
                    placeholder="Ví dụ: Phòng tầng cao, không hút thuốc, giường đôi..."
                    variant="outlined"
                    sx={{
                      '& .MuiOutlinedInput-root': {
                        borderRadius: 1,
                      },
                    }}
                  />
                </Box>
              </CardContent>
            </Card>

          </Box>

          {/* Right Column - Order Summary */}
          <Box sx={{ width: { xs: '100%', md: 450 } }}>
            <Card sx={{ position: { md: 'sticky' }, top: { md: 100 } }}>
              <CardContent>
                {/* Payment Method */}
                <Typography variant="h6" gutterBottom fontWeight={600} sx={{ mb: 3, pb: 2, borderBottom: '2px solid', borderColor: 'primary.main' }}>
                  Phương thức thanh toán
                </Typography>
                <FormControl component="fieldset" sx={{ mb: 3 }}>
                  <RadioGroup
                    value={formData.paymentMethod}
                    onChange={handleInputChange('paymentMethod')}
                  >
                    <FormControlLabel
                      value="pay_now"
                      control={<Radio />}
                      sx={{ mb:1 }}
                      label={
                        <Box>
                          <Typography variant="body1" fontWeight={600}>
                            Thanh toán trước
                          </Typography>
                          <Typography variant="body2" color="text.secondary">
                            Ví điện tử hoặc iBanking
                          </Typography>
                        </Box>
                      }
                    />
                    <FormControlLabel
                      value="pay_later"
                      control={<Radio />}
                      disabled
                      label={
                        <Box>
                          <Typography variant="body1" fontWeight={600} sx={{ opacity: 0.6 }}>
                            Thanh toán tại khách sạn
                          </Typography>
                          <Typography variant="body2" color="text.secondary" sx={{ opacity: 0.6 }}>
                            Chỉ dành cho khách hàng có điểm tín dụng cao
                          </Typography>
                        </Box>
                      }
                    />
                  </RadioGroup>
                </FormControl>

                <Divider sx={{ my: 2 }} />

                <Typography variant="h6" gutterBottom fontWeight={600} sx={{ mb: 3, pb: 2, borderBottom: '2px solid', borderColor: 'primary.main' }}>
                  Tóm tắt đơn hàng
                </Typography>

                {/* Order Items */}
                {items.map((item) => {
                  const hotel = getHotelForRoom(item.room);
                  return (
                    <Box key={item.room.id} sx={{ mb: 2 }}>
                      <Box sx={{ display: 'flex', gap: 2, alignItems: 'center' }}>
                        <Box
                          sx={{
                            width: 60,
                            height: 60,
                            bgcolor: 'grey.200',
                            borderRadius: 1,
                            backgroundImage: `url(${item.room.images?.[0] || '/images/placeholder.jpg'})`,
                            backgroundSize: 'cover',
                            backgroundPosition: 'center',
                          }}
                        />
                        <Box sx={{ flex: 1 }}>
                          <Typography variant="body2" fontWeight={600}>
                            {item.room.name}
                          </Typography>
                          {hotel && (
                            <Typography variant="caption" color="text.secondary">
                              {hotel.name}
                            </Typography>
                          )}
                          <Typography variant="caption" color="text.secondary" display="block">
                            {item.nights} đêm • {item.quantity} phòng
                          </Typography>
                          {(item.services || []).length > 0 && (
                            <Typography variant="caption" color="primary" display="block">
                              + {item.services.length} dịch vụ
                            </Typography>
                          )}
                        </Box>
                        <Box sx={{ textAlign: 'right' }}>
                          <Typography variant="body2" fontWeight={600}>
                            {(item.room.price * item.quantity * item.nights * 25000).toLocaleString('vi-VN')}₫
                          </Typography>
                          {(item.services || []).length > 0 && (
                            <Typography variant="caption" color="text.secondary" display="block">
                              + {((item.services || []).reduce((sum, service) => sum + service.price * item.nights, 0)).toLocaleString('vi-VN')} VND
                            </Typography>
                          )}
                        </Box>
                      </Box>
                      <Divider sx={{ mt: 1 }} />
                    </Box>
                  );
                })}

                {/* Pricing */}
                <Box sx={{ mt: 2 }}>
                  <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                    <Typography variant="body2">Tạm tính</Typography>
                    <Typography variant="body2">{getSubtotal().toLocaleString('vi-VN')}₫</Typography>
                  </Box>

                  {discount && (
                    <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                      <Typography variant="body2" color="success.main">
                        Giảm giá ({discount.code})
                      </Typography>
                      <Typography variant="body2" color="success.main">
                        -{(getSubtotal() * discount.percentage / 100).toLocaleString('vi-VN')}₫
                      </Typography>
                    </Box>
                  )}

                  <Divider sx={{ my: 1 }} />

                  <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 3 }}>
                    <Typography variant="h6" fontWeight={600}>
                      Tổng cộng
                    </Typography>
                    <Typography variant="h6" fontWeight={600} color="primary">
                      {getTotal().toLocaleString('vi-VN')}₫
                    </Typography>
                  </Box>
                </Box>

                {/* Submit Button */}
                <Button
                  type="submit"
                  variant="contained"
                  fullWidth
                  size="large"
                  disabled={isSubmitting}
                  startIcon={formData.paymentMethod === 'pay_now' ? <QrCode /> : <CheckCircle />}
                  sx={{ mb: 2 }}
                >
                  {isSubmitting 
                    ? 'Đang xử lý...' 
                    : formData.paymentMethod === 'pay_now' 
                      ? 'Thanh toán ngay' 
                      : 'Đặt phòng'
                  }
                </Button>

                <Typography variant="caption" color="text.secondary" sx={{ textAlign: 'center', display: 'block' }}>
                  Bằng cách đặt phòng, bạn đồng ý với{' '}
                  <Link href="/terms" style={{ color: 'inherit', textDecoration: 'underline' }}>
                    Điều khoản sử dụng
                  </Link>{' '}
                  và{' '}
                  <Link href="/privacy" style={{ color: 'inherit', textDecoration: 'underline' }}>
                    Chính sách bảo mật
                  </Link>
                </Typography>
              </CardContent>
            </Card>
          </Box>
        </Box>
      </form>
    </Container>
  );
}
