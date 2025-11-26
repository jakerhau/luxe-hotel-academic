// Cart Page - Luxe Guest Web
'use client';

import React, { useState, useEffect } from 'react';
import {
  Container, Typography, Box, Button, Card, CardContent,
  IconButton, TextField, Chip, Divider, Alert,
  useTheme, useMediaQuery, CircularProgress,
} from '@mui/material';
import {
  Delete, Add, Remove, LocalOffer, ShoppingCartCheckout,
  ShoppingCart, LocationOn, ExpandMore, ExpandLess,
  Person, BedroomParent, CheckBox, CheckBoxOutlineBlank,
  RadioButtonChecked, RadioButtonUnchecked,
} from '@mui/icons-material';
import Link from 'next/link';
import { useRouter } from 'next/navigation';
import { useCartStore } from '@/store/cartStore';
import { DatePicker } from '@mui/x-date-pickers/DatePicker';
import { LocalizationProvider } from '@mui/x-date-pickers/LocalizationProvider';
import { AdapterDayjs } from '@mui/x-date-pickers/AdapterDayjs';
import dayjs from 'dayjs';
import 'dayjs/locale/vi';
import { differenceInDays } from 'date-fns';
import TopPad from '@/components/layout/TopPad';
import { getHotelForRoom } from '@/lib/hotelHelpers';
import { type BackendRoomTypeDetail } from '@/lib/api';
import { createHold } from '@/lib/api/holdApi';

export default function CartPage() {
  const theme = useTheme();
  const isMobile = useMediaQuery(theme.breakpoints.down('md'));
  const router = useRouter();
  
  const { 
    items, 
    discount, 
    selectedItemId,
    selectItem,
    removeFromCart, 
    updateQuantity, 
    updateDates, 
    addService, 
    removeService, 
    applyDiscount, 
    removeDiscount, 
    getSubtotal, 
    getTotal, 
    setHoldData 
  } = useCartStore();
  
  const [discountCode, setDiscountCode] = useState('');
  const [discountError, setDiscountError] = useState('');
  const [discountLoading, setDiscountLoading] = useState(false);
  const [expandedServices, setExpandedServices] = useState<Record<string, boolean>>({});
  const [roomDetails, setRoomDetails] = useState<Record<string, BackendRoomTypeDetail | null>>({});
  const [loading, setLoading] = useState(true);
  const [checkoutLoading, setCheckoutLoading] = useState(false);
  const [checkoutError, setCheckoutError] = useState('');

  useEffect(() => {
    const fetchAllDetails = async () => {
      setLoading(true);
      const detailsMap: Record<string, BackendRoomTypeDetail | null> = {};
      
      // Prepare request payload - use hotelId from room object directly
      const requestBody = items
        .map(item => {
          if (item.room.hotelId && item.room.id) {
            return {
              hotelId: parseInt(item.room.hotelId),
              roomTypeId: parseInt(item.room.id)
            };
          }
          return null;
        })
        .filter(Boolean) as { hotelId: number; roomTypeId: number }[];
      
      if (requestBody.length === 0) {
        setLoading(false);
        return;
      }
      
      try {
        // Call server-side API route
        const response = await fetch('/api/cart/room-details', {
          method: 'POST',
          headers: {
            'Content-Type': 'application/json',
          },
          body: JSON.stringify(requestBody),
        });
        
        if (!response.ok) {
          console.error('Failed to fetch room details:', response.status);
          setLoading(false);
          return;
        }
        
        const data = await response.json();
        
        // Map results back to room IDs
        if (data.result) {
          data.result.forEach((result: any) => {
            detailsMap[result.roomId] = result.data;
            if (result.error) {
              console.error(`Error for ${result.roomId}:`, result.error);
            }
          });
        }
      } catch (error) {
        console.error('Error fetching room details:', error);
      }
      
      setRoomDetails(detailsMap);
      setLoading(false);
    };
    
    if (items.length > 0) {
      fetchAllDetails();
      // Auto-select first item if none selected
      if (!selectedItemId && items.length > 0) {
        selectItem(items[0].room.id);
      }
    } else {
      setLoading(false);
    }
  }, [items.length]);

  const handleApplyDiscount = async () => {
    setDiscountLoading(true);
    setDiscountError('');
    const success = await applyDiscount(discountCode);
    if (success) {
      setDiscountCode('');
    } else {
      setDiscountError('Mã giảm giá không hợp lệ');
    }
    setDiscountLoading(false);
  };

  const toggleServicesExpanded = (roomId: string) => {
    setExpandedServices(prev => ({ ...prev, [roomId]: !prev[roomId] }));
  };

  const handleRoomClick = (roomId: string) => {
    router.push(`/rooms/${roomId}`);
  };

  const handleProceedToCheckout = async () => {
    setCheckoutLoading(true);
    setCheckoutError('');
    
    try {
      // Kiểm tra giỏ hàng
      if (items.length === 0) {
        setCheckoutError('Giỏ hàng trống');
        return;
      }

      // Lấy selected item
      const selectedItem = items.find(item => item.room.id === selectedItemId);
      
      if (!selectedItem) {
        setCheckoutError('Vui lòng chọn phòng để thanh toán');
        return;
      }

      // Lấy hotelId từ cart item (fallback to 1 if not set)
      const hotelId = selectedItem.hotelId || 1;
      
      if (!hotelId) {
        setCheckoutError('Không thể xác định khách sạn');
        return;
      }

      // Lấy ratePlanId từ room details
      const detail = roomDetails[selectedItem.room.id];
      if (!detail || !detail.ratePlans || detail.ratePlans.length === 0) {
        setCheckoutError('Không tìm thấy gói giá');
        return;
      }

      const ratePlanId = detail.ratePlans[0].id;
      
      // Lấy packageId nếu có services
      const packageId = (selectedItem.services && selectedItem.services.length > 0) 
        ? parseInt(String(selectedItem.services[0].id))
        : undefined;

      // Format dates to YYYY-MM-DD
      // Convert string dates to Date objects (because persist middleware stores as strings)
      const formatDate = (dateInput: any) => {
        const date = typeof dateInput === 'string' ? new Date(dateInput) : dateInput;
        const year = date.getFullYear();
        const month = String(date.getMonth() + 1).padStart(2, '0');
        const day = String(date.getDate()).padStart(2, '0');
        return `${year}-${month}-${day}`;
      };

      // Tạo hold request
      const holdRequest = {
        roomTypeId: parseInt(selectedItem.room.id),
        ratePlanId: ratePlanId,
        checkinDate: formatDate(selectedItem.checkIn),
        checkoutDate: formatDate(selectedItem.checkOut),
        qty: selectedItem.quantity,
        packageId: packageId,
      };

      // Gọi API tạo hold
      const holdResponse = await createHold(hotelId, holdRequest);
      
      // Lưu hold data vào store
      setHoldData(holdResponse.token, holdResponse.holdId, holdResponse);
      
      // Chuyển đến trang checkout
      router.push('/checkout');
    } catch (error: any) {
      console.error('Error creating hold:', error);
      setCheckoutError(error.message || 'Có lỗi xảy ra khi tạo giữ chỗ');
    } finally {
      setCheckoutLoading(false);
    }
  };

  if (items.length === 0) {
    return (
      <Container maxWidth="md" sx={{ py: { xs: 4, md: 8 } }}>
        <TopPad />
        <Box sx={{ minHeight: '60vh', display: 'flex', flexDirection: 'column', alignItems: 'center', justifyContent: 'center', textAlign: 'center', gap: 2 }}>
          <Box sx={{ width: 80, height: 80, borderRadius: '50%', bgcolor: 'grey.100', display: 'flex', alignItems: 'center', justifyContent: 'center', color: 'text.secondary', mb: 1, boxShadow: 1 }}>
            <ShoppingCart sx={{ fontSize: 40 }} />
          </Box>
          <Typography variant="h5" fontWeight={600}>Giỏ hàng trống</Typography>
          <Typography variant="body1" color="text.secondary">Hãy thêm phòng vào giỏ hàng để tiếp tục</Typography>
          <Button component={Link} href="/rooms" variant="contained" size="large" sx={{ mt: 2 }}>Khám phá phòng</Button>
        </Box>
      </Container>
    );
  }

  return (
    <LocalizationProvider dateAdapter={AdapterDayjs} adapterLocale="vi">
      <Container maxWidth="lg" sx={{ py: { xs: 4, md: 6 } }}>
        <TopPad />
        <Typography variant={isMobile ? 'h4' : 'h3'} gutterBottom fontWeight={700}>Giỏ hàng</Typography>
        <Typography variant="body1" color="text.secondary" sx={{ mb: 4 }}>{items.length} phòng trong giỏ hàng</Typography>
        <Box sx={{ display: 'flex', flexDirection: { xs: 'column', md: 'row' }, gap: 3 }}>
          <Box sx={{ flex: 1 }}>
            {loading ? (
              <Box sx={{ display: 'flex', justifyContent: 'center', py: 4 }}>
                <CircularProgress />
              </Box>
            ) : (
              items.map((item) => {
                const hotel = getHotelForRoom(item.room);
                const details = roomDetails[item.room.id];
                const nights = differenceInDays(item.checkOut, item.checkIn) || 1;
                // Get services from backend data (hotel.services field)
                const services = details?.hotel?.services || [];
                
                console.log('Cart Item Debug:', {
                  roomId: item.room.id,
                  hasDetails: !!details,
                  hasHotel: !!details?.hotel,
                  hasServices: !!details?.hotel?.services,
                  servicesCount: services.length,
                  services: details?.hotel?.services,
                  servicesWithDiscount: services.map(s => ({
                    name: s.name,
                    price: s.price,
                    bookingDiscount: s.bookingDiscount,
                    pricingModel: s.pricingModel,
                    maxCapacity: s.maxCapacity
                  }))
                });
                
                return (
                  <Card 
                    key={item.room.id} 
                    sx={{ 
                      mb: 2,
                      border: selectedItemId === item.room.id ? 2 : 1,
                      borderColor: selectedItemId === item.room.id ? 'primary.main' : 'divider',
                      position: 'relative',
                    }}
                  >
                    <CardContent>
                      {/* Radio button ở góc trái dưới */}
                      <IconButton
                        onClick={() => selectItem(item.room.id)}
                        sx={{
                          position: 'absolute',
                          bottom: 8,
                          left: 8,
                          color: selectedItemId === item.room.id ? 'primary.main' : 'action.disabled',
                        }}
                        size="small"
                      >
                        {selectedItemId === item.room.id ? <RadioButtonChecked /> : <RadioButtonUnchecked />}
                      </IconButton>
                      
                      <Box sx={{ display: 'flex', gap: 2 }}>
                        <Box
                          onClick={() => handleRoomClick(item.room.id)}
                          sx={{
                            width: { xs: 100, sm: 140 },
                            height: { xs: 100, sm: 140 },
                            bgcolor: 'grey.200',
                            borderRadius: 2,
                            flexShrink: 0,
                            backgroundImage: `url(${item.room.images?.[0] || '/images/placeholder.jpg'})`,
                            backgroundSize: 'cover',
                            backgroundPosition: 'center',
                            cursor: 'pointer',
                            transition: 'transform 0.2s',
                            '&:hover': { transform: 'scale(1.05)' },
                          }}
                        />
                        <Box sx={{ flex: 1 }}>
                          <Box sx={{ display: 'flex', justifyContent: 'space-between', alignItems: 'flex-start', mb: 1 }}>
                            <Box sx={{ flex: 1 }}>
                              <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, mb: 0.5, flexWrap: 'wrap' }}>
                                <Typography 
                                  variant="h6" 
                                  fontWeight={600}
                                  onClick={() => handleRoomClick(item.room.id)}
                                  sx={{ cursor: 'pointer', '&:hover': { color: 'primary.main' } }}
                                >
                                  {item.room.name}
                                </Typography>
                                {details && (
                                  <Chip icon={<Person sx={{ fontSize: 16 }} />} label={`${details.capacity} người`} size="small" variant="outlined" />
                                )}
                              </Box>
                              {hotel && (
                                <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                                  <LocationOn fontSize="small" color="action" />
                                  <Typography variant="caption" color="text.secondary">
                                    {hotel.name} • {hotel.location.city}
                                  </Typography>
                                </Box>
                              )}
                            </Box>
                            <Box sx={{ display: 'flex', gap: 1, alignItems: 'center', ml: 2 }}>
                              <IconButton size="small" color="error" onClick={() => removeFromCart(item.room.id)}>
                                <Delete />
                              </IconButton>
                            </Box>
                          </Box>
                          {details && (
                            <Typography variant="body2" color="text.secondary" sx={{ mb: 2, display: '-webkit-box', WebkitLineClamp: 2, WebkitBoxOrient: 'vertical', overflow: 'hidden' }}>
                              {details.description}
                            </Typography>
                          )}
                          <Box sx={{ display: 'flex', flexDirection: { xs: 'column', md: 'row' }, gap: 2, mb: 2 }}>
                            <DatePicker
                              label="Nhận phòng"
                              value={dayjs(item.checkIn)}
                              onChange={(newValue) => { 
                                if (newValue) {
                                  const newCheckIn = newValue.toDate();
                                  const currentCheckOut = item.checkOut instanceof Date ? item.checkOut : dayjs(item.checkOut).toDate();
                                  updateDates(item.room.id, newCheckIn, currentCheckOut);
                                }
                              }}
                              slotProps={{ textField: { size: 'small', fullWidth: true } }}
                              minDate={dayjs(new Date())}
                            />
                            <DatePicker
                              label="Trả phòng"
                              value={dayjs(item.checkOut)}
                              onChange={(newValue) => { 
                                if (newValue) {
                                  const currentCheckIn = item.checkIn instanceof Date ? item.checkIn : dayjs(item.checkIn).toDate();
                                  const newCheckOut = newValue.toDate();
                                  updateDates(item.room.id, currentCheckIn, newCheckOut);
                                }
                              }}
                              slotProps={{ textField: { size: 'small', fullWidth: true } }}
                              minDate={dayjs(item.checkIn)}
                            />
                          </Box>
                          <Box sx={{ display: 'flex', alignItems: 'center', gap: 2, mb: 2 }}>
                            <Typography variant="body2" fontWeight={500}>Số lượng phòng:</Typography>
                            <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                              <IconButton size="small" onClick={() => updateQuantity(item.room.id, item.quantity - 1)} disabled={item.quantity <= 1}>
                                <Remove fontSize="small" />
                              </IconButton>
                              <Typography variant="body1" sx={{ minWidth: 30, textAlign: 'center', fontWeight: 600 }}>{item.quantity}</Typography>
                              <IconButton size="small" onClick={() => updateQuantity(item.room.id, item.quantity + 1)} disabled={item.quantity >= item.room.availableRooms}>
                                <Add fontSize="small" />
                              </IconButton>
                            </Box>
                          </Box>
                          <Box sx={{ display: 'flex', alignItems: 'baseline', gap: 1, mb: 2 }}>
                            <Typography variant="h5" fontWeight={700} color="primary">
                              {(item.room.price * item.quantity * nights).toLocaleString('vi-VN')}₫
                            </Typography>
                            <Typography variant="caption" color="text.secondary">
                              ({item.room.price.toLocaleString('vi-VN')}₫ / phòng / đêm × {item.quantity} phòng × {nights} đêm)
                            </Typography>
                          </Box>
                          {services.length > 0 && (
                            <Box>
                              <Button 
                                size="small" 
                                onClick={() => toggleServicesExpanded(item.room.id)} 
                                endIcon={expandedServices[item.room.id] ? <ExpandLess /> : <ExpandMore />} 
                                sx={{ mb: 1 }}
                              >
                                Dịch vụ khách sạn ({services.length})
                              </Button>
                              {expandedServices[item.room.id] && (
                                <Box sx={{ display: 'flex', flexDirection: 'column', gap: 1 }}>
                                  {services.map((service) => {
                                    const isSelected = item.services?.some(s => s.id === service.id) || false;
                                    
                                    return (
                                      <Card 
                                        key={service.id} 
                                        variant="outlined"
                                        onClick={() => {
                                          if (isSelected) {
                                            removeService(item.room.id, service.id);
                                          } else {
                                            // Xóa dịch vụ cũ (nếu có) trước khi thêm dịch vụ mới
                                            if (item.services && item.services.length > 0) {
                                              item.services.forEach(s => {
                                                removeService(item.room.id, s.id);
                                              });
                                            }
                                            addService(item.room.id, {
                                              id: service.id,
                                              name: service.name,
                                              price: service.price || 0,
                                              description: service.description || '',
                                              bookingDiscount: service.bookingDiscount || 0,
                                              pricingModel: service.pricingModel || 'PER_PERSON'
                                            });
                                          }
                                        }}
                                        sx={{ 
                                          p: 1.5,
                                          bgcolor: isSelected ? 'primary.50' : 'background.paper',
                                          border: '2px solid',
                                          borderColor: isSelected ? 'primary.main' : 'divider',
                                          cursor: 'pointer',
                                          transition: 'all 0.2s',
                                          '&:hover': {
                                            borderColor: 'primary.main',
                                            bgcolor: isSelected ? 'primary.100' : 'action.hover',
                                          }
                                        }}
                                      >
                                        <Box sx={{ display: 'flex', gap: 1.5, alignItems: 'center' }}>
                                          <Box sx={{ 
                                            color: isSelected ? 'primary.main' : 'action.disabled',
                                            display: 'flex',
                                            alignItems: 'center'
                                          }}>
                                            {isSelected ? <RadioButtonChecked /> : <RadioButtonUnchecked />}
                                          </Box>
                                          
                                          {service.coverImage && (
                                            <Box 
                                              sx={{ 
                                                width: 60, 
                                                height: 60, 
                                                borderRadius: 1, 
                                                backgroundImage: `url(${service.coverImage})`, 
                                                backgroundSize: 'cover', 
                                                backgroundPosition: 'center', 
                                                flexShrink: 0 
                                              }} 
                                            />
                                          )}
                                          
                                          <Box sx={{ flex: 1 }}>
                                            <Typography variant="body2" fontWeight={600}>
                                              {service.name}
                                            </Typography>
                                            <Typography 
                                              variant="caption" 
                                              color="text.secondary" 
                                              sx={{ display: 'block', mb: 0.5 }}
                                            >
                                              {service.description}
                                            </Typography>
                                            {service.price && (
                                              <Box>
                                                {(service as any).bookingDiscount && (service as any).bookingDiscount > 0 ? (
                                                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1, flexWrap: 'wrap' }}>
                                                    <Typography 
                                                      variant="caption" 
                                                      color="text.secondary"
                                                      sx={{ textDecoration: 'line-through' }}
                                                    >
                                                      {service.price.toLocaleString('vi-VN')}₫
                                                    </Typography>
                                                    <Typography variant="body2" fontWeight={600} color="error">
                                                      {(service.price * (1 - (service as any).bookingDiscount / 100)).toLocaleString('vi-VN')}₫
                                                    </Typography>
                                                    <Typography variant="caption" color="text.secondary">
                                                      / người / ngày
                                                    </Typography>
                                                    <Chip 
                                                      label={`-${(service as any).bookingDiscount}%`} 
                                                      size="small" 
                                                      color="error" 
                                                      sx={{ height: 20, fontSize: '0.7rem' }}
                                                    />
                                                  </Box>
                                                ) : (
                                                  <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                                                    <Typography variant="body2" fontWeight={600} color="primary">
                                                      {service.price.toLocaleString('vi-VN')}₫
                                                    </Typography>
                                                    <Typography variant="caption" color="text.secondary">
                                                      / người / ngày
                                                    </Typography>
                                                  </Box>
                                                )}
                                              </Box>
                                            )}
                                          </Box>
                                        </Box>
                                      </Card>
                                    );
                                  })}
                                </Box>
                              )}
                            </Box>
                          )}
                        </Box>
                      </Box>
                    </CardContent>
                  </Card>
                );
              })
            )}
          </Box>
          <Box sx={{ width: { xs: '100%', md: 380 } }}>
            <Card sx={{ position: 'sticky', top: 100 }}>
              <CardContent>
                <Typography variant="h6" fontWeight={600} gutterBottom>Tổng quan đơn hàng</Typography>
                <Divider sx={{ my: 2 }} />
                <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                  <Typography variant="body2">Tạm tính:</Typography>
                  <Typography variant="body2" fontWeight={600}>{getSubtotal().toLocaleString('vi-VN')}₫</Typography>
                </Box>
                {discount && (
                  <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 1 }}>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 0.5 }}>
                      <LocalOffer fontSize="small" color="success" />
                      <Typography variant="body2" color="success.main">Giảm giá ({discount.code}):</Typography>
                    </Box>
                    <Box sx={{ display: 'flex', alignItems: 'center', gap: 1 }}>
                      <Typography variant="body2" fontWeight={600} color="success.main">
                        -{(getSubtotal() * (discount.percentage / 100)).toLocaleString('vi-VN')}₫
                      </Typography>
                      <IconButton size="small" onClick={removeDiscount}><Delete fontSize="small" /></IconButton>
                    </Box>
                  </Box>
                )}
                <Divider sx={{ my: 2 }} />
                <Box sx={{ display: 'flex', justifyContent: 'space-between', mb: 3 }}>
                  <Typography variant="h6" fontWeight={700}>Tổng cộng:</Typography>
                  <Typography variant="h6" fontWeight={700} color="primary">{getTotal().toLocaleString('vi-VN')}₫</Typography>
                </Box>
                {!discount && (
                  <Box sx={{ mb: 3 }}>
                    <TextField fullWidth size="small" label="Mã giảm giá" value={discountCode} onChange={(e) => setDiscountCode(e.target.value)} error={!!discountError} helperText={discountError} />
                    <Button fullWidth variant="outlined" onClick={handleApplyDiscount} disabled={!discountCode || discountLoading} sx={{ mt: 1 }}>
                      {discountLoading ? 'Đang áp dụng...' : 'Áp dụng'}
                    </Button>
                  </Box>
                )}
                <Button fullWidth variant="contained" size="large" onClick={handleProceedToCheckout} startIcon={<ShoppingCartCheckout />} disabled={checkoutLoading} sx={{ py: 1.5 }}>
                  {checkoutLoading ? 'Đang tạo giữ chỗ...' : 'Tiến hành thanh toán'}
                </Button>
                {checkoutError && (
                  <Alert severity="error" sx={{ mt: 2 }}>{checkoutError}</Alert>
                )}
                <Alert severity="info" sx={{ mt: 2 }}>Miễn phí hủy phòng trước 24 giờ nhận phòng</Alert>
              </CardContent>
            </Card>
          </Box>
        </Box>
      </Container>
    </LocalizationProvider>
  );
}