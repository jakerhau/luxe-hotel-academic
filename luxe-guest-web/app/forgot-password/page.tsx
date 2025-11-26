// ============================================
// LUXE GUEST WEB - Forgot Password Page
// ============================================

'use client';

import React, { useState } from 'react';
import {
  Container,
  Card,
  CardContent,
  Typography,
  Box,
  TextField,
  Button,
  Alert,
  CircularProgress,
} from '@mui/material';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import { Hotel, ArrowBack } from '@mui/icons-material';
import TopPad from '@/components/layout/TopPad';
import * as authApi from '@/lib/api/authApi';

export default function ForgotPasswordPage() {
  const [loading, setLoading] = useState(false);
  const [error, setError] = useState('');
  const [success, setSuccess] = useState('');
  
  const [email, setEmail] = useState('');
  const [verificationCode, setVerificationCode] = useState('');
  const [newPassword, setNewPassword] = useState('');
  const [confirmPassword, setConfirmPassword] = useState('');
  const [codeSending, setCodeSending] = useState(false);
  const [codeCountdown, setCodeCountdown] = useState(0);
  
  const router = useRouter();

  const handleResetPassword = async () => {
    if (!email || !verificationCode || !newPassword || !confirmPassword) {
      setError('Vui lòng nhập đầy đủ thông tin');
      return;
    }

    if (newPassword.length < 6) {
      setError('Mật khẩu phải có ít nhất 6 ký tự');
      return;
    }

    if (newPassword !== confirmPassword) {
      setError('Mật khẩu xác nhận không khớp');
      return;
    }

    setError('');
    setSuccess('');
    setLoading(true);

    try {
      await authApi.resetPassword({
        email,
        newPassword,
        verificationCode,
      });

      setSuccess('Đổi mật khẩu thành công! Đang chuyển đến trang đăng nhập...');
      console.log('✅ Password reset successfully for:', email);
      
      setTimeout(() => {
        router.push('/login');
      }, 2000);
    } catch (err: any) {
      console.error('❌ Reset password error:', err);
      const errorMessage = err.message || 'Đổi mật khẩu thất bại';
      setError(errorMessage);
    } finally {
      setLoading(false);
    }
  };

  const handleSendCode = async () => {
    if (!email) {
      setError('Vui lòng nhập email trước');
      return;
    }

    setCodeSending(true);
    setError('');
    setSuccess('');

    try {
      await authApi.forgotPassword({ email });
      
      setSuccess(`Mã xác thực đã được gửi đến ${email}`);
      setCodeCountdown(60);
      
      // Countdown timer
      const interval = setInterval(() => {
        setCodeCountdown((prev) => {
          if (prev <= 1) {
            clearInterval(interval);
            return 0;
          }
          return prev - 1;
        });
      }, 1000);
    } catch (err: any) {
      console.error('Send code error:', err);
      setError(err.message || 'Không thể gửi mã xác thực');
    } finally {
      setCodeSending(false);
    }
  };

  return (
    <Container maxWidth="sm" sx={{ py: { xs: 4, md: 8 } }}>
      <TopPad />
      
      {/* Logo & Title */}
      <Box sx={{ textAlign: 'center', mb: 4 }}>
        <Hotel sx={{ fontSize: 64, color: 'primary.main', mb: 2 }} />
        <Typography variant="h4" fontWeight={700} gutterBottom>
          Quên mật khẩu
        </Typography>
        <Typography variant="body2" color="text.secondary">
          Nhập thông tin để đặt lại mật khẩu của bạn
        </Typography>
      </Box>

      <Card elevation={3}>
        <CardContent sx={{ p: 4 }}>
          {error && (
            <Alert severity="error" sx={{ mb: 3 }}>
              {error}
            </Alert>
          )}

          {success && (
            <Alert severity="success" sx={{ mb: 3 }}>
              {success}
            </Alert>
          )}

          <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2.5 }}>
            <TextField 
              label="Email đã đăng ký" 
              type="email" 
              value={email} 
              onChange={(e) => setEmail(e.target.value)}
              disabled={loading}
              fullWidth
              autoFocus
              placeholder="example@email.com"
            />

            <Box>
              <Box sx={{ display: 'flex', gap: 1.5, alignItems: 'flex-start' }}>
                <TextField 
                  label="Mã xác thực" 
                  value={verificationCode} 
                  onChange={(e) => setVerificationCode(e.target.value)}
                  disabled={loading}
                  fullWidth
                  placeholder="Nhập mã xác thực"
                />
                <Button
                  variant="outlined"
                  onClick={handleSendCode}
                  disabled={codeSending || codeCountdown > 0 || !email}
                  sx={{ mt: 1, whiteSpace: 'nowrap' }}
                >
                  {codeCountdown > 0 ? `${codeCountdown}s` : 'Gửi mã'}
                </Button>
              </Box>
            </Box>

            <TextField
              label="Mật khẩu mới"
              type="password"
              value={newPassword}
              onChange={(e) => setNewPassword(e.target.value)}
              disabled={loading}
              fullWidth
              placeholder="Tối thiểu 6 ký tự"
              helperText="Mật khẩu phải có ít nhất 6 ký tự"
            />

            <TextField 
              label="Xác nhận mật khẩu" 
              type="password"
              value={confirmPassword} 
              onChange={(e) => setConfirmPassword(e.target.value)}
              disabled={loading}
              onKeyDown={(e) => e.key === 'Enter' && handleResetPassword()}
              fullWidth
              placeholder="Nhập lại mật khẩu mới"
            />

            <Button 
              variant="contained" 
              size="large" 
              onClick={handleResetPassword}
              disabled={loading}
              fullWidth
              sx={{ py: 1.5, fontWeight: 600, mt: 1 }}
            >
              {loading ? <CircularProgress size={24} /> : 'Đổi mật khẩu'}
            </Button>

            <Button
              component={Link}
              href="/login"
              variant="text"
              startIcon={<ArrowBack />}
              fullWidth
              sx={{ textTransform: 'none' }}
            >
              Quay lại đăng nhập
            </Button>
          </Box>
        </CardContent>
      </Card>
    </Container>
  );
}
