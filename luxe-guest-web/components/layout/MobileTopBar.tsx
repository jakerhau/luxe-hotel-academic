// ============================================
// LUXE GUEST WEB - Mobile Top App Bar
// ============================================

'use client';

import React, { useState, useEffect } from 'react';
import { AppBar, Toolbar, Typography, IconButton, Box, Badge, Menu, MenuItem, ListItemIcon, ListItemText, Divider } from '@mui/material';
import { Hotel, ShoppingCart, Favorite, AccountCircle, Logout } from '@mui/icons-material';
import Link from 'next/link';
import { usePathname } from 'next/navigation';
import { useCartStore } from '@/store/cartStore';
import { useFavoriteStore } from '@/lib/store/favoriteStore';
import { useAuthStore } from '@/store/authStore';
import * as authApi from '@/lib/api/authApi';

export default function MobileTopBar() {
  const pathname = usePathname();
  const items = useCartStore(state => state.items);
  const cartCount = items.reduce((sum, item) => sum + item.quantity, 0);
  const favoriteRooms = useFavoriteStore(state => state.favoriteRooms);
  const favoriteCount = favoriteRooms.length;
  const { user, token, clearAuth, isAuthenticated } = useAuthStore();
  const [mounted, setMounted] = useState(false);
  const [anchorEl, setAnchorEl] = useState<null | HTMLElement>(null);
  const menuOpen = Boolean(anchorEl);

  // Fix hydration mismatch by only showing favorite/cart buttons after mount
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

  return (
    <AppBar position="sticky" color="default" elevation={1} sx={{ display: { xs: 'block', md: 'none' } }}>
      <Toolbar>
        <Link href="/" style={{ textDecoration: 'none', color: 'inherit' }}>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
            <Hotel sx={{ color: 'primary.main' }} />
            <Typography variant="subtitle1" fontWeight={700} sx={{ letterSpacing: 0.5 }}>
              LUXE HOTEL
            </Typography>
          </Box>
        </Link>

        <Box sx={{ flexGrow: 1 }} />

        {mounted && favoriteCount > 0 && (
          <IconButton 
            component={Link} 
            href="/favorites" 
            color={isActive('/favorites') ? 'primary' : 'inherit'} 
            aria-label="favorites"
          >
            <Badge badgeContent={favoriteCount} color="secondary">
              <Favorite sx={{ color: isActive('/favorites') ? 'primary.main' : 'text.primary' }} />
            </Badge>
          </IconButton>
        )}

        {mounted && cartCount > 0 && (
          <IconButton 
            component={Link} 
            href="/cart" 
            color={isActive('/cart') ? 'primary' : 'inherit'} 
            aria-label="cart"
          >
            <Badge badgeContent={cartCount} color="secondary">
              <ShoppingCart sx={{ color: isActive('/cart') ? 'primary.main' : 'text.primary' }} />
            </Badge>
          </IconButton>
        )}

        {/* User Menu */}
        <IconButton
          onClick={(e: React.MouseEvent<HTMLButtonElement>) => {
            if (isAuthenticated() && user) {
              setAnchorEl(e.currentTarget);
            } else {
              window.location.href = '/login';
            }
          }}
          color={isActive('/account') || isActive('/login') ? 'primary' : 'inherit'}
          aria-label="account"
        >
          <AccountCircle sx={{ color: (isActive('/account') || isActive('/login')) ? 'primary.main' : 'text.primary' }} />
        </IconButton>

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
      </Toolbar>
    </AppBar>
  );
}


