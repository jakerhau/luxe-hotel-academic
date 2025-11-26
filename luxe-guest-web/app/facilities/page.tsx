// ============================================
// LUXE GUEST WEB - Facilities Page
// ============================================

'use client';

import React from 'react';
import {
  Container,
  Typography,
  Box,
  Card,
  CardContent,
  CardMedia,
  Chip,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import {
  Pool,
  Spa,
  FitnessCenter,
  Restaurant,
  LocalParking,
  Wifi,
  LocalBar,
  RoomService,
} from '@mui/icons-material';
// We'll define curated facility items specifically for this page (exclude Wi‑Fi, AC)
import TopPad from '@/components/layout/TopPad';

// Icon mapping for facilities
const iconMap: Record<string, React.ReactElement> = {
  'Swimming Pool': <Pool sx={{ fontSize: 40 }} />,
  'Spa & Wellness': <Spa sx={{ fontSize: 40 }} />,
  'Fitness Center': <FitnessCenter sx={{ fontSize: 40 }} />,
  'Restaurant': <Restaurant sx={{ fontSize: 40 }} />,
  'Free Parking': <LocalParking sx={{ fontSize: 40 }} />,
  'Free WiFi': <Wifi sx={{ fontSize: 40 }} />,
  'Bar & Lounge': <LocalBar sx={{ fontSize: 40 }} />,
  'Room Service': <RoomService sx={{ fontSize: 40 }} />,
};

type FacilityItem = {
  id: string;
  name: string;
  image: string; // 4:3 image path under /public/images
  description: string;
};

const FACILITY_ITEMS: FacilityItem[] = [
  {
    id: 'pool',
    name: 'Infinity Pool',
    image: '/images/facilities/pool.jpg',
    description: 'Panoramic city views with temperature-controlled water and loungers.',
  },
  {
    id: 'spa',
    name: 'Spa & Wellness',
    image: '/images/facilities/spa.jpg',
    description: 'Signature treatments, sauna, and steam rooms for deep relaxation.',
  },
  {
    id: 'gym',
    name: 'Fitness Center',
    image: '/images/facilities/gym.jpg',
    description: '24/7 access with state-of-the-art equipment and personal trainers.',
  },
  {
    id: 'restaurant',
    name: 'Fine Dining Restaurant',
    image: '/images/facilities/restaurant.jpg',
    description: 'International cuisine crafted by award‑winning chefs.',
  },
  {
    id: 'bar',
    name: 'Bar & Lounge',
    image: '/images/facilities/bar.jpg',
    description: 'Craft cocktails, premium spirits, and live music on weekends.',
  },
  {
    id: 'parking',
    name: 'Secure Parking',
    image: '/images/facilities/parking.jpg',
    description: 'Spacious indoor parking with 24/7 surveillance and valet.',
  },
];

export default function FacilitiesPage() {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));

  return (
    <Box>
      {/* Colored top pad (scrolls with content, sits visually behind navbar) */}
      <TopPad color="#4f77b0" />

      {/* Hero Section */}
      <Box
        sx={{
          backgroundImage:
            'linear-gradient(135deg, rgba(25,118,210,0.5) 0%, rgba(21,101,192,0.8) 100%), url(/images/hero.jpg)',
          backgroundSize: 'cover',
          backgroundPosition: 'center',
          backgroundRepeat: 'no-repeat',
          color: 'white',
          py: { xs: 6, md: 10 },
          textAlign: 'center',
        }}
      >
        <Container maxWidth="md">
          <Typography variant={isMobile ? 'h3' : 'h2'} gutterBottom fontWeight={700}>
            Our Facilities
          </Typography>
          <Typography variant={isMobile ? 'body1' : 'h6'}>
            Experience luxury and comfort with our world-class amenities
          </Typography>
        </Container>
      </Box>

      {/* Facilities Grid */}
      <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
        <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 3 }}>
          {FACILITY_ITEMS.map((facility) => (
            <Box
              key={facility.id}
              sx={{
                flex: {
                  xs: '1 1 100%',
                  sm: '1 1 calc(50% - 12px)',
                  md: '1 1 calc(33.333% - 16px)',
                },
                minWidth: { xs: '100%', sm: '300px' },
              }}
            >
              <Card
                sx={{
                  height: '100%',
                  display: 'flex',
                  flexDirection: 'column',
                  transition: 'transform 0.2s',
                  '&:hover': {
                    transform: 'translateY(-4px)',
                    boxShadow: 4,
                  },
                }}
              >
                {/* Facility Image (4:3) */}
                <Box sx={{ position: 'relative', aspectRatio: '4 / 3', bgcolor: 'grey.100' }}>
                  <CardMedia
                    component="img"
                    image={facility.image}
                    alt={facility.name}
                    sx={{ width: '100%', height: '100%', objectFit: 'cover' }}
                  />
                </Box>

                <CardContent sx={{ flexGrow: 1 }}>
                  <Typography variant="h6" gutterBottom fontWeight={700}>
                    {facility.name}
                  </Typography>
                  <Typography variant="body2" color="text.secondary" paragraph>
                    {facility.description}
                  </Typography>

                  {/* Operating Hours */}
                  <Box sx={{ mt: 2 }}>
                    <Chip
                      label="Open Daily: 6:00 AM - 10:00 PM"
                      color="secondary"
                      size="small"
                      sx={{ mb: 1 }}
                    />
                  </Box>
                </CardContent>
              </Card>
            </Box>
          ))}
        </Box>

        {/* Additional Information */}
        <Box sx={{ mt: 6 }}>
          <Card sx={{ bgcolor: 'primary.main', color: 'white' }}>
            <CardContent>
              <Typography variant="h5" gutterBottom fontWeight={600}>
                Need More Information?
              </Typography>
              <Typography variant="body1" paragraph>
                Our facilities are available to all guests. Some services may require advance booking or additional fees.
              </Typography>
              <Typography variant="body1">
                <strong>Contact us:</strong> +1 234 567 8900 | info@luxehotel.com
              </Typography>
            </CardContent>
          </Card>
        </Box>
      </Container>
    </Box>
  );
}
