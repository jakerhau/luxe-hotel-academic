'use client';

// ============================================
// HOTEL DETAIL CLIENT COMPONENT
// Display individual hotel information
// ============================================

import React, { useState } from 'react';
import { useRouter } from 'next/navigation';
import {
  Container,
  Typography,
  Box,
  Chip,
  Tabs,
  Tab,
  Card,
  CardContent,
  Button,
  Divider,
  useTheme,
  useMediaQuery,
  List,
  ListItem,
  ListItemIcon,
  ListItemText,
} from '@mui/material';
import {
  LocationOn as LocationIcon,
  Phone as PhoneIcon,
  Email as EmailIcon,
  CheckCircle as CheckIcon,
  ArrowForward as ArrowIcon,
  People as PeopleIcon,
} from '@mui/icons-material';
import type { BackendHotelDetail } from '@/lib/api';
import Link from 'next/link';
import TopPad from '@/components/layout/TopPad';
import ServiceCard from '@/components/hotels/ServiceCard';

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
      id={`hotel-tabpanel-${index}`}
      aria-labelledby={`hotel-tab-${index}`}
      {...other}
    >
      {value === index && <Box sx={{ py: 3 }}>{children}</Box>}
    </div>
  );
}

interface HotelDetailClientProps {
  hotelDetail: BackendHotelDetail;
}

export default function HotelDetailClient({ hotelDetail }: HotelDetailClientProps) {
  const router = useRouter();
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  
  const [activeTab, setActiveTab] = useState(0);
  const [mainImage, setMainImage] = useState('');
  const [showFullDescription, setShowFullDescription] = useState(false);

  const { hotel, roomTypes, hotelServices } = hotelDetail;

  // Set main image on component mount
  React.useEffect(() => {
    if (hotel.galleryImages.length > 0) {
      setMainImage(hotel.galleryImages[0]);
    } else if (hotel.coverImage) {
      setMainImage(hotel.coverImage);
    }
  }, [hotel]);

  // Calculate price range from room types
  const minPrice = roomTypes.length > 0 
    ? Math.min(...roomTypes.map(rt => rt.pricingRange.minPrice))
    : 0;
  const maxPrice = roomTypes.length > 0
    ? Math.max(...roomTypes.map(rt => rt.pricingRange.maxPrice))
    : 0;

  const displayImages = hotel.galleryImages.length > 0 
    ? hotel.galleryImages 
    : hotel.coverImage 
    ? [hotel.coverImage] 
    : [];

  // Truncate description for preview (2 lines ~ 120 characters)
  const descriptionPreview = hotel.hotelDescription && hotel.hotelDescription.length > 120 
    ? hotel.hotelDescription.substring(0, 120) + '...'
    : hotel.hotelDescription;

  return (
    <>
      <TopPad />
      <Container maxWidth="lg" sx={{ py: 4 }}>
        {/* Main Content Grid */}
        <Box sx={{
          display: 'grid',
          gridTemplateColumns: { xs: '1fr', md: '2fr 1fr' },
          gap: 4,
          mb: 4
        }}>
          {/* Left Column - Hotel Details */}
          <Box>
            {/* Image Gallery */}
            {displayImages.length > 0 && (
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
                    src={mainImage || displayImages[0]}
                    alt={hotel.name}
                    sx={{
                      width: '100%',
                      height: '100%',
                      objectFit: 'cover'
                    }}
                  />
                </Box>
                
                {/* Thumbnail Gallery */}
                {displayImages.length > 1 && (
                  <Box sx={{ display: 'grid', gridTemplateColumns: 'repeat(4, 1fr)', gap: 1, height: { xs: 80, md: 100 } }}>
                    {displayImages.slice(0, 4).map((img, index) => (
                      <Box
                        key={index}
                        component="img"
                        src={img}
                        alt={`${hotel.name} ${index + 1}`}
                        onClick={() => setMainImage(img)}
                        sx={{
                          width: '100%',
                          height: '100%',
                          objectFit: 'cover',
                          borderRadius: 1,
                          cursor: 'pointer',
                          border: mainImage === img ? `3px solid ${theme.palette.primary.main}` : 'none',
                          '&:hover': {
                            opacity: 0.8,
                          },
                        }}
                      />
                    ))}
                  </Box>
                )}
              </Box>
            )}

            {/* Hotel Header - Moved below images */}
            <Box sx={{ mb: 2, pt: 5 }}>
              <Typography variant="h3" fontWeight="bold" gutterBottom>
                {hotel.name}
              </Typography>
              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 2 }}>
                <LocationIcon color="action" />
                <Typography variant="body1" color="text.secondary">
                  {hotel.address}
                </Typography>
              </Box>
              {minPrice > 0 && (
                <Typography variant="h4" color="primary" fontWeight="bold">
                  {minPrice.toLocaleString('vi-VN')}₫
                  {maxPrice > minPrice && (
                    <Typography component="span" variant="body1" color="text.secondary" sx={{ ml: 1 }}>
                      - {maxPrice.toLocaleString('vi-VN')}₫ mỗi đêm
                    </Typography>
                  )}
                </Typography>
              )}
            </Box>

            {/* Hotel Description - Truncated with Expand/Collapse */}
            {hotel.hotelDescription && (
              <Box sx={{ mb: 3 }}>
                <Typography variant="body1" paragraph>
                  {showFullDescription ? hotel.hotelDescription : descriptionPreview}
                </Typography>
                {hotel.hotelDescription.length > 120 && (
                  <Button
                    variant="text"
                    onClick={() => setShowFullDescription(!showFullDescription)}
                    sx={{ p: 0, textTransform: 'none', fontWeight: 'bold' }}
                  >
                    {showFullDescription ? 'Thu gọn' : 'Xem thêm'}
                  </Button>
                )}
              </Box>
            )}

            {/* Tabs */}
            <Box id="hotel-tabs" sx={{ borderBottom: 1, borderColor: 'divider', mb: 3 }}>
              <Tabs value={activeTab} onChange={(e, newValue) => setActiveTab(newValue)}>
                <Tab label={`Phòng (${roomTypes.length})`} />
                <Tab label={`Gói dịch vụ (${hotelServices?.length || 0})`} />
                <Tab label="Tiện ích" />
              </Tabs>
            </Box>

            {/* Tab 0: Room Types */}
            <TabPanel value={activeTab} index={0}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Loại phòng tại {hotel.city}
              </Typography>
              <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
                {roomTypes.length} loại phòng có sẵn
              </Typography>
              <Box sx={{ display: 'flex', flexDirection: 'column', gap: 3 }}>
                {roomTypes.map((roomType) => (
                  <Card key={roomType.id} sx={{ 
                    display: 'flex', 
                    flexDirection: { xs: 'column', sm: 'row' },
                    overflow: 'hidden',
                    '&:hover': {
                      boxShadow: 4,
                    }
                  }}>
                    {/* Room Image */}
                    <Box sx={{
                      width: { xs: '100%', sm: 250 },
                      minHeight: { xs: 200, sm: 'auto' },
                      position: 'relative',
                      bgcolor: 'grey.200'
                    }}>
                      {roomType.coverImage && (
                        <Box
                          component="img"
                          src={roomType.coverImage}
                          alt={roomType.name}
                          sx={{
                            width: '100%',
                            height: '100%',
                            objectFit: 'cover',
                            position: 'absolute',
                            top: 0,
                            left: 0,
                          }}
                        />
                      )}
                      <Chip
                        icon={<PeopleIcon />}
                        label={`${roomType.capacity} người`}
                        size="small"
                        sx={{
                          position: 'absolute',
                          top: 12,
                          left: 12,
                          bgcolor: 'rgba(255,255,255,0.9)',
                          fontWeight: 'bold',
                        }}
                      />
                    </Box>

                    {/* Room Info */}
                    <CardContent sx={{ flex: 1, p: 2.5 }}>
                      <Typography variant="h6" fontWeight="bold" gutterBottom>
                        {roomType.name}
                      </Typography>
                      <Typography variant="body2" color="text.secondary" sx={{ mb: 2 }}>
                        {roomType.description}
                      </Typography>

                      {/* Amenities */}
                      {roomType.amenities.length > 0 && (
                        <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 0.5, mb: 2 }}>
                          {roomType.amenities.slice(0, 4).map((amenity, idx) => (
                            <Chip key={idx} label={amenity} size="small" variant="outlined" />
                          ))}
                          {roomType.amenities.length > 4 && (
                            <Chip label={`+${roomType.amenities.length - 4}`} size="small" variant="outlined" />
                          )}
                        </Box>
                      )}

                      {/* Rate Plans */}
                      {roomType.ratePlans.length > 0 && (
                        <Box sx={{ mb: 2 }}>
                          <Typography variant="caption" color="text.secondary" sx={{ display: 'block', mb: 0.5 }}>
                            Chính sách giá:
                          </Typography>
                          <Box sx={{ display: 'flex', flexWrap: 'wrap', gap: 0.5 }}>
                            {roomType.ratePlans.map((ratePlan) => (
                              <Chip 
                                key={ratePlan.id} 
                                label={ratePlan.name} 
                                size="small" 
                                color="primary"
                                variant="outlined"
                              />
                            ))}
                          </Box>
                        </Box>
                      )}

                      {/* Price */}
                      <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'center' }}>
                        <Box>
                          <Typography variant="caption" color="text.secondary">
                            Từ
                          </Typography>
                          <Typography variant="h5" fontWeight="bold" color="primary">
                            {roomType.pricingRange.minPrice.toLocaleString('vi-VN')}₫
                          </Typography>
                          <Typography variant="caption" color="text.secondary">
                            mỗi đêm
                          </Typography>
                        </Box>
                        <Button 
                          variant="contained" 
                          endIcon={<ArrowIcon />}
                          onClick={() => router.push(`/rooms/${roomType.id}`)}
                        >
                          Đặt ngay
                        </Button>
                      </Box>
                    </CardContent>
                  </Card>
                ))}
              </Box>
            </TabPanel>

            {/* Tab 1: Hotel Services */}
            <TabPanel value={activeTab} index={1}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Gói Dịch Vụ
              </Typography>
              <Typography variant="body2" color="text.secondary" sx={{ mb: 3 }}>
                Các gói dịch vụ đặc biệt dành cho bạn
              </Typography>
              <Box sx={{
                display: 'grid',
                gridTemplateColumns: { xs: '1fr', sm: 'repeat(2, 1fr)' },
                gap: 3
              }}>
                {hotelServices && hotelServices.length > 0 ? (
                  hotelServices
                    .filter(service => service.isActive && service.status === 'AVAILABLE')
                    .map((service) => (
                      <ServiceCard key={service.id} service={service} showDiscount={true} />
                    ))
                ) : (
                  <Typography variant="body2" color="text.secondary">
                    Chưa có dịch vụ nào.
                  </Typography>
                )}
              </Box>
            </TabPanel>

            {/* Tab 2: Amenities */}
            <TabPanel value={activeTab} index={2}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Tiện Ích Khách Sạn
              </Typography>
              <Box sx={{ display: 'grid', gridTemplateColumns: { xs: '1fr', sm: '1fr 1fr' }, gap: 2 }}>
                {hotel.amenities.map((amenity, index) => (
                  <Box key={index} sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                    <CheckIcon color="success" />
                    <Typography>{amenity}</Typography>
                  </Box>
                ))}
              </Box>
            </TabPanel>

            {/* Tab 3: Introduction */}
            <TabPanel value={activeTab} index={3}>
              <Typography variant="h5" fontWeight="bold" gutterBottom>
                Giới Thiệu Khách Sạn
              </Typography>
              {hotel.hotelDescription ? (
                <Typography variant="body1" paragraph sx={{ whiteSpace: 'pre-line' }}>
                  {hotel.hotelDescription}
                </Typography>
              ) : (
                <Typography variant="body2" color="text.secondary">
                  Chưa có thông tin giới thiệu.
                </Typography>
              )}
            </TabPanel>
          </Box>

          {/* Right Column - Contact Card */}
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

                {minPrice > 0 && (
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
                      {minPrice.toLocaleString('vi-VN')}₫
                    </Typography>
                    <Typography variant="caption" color="text.secondary">
                      mỗi đêm
                    </Typography>
                  </Box>
                )}

                <Divider sx={{
                  my: 2,
                  borderColor: 'rgba(25, 118, 210, 0.2)',
                }} />

                {/* Contact Information */}
                <Box sx={{ mb: 1 }}>
                  <Typography variant="h6" fontWeight="bold" color="text.primary">
                    Thông tin liên hệ
                  </Typography>
                </Box>
                <List dense>
                  <ListItem sx={{ py: 0.5 }}>
                    <ListItemIcon sx={{ minWidth: 40 }}>
                      <LocationIcon color="primary" />
                    </ListItemIcon>
                    <ListItemText
                      primary="Địa chỉ"
                      secondary={hotel.address}
                      primaryTypographyProps={{ fontWeight: 'bold', variant: 'body2' }}
                      secondaryTypographyProps={{ variant: 'body2' }}
                    />
                  </ListItem>
                  <ListItem sx={{ py: 0.5 }}>
                    <ListItemIcon sx={{ minWidth: 40 }}>
                      <PhoneIcon color="primary" />
                    </ListItemIcon>
                    <ListItemText
                      primary="Điện thoại"
                      secondary={hotel.contactPhone}
                      primaryTypographyProps={{ fontWeight: 'bold', variant: 'body2' }}
                      secondaryTypographyProps={{ variant: 'body2' }}
                    />
                  </ListItem>
                  <ListItem sx={{ py: 0.5 }}>
                    <ListItemIcon sx={{ minWidth: 40 }}>
                      <EmailIcon color="primary" />
                    </ListItemIcon>
                    <ListItemText
                      primary="Email"
                      secondary={hotel.contactEmail}
                      primaryTypographyProps={{ fontWeight: 'bold', variant: 'body2' }}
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
                  endIcon={<ArrowIcon />}
                  onClick={() => {
                    setActiveTab(0);
                    const tabsElement = document.getElementById('hotel-tabs');
                    if (tabsElement) {
                      tabsElement.scrollIntoView({
                        behavior: 'smooth',
                        block: 'start'
                      });
                    }
                  }}
                  sx={{
                    mb: 1,
                    py: 1.5,
                    fontWeight: 'bold',
                    borderRadius: 2,
                  }}
                >
                  Xem Phòng Có Sẵn
                </Button>

                <Button
                  variant="outlined"
                  fullWidth
                  component={Link}
                  href="/hotels"
                  sx={{
                    py: 1.5,
                    fontWeight: 'bold',
                    borderRadius: 2,
                    borderWidth: 2,
                  }}
                >
                  Quay lại danh sách
                </Button>
              </CardContent>
            </Card>
          </Box>
        </Box>
      </Container>
    </>
  );
}
