// ============================================
// LUXE GUEST WEB - Mobile Bottom Navigation
// ============================================

'use client';

import React from 'react';
import {
  BottomNavigation,
  BottomNavigationAction,
  Paper,
} from '@mui/material';
import {
  Home,
  Hotel as HotelIcon,
  Person,
  Info,
  LocationCity,
} from '@mui/icons-material';
import { useRouter, usePathname } from 'next/navigation';
import { useAuthStore } from '@/store/authStore';

export default function MobileBottomNav() {
  const router = useRouter();
  const pathname = usePathname();
  const user = useAuthStore(state => state.user);

  const getActiveTab = () => {
    if (pathname === '/') return 0;
    if (pathname?.startsWith('/hotels')) return 1;
    if (pathname?.startsWith('/rooms')) return 2;
    if (pathname?.startsWith('/account') || pathname?.startsWith('/login')) return 3;
    if (pathname?.startsWith('/about')) return 4;
    return 0;
  };

  const handleNavigation = (event: React.SyntheticEvent, newValue: number) => {
    switch (newValue) {
      case 0:
        router.push('/');
        break;
      case 1:
        router.push('/hotels');
        break;
      case 2:
        router.push('/rooms');
        break;
      case 3:
        router.push(user ? '/account' : '/login');
        break;
      case 4:
        router.push('/about');
        break;
    }
  };

  return (
    <Paper
      sx={{
        position: 'fixed',
        bottom: 0,
        left: 0,
        right: 0,
        zIndex: 1000,
        display: { xs: 'block', md: 'none' },
      }}
      elevation={8}
    >
      <BottomNavigation
        value={getActiveTab()}
        onChange={handleNavigation}
        showLabels
      >
        <BottomNavigationAction label="Home" icon={<Home />} />
        <BottomNavigationAction label="Hotels" icon={<LocationCity />} />
        <BottomNavigationAction label="Rooms" icon={<HotelIcon />} />
        <BottomNavigationAction label="Me" icon={<Person />} />
        <BottomNavigationAction label="About" icon={<Info />} />
      </BottomNavigation>
    </Paper>
  );
}
