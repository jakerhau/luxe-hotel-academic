// ============================================
// LUXE GUEST WEB - Payment Callback Page
// ============================================

'use client';

import React, { useEffect, useState } from 'react';
import {
  Container,
  Typography,
  Box,
  CircularProgress,
  Alert,
  Button,
} from '@mui/material';
import { useRouter, useSearchParams } from 'next/navigation';
import { useCartStore } from '@/store/cartStore';
import TopPad from '@/components/layout/TopPad';
import { createBooking } from '@/lib/api/bookingApi';
import { parseCallbackParams } from '@/lib/api/paymentApi';

export default function PaymentCallbackPage() {
  const router = useRouter();
  const searchParams = useSearchParams();
  const { holdId, guestInfo, clearCart } = useCartStore();
  
  const [status, setStatus] = useState<'processing' | 'success' | 'error'>('processing');
  const [error, setError] = useState('');
  const [bookingCode, setBookingCode] = useState('');

  useEffect(() => {
    const processCallback = async () => {
      try {
        // Get params from URL
        const success = searchParams.get('success') === 'true';
        const holdIdFromUrl = searchParams.get('holdId');
        const errorCode = searchParams.get('error');

        if (!success) {
          setStatus('error');
          setError('Thanh toán thất bại. Mã lỗi: ' + (errorCode || 'Unknown'));
          return;
        }

        // Use holdId from URL or fallback to store
        const currentHoldId = holdIdFromUrl ? parseInt(holdIdFromUrl) : holdId;

        // Check if we have hold and guest info
        if (!currentHoldId || !guestInfo) {
          setStatus('error');
          setError('Thiếu thông tin đặt phòng');
          return;
        }

        // Create booking
        const bookingRequest = {
          holdId: currentHoldId,
          guest: guestInfo,
        };

        const booking = await createBooking(bookingRequest);
        
        // Success
        setBookingCode(booking.code);
        setStatus('success');
        
        // Clear cart
        clearCart();
        
        // Redirect to success page after 2s
        setTimeout(() => {
          router.push(`/booking-success?code=${booking.code}`);
        }, 2000);
      } catch (err: any) {
        console.error('Error processing payment callback:', err);
        setStatus('error');
        setError(err.message || 'Có lỗi xảy ra khi tạo booking');
      }
    };

    processCallback();
  }, [searchParams, holdId, guestInfo, router, clearCart]);

  return (
    <Container maxWidth="md" sx={{ py: { xs: 4, md: 8 } }}>
      <TopPad />
      
      <Box sx={{ textAlign: 'center', py: 8 }}>
        {status === 'processing' && (
          <>
            <CircularProgress size={60} />
            <Typography variant="h5" sx={{ mt: 3 }}>
              Đang xử lý thanh toán...
            </Typography>
            <Typography variant="body1" color="text.secondary" sx={{ mt: 1 }}>
              Vui lòng không đóng trang này
            </Typography>
          </>
        )}

        {status === 'success' && (
          <>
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
              <Typography variant="h3" sx={{ color: 'white' }}>✓</Typography>
            </Box>
            <Typography variant="h4" fontWeight={700} gutterBottom>
              Thanh toán thành công!
            </Typography>
            <Typography variant="body1" color="text.secondary" sx={{ mt: 1 }}>
              Mã đặt phòng: <strong>{bookingCode}</strong>
            </Typography>
            <Typography variant="body2" color="text.secondary" sx={{ mt: 1 }}>
              Đang chuyển hướng...
            </Typography>
          </>
        )}

        {status === 'error' && (
          <>
            <Alert severity="error" sx={{ mb: 3 }}>
              {error}
            </Alert>
            <Button
              variant="contained"
              size="large"
              onClick={() => router.push('/cart')}
            >
              Quay lại giỏ hàng
            </Button>
          </>
        )}
      </Box>
    </Container>
  );
}
