// ============================================
// LUXE GUEST WEB - Room Detail Client Component
// ============================================

'use client';

import React, { useState, useEffect } from 'react';
import {
  Container,
  Typography,
  Box,
  Card,
  CardContent,
  Button,
  Chip,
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
} from '@mui/icons-material';
import { useRouter } from 'next/navigation';
import Link from 'next/link';
import type { BackendRoomTypeDetail } from '@/lib/api';
import TopPad from '@/components/layout/TopPad';
import RoomCard from '@/components/rooms/RoomCard';
import Toast from '@/components/ui/Toast';
import ServiceCard from '@/components/hotels/ServiceCard';
import { useFavoriteStore } from '@/lib/store/favoriteStore';
import { useCartStore } from '@/store/cartStore';
import type { Room } from '@/types';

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

interface RoomDetailClientProps {
  roomDetail: BackendRoomTypeDetail;
}

export default function RoomDetailClient({ roomDetail }: RoomDetailClientProps) {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const router = useRouter();
  
  const { isFavorite, toggleFavorite } = useFavoriteStore();
  const addToCart = useCartStore(state => state.addToCart);
  
  const [activeTab, setActiveTab] = useState(0);
  const [selectedImage, setSelectedImage] = useState(0);
  const [showToast, setShowToast] = useState(false);
  const [mounted, setMounted] = useState(false);
  const [showFullDescription, setShowFullDescription] = useState(false);

  // Fix hydration mismatch
  useEffect(() => {
    setMounted(true);
  }, []);

  // Combine cover image and gallery images
  const allImages = [
    roomDetail.coverImage,
    ...(roomDetail.galleryImages || [])
  ].filter((img): img is string => img !== null && img !== undefined);

  // Truncate description for preview (2 lines ~ 120 characters)
  const descriptionPreview = roomDetail.description.length > 120 
    ? roomDetail.description.substring(0, 120) + '...'
    : roomDetail.description;

  // Convert BackendRoomTypeDetail to Room type for cart
  const convertToRoom = (): Room => {
    return {
      id: `${roomDetail.id}`,
      hotelId: roomDetail.hotel?.id.toString() || '',
      name: roomDetail.name,
      type: 'Standard', // Default type
      description: roomDetail.description || '',
      price: roomDetail.pricingRange?.minPrice || 0,
      images: allImages.length > 0 ? allImages : ['/images/placeholder.jpg'],
      facilities: (roomDetail.amenities || []).map((name, index) => ({
        id: `facility-${index}`,
        name: name,
        icon: 'CheckCircle',
      })),
      availableRooms: roomDetail.availableRooms || 0,
      maxGuests: roomDetail.capacity,
      size: 0, // Not available in BackendRoomTypeDetail
      bedType: '', // Not available in BackendRoomTypeDetail
      rating: 0, // Not available in BackendRoomTypeDetail
      reviews: 0, // Not available in BackendRoomTypeDetail
    };
  };

  const handleAddToCart = () => {
    const room = convertToRoom();
    const today = new Date();
    const tomorrow = new Date(today);
    tomorrow.setDate(tomorrow.getDate() + 1);
    
    // Use hotelId from roomDetail (backend data)
    const hotelId = roomDetail.hotel?.id || 1;
    
    addToCart(room, today, tomorrow, hotelId);
    setShowToast(true);
  };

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
                  src={allImages[selectedImage] || '/images/placeholder.jpg'}
                  alt={roomDetail.name}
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
                  onClick={() => toggleFavorite({ id: roomDetail.id, name: roomDetail.name } as any)}
                >
                  {mounted && isFavorite(String(roomDetail.id)) ? (
                    <FavoriteIcon color="error" />
                  ) : (
                    <FavoriteBorderIcon />
                  )}
                </Button>
              </Box>
              
              {/* Thumbnail Gallery */}
              {allImages.length > 1 && (
                <Box sx={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 1 }}>
                  {allImages.slice(0, 4).map((img, index) => (
                    <Box
                      key={index}
                      component="img"
                      src={img || '/images/placeholder.jpg'}
                      alt={`${roomDetail.name} ${index + 1}`}
                      onClick={() => setSelectedImage(index)}
                      sx={{
                        width: '100%',
                        aspectRatio: '1/1',
                        objectFit: 'cover',
                        borderRadius: 1,
                        cursor: 'pointer',
                        border: selectedImage === index ? 2 : 0,
                        borderColor: 'primary.main',
                        '&:hover': { opacity: 0.8 },
                      }}
                    />
                  ))}
                </Box>
              )}
            </Box>

            {/* Room Header - Moved here after images */}
            <Box sx={{ mb: 4 }}>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, mb: 2 }}>
                <LocationIcon color="action" />
                <Typography variant="h6" color="text.secondary">
                  {roomDetail.hotel.name} • {roomDetail.hotel.city}
                </Typography>
              </Box>
              <Typography variant="h3" fontWeight="bold" gutterBottom>
                {roomDetail.name}
              </Typography>
              <Typography variant="h4" color="primary" fontWeight="bold">
                {roomDetail.pricingRange.minPrice.toLocaleString('vi-VN')}₫
                <Typography component="span" variant="body1" color="text.secondary" sx={{ ml: 1 }}>
                  mỗi đêm
                </Typography>
              </Typography>
            </Box>

            {/* Room Description */}
            <Box sx={{ mb: 3 }}>
              <Typography variant="body1" paragraph>
                {showFullDescription ? roomDetail.description : descriptionPreview}
              </Typography>
              {roomDetail.description.length > 120 && (
                <Button
                  variant="text"
                  onClick={() => setShowFullDescription(!showFullDescription)}
                  sx={{ p: 0, textTransform: 'none', fontWeight: 'bold' }}
                >
                  {showFullDescription ? 'Thu gọn' : 'Xem thêm'}
                </Button>
              )}
            </Box>

            {/* Room Features */}
            {roomDetail.amenities && roomDetail.amenities.length > 0 && (
              <Box sx={{ mb: 4 }}>
                <Typography variant="h5" fontWeight="bold" gutterBottom>
                  Tiện ích phòng
                </Typography>
                <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: '1fr 1fr' }, gap: 2 }}>
                  {roomDetail.amenities.map((amenity, idx) => (
                    <Box key={idx} sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                      <CheckIcon color="success" />
                      <Typography>{amenity}</Typography>
                    </Box>
                  ))}
                </Box>
              </Box>
            )}

            {/* Tabs */}
            <Box sx={{ borderBottom: 1, borderColor: 'divider', mb: 3 }}>
              <Tabs value={activeTab} onChange={(e, newValue) => setActiveTab(newValue)}>
                <Tab label="Dịch vụ khách sạn" />
                <Tab label="Tiện ích khách sạn" />
                <Tab label="Chính sách giá" />
              </Tabs>
            </Box>

            {/* Tab 0: Hotel Services - Using ServiceCard component */}
            <TabPanel value={activeTab} index={0}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Dịch Vụ Khách Sạn
              </Typography>
              <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
                Các dịch vụ có sẵn tại khách sạn
              </Typography>
              {roomDetail.hotel.services && roomDetail.hotel.services.length > 0 ? (
                <Box sx={{
                  display: 'grid',
                  gridTemplateColumns: { xs: '1fr', sm: 'repeat(2, 1fr)' },
                  gap: 3
                }}>
                  {roomDetail.hotel.services.map((service) => (
                    <ServiceCard key={service.id} service={service} showDiscount={false} />
                  ))}
                </Box>
              ) : (
                <Typography variant="body2" color="text.secondary">
                  Không có dịch vụ nào
                </Typography>
              )}
            </TabPanel>

            {/* Tab 1: Hotel Amenities */}
            <TabPanel value={activeTab} index={1}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Tiện Ích Khách Sạn
              </Typography>
              {roomDetail.hotel.amenities && roomDetail.hotel.amenities.length > 0 ? (
                <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: '1fr 1fr' }, gap: 2 }}>
                  {roomDetail.hotel.amenities.map((amenity, idx) => (
                    <Box key={idx} sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                      <CheckIcon color="success" />
                      <Typography>{amenity}</Typography>
                    </Box>
                  ))}
                </Box>
              ) : (
                <Typography variant="body2" color="text.secondary">
                  Không có tiện ích nào
                </Typography>
              )}
            </TabPanel>

            {/* Tab 2: Rate Plans */}
            <TabPanel value={activeTab} index={2}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Chính Sách Giá
              </Typography>
              <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
                Các chính sách giá khác nhau cho phòng này
              </Typography>
              {roomDetail.ratePlans && roomDetail.ratePlans.length > 0 ? (
                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 2 }}>
                  {roomDetail.ratePlans.map((ratePlan) => (
                    <Card key={ratePlan.id} variant="outlined" sx={{ p: 2.5 }}>
                      <Typography variant="h6" fontWeight="bold" gutterBottom>
                        {ratePlan.name}
                      </Typography>
                      {ratePlan.policyJson && (
                        <Box sx={{ mt: 2 }}>
                          {(() => {
                            try {
                              const policy = JSON.parse(ratePlan.policyJson);
                              return (
                                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1 }}>
                                  {Object.entries(policy).map(([key, value]) => (
                                    <Box key={key} sx={{ display: 'flex', alignItems: 'flex-start', gap: 1 }}>
                                      <CheckIcon color="success" fontSize="small" sx={{ mt: 0.3 }} />
                                      <Typography variant="body2" color="text.secondary">
                                        {String(value)}
                                      </Typography>
                                    </Box>
                                  ))}
                                </Box>
                              );
                            } catch {
                              return (
                                <Typography variant="body2" color="text.secondary">
                                  {ratePlan.policyJson}
                                </Typography>
                              );
                            }
                          })()}
                        </Box>
                      )}
                    </Card>
                  ))}
                </Box>
              ) : (
                <Typography variant="body2" color="text.secondary">
                  Không có chính sách giá nào
                </Typography>
              )}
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
                    {roomDetail.pricingRange.minPrice.toLocaleString('vi-VN')}₫
                  </Typography>
                  <Typography variant="caption" color="text.secondary">
                    mỗi đêm
                  </Typography>
                  {roomDetail.pricingRange.maxPrice > roomDetail.pricingRange.minPrice && (
                    <Typography variant="body2" color="text.secondary" sx={{ mt: 1 }}>
                      Lên đến {roomDetail.pricingRange.maxPrice.toLocaleString('vi-VN')}₫ / đêm
                    </Typography>
                  )}
                </Box>

                <Divider sx={{
                  my: 2,
                  borderColor: 'rgba(25, 118, 210, 0.2)',
                }} />

                {/* Availability */}
                <Box sx={{ mb: 2 }}>
                  <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                    <Typography variant="body2" color="text.secondary">
                      Tổng số phòng:
                    </Typography>
                    <Typography variant="body2" fontWeight={600}>
                      {roomDetail.totalRooms}
                    </Typography>
                  </Box>
                  <Box sx={{ display: 'flex', justifyContent: 'space-between' }}>
                    <Typography variant="body2" color="text.secondary">
                      Phòng còn trống:
                    </Typography>
                    <Typography variant="body2" fontWeight={600} color="success.main">
                      {roomDetail.availableRooms}
                    </Typography>
                  </Box>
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
                      secondary={roomDetail.hotel.address}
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
                      secondary={roomDetail.hotel.contactPhone}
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
                      secondary={roomDetail.hotel.contactEmail}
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
                  href={`/hotels/${roomDetail.hotel.id}`}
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
      </Container>

      {/* Toast Notification */}
      <Toast
        open={showToast}
        onClose={() => setShowToast(false)}
        type="success"
        title="Đã thêm vào giỏ hàng!"
        message={`${roomDetail.name} đã được thêm vào giỏ hàng của bạn.`}
        duration={3}
        autoClose={false}
        showCountdown={true}
        actions={{
          primary: {
            label: 'Xem giỏ hàng',
            onClick: () => {
              setShowToast(false);
              router.push('/cart');
            },
          },
          secondary: {
            label: 'Thoát',
            onClick: () => setShowToast(false),
          },
        }}
      />
    </>
  );
}
