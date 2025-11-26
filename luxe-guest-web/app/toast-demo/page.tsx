// ============================================
// LUXE GUEST WEB - Toast Demo Page
// ============================================

'use client';

import React, { useState } from 'react';
import {
  Box,
  Container,
  Typography,
  Button,
  Grid,
  Card,
  CardContent,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import Toast from '@/components/ui/Toast';

export default function ToastDemoPage() {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  
  const [toasts, setToasts] = useState<Record<string, boolean>>({});

  const positions = [
    { key: 'top-left', label: 'Top Left', color: 'primary' },
    { key: 'top', label: 'Top Center', color: 'info' },
    { key: 'top-right', label: 'Top Right', color: 'success' },
    { key: 'bottom-left', label: 'Bottom Left', color: 'warning' },
    { key: 'bottom', label: 'Bottom Center', color: 'error' },
    { key: 'bottom-right', label: 'Bottom Right', color: 'primary' },
    { key: 'center', label: 'Center', color: 'secondary' },
  ];

  const showToast = (position: string) => {
    setToasts(prev => ({ ...prev, [position]: true }));
  };

  const hideToast = (position: string) => {
    setToasts(prev => ({ ...prev, [position]: false }));
  };

  return (
    <Container maxWidth="lg" sx={{ py: 4 }}>
      <Typography variant="h4" component="h1" gutterBottom fontWeight="bold">
        Toast Component Demo
      </Typography>
      
      <Typography variant="body1" color="text.secondary" sx={{ mb: 4 }}>
        Test các vị trí khác nhau của Toast component. Trên mobile, các vị trí góc sẽ tự động chuyển thành top/bottom center.
      </Typography>

      <Grid container spacing={3}>
        {positions.map(({ key, label, color }) => (
          <Grid size={{ xs: 12, sm: 6, md: 4 }} key={key}>
            <Card>
              <CardContent>
                <Typography variant="h6" gutterBottom>
                  {label}
                </Typography>
                <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                  Position: {key}
                </Typography>
                <Button
                  variant="contained"
                  color={color as 'primary' | 'secondary' | 'error' | 'info' | 'success' | 'warning'}
                  onClick={() => showToast(key)}
                  fullWidth
                >
                  Show Toast
                </Button>
              </CardContent>
            </Card>
          </Grid>
        ))}
      </Grid>

      {/* Toast Components */}
      {positions.map(({ key, label, color }) => (
        <Toast
          key={key}
          open={toasts[key] || false}
          onClose={() => hideToast(key)}
          title={`Toast ${label}`}
          message={`Đây là toast ở vị trí ${key}. Trên mobile sẽ tự động responsive!`}
          type={color as 'success' | 'error' | 'warning' | 'info'}
          duration={5}
          showProgress={true}
          showCountdown={true}
          position={key as 'bottom-right' | 'bottom-left' | 'top-right' | 'top-left' | 'center' | 'top' | 'bottom'}
          maxWidth={400}
          autoClose={true}
          actions={{
            secondary: {
              label: 'Đóng',
              onClick: () => hideToast(key),
              variant: 'outlined',
            },
            primary: {
              label: 'OK',
              onClick: () => hideToast(key),
              variant: 'contained',
            },
          }}
        />
      ))}

      {/* Mobile Info */}
      {isMobile && (
        <Box sx={{ mt: 4, p: 2, bgcolor: 'info.50', borderRadius: 2 }}>
          <Typography variant="body2" color="info.main">
            📱 <strong>Mobile Mode:</strong> Các vị trí góc sẽ tự động chuyển thành top/bottom center để tối ưu trải nghiệm trên mobile.
          </Typography>
        </Box>
      )}
    </Container>
  );
}
