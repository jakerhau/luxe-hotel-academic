// ============================================
// LUXE GUEST WEB - Payment Page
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
  CircularProgress,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import {
  QrCode,
  CheckCircle,
} from '@mui/icons-material';
import { useRouter } from 'next/navigation';
import { useCartStore } from '@/store/cartStore';
import TopPad from '@/components/layout/TopPad';

export default function PaymentPage() {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const router = useRouter();
  
  const { getTotal, clearCart } = useCartStore();
  const [countdown, setCountdown] = useState(5);
  const [isProcessing, setIsProcessing] = useState(false);

  useEffect(() => {
    if (countdown > 0) {
      const timer = setTimeout(() => {
        setCountdown(countdown - 1);
      }, 1000);
      return () => clearTimeout(timer);
    } else {
      // Auto redirect to success page
      setIsProcessing(true);
      clearCart();
      setTimeout(() => {
        router.push('/booking-success');
      }, 1000);
    }
  }, [countdown, router, clearCart]);

  const handleManualRedirect = () => {
    setIsProcessing(true);
    clearCart();
    router.push('/booking-success');
  };

  return (
    <Container maxWidth="md" sx={{ py: { xs: 4, md: 6 } }}>
      <TopPad />
      
      {/* Header */}
      <Box sx={{ mb: 4, textAlign: 'center' }}>
        <Typography variant={isMobile ? 'h4' : 'h3'} gutterBottom fontWeight={700}>
          Thanh toán
        </Typography>
        <Typography variant="body1" color="text.secondary">
          Quét mã QR để thanh toán hoặc chờ tự động chuyển hướng
        </Typography>
      </Box>

      {/* Payment Card */}
      <Card sx={{ maxWidth: 500, mx: 'auto', mb: 4 }}>
        <CardContent sx={{ textAlign: 'center', py: 4 }}>
          {/* QR Code */}
          <Box sx={{ mb: 3 }}>
            <Box
              sx={{
                width: 200,
                height: 200,
                mx: 'auto',
                mb: 2,
                bgcolor: 'white',
                border: '2px solid',
                borderColor: 'grey.300',
                borderRadius: 2,
                display: 'flex',
                alignItems: 'center',
                justifyContent: 'center',
                position: 'relative',
                overflow: 'hidden',
              }}
            >
              {/* QR Code Image */}
              <Box
                component="img"
                src="/images/qr_payment.png"
                alt="QR Code for Payment"
                sx={{
                  width: '100%',
                  height: '100%',
                  objectFit: 'contain',
                }}
                onError={(e) => {
                  // Fallback to placeholder if image fails to load
                  e.currentTarget.style.display = 'none';
                  const nextElement = e.currentTarget.nextElementSibling as HTMLElement;
                  if (nextElement) {
                    nextElement.style.display = 'flex';
                  }
                }}
              />
              {/* Fallback QR Code Placeholder */}
              <Box
                sx={{
                  width: '100%',
                  height: '100%',
                  background: `
                    linear-gradient(45deg, #000 25%, transparent 25%), 
                    linear-gradient(-45deg, #000 25%, transparent 25%), 
                    linear-gradient(45deg, transparent 75%, #000 75%), 
                    linear-gradient(-45deg, transparent 75%, #000 75%)
                  `,
                  backgroundSize: '20px 20px',
                  backgroundPosition: '0 0, 0 10px, 10px -10px, -10px 0px',
                  display: 'none',
                  alignItems: 'center',
                  justifyContent: 'center',
                }}
              >
                <QrCode 
                  sx={{ 
                    fontSize: 40,
                    color: 'grey.600',
                    opacity: 0.3,
                  }} 
                />
              </Box>
            </Box>
            
            <Typography variant="h6" fontWeight={600} gutterBottom>
              Quét mã QR để thanh toán
            </Typography>
            <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
              Sử dụng ứng dụng ngân hàng để quét mã QR và hoàn tất thanh toán
            </Typography>
          </Box>

          {/* Amount */}
          <Box sx={{ mb: 3 }}>
            <Typography variant="h4" fontWeight={700} color="primary">
              {(getTotal() * 25000).toLocaleString('vi-VN')}₫
            </Typography>
            <Typography variant="body2" color="text.secondary">
              Số tiền cần thanh toán
            </Typography>
          </Box>

          {/* Countdown */}
          <Box sx={{ mb: 3 }}>
            {isProcessing ? (
              <Box sx={{ display: 'flex', alignItems: 'center', justifyContent: 'center', gap: 2 }}>
                <CircularProgress size={24} />
                <Typography variant="body1">
                  Đang xử lý thanh toán...
                </Typography>
              </Box>
            ) : (
              <Box>
                <Typography variant="h5" fontWeight={600} color="primary" gutterBottom>
                  {countdown}
                </Typography>
                <Typography variant="body2" color="text.secondary">
                  giây nữa sẽ tự động chuyển hướng
                </Typography>
              </Box>
            )}
          </Box>

          {/* Manual Button */}
          <Button
            variant="contained"
            size="large"
            onClick={handleManualRedirect}
            disabled={isProcessing}
            startIcon={<CheckCircle />}
            sx={{ mb: 2 }}
          >
            {isProcessing ? 'Đang xử lý...' : 'Đã thanh toán thành công'}
          </Button>

          <Typography variant="caption" color="text.secondary" display="block">
            Nếu bạn đã hoàn tất thanh toán, nhấn nút trên để tiếp tục
          </Typography>
        </CardContent>
      </Card>

      {/* Payment Methods */}
      <Card sx={{ maxWidth: 500, mx: 'auto' }}>
        <CardContent>
          <Typography variant="h6" gutterBottom fontWeight={600}>
            Các phương thức thanh toán được hỗ trợ
          </Typography>
          <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 2, mt: 2 }}>
            {['Vietcombank', 'Techcombank', 'BIDV', 'Agribank', 'VPBank', 'Momo', 'ZaloPay'].map((bank) => (
              <Box
                key={bank}
                sx={{
                  px: 2,
                  py: 1,
                  bgcolor: 'grey.100',
                  borderRadius: 1,
                  fontSize: '0.875rem',
                  fontWeight: 500,
                }}
              >
                {bank}
              </Box>
            ))}
          </Box>
        </CardContent>
      </Card>
    </Container>
  );
}
