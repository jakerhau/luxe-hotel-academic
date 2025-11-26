'use client';

import { useState, useEffect } from 'react';
import { useParams, useRouter } from 'next/navigation';
import {
  Box,
  Container,
  Typography,
  Card,
  CardContent,
  CardMedia,
  Button,
  Chip,
  Rating,
  Divider,
  Tabs,
  Tab,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
  useTheme,
  useMediaQuery,
} from '@mui/material';
import {
  ArrowBack as ArrowBackIcon,
  Favorite as FavoriteIcon,
  FavoriteBorder as FavoriteBorderIcon,
  LocationOn as LocationIcon,
  Phone as PhoneIcon,
  Email as EmailIcon,
  Check as CheckIcon,
  Star as StarIcon,
  ArrowForward as ArrowIcon,
  Visibility as ViewIcon,
  Hotel as BookIcon,
} from '@mui/icons-material';
import Link from 'next/link';
import TopPad from '@/components/layout/TopPad';
import { ROOMS, HOTELS } from '@/lib/mockData';
import { useFavoriteStore } from '@/lib/store/favoriteStore';
import { useCartStore } from '@/store/cartStore';
import HotRoomsSection from '@/components/rooms/HotRoomsSection';
import RoomCard from '@/components/rooms/RoomCard';
import Toast from '@/components/ui/Toast';
import type { Room, Hotel } from '@/types';

interface TabPanelProps {
  children?: React.ReactNode;
  index: number;
  value: number;
}

function TabPanel(props: TabPanelProps) {
  const { children, value, index, ...other } = props;

  return (
    <div
      role="tabpanel"
      hidden={value !== index}
      id={`room-tabpanel-${index}`}
      aria-labelledby={`room-tab-${index}`}
      {...other}
    >
      {value === index && <Box sx={{ py: 3 }}>{children}</Box>}
    </div>
  );
}

export default function RoomDetailClient() {
  const params = useParams();
  const router = useRouter();
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  
  const { isFavorite, toggleFavorite } = useFavoriteStore();
  const addToCart = useCartStore(state => state.addToCart);
  
  const [activeTab, setActiveTab] = useState(0);
  const [showToast, setShowToast] = useState(false);
  const [mounted, setMounted] = useState(false);

  // Fix hydration mismatch by only showing favorite state after mount
  useEffect(() => {
    setMounted(true);
  }, []);
  const [countdown, setCountdown] = useState(4);
  const [progress, setProgress] = useState(0);

  const roomSlug = params?.roomSlug as string;
  const room = ROOMS.find(r => r.id === roomSlug);
  const hotel = room ? HOTELS.find(h => h.id === room.hotelId) : null;

  if (!room || !hotel) {
    return (
      <>
        <TopPad />
        <Container maxWidth="lg" sx={{ py: 4 }}>
          <Typography variant="h4" gutterBottom>
            Phòng không tồn tại
          </Typography>
          <Button
            component={Link}
            href="/rooms"
            startIcon={<ArrowBackIcon />}
            variant="outlined"
          >
            Quay lại danh sách phòng
          </Button>
        </Container>
      </>
    );
  }

  const handleAddToCart = () => {
    const checkIn = new Date();
    const checkOut = new Date();
    checkOut.setDate(checkOut.getDate() + 1);
    addToCart(room, checkIn, checkOut);
    setShowToast(true);
    
    // Countdown timer
    const timer = setInterval(() => {
      setCountdown((prev) => {
        if (prev <= 1) {
          clearInterval(timer);
          setShowToast(false);
          return 4;
        }
        return prev - 1;
      });
    }, 1000);

    // Progress bar
    const progressTimer = setInterval(() => {
      setProgress((prev) => {
        if (prev >= 100) {
          clearInterval(progressTimer);
          return 100;
        }
        return prev + 2.5; // 4 seconds = 100%, so 2.5% per 100ms
      });
    }, 100);
  };

  const otherRooms = ROOMS.filter(r => r.hotelId === hotel.id && r.id !== room.id);
  const hotRooms = ROOMS.filter(r => r.id !== room.id).slice(0, 3);

  return (
    <>
      <TopPad />
      <Container maxWidth="lg" sx={{ py: 4 }}>
        {/* Back Button */}
        <Button
          component={Link}
          href="/rooms"
          startIcon={<ArrowBackIcon />}
          variant="outlined"
          sx={{ mb: 3 }}
        >
          Quay lại danh sách phòng
        </Button>

        {/* Room Header */}
        <Box sx={{ mb: 4 }}>
          <Typography variant="h3" fontWeight="bold" gutterBottom>
            {room.name}
          </Typography>
          <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, mb: 2 }}>
            <Rating value={room.rating} precision={0.1} readOnly size="large" />
            <Typography variant="h6" color="text.secondary">
              {room.rating}/5 ({room.reviews} đánh giá)
            </Typography>
          </Box>
          <Typography variant="h4" color="primary" fontWeight="bold">
            {(room.price * 25000).toLocaleString('vi-VN')}₫
            <Typography component="span" variant="body1" color="text.secondary" sx={{ ml: 1 }}>
              mỗi đêm
            </Typography>
          </Typography>
        </Box>

        {/* Main Content Grid */}
        <Box sx={{
          display: 'grid',
          gridTemplateColumns: { xs: '1fr', md: '2fr 1fr' },
          gap: 4,
          mb: 4
        }}>
          {/* Left Column - Room Details */}
          <Box>
            {/* Image Gallery */}
            <Box sx={{ mb: 4 }}>
              <Box sx={{
                position: 'relative',
                aspectRatio: '16/9',
                mb: 2,
                borderRadius: 2,
                overflow: 'hidden',
                bgcolor: 'grey.200'
              }}>
                <Box
                  component="img"
                  src={room.images?.[0] || '/images/placeholder.jpg'}
                  alt={room.name}
                  sx={{
                    width: '100%',
                    height: '100%',
                    objectFit: 'cover'
                  }}
                />
                {/* Favorite Button */}
                <Button
                  sx={{
                    position: 'absolute',
                    top: 16,
                    right: 16,
                    bgcolor: 'rgba(255,255,255,0.9)',
                    '&:hover': { bgcolor: 'white' },
                  }}
                  onClick={() => toggleFavorite(room)}
                >
                  {mounted && isFavorite(room.id) ? (
                    <FavoriteIcon color="error" />
                  ) : (
                    <FavoriteBorderIcon />
                  )}
                </Button>
              </Box>
              
              {/* Thumbnail Gallery */}
              <Box sx={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 1 }}>
                {room.images.slice(0, 4).map((img, index) => (
                  <Box
                    key={index}
                    component="img"
                    src={img}
                    alt={`${room.name} ${index + 1}`}
                    sx={{
                      width: '100%',
                      aspectRatio: '1/1',
                      objectFit: 'cover',
                      borderRadius: 1,
                      cursor: 'pointer',
                      '&:hover': { opacity: 0.8 },
                    }}
                  />
                ))}
              </Box>
            </Box>

            {/* Room Description */}
            <Typography variant="body1" paragraph sx={{ mb: 3 }}>
              {room.description}
            </Typography>

            {/* Room Features */}
            <Box sx={{ mb: 4 }}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Tiện ích phòng
              </Typography>
              <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: '1fr 1fr' }, gap: 2 }}>
                {room.facilities.map((facility) => (
                  <Box key={facility.id} sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <CheckIcon color="success" />
                    <Typography>{facility.name}</Typography>
                  </Box>
                ))}
              </Box>
            </Box>

            {/* Tabs */}
            <Box sx={{ borderBottom: 1, borderColor: 'divider', mb: 3 }}>
              <Tabs value={activeTab} onChange={(e, newValue) => setActiveTab(newValue)}>
                <Tab label="Dịch vụ" />
                <Tab label="Giới thiệu" />
                <Tab label="Tiện ích" />
              </Tabs>
            </Box>

            <TabPanel value={activeTab} index={0}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Dịch Vụ Khách Sạn
              </Typography>
              <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
                Các dịch vụ cao cấp với giá cả và giờ hoạt động
              </Typography>
              <Box sx={{
                display: 'grid',
                gridTemplateColumns: { xs: '1fr', sm: 'repeat(2, 1fr)', lg: 'repeat(3, 1fr)' },
                gap: 3
              }}>
                {hotel.services.map((service) => (
                  <Card key={service.id} sx={{ p: 2 }}>
                    <Box sx={{
                      position: 'relative',
                      aspectRatio: '16/9',
                      mb: 2,
                      borderRadius: 1,
                      overflow: 'hidden',
                      bgcolor: 'grey.200'
                    }}>
                      <Box
                        component="img"
                        src={service.image}
                        alt={service.name}
                        sx={{
                          width: '100%',
                          height: '100%',
                          objectFit: 'cover'
                        }}
                      />
                      <Chip
                        label={service.category}
                        size="small"
                        color="secondary"
                        variant="outlined"
                        sx={{
                          position: 'absolute',
                          bottom: 8,
                          right: 8,
                          bgcolor: 'rgba(255,255,255,0.9)',
                          '&:hover': { bgcolor: 'white' },
                        }}
                      />
                    </Box>
                    <Typography variant="h6" fontWeight="bold" gutterBottom>
                      {service.name}
                    </Typography>
                    <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                      {service.description}
                    </Typography>
                    <Box sx={{ mb: 1 }}>
                      <Typography variant="h6" color="primary" fontWeight="bold">
                        {service.price.toLocaleString('vi-VN')} {service.currency} / phòng / đêm
                      </Typography>
                    </Box>
                    <Typography variant="caption" color="text.secondary">
                      Giờ hoạt động: {service.operatingHours}
                    </Typography>
                  </Card>
                ))}
              </Box>
            </TabPanel>

            <TabPanel value={activeTab} index={1}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Giới Thiệu {hotel.shortName}
              </Typography>
              <Typography variant="body1" paragraph>
                {hotel.longDescription}
              </Typography>
              
              <Divider sx={{ my: 3 }} />
              
              <Typography variant="h6" fontWeight="bold" gutterBottom>
                Chính sách hủy
              </Typography>
              <Typography variant="body2" color="text.secondary">
                {hotel.cancellationPolicy}
              </Typography>
            </TabPanel>

            <TabPanel value={activeTab} index={2}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Tiện Ích Khách Sạn
              </Typography>
              <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: '1fr 1fr' }, gap: 2 }}>
                {hotel.facilities.map((facility) => (
                  <Box key={facility.id} sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <CheckIcon color="success" />
                    <Typography>{facility.name}</Typography>
                  </Box>
                ))}
              </Box>
            </TabPanel>
          </Box>

          {/* Right Column - Booking Card */}
          <Box>
            <Card sx={{
              position: { md: 'sticky' },
              top: { md: 100 },
              boxShadow: 3,
              borderRadius: 2,
              border: '1px solid rgba(25, 118, 210, 0.1)',
            }}>
              <CardContent>
                <Typography variant="h5" fontWeight="bold" gutterBottom>
                  Đặt Phòng
                </Typography>

                <Box sx={{
                  mb: 3,
                  textAlign: 'center',
                  p: 2,
                  bgcolor: 'rgba(25, 118, 210, 0.05)',
                  borderRadius: 2,
                }}>
                  <Typography variant="caption" color="text.secondary">
                    Bắt đầu từ
                  </Typography>
                  <Typography variant="h3" fontWeight="bold" color="primary">
                    {(room.price * 25000).toLocaleString('vi-VN')}₫
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    mỗi đêm
                  </Typography>
                </Box>

                <Divider sx={{
                  my: 2,
                  borderColor: 'rgba(25, 118, 210, 0.2)',
                }} />

                {/* Hotel Information */}
                <Box sx={{ mb: 1 }}>
                  <Typography variant="h6" fontWeight="bold" color="text.primary">
                    Thông tin khách sạn
                  </Typography>
                </Box>
                <List dense>
                  <ListItem sx={{ py: 0.5 }}>
                    <ListItemIcon sx={{ minWidth: 40 }}>
                      <LocationIcon color="primary" />
                    </ListItemIcon>
                    <ListItemText
                      primary="Địa chỉ"
                      secondary={hotel.location.address}
                      primaryTypographyProps={{ fontWeight: 'bold', variant: 'body1' }}
                      secondaryTypographyProps={{ variant: 'body2' }}
                    />
                  </ListItem>
                  <ListItem sx={{ py: 0.5 }}>
                    <ListItemIcon sx={{ minWidth: 40 }}>
                      <PhoneIcon color="primary" />
                    </ListItemIcon>
                    <ListItemText
                      primary="Điện thoại"
                      secondary={hotel.contact.phone}
                      primaryTypographyProps={{ fontWeight: 'bold', variant: 'body1' }}
                      secondaryTypographyProps={{ variant: 'body2' }}
                    />
                  </ListItem>
                  <ListItem sx={{ py: 0.5 }}>
                    <ListItemIcon sx={{ minWidth: 40 }}>
                      <EmailIcon color="primary" />
                    </ListItemIcon>
                    <ListItemText
                      primary="Email"
                      secondary={hotel.contact.email}
                      primaryTypographyProps={{ fontWeight: 'bold', variant: 'body1' }}
                      secondaryTypographyProps={{ variant: 'body2' }}
                    />
                  </ListItem>
                </List>

                <Divider sx={{
                  my: 2,
                  borderColor: 'rgba(25, 118, 210, 0.2)',
                }} />

                <Button
                  variant="contained"
                  fullWidth
                  size="large"
                  onClick={handleAddToCart}
                  sx={{
                    mb: 1,
                    py: 1.5,
                    fontWeight: 'bold',
                    borderRadius: 2,
                  }}
                >
                  Đặt phòng ngay
                </Button>

                <Button
                  variant="outlined"
                  fullWidth
                  component={Link}
                  href={`/hotels/${hotel.slug}`}
                  sx={{
                    py: 1.5,
                    fontWeight: 'bold',
                    borderRadius: 2,
                    borderWidth: 2,
                  }}
                >
                  Xem khách sạn
                </Button>
              </CardContent>
            </Card>
          </Box>
        </Box>

        {/* Other Rooms Section */}
        {otherRooms.length > 0 && (
          <Box sx={{ mb: 4 }}>
            <Typography variant="h4" fontWeight="bold" gutterBottom>
              Các phòng khác tại {hotel.name}
            </Typography>
            <Box sx={{
              display: 'grid',
              gridTemplateColumns: { xs: '1fr', sm: 'repeat(2, 1fr)', lg: 'repeat(3, 1fr)' },
              gap: 3
            }}>
              {otherRooms.slice(0, 3).map((otherRoom) => (
                <RoomCard key={otherRoom.id} room={otherRoom} />
              ))}
            </Box>
          </Box>
        )}

        {/* Hot Rooms Section */}
        <HotRoomsSection rooms={hotRooms} />
      </Container>

      {/* Toast Notification */}
      <Toast
        open={showToast}
        onClose={() => setShowToast(false)}
        type="success"
        title="Đã thêm vào giỏ hàng!"
        message={`${room.name} đã được thêm vào giỏ hàng của bạn.`}
        autoClose={false}
        showCountdown={true}
        actions={{
          primary: {
            label: 'Có',
            onClick: () => {
              setShowToast(false);
              router.push('/cart');
            },
          },
          secondary: {
            label: 'Không',
            onClick: () => setShowToast(false),
          },
        }}
      />
    </>
  );
}
