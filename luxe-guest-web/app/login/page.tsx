'use client';

import React, { useState, useEffect } from 'react';
import {
  Container,
  Box,
  Card,
  CardContent,
  TextField,
  Button,
  Typography,
  Alert,
  CircularProgress,
  Tabs,
  Tab,
  Checkbox,
  FormControlLabel,
  Divider,
} from '@mui/material';
import { Hotel, Login as LoginIcon, PersonAdd } from '@mui/icons-material';
import { useRouter, useSearchParams } from 'next/navigation';
import Link from 'next/link';
import TopPad from '@/components/layout/TopPad';
import * as authApi from '@/lib/api/authApi';
import { useAuthStore } from '@/store/authStore';

export default function LoginPage() {
  const searchParams = useSearchParams();
  const initialTab = searchParams.get('tab') === 'register' ? 1 : 0;
  const [activeTab, setActiveTab] = useState(initialTab);
  const router = useRouter();
  const { setAuth, isAuthenticated, user } = useAuthStore();

  // Check if already authenticated and redirect to account page
  useEffect(() => {
    if (isAuthenticated() && user) {
      router.push('/account');
    }
  }, [isAuthenticated, user, router]);

  const [loginEmail, setLoginEmail] = useState('');
  const [loginPassword, setLoginPassword] = useState('');
  const [loginLoading, setLoginLoading] = useState(false);
  const [loginError, setLoginError] = useState('');

  const [registerForm, setRegisterForm] = useState({
    fullName: '',
    email: '',
    password: '',
    phone: '',
  });
  const [registerLoading, setRegisterLoading] = useState(false);
  const [registerError, setRegisterError] = useState('');
  const [agreedToTerms, setAgreedToTerms] = useState(false);

  const handleLogin = async () => {
    if (!loginEmail || !loginPassword) {
      setLoginError('Vui l�ng nh?p d?y d? th�ng tin');
      return;
    }

    setLoginError('');
    setLoginLoading(true);

    try {
      const response = await authApi.login({
        email: loginEmail,
        password: loginPassword,
      });

      setAuth(response.token, response.user, response.expires);
      router.push('/');
    } catch (err: any) {
      setLoginError(err.message);
    } finally {
      setLoginLoading(false);
    }
  };

  const handleRegister = async () => {
    if (!registerForm.fullName || !registerForm.email || !registerForm.password || !registerForm.phone) {
      setRegisterError('Vui l�ng nh?p d?y d? th�ng tin');
      return;
    }

    if (registerForm.password.length < 6) {
      setRegisterError('M?t kh?u ph?i c� �t nh?t 6 k� t?');
      return;
    }

    if (!agreedToTerms) {
      setRegisterError('B?n c?n d?ng � v?i di?u kho?n s? d?ng');
      return;
    }

    setRegisterError('');
    setRegisterLoading(true);

    try {
      const response = await authApi.register({
        fullName: registerForm.fullName,
        email: registerForm.email,
        password: registerForm.password,
        phone: registerForm.phone,
      });

      setAuth(response.token, response.user, response.expires);
      router.push('/');
    } catch (err: any) {
      setRegisterError(err.message);
    } finally {
      setRegisterLoading(false);
    }
  };

  return (
    <Container maxWidth="sm" sx={{ py: { xs: 4, md: 8 } }}>
      <TopPad />
      
      <Box sx={{ textAlign: 'center', mb: 4 }}>
        <Hotel sx={{ fontSize: 64, color: 'primary.main', mb: 2 }} />
        <Typography variant="h4" fontWeight={700} gutterBottom>
          LUXE HOTELS
        </Typography>
        <Typography variant="body2" color="text.secondary">
          Trải nghiệm sang trọng, dịch vụ hoàn hảo
        </Typography>
      </Box>

      <Card elevation={3}>
        <Tabs
          value={activeTab}
          onChange={(_, newValue) => setActiveTab(newValue)}
          variant="fullWidth"
          sx={{ borderBottom: 1, borderColor: 'divider' }}
        >
          <Tab label="Đăng nhập" icon={<LoginIcon />} iconPosition="start" />
          <Tab label="Đăng ký" icon={<PersonAdd />} iconPosition="start" />
        </Tabs>

        <CardContent sx={{ p: 4 }}>
          {activeTab === 0 && (
            <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2.5 }}>
              <Typography variant="h6" fontWeight={600}>
                Chào mừng trở lại!
              </Typography>

              {loginError && (
                <Alert severity="error" onClose={() => setLoginError('')}>
                  {loginError}
                </Alert>
              )}

              <TextField
                label="Email"
                type="email"
                value={loginEmail}
                onChange={(e) => setLoginEmail(e.target.value)}
                disabled={loginLoading}
                autoFocus
                fullWidth
                placeholder="example@email.com"
              />

              <TextField
                label="Mật khẩu"
                type="password"
                value={loginPassword}
                onChange={(e) => setLoginPassword(e.target.value)}
                disabled={loginLoading}
                onKeyDown={(e) => e.key === 'Enter' && handleLogin()}
                fullWidth
                placeholder="Nhập mật khẩu"
              />

              <Box sx={{ textAlign: 'right' }}>
                <Button
                  component={Link}
                  href="/forgot-password"
                  size="small"
                  sx={{ textTransform: 'none' }}
                >
                  Quên mật khẩu?
                </Button>
              </Box>

              <Button
                variant="contained"
                size="large"
                onClick={handleLogin}
                disabled={loginLoading}
                fullWidth
                sx={{ py: 1.5, fontWeight: 600 }}
              >
                {loginLoading ? <CircularProgress size={24} /> : 'Đăng nhập'}
              </Button>
            </Box>
          )}

          {activeTab === 1 && (
            <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2.5 }}>
              <Typography variant="h6" fontWeight={600}>
                Tạo tài khoản mới
              </Typography>

              {registerError && (
                <Alert severity="error" onClose={() => setRegisterError('')}>
                  {registerError}
                </Alert>
              )}

              <TextField
                label="Họ và tên"
                value={registerForm.fullName}
                onChange={(e) => setRegisterForm({ ...registerForm, fullName: e.target.value })}
                disabled={registerLoading}
                autoFocus
                fullWidth
                placeholder="Nguyễn Văn A"
              />

              <TextField
                label="Email"
                type="email"
                value={registerForm.email}
                onChange={(e) => setRegisterForm({ ...registerForm, email: e.target.value })}
                disabled={registerLoading}
                fullWidth
                placeholder="example@email.com"
              />

              <TextField
                label="Số điện thoại"
                value={registerForm.phone}
                onChange={(e) => setRegisterForm({ ...registerForm, phone: e.target.value })}
                disabled={registerLoading}
                fullWidth
                placeholder="0912345678"
              />

              <TextField
                label="Mật khẩu"
                type="password"
                value={registerForm.password}
                onChange={(e) => setRegisterForm({ ...registerForm, password: e.target.value })}
                disabled={registerLoading}
                fullWidth
                placeholder="Tối thiểu 6 ký tự"
                helperText="Mật khẩu phải có ít nhất 6 ký tự"
              />

              <FormControlLabel
                control={
                  <Checkbox
                    checked={agreedToTerms}
                    onChange={(e) => setAgreedToTerms(e.target.checked)}
                    disabled={registerLoading}
                  />
                }
                label={
                  <Typography variant="body2" color="text.secondary">
                    Bằng cách sử dụng dịch vụ của chúng tôi, bạn đồng ý với{' '}
                    <Link href="/privacy" target="_blank" style={{ color: '#1976d2', textDecoration: 'none' }}>
                      Chính sách bảo mật
                    </Link>
                    {' '}và{' '}
                    <Link href="/terms" target="_blank" style={{ color: '#1976d2', textDecoration: 'none' }}>
                      Điều khoản sử dụng
                    </Link>
                  </Typography>
                }
              />

              <Button
                variant="contained"
                size="large"
                onClick={handleRegister}
                disabled={registerLoading || !agreedToTerms}
                fullWidth
                sx={{ py: 1.5, fontWeight: 600 }}
              >
                {registerLoading ? <CircularProgress size={24} /> : 'Đăng ký'}
              </Button>
            </Box>
          )}
        </CardContent>
      </Card>

      <Box sx={{ textAlign: 'center', mt: 3 }}>
        <Button component={Link} href="/" variant="text" size="small">
          Quay lại trang chủ
        </Button>
      </Box>
    </Container>
  );
}
