'use client';

// ============================================
// QUICK SEARCH COMPONENT
// Hotel chain search widget for homepage
// ============================================

import { useState, useEffect } from 'react';
import {
  Box,
  Paper,
  FormControl,
  InputLabel,
  Select,
  MenuItem,
  TextField,
  Button,
  Typography,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import {
  Search as SearchIcon,
  LocationOn as LocationIcon,
  CalendarToday as CalendarIcon,
  People as PeopleIcon,
} from '@mui/icons-material';
import { useRouter } from 'next/navigation';

interface QuickSearchProps {
  cities: string[];
  onSearch?: (params: {
    city: string;
    checkinDate: string;
    checkoutDate: string;
    guests: number;
  }) => void;
}

export default function QuickSearch({ cities, onSearch }: QuickSearchProps) {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('sm'));
  const router = useRouter();

  const [location, setLocation] = useState('');
  const [checkIn, setCheckIn] = useState('');
  const [checkOut, setCheckOut] = useState('');
  const [guests, setGuests] = useState(2);

  // Get today's date in YYYY-MM-DD format
  const today = new Date().toISOString().split('T')[0];

  // Set default check-in date to today when component mounts
  useEffect(() => {
    if (!checkIn) {
      setCheckIn(today);
    }
  }, [checkIn, today]);

  const handleSearch = () => {
    // If onSearch callback provided, use it (for homepage)
    if (onSearch && location && checkIn && checkOut) {
      onSearch({
        city: location,
        checkinDate: checkIn,
        checkoutDate: checkOut,
        guests: guests,
      });
      return;
    }

    // Otherwise navigate to hotels page (default behavior)
    const params = new URLSearchParams();
    if (location) params.set('location', location);
    if (checkIn) params.set('checkIn', checkIn);
    if (checkOut) params.set('checkOut', checkOut);
    if (guests) params.set('guests', guests.toString());

    router.push(`/hotels?${params.toString()}`);
  };

  return (
    <Paper
      elevation={8}
      sx={{
        p: { xs: 2, sm: 3, md: 4 },
        borderRadius: 1,
        background: 'rgba(255, 255, 255, 0.98)',
        backdropFilter: 'blur(10px)',
        maxWidth: 1200,
        mx: 'auto',
      }}
    >
      <Box sx={{ mb: 3 }}>
        <Typography
          variant={isMobile ? 'h6' : 'h5'}
          fontWeight="bold"
          gutterBottom
          sx={{ display: 'flex', alignItems: 'center', gap: 1 }}
        >
          <SearchIcon color="primary" />
          Tìm nơi lưu trú lý tưởng
        </Typography>
        <Typography variant="body2" color="text.secondary">
          Tìm kiếm trong chuỗi khách sạn cao cấp của chúng tôi tại Việt Nam
        </Typography>
      </Box>

      <Box sx={{ 
        display: 'flex', 
        gap: 2, 
        alignItems: 'end',
        flexWrap: 'wrap'
      }}>
        {/* Location */}
        <Box sx={{ 
          flex: { xs: '1 1 100%', sm: '1 1 calc(40% - 8px)', md: '2 1 220px' },
          minWidth: { xs: '100%', sm: '200px' }
        }}>
          <FormControl fullWidth>
            <InputLabel>Địa điểm</InputLabel>
            <Select
              value={location}
              label="Địa điểm"
              onChange={(e) => setLocation(e.target.value)}
              startAdornment={<LocationIcon sx={{ mr: 1, color: 'action.active' }} />}
              displayEmpty
            >
              <MenuItem value="">
                Tất cả địa điểm
              </MenuItem>
              {cities.map((city) => (
                <MenuItem key={city} value={city}>
                  {city}
                </MenuItem>
              ))}
            </Select>
          </FormControl>
        </Box>

        {/* Check-in Date */}
        <Box sx={{ 
          flex: { xs: '1 1 calc(50% - 8px)', sm: '1 1 calc(30% - 8px)', md: '1 1 180px' },
          minWidth: { xs: '180px', sm: '160px' }
        }}>
          <TextField
            fullWidth
            label="Nhận phòng"
            type="date"
            value={checkIn}
            onChange={(e) => setCheckIn(e.target.value)}
            InputLabelProps={{ shrink: true }}
            inputProps={{ min: today }}
            InputProps={{
              startAdornment: <CalendarIcon sx={{ mr: 1, color: 'action.active' }} />,
            }}
          />
        </Box>

        {/* Check-out Date */}
        <Box sx={{ 
          flex: { xs: '1 1 calc(50% - 8px)', sm: '1 1 calc(30% - 8px)', md: '1 1 180px' },
          minWidth: { xs: '180px', sm: '160px' }
        }}>
          <TextField
            fullWidth
            label="Trả phòng"
            type="date"
            value={checkOut}
            onChange={(e) => setCheckOut(e.target.value)}
            InputLabelProps={{ shrink: true }}
            inputProps={{ min: checkIn || today }}
            disabled={!checkIn}
            InputProps={{
              startAdornment: <CalendarIcon sx={{ mr: 1, color: 'action.active' }} />,
            }}
          />
        </Box>

        {/* Guests */}
        <Box sx={{ 
          flex: { xs: '1 1 calc(50% - 8px)', sm: '1 1 calc(20% - 8px)', md: '1 1 120px' },
          minWidth: { xs: '120px', sm: '100px' }
        }}>
          <FormControl fullWidth>
            <InputLabel>Khách</InputLabel>
            <Select
              value={guests}
              label="Khách"
              onChange={(e) => setGuests(e.target.value as number)}
              startAdornment={<PeopleIcon sx={{ mr: 1, color: 'action.active' }} />}
            >
              {[1, 2, 3, 4, 5, 6].map((num) => (
                <MenuItem key={num} value={num}>
                  {num} {num === 1 ? 'khách' : 'khách'}
                </MenuItem>
              ))}
            </Select>
          </FormControl>
        </Box>

        {/* Search Button */}
        <Box sx={{ 
          flex: { xs: '1 1 100%', sm: '1 1 calc(40% - 8px)', md: '1 1 180px' },
          minWidth: { xs: '100%', sm: '160px' },
          mt: { xs: 2, sm: 0 }
        }}>
          <Button
            fullWidth
            variant="contained"
            size="large"
            onClick={handleSearch}
            startIcon={<SearchIcon />}
            sx={{
              py: 1.5,
              px: 3,
              fontSize: '1rem',
              fontWeight: 'bold',
              background: 'linear-gradient(45deg, #1976d2 30%, #42a5f5 90%)',
              boxShadow: '0 3px 5px 2px rgba(33, 150, 243, .3)',
              '&:hover': {
                background: 'linear-gradient(45deg, #1565c0 30%, #1976d2 90%)',
                transform: 'translateY(-2px)',
                boxShadow: '0 6px 10px 2px rgba(33, 150, 243, .3)',
              },
              transition: 'all 0.3s',
            }}
          >
            Tìm khách sạn
          </Button>
        </Box>
      </Box>
    </Paper>
  );
}
