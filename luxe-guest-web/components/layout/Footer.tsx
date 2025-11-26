// ============================================
// LUXE GUEST WEB - Footer Component
// ============================================

'use client';

import React from 'react';
import {
  Box,
  Container,
  Typography,
  Grid,
  Link,
  Divider,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import {
  LocationOn,
  Phone,
  Email,
  Facebook,
  Instagram,
  Twitter,
} from '@mui/icons-material';
import { HOTEL_CHAIN } from '@/lib/mockData';

export default function Footer() {
  const theme = useTheme();
  const isDesktop = useMediaQuery(theme.breakpoints.up('md'));

  // Chỉ hiển thị trên desktop
  if (!isDesktop) {
    return null;
  }

  return (
    <Box
      component="footer"
      sx={{
        bgcolor: 'grey.900',
        color: 'white',
        py: 6,
        mt: 'auto',
      }}
    >
      <Container maxWidth="lg">
        <Grid container spacing={4}>
          {/* Company Info */}
          <Grid size={{ xs: 12, md: 6 }}>
            <Box sx={{ mb: 3 }}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                {HOTEL_CHAIN.name}
              </Typography>
              <Typography variant="body2" color="grey.300" paragraph sx={{ pr:10 }}>
                {HOTEL_CHAIN.description}
              </Typography>
            </Box>
            
            {/* Social Media */}
            <Box sx={{ display: 'flex', gap: 2 }}>
              <Link
                href={HOTEL_CHAIN.socialMedia.facebook}
                target="_blank"
                rel="noopener noreferrer"
                sx={{ color: 'grey.300', '&:hover': { color: 'primary.main' } }}
              >
                <Facebook />
              </Link>
              <Link
                href={HOTEL_CHAIN.socialMedia.instagram}
                target="_blank"
                rel="noopener noreferrer"
                sx={{ color: 'grey.300', '&:hover': { color: 'primary.main' } }}
              >
                <Instagram />
              </Link>
              <Link
                href={HOTEL_CHAIN.socialMedia.twitter}
                target="_blank"
                rel="noopener noreferrer"
                sx={{ color: 'grey.300', '&:hover': { color: 'primary.main' } }}
              >
                <Twitter />
              </Link>
            </Box>
          </Grid>

          {/* Quick Links - Moved to position 2 (where Services was) */}
          <Grid size={{ xs: 12, md: 3, }}>
            <Typography variant="h6" fontWeight="bold" gutterBottom>
              Liên Kết Nhanh
            </Typography>
            <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1 }}>
              <Link href="/" color="grey.300" underline="hover">
                Trang chủ
              </Link>
              <Link href="/hotels" color="grey.300" underline="hover">
                Khách sạn
              </Link>
              <Link href="/rooms" color="grey.300" underline="hover">
                Phòng
              </Link>
              <Link href="/about" color="grey.300" underline="hover">
                Giới thiệu
              </Link>
            </Box>
          </Grid>

          {/* Contact Info */}
          <Grid size={{ xs: 12, md: 3 }}>
            <Typography variant="h6" fontWeight="bold" gutterBottom>
              Liên Hệ
            </Typography>
            <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <LocationOn fontSize="small" color="primary" />
                <Typography variant="body2" color="grey.300">
                  {HOTEL_CHAIN.headquarters}
                </Typography>
              </Box>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Phone fontSize="small" color="primary" />
                <Typography variant="body2" color="grey.300">
                  +84 24 3826 8888
                </Typography>
              </Box>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                <Email fontSize="small" color="primary" />
                <Typography variant="body2" color="grey.300">
                  info@luxehotels.vn
                </Typography>
              </Box>
            </Box>
          </Grid>
        </Grid>

        <Divider sx={{ my: 4, bgcolor: 'grey.700' }} />

        {/* Bottom Section */}
        <Box
          sx={{
            display: 'flex',
            justifyContent: 'space-between',
            alignItems: 'center',
            flexWrap: 'wrap',
            gap: 2,
          }}
        >
          <Typography variant="body2" color="grey.400">
            © {new Date().getFullYear()} {HOTEL_CHAIN.name}. Tất cả quyền được bảo lưu.
          </Typography>
          <Box sx={{ display: 'flex', gap: 3 }}>
            <Link href="/privacy" color="grey.400" underline="hover" variant="body2">
              Chính sách bảo mật
            </Link>
            <Link href="/terms" color="grey.400" underline="hover" variant="body2">
              Điều khoản sử dụng
            </Link>
            <Link href="/cookies" color="grey.400" underline="hover" variant="body2">
              Chính sách cookie
            </Link>
          </Box>
        </Box>
      </Container>
    </Box>
  );
}
