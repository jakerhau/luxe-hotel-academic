// ============================================
// LUXE GUEST WEB - Desktop Navigation Bar
// ============================================

'use client';

import React, { useState, useEffect } from 'react';
import {
  AppBar,
  Toolbar,
  Typography,
  Button,
  Badge,
  IconButton,
  Container,
  Box,
} from '@mui/material';
import {
  ShoppingCart,
  Hotel,
  Info,
  Hotel as HotelIcon,
  Home,
  LocationCity,
  Favorite,
} from '@mui/icons-material';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useCartStore } from '@/store/cartStore';
import { useFavoriteStore } from '@/lib/store/favoriteStore';
import { useAuthStore } from '@/store/authStore';
import { AccountCircle, Logout } from '@mui/icons-material';
import * as authApi from '@/lib/api/authApi';
import { Menu, MenuItem, ListItemIcon, ListItemText, Divider } from '@mui/material';

export default function DesktopNav() {
  const pathname = usePathname();
  const items = useCartStore(state => state.items);
  const cartCount = items.reduce((sum, item) => sum + item.quantity, 0);
  const favoriteRooms = useFavoriteStore(state => state.favoriteRooms);
  const favoriteCount = favoriteRooms.length;
  const { user, token, clearAuth, isAuthenticated } = useAuthStore();
  const [mounted, setMounted] = useState(false);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const menuOpen = Boolean(anchorEl);

  // Fix hydration mismatch by only showing favorite button after mount
  useEffect(() => {
    setMounted(true);
  }, []);

  // Helper function to check if a path is active
  const isActive = (path: string) => {
    if (path === '/') {
      return pathname === '/';
    }
    return pathname.startsWith(path);
  };

  // Helper function to get button color based on active state
  const getButtonColor = (path: string) => {
    return isActive(path) ? 'primary' : 'inherit';
  };

  // Helper function to get icon color based on active state
  const getIconColor = (path: string) => {
    return isActive(path) ? 'primary.main' : 'text.primary';
  };

  return (
    <AppBar position="fixed" color="transparent" elevation={0} sx={{ backdropFilter: 'saturate(180%) blur(8px)', zIndex: (theme) => theme.zIndex.appBar }}>
      <Container maxWidth="lg" sx={{ py: 1 }}>
        <Toolbar
          disableGutters
          sx={{
            bgcolor: 'background.paper',
            borderRadius: 2,
            px: 2,
            minHeight: 64,
            boxShadow: (theme) => theme.shadows[1],
          }}
        >
          {/* Logo */}
          <Link href="/" style={{ textDecoration: 'none', color: 'inherit' }}>
            <Box sx={{ display: 'flex', alignItems: 'center', mr: 4 }}>
              <Hotel sx={{ fontSize: 32, color: 'primary.main', mr: 1 }} />
              <Typography
                variant="h6"
                noWrap
                sx={{
                  fontWeight: 700,
                  background: 'linear-gradient(45deg, #1976d2, #d4af37)',
                  backgroundClip: 'text',
                  WebkitBackgroundClip: 'text',
                  WebkitTextFillColor: 'transparent',
                }}
              >
                LUXE HOTELS
              </Typography>
            </Box>
          </Link>

          {/* Navigation Links */}
          <Box sx={{ flexGrow: 1, display: 'flex', gap: 1 }}>
            <Button
              component={Link}
              href="/"
              color={getButtonColor('/')}
              startIcon={<Home sx={{ color: getIconColor('/') }} />}
            >
              Trang chủ
            </Button>
            <Button
              component={Link}
              href="/hotels"
              color={getButtonColor('/hotels')}
              startIcon={<LocationCity sx={{ color: getIconColor('/hotels') }} />}
            >
              Khách sạn
            </Button>
            <Button
              component={Link}
              href="/rooms"
              color={getButtonColor('/rooms')}
              startIcon={<HotelIcon sx={{ color: getIconColor('/rooms') }} />}
            >
              Phòng
            </Button>
            <Button
              component={Link}
              href="/about"
              color={getButtonColor('/about')}
              startIcon={<Info sx={{ color: getIconColor('/about') }} />}
            >
              Giới thiệu
            </Button>
          </Box>

          {/* Favorites Icon */}
          {mounted && favoriteCount > 0 && (
            <IconButton
              component={Link}
              href="/favorites"
              color={isActive('/favorites') ? 'primary' : 'inherit'}
              size="large"
            >
              <Badge badgeContent={favoriteCount} color="secondary">
                <Favorite sx={{ color: isActive('/favorites') ? 'primary.main' : 'text.primary' }} />
              </Badge>
            </IconButton>
          )}

          {/* Cart Icon */}
          <IconButton
            component={Link}
            href="/cart"
            color={isActive('/cart') ? 'primary' : 'inherit'}
            size="large"
          >
            <Badge badgeContent={cartCount} color="secondary">
              <ShoppingCart sx={{ color: isActive('/cart') ? 'primary.main' : 'text.primary' }} />
            </Badge>
          </IconButton>

          {/* User Icon */}
          {isAuthenticated() && user ? (
            <IconButton
              onClick={(e: React.MouseEvent<HTMLButtonElement>) => {
                setAnchorEl(e.currentTarget);
              }}
              color={isActive('/account') ? 'primary' : 'inherit'}
              size="large"
              sx={{ ml: 1 }}
            >
              <AccountCircle sx={{ color: isActive('/account') ? 'primary.main' : 'text.primary' }} />
            </IconButton>
          ) : (
            <IconButton
              component={Link}
              href="/login"
              color={isActive('/login') ? 'primary' : 'inherit'}
              size="large"
              sx={{ ml: 1 }}
            >
              <AccountCircle sx={{ color: isActive('/login') ? 'primary.main' : 'text.primary' }} />
            </IconButton>
          )}

          {/* User Menu - Only show when authenticated */}
          {isAuthenticated() && user && (
            <Menu
              anchorEl={anchorEl}
              open={menuOpen}
              onClose={() => setAnchorEl(null)}
              onClick={() => setAnchorEl(null)}
              transformOrigin={{ horizontal: 'right', vertical: 'top' }}
              anchorOrigin={{ horizontal: 'right', vertical: 'bottom' }}
            >
              {[
                <Box key="user-info" sx={{ px: 2, py: 1 }}>
                  <Typography variant="subtitle2" fontWeight={600}>
                    {user.fullName}
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    {user.email}
                  </Typography>
                </Box>,
                <Divider key="divider" />,
                <MenuItem key="account" component={Link} href="/account">
                  <ListItemIcon>
                    <AccountCircle fontSize="small" />
                  </ListItemIcon>
                  <ListItemText>Tài khoản</ListItemText>
                </MenuItem>,
                <MenuItem key="logout" onClick={async () => {
                  try {
                    if (token) {
                      await authApi.logout(token);
                    }
                  } catch (error) {
                    console.error('Logout error:', error);
                  } finally {
                    clearAuth();
                    window.location.href = '/';
                  }
                }}>
                  <ListItemIcon>
                    <Logout fontSize="small" />
                  </ListItemIcon>
                  <ListItemText>Đăng xuất</ListItemText>
                </MenuItem>,
              ]}
            </Menu>
          )}

          {mounted && isAuthenticated() && user && (
            <Typography variant="body2" sx={{ ml: 1 }} color="text.primary">
              {user.fullName}
            </Typography>
          )}
        </Toolbar>
      </Container>
    </AppBar>
  );
}
